import { CircleCheck, Play, Wrench } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { cn } from '@/lib/utils'
import { useTraduction } from '@/traduction'

export default function ProchaineAction({
  controle,
  statut,
  onCommencer,
  onResoudre,
}) {
  const { t } = useTraduction()
  const termine = statut === 'termine'
  const enCours = statut === 'en_cours'

  return (
    <section
      className={cn(
        'rounded-xl border p-4 sm:p-5',
        termine
          ? 'border-success/35 bg-success/5'
          : 'border-primary/25 bg-primary/[0.04]',
      )}
      aria-labelledby="prochaine-action-titre"
    >
      <div className="flex flex-wrap items-center gap-2">
        <span
          className={cn(
            'grid size-8 shrink-0 place-items-center rounded-lg',
            termine
              ? 'bg-success/10 text-success'
              : 'bg-primary/10 text-primary',
          )}
          aria-hidden="true"
        >
          {termine ? <CircleCheck size={16} /> : <Wrench size={16} />}
        </span>
        <h3
          id="prochaine-action-titre"
          className="text-sm font-semibold text-foreground"
        >
          {t('resultats.action.titre')}
        </h3>
        {enCours && (
          <span className="rounded-full border border-prio-moyenne/35 bg-prio-moyenne/10 px-2 py-0.5 text-[10.5px] font-semibold text-prio-moyenne">
            {t('resultats.action.enCours')}
          </span>
        )}
        {termine && (
          <span className="rounded-full border border-success/35 bg-success/10 px-2 py-0.5 text-[10.5px] font-semibold text-sev-faible-texte">
            {t('resultats.action.termine')}
          </span>
        )}
      </div>

      {controle ? (
        <p className="mt-2.5 text-[15px] leading-relaxed font-medium break-words text-foreground">
          {controle}
        </p>
      ) : (
        <p className="mt-2.5 text-sm text-muted-foreground">
          {t('resultats.detail.aucunControle')}
        </p>
      )}

      {termine ? (
        <p className="mt-3 flex items-start gap-2 text-sm leading-relaxed text-sev-faible-texte">
          <CircleCheck size={15} className="mt-0.5 shrink-0" aria-hidden="true" />
          {t('resultats.action.termineTexte')}
        </p>
      ) : (
        <div className="mt-4 flex flex-wrap gap-2">
          <Button
            onClick={onCommencer}
            disabled={!controle}
            className="h-10 rounded-lg px-4"
          >
            <Play aria-hidden="true" />
            {t('resultats.action.commencer')}
          </Button>
          {controle && (
            <Button
              variant="outline"
              onClick={onResoudre}
              className="h-10 rounded-lg px-4"
            >
              {t('resultats.action.resoudre')}
            </Button>
          )}
        </div>
      )}
    </section>
  )
}
