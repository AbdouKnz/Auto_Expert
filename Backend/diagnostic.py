"""
Logique de diagnostic : validation, requete Prolog et mise en forme.

Ce module ne depend pas de pyswip : il recoit un objet `prolog` deja initialise.

Deux modes coexistent :
- le diagnostic exact historique (`diagnostiquer_listes/7`) ;
- un diagnostic elargi (`diagnostiquer_plausible_listes/9`) utilise en repli
  lorsqu'aucune regle exacte ne correspond. Chaque piste est alors notee par sa
  couverture (pourcentage de conditions satisfaites) et les symptomes manquants
  sont renvoyes pour guider l'utilisateur.
"""

from __future__ import annotations

from typing import Any, Iterable

import catalogue
from config import ORDRE_GRAVITE
from erreurs import (
    ErreurMoteur,
    SymptomeInconnuError,
    SymptomesIncoherentsError,
)

LIMITE_RESULTATS = 12


def normaliser(symptomes: Iterable[str] | str | None) -> list[str]:
    """Nettoie, dedoublonne et conserve l'ordre des codes recus."""
    if symptomes is None:
        return []
    if isinstance(symptomes, str):
        symptomes = [symptomes]

    uniques: list[str] = []
    for symptome in symptomes:
        code = str(symptome).strip()
        if code and code not in uniques:
            uniques.append(code)
    return uniques


def liste_prolog(symptomes: Iterable[str]) -> str:
    """Construit une liste Prolog a partir de codes deja valides."""
    # Les codes sont valides contre le catalogue avant cet appel :
    # ce sont donc des atomes Prolog surs (minuscules, chiffres, _).
    return "[" + ",".join(symptomes) + "]"


def valider(
    presents: list[str],
    absents: list[str],
    symptomes_valides: set[str],
) -> None:
    """Verifie les codes inconnus puis les contradictions present/absent."""
    inconnus = sorted((set(presents) | set(absents)) - symptomes_valides)
    if inconnus:
        raise SymptomeInconnuError(inconnus)

    incoherents = sorted(set(presents) & set(absents))
    if incoherents:
        raise SymptomesIncoherentsError(incoherents)


def _mettre_en_forme(
    prolog: Any,
    code: str,
    gravite: str,
    confiance: int,
    explication: str,
    reparation: str,
    declencheurs: list[str],
    libelles_pannes: dict[str, str],
    libelles_symptomes: dict[str, str],
    libelles_categories: dict[str, str] | None,
    niveau: str,
    couverture: int,
    manquants: list[str],
) -> dict[str, Any]:
    """Construit le dictionnaire commun aux deux modes de diagnostic."""
    fiche = catalogue.lister_fiche(prolog, code)
    categorie = fiche["categorie"]

    return {
        "panne": code,
        "libelle": libelles_pannes.get(code, code),
        "gravite": gravite,
        "confiance": confiance,
        "explication": explication,
        "reparation": reparation,
        "symptomes_declencheurs": declencheurs,
        "justification": " + ".join(
            libelles_symptomes.get(s, s) for s in declencheurs
        ),
        "categorie": categorie,
        "categorie_libelle": (
            (libelles_categories or {}).get(categorie, categorie)
            if categorie
            else None
        ),
        "composants": fiche["composants"],
        "controles": fiche["controles"],
        "preventions": fiche["preventions"],
        "pieces": fiche["pieces"],
        "cout": fiche["cout"],
        "duree": fiche["duree"],
        "pannes_associees": fiche["pannes_associees"],
        "niveau": niveau,
        "couverture": couverture,
        "symptomes_manquants": manquants,
    }


