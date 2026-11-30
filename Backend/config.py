"""
Configuration du pont Python <-> Prolog.

Ce module doit etre importe AVANT pyswip : il ajoute le dossier bin de
SWI-Prolog au PATH, ce qui permet a pyswip de trouver libswipl.dll sous Windows.

Variables d'environnement :
    PROLOG_DIR   dossier des fichiers .pl      (defaut : <projet>/Prolog)
    SWIPL_BIN    dossier bin de SWI-Prolog     (defaut : C:\\Program Files\\swipl\\bin)
"""

from __future__ import annotations

import os
from pathlib import Path

RACINE_PROJET = Path(__file__).resolve().parent.parent
DOSSIER_PROLOG = Path(
    os.getenv("PROLOG_DIR", str(RACINE_PROJET / "Prolog"))
).resolve()
SWIPL_BIN = os.getenv("SWIPL_BIN", r"C:\Program Files\swipl\bin")
FICHIERS_PROLOG = ("connaissances.pl", "faits.pl", "moteur.pl")

# Ordre d'affichage : les pannes les plus graves d'abord.
ORDRE_GRAVITE = {"critique": 0, "elevee": 1, "moyenne": 2, "faible": 3}

# Ordre d'affichage des groupes de symptomes dans l'interface.
ORDRE_CATEGORIES = [
    "electrique",
    "moteur",
    "carburant",
    "admission",
    "refroidissement",
    "freinage",
    "transmission",
    "suspension",
    "direction",
    "echappement",
    "climatisation",
    "electronique",
]


def configurer_path_swipl() -> None:
    """Ajoute le dossier bin de SWI-Prolog au PATH si necessaire."""
    if not SWIPL_BIN or not Path(SWIPL_BIN).is_dir():
        return
    chemins = os.environ.get("PATH", "").split(os.pathsep)
    if SWIPL_BIN not in chemins:
        os.environ["PATH"] = SWIPL_BIN + os.pathsep + os.environ.get("PATH", "")


configurer_path_swipl()
