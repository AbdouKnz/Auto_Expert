# Système expert de diagnostic automobile

Application de diagnostic automobile basée sur un moteur d'inférence **Prolog**
(SWI-Prolog), une API **Python/Flask** et une interface **React**.

Le moteur Prolog contient 98 règles de diagnostic, 105 symptômes et 12 systèmes
(électrique, moteur, carburant, admission, refroidissement, freinage,
transmission, suspension, direction, échappement, climatisation, électronique).
Chaque panne possède une fiche descriptive : système, composants mis en cause,
contrôles à effectuer, prévention, pièces à prévoir, coût et durée estimés,
ainsi que les pannes voisines à écarter.

---

## Architecture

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

## Arborescence

```
SysExpert/
├─ Prolog/
│  ├─ connaissances.pl    # composants, symptômes, règles, réparations,
│  │                      # gravités, explications, libellés
│  ├─ faits.pl            # véhicule et symptômes observés
│  ├─ moteur.pl           # diagnostiquer/2, diagnostiquer/3,
│  │                      # diagnostiquer_listes/7, justification, confiance
│  └─ tests.pl            # 13 tests plunit
├─ Backend/
│  ├─ config.py           # chemins, constantes, PATH SWI-Prolog
│  ├─ erreurs.py          # exceptions métier
│  ├─ catalogue.py        # lecture des symptômes / catégories / pannes
│  ├─ proximite.py        # symptômes proches issus des règles Prolog
│  ├─ diagnostic.py       # validation + requête Prolog + mise en forme
│  ├─ moteur.py           # MoteurExpert, singleton, démo
│  ├─ api.py              # routes Flask, CORS, erreurs
│  ├─ run.py              # lancement du serveur
│  ├─ requirements.txt
│  ├─ tests/test_api.py   # 16 tests pytest
│  └─ venv/               # environnement Python (fourni)
└─ Frontend/
   ├─ index.html
   ├─ package.json
   ├─ vite.config.js      # proxy /api → 127.0.0.1:5000
   └─ src/
      ├─ main.jsx
      ├─ App.jsx
      ├─ api.js
      ├─ hooks/useDiagnosis.js
       ├─ pages/NewDiagnosis.jsx
      ├─ pages/Resultats.jsx
       ├─ components/WizardStepper.jsx
       ├─ components/VehicleStep.jsx
       ├─ components/CategoryStep.jsx
       ├─ components/SymptomStep.jsx
      └─ components/RelatedSymptoms.jsx
```

## Prérequis

- **Windows** (les commandes ci-dessous sont PowerShell)
- **SWI-Prolog 11** installé, par défaut dans
  `C:\Program Files\swipl\bin`
- **Python 3.15** (le `venv` fourni utilise cette version)
- **Node.js 24** et **npm 11**

> Le `venv` est nécessaire : le Python global ne contient ni `pyswip` ni `Flask`.

## Installation

### Backend

```powershell
cd D:\Abdou\SysExpert\Backend
.\venv\Scripts\python.exe -m pip install -r requirements.txt
```

Si le `venv` est absent :

```powershell
python -m venv venv
.\venv\Scripts\python.exe -m pip install -r requirements.txt
```

### Frontend

```powershell
cd D:\Abdou\SysExpert\Frontend
npm install
```

## Lancement

### 1. Backend

```powershell
cd D:\Abdou\SysExpert\Backend
.\venv\Scripts\python.exe run.py
```

Attendu :

```
 * Running on http://127.0.0.1:5000
```

### 2. Frontend

```powershell
cd D:\Abdou\SysExpert\Frontend
npm run dev
```

Attendu :

```
Local: http://127.0.0.1:5173/
```

Ouvrir <http://127.0.0.1:5173>.

### Variables d'environnement

| Variable | Défaut | Rôle |
|---|---|---|
| `PROLOG_DIR` | `<projet>\Prolog` | Dossier des fichiers `.pl` |
| `SWIPL_BIN` | `C:\Program Files\swipl\bin` | Dossier `bin` de SWI-Prolog |
| `FLASK_HOST` | `127.0.0.1` | Interface d'écoute |
| `FLASK_PORT` | `5000` | Port du backend |
| `FLASK_DEBUG` | `0` | `1` pour activer le debug |
| `CORS_ORIGINS` | `http://localhost:5173` | Origines autorisées (ou `*`) |
| `VITE_API_URL` | vide (proxy) | URL directe du backend si pas de proxy |

## Parcours de l’interface

1. **Véhicule** — tous les champs sont obligatoires.
2. **Type de problème** — choix du système (électrique, moteur, etc.).
3. **Symptômes** — sélection dans le système choisi, avec un panneau de
   **symptômes associés** calculé à partir des règles Prolog. Les symptômes
   associés peuvent appartenir à d’autres systèmes.
4. **Résultats** — pannes exactes ou pistes probables, avec les symptômes
   manquants à vérifier.

## API

| Méthode | Route | Description |
|---|---|---|
| GET | `/api/health` | État de l'API et du moteur Prolog |
| GET | `/api/symptomes` | Symptômes groupés par système |
| POST | `/api/symptomes/proches` | Symptômes proches d’une sélection (issus des règles) |
| GET | `/api/pannes` | Catalogue des 98 pannes et de leurs fiches descriptives |
| POST | `/api/diagnostic` | Diagnostic à partir de symptômes |

### Exemple

```powershell
$corps = @{
  symptomes = @("ne_demarre_pas", "bruit_cliquetis", "voyant_batterie", "batterie_faible")
} | ConvertTo-Json

Invoke-RestMethod `
  -Uri http://127.0.0.1:5000/api/diagnostic `
  -Method Post `
  -ContentType "application/json" `
  -Body $corps