def _diagnostic_exact(
    prolog: Any,
    presents: list[str],
    libelles_pannes: dict[str, str],
    libelles_symptomes: dict[str, str],
    libelles_categories: dict[str, str] | None,
) -> list[dict[str, Any]]:
    """Diagnostic historique : toutes les conditions de la regle sont requises."""
    requete = (
        "diagnostiquer_listes("
        f"{liste_prolog(presents)}, P, G, R, E, C, J)"
    )

    try:
        lignes = list(prolog.query(requete))
    except Exception as exc:
        raise ErreurMoteur(f"Erreur Prolog pendant le diagnostic : {exc}") from exc

    if not lignes:
        return []

    ligne = lignes[0]
    resultats: list[dict[str, Any]] = []
    for index, panne in enumerate(ligne["P"]):
        code = str(panne)
        declencheurs = [str(s) for s in ligne["J"][index]]
        resultats.append(
            _mettre_en_forme(
                prolog,
                code,
                str(ligne["G"][index]),
                int(ligne["C"][index]),
                str(ligne["E"][index]),
                str(ligne["R"][index]),
                declencheurs,
                libelles_pannes,
                libelles_symptomes,
                libelles_categories,
                niveau="exact",
                couverture=100,
                manquants=[],
            )
        )

    resultats.sort(
        key=lambda r: (ORDRE_GRAVITE.get(r["gravite"], 99), -r["confiance"])
    )
    return resultats


def _diagnostic_elargi(
    prolog: Any,
    presents: list[str],
    libelles_pannes: dict[str, str],
    libelles_symptomes: dict[str, str],
    libelles_categories: dict[str, str] | None,
    limite: int,
) -> list[dict[str, Any]]:
    """Pistes probables lorsque le diagnostic exact ne renvoie rien."""
    requete = (
        "diagnostiquer_plausible_listes("
        f"{liste_prolog(presents)}, P, G, R, E, C, D, M, Cov)"
    )

    try:
        lignes = list(prolog.query(requete))
    except Exception as exc:
        raise ErreurMoteur(
            f"Erreur Prolog pendant le diagnostic elargi : {exc}"
        ) from exc

    if not lignes:
        return []

    ligne = lignes[0]
    resultats: list[dict[str, Any]] = []
    for index, panne in enumerate(ligne["P"]):
        code = str(panne)
        resultats.append(
            _mettre_en_forme(
                prolog,
                code,
                str(ligne["G"][index]),
                int(ligne["C"][index]),
                str(ligne["E"][index]),
                str(ligne["R"][index]),
                [str(s) for s in ligne["D"][index]],
                libelles_pannes,
                libelles_symptomes,
                libelles_categories,
                niveau="elargi",
                couverture=int(ligne["Cov"][index]),
                manquants=[str(s) for s in ligne["M"][index]],
            )
        )

    resultats.sort(
        key=lambda r: (
            -r["couverture"],
            ORDRE_GRAVITE.get(r["gravite"], 99),
            -r["confiance"],
        )
    )
    return resultats[:limite]


def diagnostiquer(
    prolog: Any,
    presents: Iterable[str] | str | None,
    absents: Iterable[str] | str | None,
    symptomes_valides: set[str],
    libelles_pannes: dict[str, str],
    libelles_symptomes: dict[str, str],
    libelles_categories: dict[str, str] | None = None,
    elargi: bool = True,
    limite: int = LIMITE_RESULTATS,
) -> list[dict[str, Any]]:
    """Interroge le moteur et renvoie les pannes sous forme de dictionnaires.

    Le mode exact est toujours prioritaire. Le mode elargi ne sert que de
    repli lorsqu'aucune regle complete ne correspond et que `elargi` est vrai.
    """
    presents = normaliser(presents)
    absents = normaliser(absents)
    valider(presents, absents, symptomes_valides)

    if not presents:
        return []

    resultats = _diagnostic_exact(
        prolog,
        presents,
        libelles_pannes,
        libelles_symptomes,
        libelles_categories,
    )
    if resultats or not elargi:
        return resultats[:limite]

    return _diagnostic_elargi(
        prolog,
        presents,
        libelles_pannes,
        libelles_symptomes,
        libelles_categories,
        limite,
    )
