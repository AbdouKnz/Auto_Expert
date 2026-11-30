import { useRef } from 'react'
import CartePanne from './CartePanne.jsx'

const ID_PREFIXE = 'panne'

export function idOnglet(panne) {
  return `${ID_PREFIXE}-onglet-${panne}`
}

export function idPanneau(panne) {
  return `${ID_PREFIXE}-panneau-${panne}`
}

export default function ListePannes({
  resultats,
  panneActive,
  onSelect,
  statuts,
}) {
  const references = useRef([])

  function gererClavier(evenement, index) {
    const dernier = resultats.length - 1
    let cible = null

    if (evenement.key === 'ArrowDown' || evenement.key === 'ArrowRight') {
      cible = index === dernier ? 0 : index + 1
    } else if (evenement.key === 'ArrowUp' || evenement.key === 'ArrowLeft') {
      cible = index === 0 ? dernier : index - 1
    } else if (evenement.key === 'Home') {
      cible = 0
    } else if (evenement.key === 'End') {
      cible = dernier
    }

    if (cible === null) return
    evenement.preventDefault()
    onSelect(resultats[cible].panne)
    references.current[cible]?.focus()
  }

  return (
    <div
      role="tablist"
      aria-orientation="vertical"
      className="flex flex-col gap-2"
    >
      {resultats.map((resultat, index) => {
        const actif = resultat.panne === panneActive
        return (
          <CartePanne
            key={resultat.panne}
            resultat={resultat}
            rang={index + 1}
            actif={actif}
            statutControle={statuts[resultat.panne]}
            onSelect={onSelect}
            onKeyDown={(evenement) => gererClavier(evenement, index)}
            id={idOnglet(resultat.panne)}
            panelId={idPanneau(resultat.panne)}
            tabIndex={actif ? 0 : -1}
            refElement={(element) => {
              references.current[index] = element
            }}
          />
        )
      })}
    </div>
  )
}
