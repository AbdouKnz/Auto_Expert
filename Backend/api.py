"""
API HTTP du systeme expert de diagnostic automobile.

Routes :
    GET  /api/health       etat de l'API et du moteur Prolog
    GET  /api/symptomes    symptomes groupes par systeme
    GET  /api/pannes       catalogue des pannes
    POST /api/diagnostic   diagnostic a partir d'une liste de symptomes

Variables d'environnement :
    CORS_ORIGINS   origines autorisees (defaut : http://localhost:5173)
    FLASK_HOST     interface d'ecoute (defaut : 127.0.0.1)
    FLASK_PORT     port (defaut : 5000)
    FLASK_DEBUG    1 pour activer le mode debug
"""

from __future__ import annotations

import os

from flask import Flask, jsonify, request
from flask_cors import CORS

from erreurs import (
    ErreurMoteur,
    MoteurIndisponibleError,
    SymptomeInconnuError,
    SymptomesIncoherentsError,
)
from moteur import obtenir_moteur


def _origines_cors() -> list[str] | str:
    valeur = os.getenv("CORS_ORIGINS", "http://localhost:5173").strip()
    if valeur == "*":
        return "*"
    return [origine.strip() for origine in valeur.split(",") if origine.strip()]


def creer_app() -> Flask:
    app = Flask(__name__)
    app.json.ensure_ascii = False
    CORS(app, resources={r"/api/*": {"origins": _origines_cors()}})

    # ------------------------------------------------------------------
    # Gestion des erreurs
    # ------------------------------------------------------------------

    @app.errorhandler(SymptomeInconnuError)
    def _symptome_inconnu(exc: SymptomeInconnuError):
        return (
            jsonify(
                {
                    "erreur": str(exc),
                    "symptomes_inconnus": exc.symptomes,
                }
            ),
            400,
        )

    @app.errorhandler(SymptomesIncoherentsError)
    def _symptomes_incoherents(exc: SymptomesIncoherentsError):
        return (
            jsonify(
                {
                    "erreur": str(exc),
                    "symptomes_incoherents": exc.symptomes,
                }
            ),
            409,
        )

    @app.errorhandler(MoteurIndisponibleError)
    def _moteur_indisponible(exc: MoteurIndisponibleError):
        return jsonify({"erreur": str(exc)}), 503

    @app.errorhandler(ErreurMoteur)
    def _erreur_moteur(exc: ErreurMoteur):
        return jsonify({"erreur": str(exc)}), 500

    @app.errorhandler(404)
    def _introuvable(_exc):
        return jsonify({"erreur": "Route introuvable."}), 404

    @app.errorhandler(405)
    def _methode_non_autorisee(_exc):
        return jsonify({"erreur": "Methode non autorisee."}), 405

    # ------------------------------------------------------------------
    # Routes
    # ------------------------------------------------------------------

    @app.get("/")
    def racine():
        return jsonify(
            {
                "api": "Systeme expert de diagnostic automobile",
                "version": "1.0",
                "routes": [
                    "GET /api/health",
                    "GET /api/symptomes",
                    "POST /api/symptomes/proches",
                    "GET /api/pannes",
                    "POST /api/diagnostic",
                ],
            }
        )

    @app.get("/api/health")
    def health():
        try:
            etat = obtenir_moteur().sante()
        except MoteurIndisponibleError as exc:
            return (
                jsonify(
                    {
                        "api": "ok",
                        "moteur": {"statut": "indisponible", "erreur": str(exc)},
                    }
                ),
                503,
            )
        return jsonify({"api": "ok", "moteur": etat})

    @app.get("/api/symptomes")
    def symptomes():
        categories = obtenir_moteur().lister_categories()
        total = sum(len(categorie["symptomes"]) for categorie in categories)
        return jsonify({"categories": categories, "total": total})

    @app.post("/api/symptomes/proches")
    def symptomes_proches():
        donnees = request.get_json(silent=True)
        if not isinstance(donnees, dict):
            return jsonify({"erreur": "Corps JSON invalide ou absent."}), 400

        symptomes = donnees.get("symptomes")
        if not isinstance(symptomes, list):
            return (
                jsonify({"erreur": "Le champ 'symptomes' doit etre une liste."}),
                400,
            )
        if not all(isinstance(s, str) for s in symptomes):
            return (
                jsonify({"erreur": "Chaque symptome doit etre une chaine."}),
                400,
            )

        limite = donnees.get("limite", 8)
        if isinstance(limite, bool) or not isinstance(limite, int):
            return (
                jsonify({"erreur": "Le champ 'limite' doit etre un entier."}),
                400,
            )

        suggestions = obtenir_moteur().symptomes_proches(symptomes, limite)
        return jsonify({"symptomes": suggestions})

    @app.get("/api/pannes")
    def pannes():
        liste = obtenir_moteur().lister_pannes()
        return jsonify({"pannes": liste, "total": len(liste)})

    @app.post("/api/diagnostic")
    def diagnostic():
        donnees = request.get_json(silent=True)
        if not isinstance(donnees, dict):
            return jsonify({"erreur": "Corps JSON invalide ou absent."}), 400

        symptomes = donnees.get("symptomes")
        if not isinstance(symptomes, list):
            return (
                jsonify({"erreur": "Le champ 'symptomes' doit etre une liste."}),
                400,
            )
        if not all(isinstance(s, str) for s in symptomes):
            return (
                jsonify({"erreur": "Chaque symptome doit etre une chaine."}),
                400,
            )

        absents = donnees.get("absents", [])
        if absents is None:
            absents = []
        if not isinstance(absents, list) or not all(
            isinstance(s, str) for s in absents
        ):
            return (
                jsonify(
                    {"erreur": "Le champ 'absents' doit etre une liste de chaines."}
                ),
                400,
            )

        elargi = donnees.get("elargi", True)
        if not isinstance(elargi, bool):
            return (
                jsonify({"erreur": "Le champ 'elargi' doit etre un booleen."}),
                400,
            )

        resultats = obtenir_moteur().diagnostiquer(symptomes, absents, elargi)

        reponse = {
            "symptomes": symptomes,
            "absents": absents,
            "resultats": resultats,
            "total": len(resultats),
            "mode": (
                "elargi"
                if any(r.get("niveau") == "elargi" for r in resultats)
                else "exact"
            ),
            "incoherences": [],
        }
        if not resultats:
            reponse["message"] = (
                "Aucune panne connue ne correspond a cette combinaison de symptomes."
            )
        return jsonify(reponse)

    return app
