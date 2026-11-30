// Correspondance purement visuelle des gravités renvoyées par le moteur
// Prolog. Les libellés viennent des traductions `gravites.<code>.libelle`.
export const ORDRE_GRAVITES = ['critique', 'elevee', 'moyenne', 'faible']

const NEUTRE = {
  badge: 'border-border bg-muted text-muted-foreground',
  icone: 'bg-muted text-muted-foreground',
  barre: '[&>[data-slot=progress-indicator]]:bg-muted-foreground',
  texte: 'text-muted-foreground',
  panneau: 'border-border bg-muted/40',
}

export const GRAVITES = {
  critique: {
    badge: 'border-destructive/35 bg-destructive/10 text-destructive-texte',
    icone: 'bg-destructive/10 text-destructive',
    barre: '[&>[data-slot=progress-indicator]]:bg-destructive',
    texte: 'text-destructive-texte',
    panneau: 'border-destructive/30 bg-destructive/5',
  },
  elevee: {
    badge: 'border-prio-elevee/35 bg-prio-elevee/10 text-prio-elevee',
    icone: 'bg-prio-elevee/10 text-prio-elevee',
    barre: '[&>[data-slot=progress-indicator]]:bg-prio-elevee',
    texte: 'text-prio-elevee',
    panneau: 'border-prio-elevee/30 bg-prio-elevee/5',
  },
  moyenne: {
    badge: 'border-prio-moyenne/35 bg-prio-moyenne/10 text-prio-moyenne',
    icone: 'bg-prio-moyenne/10 text-prio-moyenne',
    barre: '[&>[data-slot=progress-indicator]]:bg-prio-moyenne',
    texte: 'text-prio-moyenne',
    panneau: 'border-prio-moyenne/30 bg-prio-moyenne/5',
  },
  faible: {
    badge: 'border-success/35 bg-success/10 text-sev-faible-texte',
    icone: 'bg-success/10 text-success',
    barre: '[&>[data-slot=progress-indicator]]:bg-success',
    texte: 'text-sev-faible-texte',
    panneau: 'border-success/30 bg-success/5',
  },
}

export function stylesGravite(code) {
  return GRAVITES[code] ?? NEUTRE
}

/** Gravité la plus élevée présente dans les résultats (ordre du moteur). */
export function graviteDominante(resultats) {
  return (
    ORDRE_GRAVITES.find((code) =>
      resultats.some((resultat) => resultat.gravite === code),
    ) ?? null
  )
}
