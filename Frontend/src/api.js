const BASE = import.meta.env.VITE_API_URL ?? ''

async function requete(chemin, options = {}) {
  const reponse = await fetch(`${BASE}${chemin}`, {
    headers: { 'Content-Type': 'application/json' },
    ...options,
  })

  const corps = await reponse.json().catch(() => ({}))

  if (!reponse.ok) {
    const erreur = new Error(corps.erreur ?? `Erreur HTTP ${reponse.status}`)
    erreur.statut = reponse.status
    erreur.details = corps
    throw erreur
  }

  return corps
}

export function recupererSymptomes() {
  return requete('/api/symptomes')
}

export function recupererSymptomesProches(symptomes) {
  return requete('/api/symptomes/proches', {
    method: 'POST',
    body: JSON.stringify({ symptomes }),
  })
}

export function lancerDiagnostic(symptomes, options = {}) {
  return requete('/api/diagnostic', {
    method: 'POST',
    body: JSON.stringify({ symptomes, ...options }),
  })
}
