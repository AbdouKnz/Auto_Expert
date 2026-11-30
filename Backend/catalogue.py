"""
Lecture du catalogue Prolog.

Ce module ne depend pas de pyswip : il recoit un objet `prolog` deja initialise
et se contente de lire les faits d'affichage (symptomes, categories, pannes)
ainsi que les fiches descriptives enrichies (systeme, composants, controles,
prevention, pieces, cout, duree, pannes associees).
"""

from __future__ import annotations

import re
from typing import Any

from config import ORDRE_CATEGORIES

# Champs de fiche_panne/3 qui peuvent avoir plusieurs valeurs.
CHAMPS_LISTES = (
    "composants",
    "controles",
    "preventions",
    "pieces",
    "pannes_associees",
)

CODE_VALIDE = re.compile(r"^[a-z][a-z0-9_]*$")


def _fiche_vide() -> dict[str, Any]:
    return {
        "categorie": None,
        "composants": [],
        "controles": [],
        "preventions": [],
        "pieces": [],
        "cout": None,
        "duree": None,
        "pannes_associees": [],
    }


def lister_fiche(prolog: Any, code: str) -> dict[str, Any]:
    """Fiche descriptive d'une panne, via fiche_panne/3.

    Les champs absents restent vides : la fiche n'echoue jamais et ne bloque
    donc pas un diagnostic.
    """
    fiche = _fiche_vide()
    if not CODE_VALIDE.match(code):
        return fiche

    try:
        lignes = list(prolog.query(f"fiche_panne({code}, Cle, Valeur)"))
    except Exception:
        return fiche

    for ligne in lignes:
        cle = str(ligne["Cle"])
        valeur = str(ligne["Valeur"])
        if cle in CHAMPS_LISTES:
            fiche[cle].append(valeur)
        elif cle in ("categorie", "cout", "duree") and fiche[cle] is None:
            fiche[cle] = valeur

    for cle in CHAMPS_LISTES:
        fiche[cle] = sorted(set(fiche[cle]))
    return fiche


def lister_symptomes(
    prolog: Any, libelles_symptomes: dict[str, str]
) -> list[dict[str, str]]:
    """Tous les symptomes avec leur libelle et leur categorie."""
    return [
        {
            "code": str(ligne["S"]),
            "libelle": libelles_symptomes.get(str(ligne["S"]), str(ligne["S"])),
            "categorie": str(ligne["C"]),
        }
        for ligne in prolog.query("symptome_categorie(S, C)")
    ]


def lister_categories(
    prolog: Any,
    libelles_symptomes: dict[str, str],
    libelles_categories: dict[str, str],
) -> list[dict[str, Any]]:
    """Symptomes regroupes par systeme, dans l'ordre d'affichage."""
    symptomes = lister_symptomes(prolog, libelles_symptomes)

    groupes: dict[str, list[dict[str, str]]] = {}
    for symptome in symptomes:
        groupes.setdefault(symptome["categorie"], []).append(symptome)

    def rang(code: str) -> tuple[int, str]:
        try:
            return (ORDRE_CATEGORIES.index(code), code)
        except ValueError:
            return (len(ORDRE_CATEGORIES), code)

    return [
        {
            "code": code,
            "libelle": libelles_categories.get(code, code),
            "symptomes": sorted(groupes.get(code, []), key=lambda s: s["libelle"]),
        }
        for code in sorted(groupes, key=rang)
    ]


def lister_pannes(
    prolog: Any,
    libelles_pannes: dict[str, str],
    libelles_categories: dict[str, str] | None = None,
) -> list[dict[str, Any]]:
    """Catalogue complet des pannes connues, fiches descriptives incluses."""
    libelles_categories = libelles_categories or {}
    pannes = [str(ligne["P"]) for ligne in prolog.query("libelle_panne(P, L)")]
    gravites = {
        str(ligne["P"]): str(ligne["G"])
        for ligne in prolog.query("gravite(P, G)")
    }
    reparations = {
        str(ligne["P"]): str(ligne["R"])
        for ligne in prolog.query("reparation(P, R)")
    }
    explications = {
        str(ligne["P"]): str(ligne["E"])
        for ligne in prolog.query("explication(P, E)")
    }

    catalogue = []
    for panne in pannes:
        fiche = lister_fiche(prolog, panne)
        categorie = fiche["categorie"]
        catalogue.append(
            {
                "panne": panne,
                "libelle": libelles_pannes.get(panne, panne),
                "gravite": gravites.get(panne, "inconnue"),
                "reparation": reparations.get(panne, ""),
                "explication": explications.get(panne, ""),
                "categorie": categorie,
                "categorie_libelle": (
                    libelles_categories.get(categorie, categorie)
                    if categorie
                    else None
                ),
                **{
                    cle: fiche[cle]
                    for cle in CHAMPS_LISTES
                },
                "cout": fiche["cout"],
                "duree": fiche["duree"],
            }
        )
    return catalogue
