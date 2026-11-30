import { useCallback, useEffect, useMemo, useState } from 'react'
import {
  lancerDiagnostic,
  recupererSymptomes,
  recupererSymptomesProches,
} from '../api.js'
import { INCOMPATIBLES } from '../data/symptoms.js'
import { useTraduction } from '../traduction/index.jsx'

const VEHICULE_INITIAL = {
  marque: '',
  modele: '',
  annee: '',
  motorisation: '',
}

const CHAMPS_REQUIS = ['marque', 'modele', 'annee', 'motorisation']

/**
 * Centralise le catalogue, le parcours en trois etapes, la selection des
 * symptomes, les suggestions issues de Prolog et les resultats.
 */
export function useDiagnosis() {
  const { t } = useTraduction()
  const [categories, setCategories] = useState([])
  const [totalSymptomes, setTotalSymptomes] = useState(0)
  const [chargementCatalogue, setChargementCatalogue] = useState(true)
  const [erreurCatalogue, setErreurCatalogue] = useState(null)

  const [etape, setEtape] = useState('vehicule')
  const [categorieActive, setCategorieActive] = useState(null)
  const [selection, setSelection] = useState([])
  const [vehicule, setVehicule] = useState(VEHICULE_INITIAL)
  const [erreursVehicule, setErreursVehicule] = useState({})

  const [proches, setProches] = useState([])
  const [chargementProches, setChargementProches] = useState(false)
  const [erreurProches, setErreurProches] = useState(null)

  const [chargement, setChargement] = useState(false)
  const [erreur, setErreur] = useState(null)
  const [resultats, setResultats] = useState([])
  const [message, setMessage] = useState(null)

  const chargerCatalogue = useCallback(async () => {
    setChargementCatalogue(true)
    setErreurCatalogue(null)

    try {
      const reponse = await recupererSymptomes()
      const liste = reponse.categories ?? []

      setCategories(liste)
      setTotalSymptomes(
        reponse.total ??
          liste.reduce((total, categorie) => total + categorie.symptomes.length, 0),
      )
    } catch (probleme) {
      setErreurCatalogue(probleme.message)
    } finally {
      setChargementCatalogue(false)
    }
  }, [])

  useEffect(() => {
    chargerCatalogue()
  }, [chargerCatalogue])

  const categoriesDisponibles = useMemo(
    () => categories.filter((categorie) => categorie.symptomes.length > 0),
    [categories],
  )

  const categorieCourante = useMemo(
    () =>
      categoriesDisponibles.find(
        (categorie) => categorie.code === categorieActive,
      ) ?? null,
    [categoriesDisponibles, categorieActive],
  )

  const symptomesCategorie = categorieCourante?.symptomes ?? []

  const libellesCategories = useMemo(
    () =>
      Object.fromEntries(
        categories.map((categorie) => [
          categorie.code,
          t('donnees.categories.' + categorie.code, {}, categorie.libelle),
        ]),
      ),
    [categories, t],
  )

  const libellesSymptomes = useMemo(() => {
    const libelles = {}
    for (const categorie of categories) {
      for (const symptome of categorie.symptomes) {
        libelles[symptome.code] = t(
          'donnees.symptomes.' + symptome.code,
          {},
          symptome.libelle,
        )
      }
    }
    return libelles
  }, [categories, t])

  const symptomesSelectionnes = useMemo(
    () =>
      categories.flatMap((categorie) =>
        categorie.symptomes.filter((symptome) =>
          selection.includes(symptome.code),
        ),
      ),
    [categories, selection],
  )

  const repartition = useMemo(
    () =>
      categories.map((categorie) => ({
        code: categorie.code,
        libelle: t('donnees.categories.' + categorie.code, {}, categorie.libelle),
        nombre: categorie.symptomes.filter((symptome) =>
          selection.includes(symptome.code),
        ).length,
      })),
    [categories, selection, t],
  )

  const suggestionsParSymptome = useMemo(
    () =>
      proches
        .map((groupe) => ({
          ...groupe,
          libelle: t('donnees.symptomes.' + groupe.code, {}, groupe.libelle),
          suggestions: (groupe.suggestions ?? [])
            .filter((suggestion) => {
              if (selection.includes(suggestion.code)) return false
              const incompatible = INCOMPATIBLES[suggestion.code]
              return !(incompatible && selection.includes(incompatible))
            })
            .map((suggestion) => ({
              ...suggestion,
              libelle: t(
                'donnees.symptomes.' + suggestion.code,
                {},
                suggestion.libelle,
              ),
              categorie_libelle: t(
                'donnees.categories.' + suggestion.categorie,
                {},
                suggestion.categorie_libelle,
              ),
              pannes: (suggestion.pannes ?? []).map((panne) => ({
                ...panne,
                libelle: t(
                  'donnees.pannes.' + panne.panne,
                  {},
                  panne.libelle,
                ),
              })),
            })),
        }))
        .filter((groupe) => groupe.suggestions.length > 0),
    [proches, selection, t],
  )

  const basculerSymptome = useCallback((code) => {
    setSelection((actuelle) => {
      if (actuelle.includes(code)) {
        return actuelle.filter((element) => element !== code)
      }

      const incompatible = INCOMPATIBLES[code]
      const sansIncompatible = incompatible
        ? actuelle.filter((element) => element !== incompatible)
        : actuelle

      return [...sansIncompatible, code]
    })
  }, [])

  const ajouterSymptomes = useCallback((codes) => {
    if (!Array.isArray(codes) || codes.length === 0) return

    setSelection((actuelle) => {
      let nouvelle = [...actuelle]

      for (const code of codes) {
        if (nouvelle.includes(code)) continue

        const incompatible = INCOMPATIBLES[code]
        if (incompatible) {
          nouvelle = nouvelle.filter((element) => element !== incompatible)
        }
        nouvelle.push(code)
      }

      return nouvelle
    })
  }, [])

  const modifierVehicule = useCallback((champ, valeur) => {
    setVehicule((actuel) => ({ ...actuel, [champ]: valeur }))
    setErreursVehicule((actuelles) => {
      if (!actuelles[champ]) return actuelles
      const suivantes = { ...actuelles }
      delete suivantes[champ]
      return suivantes
    })
  }, [])

  const validerVehicule = useCallback(() => {
    const erreurs = {}

    for (const champ of CHAMPS_REQUIS) {
      if (!String(vehicule[champ] ?? '').trim()) {
        erreurs[champ] = t('vehicule.erreurs.requis')
      }
    }

    const annee = Number(vehicule.annee)
    if (
      !erreurs.annee &&
      (!Number.isInteger(annee) || annee < 1900 || annee > 2100)
    ) {
      erreurs.annee = t('vehicule.erreurs.annee')
    }

    setErreursVehicule(erreurs)
    return Object.keys(erreurs).length === 0
  }, [vehicule])

  const allerEtape = useCallback((suivante) => {
    setEtape(suivante)
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }, [])

  const suivant = useCallback(() => {
    if (etape === 'vehicule') {
      if (!validerVehicule()) return false
      allerEtape('categorie')
      return true
    }

    if (etape === 'categorie') {
      if (!categorieActive) return false
      allerEtape('symptomes')
      return true
    }

    return false
  }, [etape, validerVehicule, categorieActive, allerEtape])

  const precedent = useCallback(() => {
    if (etape === 'symptomes') {
      allerEtape('categorie')
    } else if (etape === 'categorie') {
      allerEtape('vehicule')
    }
  }, [etape, allerEtape])

  const choisirCategorie = useCallback((code) => {
    setCategorieActive(code)
  }, [])

  useEffect(() => {
    if (selection.length === 0) {
      setProches([])
      setErreurProches(null)
      setChargementProches(false)
      return undefined
    }

    let actif = true
    setChargementProches(true)
    setErreurProches(null)

    recupererSymptomesProches(selection)
      .then((reponse) => {
        if (actif) setProches(reponse.symptomes ?? [])
      })
      .catch((probleme) => {
        if (!actif) return
        setProches([])
        setErreurProches(
          probleme.message ?? t('erreurs.proches'),
        )
      })
      .finally(() => {
        if (actif) setChargementProches(false)
      })

    return () => {
      actif = false
    }
  }, [selection])

  const reinitialiser = useCallback(() => {
    setSelection([])
    setProches([])
    setErreur(null)
    setErreurProches(null)
  }, [])

  const effacerResultats = useCallback(() => {
    setResultats([])
    setMessage(null)
    setErreur(null)
  }, [])

  const revenirAuxSymptomes = useCallback(() => {
    setResultats([])
    setMessage(null)
    setErreur(null)

    setCategorieActive((actuelle) => {
      if (actuelle) return actuelle

      const avecSelection = categoriesDisponibles.find((categorie) =>
        categorie.symptomes.some((symptome) =>
          selection.includes(symptome.code),
        ),
      )
      return avecSelection?.code ?? categoriesDisponibles[0]?.code ?? null
    })

    allerEtape('symptomes')
  }, [categoriesDisponibles, selection, allerEtape])

  const reinitialiserDiagnostic = useCallback(() => {
    setSelection([])
    setProches([])
    setErreur(null)
    setErreurProches(null)
    setResultats([])
    setMessage(null)
    setVehicule(VEHICULE_INITIAL)
    setErreursVehicule({})
    setCategorieActive(null)
    allerEtape('vehicule')
  }, [allerEtape])

  const diagnostiquer = useCallback(async () => {
    if (selection.length === 0) return false

    setChargement(true)
    setErreur(null)

    try {
      const reponse = await lancerDiagnostic(selection)
      setResultats(reponse.resultats ?? [])
      setMessage(reponse.message ?? null)
      return true
    } catch (probleme) {
      setErreur(probleme.message)
      setResultats([])
      setMessage(null)
      return false
    } finally {
      setChargement(false)
    }
  }, [selection])

  return {
    categories,
    categoriesDisponibles,
    totalSymptomes,
    chargementCatalogue,
    erreurCatalogue,
    rechargerCatalogue: chargerCatalogue,
    etape,
    allerEtape,
    suivant,
    precedent,
    categorieActive,
    categorieCourante,
    symptomesCategorie,
    choisirCategorie,
    selection,
    symptomesSelectionnes,
    repartition,
    libellesSymptomes,
    libellesCategories,
    basculerSymptome,
    ajouterSymptomes,
    reinitialiser,
    proches: suggestionsParSymptome,
    chargementProches,
    erreurProches,
    vehicule,
    modifierVehicule,
    erreursVehicule,
    validerVehicule,
    chargement,
    erreur,
    resultats,
    message,
    diagnostiquer,
    effacerResultats,
    revenirAuxSymptomes,
    reinitialiserDiagnostic,
  }
}
