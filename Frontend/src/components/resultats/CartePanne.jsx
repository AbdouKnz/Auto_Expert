import { CircleCheck, CircleDashed } from 'lucide-react'
import { Badge } from '@/components/ui/badge'
import { Progress } from '@/components/ui/progress'
import { cn } from '@/lib/utils'
import { useTraduction } from '@/traduction'
import { iconeCategorie } from '../../data/symptoms.js'
import { stylesGravite } from '../../data/gravites.js'

export default function CartePanne({
  resultat,
  rang,
  actif,
  statutControle,
  onSelect,
  onKeyDown,
  id,
  panelId,
  tabIndex,
  refElement,
}) {
  const { t } = useTraduction()
  const Icone = iconeCategorie(resultat.categorie)
  const styles = stylesGravite(resultat.gravite)
  const exacte = resultat.niveau !== 'elargi'
  const confiance = Number(resultat.confiance) || 0
  const nombreSymptomes = (resultat.symptomes_declencheurs ?? []).length

  return (
    <button
      type="button"
      role="tab"
      id={id}
      aria-selected={actif}
      aria-controls={panelId}
      aria-label={t('resultats.liste.ariaCarte', {
        rang,
        libelle: resultat.libelle,
        priorite: t(`gravites.${resultat.gravite}.libelle`, {}, resultat.gravite),
        confiance,
      })}
      tabIndex={tabIndex}
      ref={refElement}
      onClick={() => onSelect(resultat.panne)}
      onKeyDown={onKeyDown}
      className={cn(
        'group w-full rounded-xl border border-border bg-card px-4 py-3.5 text-left transition-colors duration-150',
        'hover:border-primary/40 hover:bg-accent/60',
        'focus-visible:border-ring focus-visible:ring-[3px] focus-visible:ring-ring/40 focus-visible:outline-none',
        actif && 'border-primary/70 bg-primary/5 hover:bg-primary/5',
      )}
    >
      <div className="flex items-start gap-3">
        <span className="mt-0.5 text-[11px] font-semibold tabular-nums text-muted-foreground">
          {String(rang).padStart(2, '0')}
        </span>

        <span
          className={cn(
            'grid size-9 shrink-0 place-items-center rounded-lg',
            styles.icone,
          )}
          aria-hidden="true"
        >
          <Icone size={17} />
        </span>

        <div className="min-w-0 flex-1">
          <div className="flex items-start justify-between gap-2">
            <span
              className="line-clamp-2 block text-sm leading-snug font-semibold break-words text-foreground"
              title={resultat.libelle}
            >
              {resultat.libelle}
            </span>
            <Badge
              variant="outline"
              className={cn(
                'shrink-0 px-2 py-0 text-[10.5px] font-semibold',
                styles.badge,
              )}
            >
              {t(`gravites.${resultat.gravite}.libelle`, {}, resultat.gravite)}
            </Badge>
          </div>
          <p className="mt-0.5 truncate text-xs text-muted-foreground">
            {resultat.categorie_libelle}
          </p>
        </div>
      </div>

      <div className="mt-3">
        <div className="flex items-baseline justify-between gap-2 text-[11px] text-muted-foreground">
          <span>{t('resultats.carte.confiance')}</span>
          <strong className="text-xs font-semibold tabular-nums text-foreground">
            {confiance} %
          </strong>
        </div>
        <Progress
          value={confiance}
          aria-label={t('resultat.confianceAria', { confiance })}
          className={cn('mt-1.5 h-1.5 bg-muted', styles.barre)}
        />
      </div>

      <div className="mt-2.5 flex flex-wrap items-center gap-x-3 gap-y-1 text-[11px]">
        <span className="text-muted-foreground">
          {t('resultats.carte.symptomes', { count: nombreSymptomes })}
        </span>

        <span
          className={cn(
            'inline-flex items-center gap-1',
            exacte ? 'text-sev-faible-texte' : 'text-prio-elevee',
          )}
        >
          {exacte ? (
            <CircleCheck size={12} aria-hidden="true" />
          ) : (
            <CircleDashed size={12} aria-hidden="true" />
          )}
          {exacte
            ? t('resultats.carte.exacte')
            : t('resultats.carte.partielle', {
                couverture: Number(resultat.couverture) || 0,
              })}
        </span>

        {statutControle === 'en_cours' && (
          <span className="inline-flex items-center gap-1 text-prio-moyenne">
            {t('resultats.action.enCours')}
          </span>
        )}

        {statutControle === 'termine' && (
          <span className="inline-flex items-center gap-1 text-sev-faible-texte">
            <CircleCheck size={12} aria-hidden="true" />
            {t('resultats.carte.termine')}
          </span>
        )}
      </div>
    </button>
  )
}
