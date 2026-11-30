"""
Tests d'integration de l'API Flask.

Lancement (depuis Backend) :
    .\\venv\\Scripts\\python.exe -m pytest tests -q

Les tests utilisent le client de test Flask : aucun serveur HTTP n'est lance.
Le moteur Prolog est cree une seule fois (singleton) puis reutilise.
"""

from __future__ import annotations

import os

import pytest

from api import creer_app

ORIGINE_DEFAUT = "http://localhost:5173"


@pytest.fixture(scope="module")
def client():
    os.environ.setdefault("CORS_ORIGINS", ORIGINE_DEFAUT)
    app = creer_app()
    app.config.update(TESTING=True)
    with app.test_client() as client:
        yield client


# ---------------------------------------------------------------------------
# Sante et catalogues
# ---------------------------------------------------------------------------


def test_health(client):
    reponse = client.get("/api/health")

    assert reponse.status_code == 200
    corps = reponse.get_json()
    assert corps["api"] == "ok"
    assert corps["moteur"]["statut"] == "ok"


def test_symptomes(client):
    reponse = client.get("/api/symptomes")

    assert reponse.status_code == 200
    corps = reponse.get_json()
    assert corps["total"] == 105
    assert len(corps["categories"]) == 12

    codes = {s["code"] for c in corps["categories"] for s in c["symptomes"]}
    assert "ne_demarre_pas" in codes
    assert "batterie_normale" in codes
    assert "bruit_suspension" in codes
    assert "voyant_abs" in codes

    libelles = {c["code"]: c["libelle"] for c in corps["categories"]}
    assert libelles["suspension"] == "Suspension"
    assert libelles["electronique"] == "Électronique et aides"


def test_symptomes_proches(client):
    reponse = client.post(
        "/api/symptomes/proches",
        json={"symptomes": ["surchauffe"]},
    )

    assert reponse.status_code == 200
    corps = reponse.get_json()
    assert len(corps["symptomes"]) == 1
    groupe = corps["symptomes"][0]
    assert groupe["code"] == "surchauffe"
    suggestions = {s["code"]: s for s in groupe["suggestions"]}
    assert "temperature_instable" in suggestions
    assert "fuite_liquide_refroidissement" in suggestions
    assert suggestions["temperature_instable"]["pannes"][0]["panne"] == (
        "thermostat_defectueux"
    )


def test_symptomes_proches_inconnu(client):
    reponse = client.post(
        "/api/symptomes/proches",
        json={"symptomes": ["foo"]},
    )

    assert reponse.status_code == 400
    assert reponse.get_json()["symptomes_inconnus"] == ["foo"]


def test_symptomes_proches_vide(client):
    reponse = client.post("/api/symptomes/proches", json={"symptomes": []})

    assert reponse.status_code == 200
    assert reponse.get_json()["symptomes"] == []


def test_pannes(client):
    reponse = client.get("/api/pannes")

    assert reponse.status_code == 200
    corps = reponse.get_json()
    assert corps["total"] == 98
    assert all("libelle" in panne for panne in corps["pannes"])
    assert all("gravite" in panne for panne in corps["pannes"])

    pannes = {panne["panne"]: panne for panne in corps["pannes"]}
    assert pannes["amortisseurs_uses"]["categorie"] == "suspension"
    assert pannes["amortisseurs_uses"]["composants"] == ["amortisseur"]
    assert pannes["amortisseurs_uses"]["controles"]
    assert pannes["amortisseurs_uses"]["cout"]
    assert pannes["batterie_dechargee"]["categorie_libelle"] == "Électrique"
    assert pannes["turbo_defectueux"]["pieces"]


# ---------------------------------------------------------------------------
# Diagnostic nominal
# ---------------------------------------------------------------------------


def test_diagnostic_batterie(client):
    reponse = client.post(
        "/api/diagnostic",
        json={
            "symptomes": [
                "ne_demarre_pas",
                "bruit_cliquetis",
                "voyant_batterie",
                "batterie_faible",
            ]
        },
    )

    assert reponse.status_code == 200
    corps = reponse.get_json()
    assert corps["total"] == 3
    assert [r["panne"] for r in corps["resultats"]] == [
        "alternateur_defectueux",
        "batterie_dechargee",
        "batterie_faible",
    ]
    assert corps["resultats"][0]["gravite"] == "moyenne"
    assert corps["resultats"][0]["confiance"] == 75
    assert corps["resultats"][0]["symptomes_declencheurs"] == [
        "batterie_faible",
        "voyant_batterie",
    ]
    assert corps["incoherences"] == []
    assert corps["mode"] == "exact"
    assert corps["resultats"][0]["niveau"] == "exact"
    assert corps["resultats"][0]["couverture"] == 100
    assert corps["resultats"][0]["symptomes_manquants"] == []


def test_diagnostic_elargi(client):
    reponse = client.post(
        "/api/diagnostic",
        json={"symptomes": ["surchauffe"]},
    )

    assert reponse.status_code == 200
    corps = reponse.get_json()
    assert corps["mode"] == "elargi"
    assert corps["total"] > 0
    assert all(r["niveau"] == "elargi" for r in corps["resultats"])

    pannes = {r["panne"]: r for r in corps["resultats"]}
    assert "thermostat_defectueux" in pannes
    thermostat = pannes["thermostat_defectueux"]
    assert thermostat["couverture"] == 50
    assert thermostat["symptomes_manquants"] == ["temperature_instable"]


def test_diagnostic_elargi_desactive(client):
    reponse = client.post(
        "/api/diagnostic",
        json={"symptomes": ["surchauffe"], "elargi": False},
    )

    assert reponse.status_code == 200
    corps = reponse.get_json()
    assert corps["total"] == 0
    assert corps["mode"] == "exact"
    assert "message" in corps


