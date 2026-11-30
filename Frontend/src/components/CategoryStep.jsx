import { AlertTriangle, ArrowLeft, ArrowRight, ClipboardList } from 'lucide-react'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import { iconeCategorie } from '../data/symptoms.js'
import { cn } from '@/lib/utils'
import EmptyState from './EmptyState.jsx'
import LoadingState from './LoadingState.jsx'
import { useTraduction } from '@/traduction'

export default function CategoryStep({
  categories,
  categorieActive,
  chargement,
  erreur,
  onRecharger,
  onChoisir,
  onPrecedent,
  onSuivant,
}) {
  if (erreur) {
    return (
      <EmptyState
        icone={AlertTriangle}
        variante="erreur"
        titre="Impossible de charger les systèmes"
        description={`${erreur} — vérifiez que le backend est lancé sur le port 5000.`}
      >
        <Button variant="outline" onClick={onRecharger}>
          Réessayer
        </Button>
      </EmptyState>
    )
  }

  if (chargement) {
    return (
      <div className="rounded-xl border border-border bg-card py-8 shadow-sm">
        <LoadingState texte="Chargement des systèmes…" />
      </div>
    )
  }

  if (categories.length === 0) {
    return (
      <EmptyState
        icone={ClipboardList}
        titre="Aucun système disponible"
        description="La base de connaissances n’a renvoyé aucun symptôme."
      />
    )
  }

  return (
    <div className="space-y-6">
      <div className="space-y-1">
        <h2 className="text-lg font-semibold tracking-tight text-foreground">
          Quel est le type de problème ?
        </h2>
        <p className="max-w-[70ch] text-sm leading-relaxed text-muted-foreground">
          Choisissez le système concerné. Vous pourrez ensuite sélectionner les
          symptômes observés et les compléter avec des symptômes associés.
        </p>
      </div>

      <div
        className="grid gap-3 sm:grid-cols-2 xl:grid-cols-3"
        role="group"
        aria-label="Systèmes du véhicule"
      >
        {categories.map((categorie) => {
          const Icone = iconeCategorie(categorie.code)
          const active = categorie.code === categorieActive

          return (
            <button
              key={categorie.code}
              type="button"
              aria-pressed={active}
              onClick={() => onChoisir(categorie.code)}
              className={cn(
                'flex items-center gap-3 rounded-xl border border-border bg-card px-4 py-3.5 text-left shadow-sm transition-colors',
                'hover:border-primary/40 hover:bg-secondary/50',
                active &&
                  'border-primary bg-secondary ring-1 ring-primary/25 hover:bg-secondary',
              )}
            >
              <span
                className={cn(
                  'grid size-10 shrink-0 place-items-center rounded-lg bg-muted text-muted-foreground transition-colors',
                  active && 'bg-primary/10 text-primary',
                )}
                aria-hidden="true"
              >
                <Icone size={20} />
              </span>

              <span className="min-w-0 flex-1">
                <span className="block truncate text-sm font-semibold text-foreground">
                  {categorie.libelle}
                </span>
                <span className="mt-0.5 block text-xs text-muted-foreground">
                  {categorie.symptomes.length} symptôme
                  {categorie.symptomes.length > 1 ? 's' : ''}
                </span>
              </span>

              <Badge
                variant={active ? 'default' : 'secondary'}
                className="shrink-0 px-2 py-0.5 text-[11px] tabular-nums"
              >
                {categorie.symptomes.length}
              </Badge>
            </button>
          )
        })}
      </div>

      <div className="flex flex-wrap items-center justify-between gap-3">
        <Button variant="outline" onClick={onPrecedent}>
          <ArrowLeft aria-hidden="true" />
          Retour
        </Button>

        <Button size="lg" disabled={!categorieActive} onClick={onSuivant}>
          Continuer
          <ArrowRight aria-hidden="true" />
        </Button>
      </div>
    </div>
  )
}