```

Réponse (extrait) :

```json
{
  "total": 3,
  "mode": "exact",
  "resultats": [
    {
      "panne": "alternateur_defectueux",
      "libelle": "Alternateur défectueux",
      "gravite": "moyenne",
      "confiance": 75,
      "niveau": "exact",
      "couverture": 100,
      "symptomes_manquants": [],
      "explication": "Le voyant batterie est allumé et la batterie est faible.",
      "reparation": "Controler la tension de charge et reparer l alternateur.",
      "symptomes_declencheurs": ["batterie_faible", "voyant_batterie"],
      "justification": "Batterie faible + Voyant batterie allumé",
      "categorie": "electrique",
      "categorie_libelle": "Électrique",
      "composants": ["alternateur"],
      "controles": ["Mesurer la tension de charge moteur tournant."],
      "preventions": ["Controler la courroie et la tension de charge."],
      "pieces": ["Alternateur"],
      "cout": "250-600 EUR",
      "duree": "1 h 30",
      "pannes_associees": ["batterie_dechargee"]
    }
  ],
  "incoherences": []
}
```

### Diagnostic élargi

Si aucune règle exacte ne correspond, l’API renvoie des pistes probables
classées par couverture. Exemple avec le seul symptôme `surchauffe` :

```json
{
  "mode": "elargi",
  "total": 4,
  "resultats": [
    {
      "panne": "thermostat_defectueux",
      "niveau": "elargi",
      "couverture": 50,
      "symptomes_manquants": ["temperature_instable"],
      "confiance": 60
    }
  ]
}
```

Le champ `elargi` (défaut `true`) permet de désactiver ce repli pour ne
conserver que le diagnostic exact.

### Symptômes proches

`POST /api/symptomes/proches` accepte une liste de codes et renvoie, pour
chaque symptôme, les symptômes qui apparaissent avec lui dans une règle de
diagnostic :

```json
{
  "symptomes": [
    {
      "code": "surchauffe",
      "libelle": "Surchauffe moteur",
      "suggestions": [
        {
          "code": "temperature_instable",
          "libelle": "Température instable",
          "frequence": 1,
          "pannes": [
            {
              "panne": "thermostat_defectueux",
              "libelle": "Thermostat défectueux",
              "gravite": "elevee"
            }
          ]
        }
      ]
    }
  ]
}
```

### Codes d'erreur

| Code | Cas |
|---|---|
| `400` | JSON invalide, champ `symptomes` manquant, symptôme inconnu |
| `409` | Symptôme présent **et** absent |
| `503` | Moteur Prolog indisponible |

## Tests

### Prolog (plunit)

```powershell
cd D:\Abdou\SysExpert\Prolog
& "C:\Program Files\swipl\bin\swipl.exe" -s tests.pl -t run_tests
```

Attendu : `All 29 tests passed` (incluant les contrôles de couverture de la base :
symptômes orphelins, fiches incomplètes, règles incohérentes, doublons).

### API (pytest)

```powershell
cd D:\Abdou\SysExpert\Backend
.\venv\Scripts\python.exe -m pytest tests -q
```

Attendu : `24 passed`.

### Frontend (build)

```powershell
cd D:\Abdou\SysExpert\Frontend
npm run build
```

## Fonctionnement du moteur

- **Entrée** : liste de codes de symptômes (`ne_demarre_pas`, `surchauffe`…).
- **Isolation** : `setup_call_cleanup/3` asserte les symptômes, exécute
  `findall`, puis `retractall` — aucune contamination entre deux requêtes.
- **Justification** : `symptomes_requis/2` introspecte la clause
  `diagnostic/1` pour retrouver les symptômes déclencheurs.
- **Confiance** : `45 + 15 × nombre de conditions`, plafonnée à 95
  (2 conditions → 75, 3 conditions → 90).
- **Tri** : gravité (critique → faible), puis confiance décroissante.
- **Diagnostic élargi** : si aucune règle exacte ne correspond, le moteur note
  chaque règle par sa couverture (conditions satisfaites / conditions totales).
  Seules les règles couvertes à 50 % minimum sont renvoyées, triées par
  couverture puis par gravité. Les symptômes manquants sont exposés pour
  permettre à l’utilisateur de compléter sa sélection.
- **Symptômes proches** : `compagnon_panne/3` introspecte les règles pour
  proposer, pour chaque symptôme coché, les symptômes qui complètent une piste.

### Symptôme spécial

`batterie_normale` est un fait Prolog 0-aire, pas un symptôme classique.
Il est exposé comme une case à cocher « Batterie en bon état » et ne peut pas
être combiné avec « Batterie faible » dans l'interface.

## Dépannage

| Problème | Solution |
|---|---|
| `pyswip` ne trouve pas `libswipl.dll` | Vérifier `SWIPL_BIN` ou ajouter `C:\Program Files\swipl\bin` au `PATH` |
| `ModuleNotFoundError: pyswip` | Utiliser `.\venv\Scripts\python.exe`, pas le Python global |
| Port 5000 occupé | `$env:FLASK_PORT="5001"` et mettre à jour le proxy dans `vite.config.js` |
| CORS bloqué | `$env:CORS_ORIGINS="http://localhost:5173"` |
| Aucun symptôme affiché | Vérifier que le backend tourne et que `/api/health` répond `200` |
| Frontend ne trouve pas l'API | Vérifier le proxy Vite ou définir `VITE_API_URL` |
