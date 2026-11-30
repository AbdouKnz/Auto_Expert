"""Exceptions metier du moteur expert."""

from __future__ import annotations


class ErreurMoteur(Exception):
    """Erreur de base du moteur expert."""


class MoteurIndisponibleError(ErreurMoteur):
    """SWI-Prolog, pyswip ou les fichiers .pl sont indisponibles."""


class SymptomeInconnuError(ErreurMoteur):
    """Un ou plusieurs symptomes ne figurent pas dans la base de connaissances."""

    def __init__(self, symptomes: list[str]) -> None:
        self.symptomes = sorted(symptomes)
        super().__init__("Symptome(s) inconnu(s) : " + ", ".join(self.symptomes))


class SymptomesIncoherentsError(ErreurMoteur):
    """Un symptome est declare a la fois present et absent."""

    def __init__(self, symptomes: list[str]) -> None:
        self.symptomes = sorted(symptomes)
        super().__init__(
            "Symptome(s) a la fois present(s) et absent(s) : "
            + ", ".join(self.symptomes)
        )
