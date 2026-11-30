import { cn } from '@/lib/utils'

export default function EmptyState({
  icone: Icone,
  titre,
  description,
  variante = 'neutre',
  children,
}) {
  const erreur = variante === 'erreur'

  return (
    <div
      className={cn(
        'flex flex-col items-center gap-3 rounded-xl border border-dashed border-border bg-card px-5 py-10 text-center',
        erreur && 'border-destructive/40 bg-card',
      )}
      role={erreur ? 'alert' : 'status'}
    >
      {Icone && (
        <span
          className={cn(
            'grid size-14 place-items-center rounded-full bg-secondary text-primary',
            erreur && 'bg-destructive/10 text-destructive-texte',
          )}
          aria-hidden="true"
        >
          <Icone size={26} />
        </span>
      )}

      <h3
        className={cn(
          'text-base font-semibold text-foreground',
          erreur && 'text-sev-critique-texte',
        )}
      >
        {titre}
      </h3>

      {description && (
        <p className="max-w-[58ch] text-sm leading-relaxed text-muted-foreground">
          {description}
        </p>
      )}

      {children && (
        <div className="mt-2 flex flex-wrap justify-center gap-2">
          {children}
        </div>
      )}
    </div>
  )
}
