"""
Moteur expert : composition du pont Python <-> Prolog.

Ce module est le point d'entree cote Python :
- importe config (qui configure le PATH de SWI-Prolog) avant pyswip ;
- charge les fichiers .pl une seule fois ;
- expose un singleton thread-safe.

Usage :
    from moteur import obtenir_moteur

    moteur = obtenir_moteur()
    moteur.diagnostiquer(["ne_demarre_pas", "voyant_batterie"])
"""

from __future__ import annotations

import threading
from pathlib import Path
from typing import Any, Iterable

from config import DOSSIER_PROLOG, FICHIERS_PROLOG
from erreurs import ErreurMoteur, MoteurIndisponibleError

import catalogue
import diagnostic
import proximite

try:
    from pyswip import Prolog, PySwipError
    from pyswip.prolog import PrologError

    _PYSWIP_OK = True
    _PYSWIP_ERREUR: Exception | None = None
except Exception as exc:  # pragma: no cover - depend de l'environnement
    Prolog = None  # type: ignore[assignment]
    PrologError = Exception  # type: ignore[assignment,misc]
    PySwipError = Exception  # type: ignore[assignment,misc]
    _PYSWIP_OK = False
    _PYSWIP_ERREUR = exc


class MoteurExpert:
    """Encapsule une instance SWI-Prolog et expose une API Python simple."""

    def __init__(
        self,
        dossier_prolog: str | Path | None = None,
        fichiers: Iterable[str] | None = None,
    ) -> None:
        if not _PYSWIP_OK:
            raise MoteurIndisponibleError(
                "pyswip/SWI-Prolog indisponible. Verifiez l'installation de "
                "SWI-Prolog et la variable SWIPL_BIN."
            ) from _PYSWIP_ERREUR

        self._verrou = threading.RLock()
        self._dossier = Path(dossier_prolog or DOSSIER_PROLOG).resolve()
        self._fichiers = tuple(fichiers or FICHIERS_PROLOG)

        self._verifier_fichiers()
        try:
            self._prolog = Prolog()
            self._charger_fichiers()
        except (PrologError, PySwipError, OSError) as exc:
            raise MoteurIndisponibleError(
                f"Impossible d'initialiser SWI-Prolog : {exc}"
            ) from exc

        self._symptomes_valides = self._charger_symptomes_valides()
        self._libelles_symptomes = self._charger_libelles("libelle_symptome")
        self._libelles_pannes = self._charger_libelles("libelle_panne")
        self._libelles_categories = self._charger_libelles("libelle_categorie")
        self._categories_symptomes = self._charger_categories_symptomes()
        self._gravites_pannes = self._charger_gravites()

    # ------------------------------------------------------------------
    # Initialisation
    # ------------------------------------------------------------------

    def _verifier_fichiers(self) -> None:
        manquants = [
            nom for nom in self._fichiers if not (self._dossier / nom).is_file()
        ]
        if manquants:
            raise MoteurIndisponibleError(
                f"Fichier(s) Prolog introuvable(s) dans {self._dossier} : "
                + ", ".join(manquants)
            )

    def _charger_fichiers(self) -> None:
        for nom in self._fichiers:
            self._prolog.consult((self._dossier / nom).as_posix())

    def _charger_symptomes_valides(self) -> set[str]:
        lignes = self._prolog.query("symptome_categorie(S, C)")
        return {str(ligne["S"]) for ligne in lignes}

    def _charger_libelles(self, predicat: str) -> dict[str, str]:
        lignes = self._prolog.query(f"{predicat}(X, L)")
        return {str(ligne["X"]): str(ligne["L"]) for ligne in lignes}

    def _charger_categories_symptomes(self) -> dict[str, str]:
        lignes = self._prolog.query("symptome_categorie(S, C)")
        return {str(ligne["S"]): str(ligne["C"]) for ligne in lignes}

    def _charger_gravites(self) -> dict[str, str]:
        lignes = self._prolog.query("gravite(P, G)")
        return {str(ligne["P"]): str(ligne["G"]) for ligne in lignes}

    # ------------------------------------------------------------------
    # Lecture du catalogue
    # ------------------------------------------------------------------

    def sante(self) -> dict[str, Any]:
        """Etat du moteur, utile pour GET /api/health."""
        with self._verrou:
            try:
                actif = bool(list(self._prolog.query("current_predicate(diagnostic/1)")))
            except (PrologError, PySwipError):
                actif = False
        return {
            "statut": "ok" if actif else "degrade",
            "dossier_prolog": str(self._dossier),
            "fichiers": list(self._fichiers),
        }

    def lister_symptomes(self) -> list[dict[str, str]]:
        with self._verrou:
            return catalogue.lister_symptomes(
                self._prolog, self._libelles_symptomes
            )

    def lister_categories(self) -> list[dict[str, Any]]:
        with self._verrou:
            return catalogue.lister_categories(
                self._prolog,
                self._libelles_symptomes,
                self._libelles_categories,
            )

    def lister_pannes(self) -> list[dict[str, Any]]:
        with self._verrou:
            return catalogue.lister_pannes(
                self._prolog,
                self._libelles_pannes,
                self._libelles_categories,
            )

    # ------------------------------------------------------------------
    # Symptomes proches
    # ------------------------------------------------------------------

    def symptomes_proches(
        self,
        symptomes: Iterable[str] | str | None,
        limite: int = 8,
    ) -> list[dict[str, Any]]:
        """Symptomes qui completent une regle pour chaque code fourni."""
        codes = proximite.normaliser_codes(symptomes)
        diagnostic.valider(codes, [], self._symptomes_valides)
        with self._verrou:
            return proximite.lister_symptomes_proches(
                self._prolog,
                codes,
                self._libelles_symptomes,
                self._libelles_pannes,
                self._libelles_categories,
                self._categories_symptomes,
                self._gravites_pannes,
                limite,
            )

    # ------------------------------------------------------------------
    # Diagnostic
    # ------------------------------------------------------------------

    def diagnostiquer(
        self,
        symptomes: Iterable[str] | str | None,
        absents: Iterable[str] | str | None = None,
        elargi: bool = True,
    ) -> list[dict[str, Any]]:
        """Diagnostique une liste de symptomes presents.

        Leve SymptomeInconnuError si un code est absent du catalogue,
        SymptomesIncoherentsError si un code est a la fois present et absent.

        Si aucune regle exacte ne correspond et que `elargi` est vrai, renvoie
        des pistes classees par couverture des conditions de regle.
        """
        with self._verrou:
            return diagnostic.diagnostiquer(
                self._prolog,
                symptomes,
                absents,
                self._symptomes_valides,
                self._libelles_pannes,
                self._libelles_symptomes,
                self._libelles_categories,
                elargi=elargi,
            )


