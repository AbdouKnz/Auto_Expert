# Système expert de diagnostic automobile

Diagnostic de pannes automobiles via un moteur d'inférence **Prolog** (SWI-Prolog), une API **Flask** et une interface **React**.

- **98 règles** de diagnostic, **105 symptômes**, **12 systèmes** (électrique, moteur, carburant, admission, refroidissement, freinage, transmission, suspension, direction, échappement, climatisation, électronique)
- Chaque panne a une fiche : composants en cause, contrôles, prévention, pièces, coût et durée estimés, pannes voisines à écarter

# Architecture

```
┌─────────────────────────┐
│  React (Vite)           │  Frontend : sélection + résultats
│  localhost:5173         │
└───────────┬─────────────┘
            │ /api (proxy Vite)
┌───────────▼─────────────┐
│  Flask                  │  Backend : validation, HTTP, CORS
│  localhost:5000         │
└───────────┬─────────────┘
            │ pyswip
┌───────────▼─────────────┐
│  SWI-Prolog             │  moteur.pl : inférence, justification,
│  connaissances.pl       │  confiance
│  faits.pl               │
└─────────────────────────┘
```

```
SysExpert/
├─ Prolog/     connaissances.pl · faits.pl · moteur.pl · tests.pl
├─ Backend/    api.py · diagnostic.py · moteur.py · catalogue.py · proximite.py
│              config.py · erreurs.py · run.py · tests/ · requirements.txt
└─ Frontend/   vite.config.js · src/ (App, api.js, hooks/, pages/, components/)
```

# Prérequis

- Windows (commandes PowerShell)
- SWI-Prolog 11 (par défaut dans `C:\Program Files\swipl\bin`)
- Python 3.15
- Node.js 24 et npm 11

# Installation et lancement

**Backend**

```powershell
cd SysExpert\Backend
python -m venv venv                      # si le venv est absent
.\venv\Scripts\python.exe -m pip install -r requirements.txt
.\venv\Scripts\python.exe run.py         # → http://127.0.0.1:5000
```

**Frontend**

```powershell
cd SysExpert\Frontend
npm install
npm run dev                              # → http://127.0.0.1:5173
```

> Utiliser le Python du `venv` : le Python global ne contient ni `pyswip` ni `Flask`.

# Variables d'environnement

| Variable | Défaut | Rôle |
|---|---|---|
| `PROLOG_DIR` | `<projet>\Prolog` | Dossier des fichiers `.pl` |
| `SWIPL_BIN` | `C:\Program Files\swipl\bin` | Dossier `bin` de SWI-Prolog |
| `FLASK_HOST` / `FLASK_PORT` | `127.0.0.1` / `5000` | Interface et port du backend |
| `FLASK_DEBUG` | `0` | `1` pour activer le debug |
| `CORS_ORIGINS` | `http://localhost:5173` | Origines autorisées (ou `*`) |
| `VITE_API_URL` | vide (proxy) | URL directe du backend sans proxy |

# Parcours utilisateur

1. **Véhicule** : tous les champs sont obligatoires
2. **Type de problème** : choix du système
3. **Symptômes** : sélection, avec un panneau de symptômes associés (calculé depuis les règles, pouvant venir d'autres systèmes)
4. **Résultats** : pannes exactes ou pistes probables, avec les symptômes manquants à vérifier

# API

| Méthode | Route | Description |
|---|---|---|
| GET | `/api/health` | État de l'API et du moteur Prolog |
| GET | `/api/symptomes` | Symptômes groupés par système |
| POST | `/api/symptomes/proches` | Symptômes proches d'une sélection |
| GET | `/api/pannes` | Catalogue des pannes et fiches |
| POST | `/api/diagnostic` | Diagnostic à partir de symptômes |

**Codes d'erreur** : `400` JSON invalide, `symptomes` manquant ou symptôme inconnu · `409` symptôme à la fois présent et absent · `503` moteur Prolog indisponible

# Fonctionnement du moteur

- **Entrée** : liste de codes de symptômes (`ne_demarre_pas`, `surchauffe`…)
- **Isolation** : `setup_call_cleanup/3` asserte les symptômes, lance `findall`, puis `retractall` ; aucune contamination entre requêtes
- **Justification** : `symptomes_requis/2` introspecte la clause `diagnostic/1` pour retrouver les symptômes déclencheurs
- **Confiance** : `45 + 15 × nb_conditions`, plafonnée à 95
- **Tri** : gravité (critique → faible), puis confiance décroissante
- **Diagnostic élargi** : sans règle exacte, chaque règle est notée par sa couverture (conditions satisfaites / totales) ; seules les règles couvertes à 50 % minimum sont renvoyées, avec les symptômes manquants
- **Symptômes proches** : `compagnon_panne/3` propose, pour chaque symptôme coché, ceux qui complètent une piste
- **Cas spécial** : `batterie_normale` est un fait 0-aire exposé comme case « Batterie en bon état », incompatible avec « Batterie faible »

# Tests

```powershell
# Prolog (plunit) : 29 tests, dont contrôles de cohérence de la base
cd SysExpert\Prolog
& "C:\Program Files\swipl\bin\swipl.exe" -s tests.pl -t run_tests

# API (pytest) : 16 tests
cd SysExpert\Backend
.\venv\Scripts\python.exe -m pytest tests
```

# Dépannage

| Problème | Solution |
|---|---|
| `pyswip` ne trouve pas `libswipl.dll` | Définir `SWIPL_BIN` ou ajouter `C:\Program Files\swipl\bin` au `PATH` |
| `ModuleNotFoundError: pyswip` | Utiliser `.\venv\Scripts\python.exe` |
| Port 5000 occupé | `$env:FLASK_PORT="5001"` et mettre à jour le proxy dans `vite.config.js` |
| CORS bloqué | `$env:CORS_ORIGINS="http://localhost:5173"` |
| Aucun symptôme affiché | Vérifier que `/api/health` répond `200` |
| Frontend ne trouve pas l'API | Vérifier le proxy Vite ou définir `VITE_API_URL` |
