import { useCallback, useEffect, useState } from 'react'

const CLE = 'autoexpert-theme'

function preferenceInitiale() {
  try {
    const choix = window.localStorage.getItem(CLE)
    if (choix === 'dark') return true
    if (choix === 'light') return false
  } catch (erreur) {
    // Stockage indisponible : on retombe sur la préférence système.
  }

  return window.matchMedia('(prefers-color-scheme: dark)').matches
}

/**
 * Gère le thème clair / sombre : choix persistant, préférence système en
 * secours, et application de la classe `dark` sur <html>.
 */
export function useTheme() {
  const [sombre, setSombre] = useState(preferenceInitiale)

  useEffect(() => {
    document.documentElement.classList.toggle('dark', sombre)
  }, [sombre])

  useEffect(() => {
    const media = window.matchMedia('(prefers-color-scheme: dark)')

    function suivreSysteme(evenement) {
      try {
        if (window.localStorage.getItem(CLE)) return
      } catch (erreur) {
        // Stockage indisponible : on suit le système.
      }
      setSombre(evenement.matches)
    }

    media.addEventListener('change', suivreSysteme)
    return () => media.removeEventListener('change', suivreSysteme)
  }, [])

  const basculer = useCallback(() => {
    setSombre((actuel) => {
      const suivant = !actuel
      try {
        window.localStorage.setItem(CLE, suivant ? 'dark' : 'light')
      } catch (erreur) {
        // Stockage indisponible : le choix reste en mémoire.
      }
      return suivant
    })
  }, [])

  return { sombre, basculer }
}
