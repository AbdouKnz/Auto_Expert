import { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react'
import { en } from './en'
import { fr } from './fr'

const DICTIONNAIRES = { fr, en }
const CLE_STOCKAGE = 'autoexpert-langue'

function estLangue(valeur) {
  return valeur === 'fr' || valeur === 'en'
}

function preferenceInitiale() {
  try {
    const choix = window.localStorage.getItem(CLE_STOCKAGE)
    if (estLangue(choix)) return choix
  } catch (erreur) {
    // Stockage indisponible : on retombe sur la langue du navigateur.
  }

  const langueNavigateur = window.navigator.language?.toLowerCase() ?? ''
  return langueNavigateur.startsWith('en') ? 'en' : 'fr'
}

function lire(objet, chemin) {
  return chemin.split('.').reduce((valeur, cle) => valeur?.[cle], objet)
}

function interpoler(texte, parametres) {
  if (!parametres) return texte

  return texte.replace(/\{\{\s*(\w+)\s*\}\}/g, (correspondance, cle) =>
    parametres[cle] === undefined ? correspondance : String(parametres[cle]),
  )
}

function resoudre(valeur, langue, parametres) {
  if (typeof valeur === 'string') {
    return interpoler(valeur, parametres)
  }

  if (valeur && typeof valeur === 'object') {
    const nombre = Number(parametres?.count ?? 0)
    const regle = new Intl.PluralRules(langue).select(nombre)
    const texte = valeur[regle] ?? valeur.other ?? valeur.one ?? ''
    return interpoler(texte, parametres)
  }

  return ''
}

const ContexteTraduction = createContext(null)

export function TraductionProvider({ children }) {
  const [langue, setLangue] = useState(preferenceInitiale)

  useEffect(() => {
    document.documentElement.lang = langue

    try {
      window.localStorage.setItem(CLE_STOCKAGE, langue)
    } catch (erreur) {
      // Stockage indisponible : le choix reste valable pour la session.
    }
  }, [langue])

  const t = useCallback(
    (cle, parametres = {}, secours) => {
      const valeur =
        lire(DICTIONNAIRES[langue], cle) ?? lire(fr, cle) ?? secours

      if (valeur === undefined || valeur === null) return cle
      return resoudre(valeur, langue, parametres)
    },
    [langue],
  )

  const changerLangue = useCallback((suivante) => {
    if (estLangue(suivante)) setLangue(suivante)
  }, [])

  const valeur = useMemo(
    () => ({ langue, changerLangue, t }),
    [langue, changerLangue, t],
  )

  return (
    <ContexteTraduction.Provider value={valeur}>
      {children}
    </ContexteTraduction.Provider>
  )
}

export function useTraduction() {
  const contexte = useContext(ContexteTraduction)

  if (!contexte) {
    throw new Error(
      'useTraduction doit être utilisé à l’intérieur de TraductionProvider.',
    )
  }

  return contexte
}
