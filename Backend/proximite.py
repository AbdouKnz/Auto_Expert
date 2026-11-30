"""
Symptomes proches d'une selection.

Ce module interroge le predicat Prolog `compagnon_panne/3` : pour un symptome
donne, il renvoie les autres symptomes qui apparaissent avec lui dans une regle
de diagnostic, ainsi que les pannes auxquelles ces combinaisons menent.

Aucune logique metier n'est dupliquee cote interface : les suggestions sont
directement issues de la base de connaissances.
"""

from __future__ import annotations

from typing import Any, Iterable

from catalogue import CODE_VALIDE


def _libelle(mapping: dict[str, str] | None, code: str | None) -> str | None:
    if code is None:
        return None
    return (mapping or {}).get(code, code)


def normaliser_codes(codes: Iterable[str] | str | None) -> list[str]:
    """Nettoie et dedoublonne les codes recus en conservant leur ordre."""
    if codes is None:
        return []
    if isinstance(codes, str):
        codes = [codes]

    uniques: list[str] = []
    for code in codes:
        valeur = str(code).strip()
        if valeur and valeur not in uniques:
            uniques.append(valeur)
    return uniques


def lister_symptomes_proches(
    prolog: Any,
    codes: Iterable[str] | str | None,
    libelles_symptomes: dict[str, str],
    libelles_pannes: dict[str, str],
    libelles_categories: dict[str, str],
    categories_symptomes: dict[str, str],
    gravites_pannes: dict[str, str],
    limite: int = 8,
) -> list[dict[str, Any]]:
    """Pour chaque symptome, liste les symptomes qui completent une regle."""
    limite = max(1, min(int(limite), 20))
    resultats: list[dict[str, Any]] = []

    for code in normaliser_codes(codes):
        if not CODE_VALIDE.match(code):
            continue

        try:
            lignes = list(prolog.query(f"compagnon_panne({code}, C, P)"))
        except Exception:
            lignes = []

        pannes_par_compagnon: dict[str, set[str]] = {}
        for ligne in lignes:
            compagnon = str(ligne["C"])
            panne = str(ligne["P"])
            pannes_par_compagnon.setdefault(compagnon, set()).add(panne)

        suggestions: list[dict[str, Any]] = []
        for compagnon, pannes in pannes_par_compagnon.items():
            categorie = categories_symptomes.get(compagnon)
            suggestions.append(
                {
                    "code": compagnon,
                    "libelle": libelles_symptomes.get(compagnon, compagnon),
                    "categorie": categorie,
                    "categorie_libelle": _libelle(
                        libelles_categories, categorie
                    ),
                    "frequence": len(pannes),
                    "pannes": [
                        {
                            "panne": panne,
                            "libelle": libelles_pannes.get(panne, panne),
                            "gravite": gravites_pannes.get(panne, "inconnue"),
                        }
                        for panne in sorted(
                            pannes,
                            key=lambda valeur: libelles_pannes.get(valeur, valeur),
                        )
                    ],
                }
            )

        suggestions.sort(key=lambda s: (-s["frequence"], s["libelle"]))

        categorie_source = categories_symptomes.get(code)
        resultats.append(
            {
                "code": code,
                "libelle": libelles_symptomes.get(code, code),
                "categorie": categorie_source,
                "categorie_libelle": _libelle(
                    libelles_categories, categorie_source
                ),
                "suggestions": suggestions[:limite],
            }
        )

    return resultats
