"""
Lancement du serveur Flask.

Usage :
    .\\venv\\Scripts\\python.exe run.py

Variables d'environnement :
    FLASK_HOST    interface d'ecoute (defaut : 127.0.0.1)
    FLASK_PORT    port (defaut : 5000)
    FLASK_DEBUG   1 pour activer le mode debug
"""

from __future__ import annotations

import os

from api import creer_app

app = creer_app()


if __name__ == "__main__":
    hote = os.getenv("FLASK_HOST", "127.0.0.1")
    port = int(os.getenv("FLASK_PORT", "5000"))
    debug = os.getenv("FLASK_DEBUG", "0") == "1"

    # use_reloader=False : evite un second processus et une seconde instance
    # de SWI-Prolog lors du rechargement automatique.
    app.run(host=hote, port=port, debug=debug, use_reloader=False)