# ============================================================================
# SINGLETON
# ============================================================================

_moteur: MoteurExpert | None = None
_verrou_singleton = threading.Lock()


def obtenir_moteur() -> MoteurExpert:
    """Retourne l'instance unique du moteur (creation paresseuse et thread-safe)."""
    global _moteur
    if _moteur is None:
        with _verrou_singleton:
            if _moteur is None:
                _moteur = MoteurExpert()
    return _moteur


# ============================================================================
# DEMONSTRATION
# ============================================================================

if __name__ == "__main__":
    moteur = obtenir_moteur()

    print("Sante        :", moteur.sante())
    print("Categories   :", [c["code"] for c in moteur.lister_categories()])
    print("Symptomes    :", len(moteur.lister_symptomes()))
    print("Pannes       :", len(moteur.lister_pannes()))

    exemple = [
        "ne_demarre_pas",
        "bruit_cliquetis",
        "voyant_batterie",
        "batterie_faible",
    ]
    print("\nDiagnostic pour", exemple)
    for resultat in moteur.diagnostiquer(exemple):
        print(
            f"  - {resultat['libelle']} "
            f"({resultat['gravite']}, {resultat['confiance']} %) : "
            f"{resultat['justification']}"
        )

    print("\nDeuxieme appel (isolation) :", moteur.diagnostiquer([]))