def test_diagnostic_moteur(client):
    reponse = client.post(
        "/api/diagnostic",
        json={
            "symptomes": [
                "fumee_noire",
                "consommation_elevee",
                "perte_puissance",
            ]
        },
    )

    assert reponse.status_code == 200
    pannes = {r["panne"] for r in reponse.get_json()["resultats"]}
    assert pannes == {"injecteurs_defectueux", "probleme_filtre_air"}


def test_diagnostic_refroidissement(client):
    reponse = client.post(
        "/api/diagnostic",
        json={"symptomes": ["surchauffe", "temperature_instable"]},
    )

    assert reponse.status_code == 200
    pannes = [r["panne"] for r in reponse.get_json()["resultats"]]
    assert pannes == ["thermostat_defectueux"]


def test_diagnostic_batterie_normale(client):
    reponse = client.post(
        "/api/diagnostic",
        json={
            "symptomes": [
                "ne_demarre_pas",
                "bruit_cliquetis",
                "batterie_normale",
            ]
        },
    )

    assert reponse.status_code == 200
    pannes = [r["panne"] for r in reponse.get_json()["resultats"]]
    assert pannes == ["demarreur_defectueux"]


def test_diagnostic_suspension(client):
    reponse = client.post(
        "/api/diagnostic",
        json={"symptomes": ["bruit_suspension", "rebonds_excessifs"]},
    )

    assert reponse.status_code == 200
    resultats = reponse.get_json()["resultats"]
    assert [r["panne"] for r in resultats] == ["amortisseurs_uses"]
    resultat = resultats[0]
    assert resultat["categorie"] == "suspension"
    assert resultat["categorie_libelle"] == "Suspension"
    assert resultat["composants"] == ["amortisseur"]
    assert resultat["controles"]
    assert resultat["preventions"]
    assert resultat["pieces"]
    assert resultat["cout"]
    assert resultat["duree"]
    assert resultat["pannes_associees"] == ["amortisseur_fuyard"]


def test_diagnostic_electronique(client):
    reponse = client.post(
        "/api/diagnostic",
        json={"symptomes": ["voyant_esp", "capteur_defaillant"]},
    )

    assert reponse.status_code == 200
    resultats = reponse.get_json()["resultats"]
    assert [r["panne"] for r in resultats] == ["capteur_esp_defectueux"]
    assert resultats[0]["categorie_libelle"] == "Électronique et aides"


def test_diagnostic_echappement(client):
    reponse = client.post(
        "/api/diagnostic",
        json={"symptomes": ["voyant_antipollution", "odeur_oeuf_pourri"]},
    )

    assert reponse.status_code == 200
    pannes = [r["panne"] for r in reponse.get_json()["resultats"]]
    assert pannes == ["catalyseur_defectueux"]


# ---------------------------------------------------------------------------
# Cas limites
# ---------------------------------------------------------------------------


def test_diagnostic_vide(client):
    reponse = client.post("/api/diagnostic", json={"symptomes": []})

    assert reponse.status_code == 200
    corps = reponse.get_json()
    assert corps["total"] == 0
    assert "message" in corps


def test_diagnostic_symptome_inconnu(client):
    reponse = client.post("/api/diagnostic", json={"symptomes": ["foo", "bar"]})

    assert reponse.status_code == 400
    corps = reponse.get_json()
    assert corps["symptomes_inconnus"] == ["bar", "foo"]


def test_diagnostic_incoherent(client):
    reponse = client.post(
        "/api/diagnostic",
        json={"symptomes": ["surchauffe"], "absents": ["surchauffe"]},
    )

    assert reponse.status_code == 409
    corps = reponse.get_json()
    assert corps["symptomes_incoherents"] == ["surchauffe"]


def test_diagnostic_champ_manquant(client):
    reponse = client.post("/api/diagnostic", json={})

    assert reponse.status_code == 400
    assert "symptomes" in reponse.get_json()["erreur"]


def test_diagnostic_mauvais_type(client):
    reponse = client.post("/api/diagnostic", json={"symptomes": "ne_demarre_pas"})

    assert reponse.status_code == 400


def test_diagnostic_json_invalide(client):
    reponse = client.post(
        "/api/diagnostic",
        data="pas du json",
        content_type="application/json",
    )

    assert reponse.status_code == 400
    assert "JSON" in reponse.get_json()["erreur"]


# ---------------------------------------------------------------------------
# Isolation et CORS
# ---------------------------------------------------------------------------


def test_isolation_entre_requetes(client):
    charge = {"symptomes": ["ne_demarre_pas", "voyant_batterie"]}

    premier = client.post("/api/diagnostic", json=charge).get_json()
    deuxieme = client.post("/api/diagnostic", json=charge).get_json()
    assert premier["resultats"] == deuxieme["resultats"]

    vide = client.post("/api/diagnostic", json={"symptomes": []}).get_json()
    assert vide["total"] == 0


def test_cors(client):
    origine = os.environ.get("CORS_ORIGINS", ORIGINE_DEFAUT)
    origine = origine.split(",")[0].strip()

    if origine == "*":
        pytest.skip("CORS ouvert a toutes les origines.")

    reponse = client.get("/api/symptomes", headers={"Origin": origine})

    assert reponse.status_code == 200
    assert reponse.headers.get("Access-Control-Allow-Origin") == origine


def test_route_inconnue(client):
    reponse = client.get("/api/inexistante")

    assert reponse.status_code == 404
    assert reponse.is_json
    assert "erreur" in reponse.get_json()
