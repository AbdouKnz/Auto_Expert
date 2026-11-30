import { Check } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { iconeSymptome } from '../data/symptoms.js'
import { cn } from '@/lib/utils'

export default function SymptomCard({
  symptome,
  categorieCode,
  actif,
  onBasculer,
}) {
  const Icone = iconeSymptome(symptome.code, categorieCode)

  return (
    <Button
      type="button"
      variant="outline"
      aria-pressed={actif}
      onClick={() => onBasculer(symptome.code)}
      className={cn(
        'h-auto min-h-14 w-full justify-start gap-3 rounded-lg px-3 py-2.5 text-left whitespace-normal shadow-none transition-colors',
        'hover:border-primary/40 hover:bg-secondary/60',
        actif &&
          'border-primary bg-secondary ring-1 ring-primary/25 hover:bg-secondary',
      )}
    >
      <span
        className={cn(
          'grid size-9 shrink-0 place-items-center rounded-lg bg-muted text-muted-foreground transition-colors',
          actif && 'bg-primary/10 text-primary',
        )}
        aria-hidden="true"
      >
        <Icone size={18} />
      </span>

      <span
        className={cn(
          'flex-1 text-sm leading-snug font-medium text-foreground',
          actif && 'font-semibold text-secondary-foreground',
        )}
      >
        {symptome.libelle}
      </span>

      <span
        className={cn(
          'grid size-5 shrink-0 place-items-center rounded-full border border-border text-transparent transition-colors',
          actif && 'border-primary bg-primary text-primary-foreground',
        )}
        aria-hidden="true"
      >
        {actif && <Check size={12} strokeWidth={3} />}
      </span>
    </Button>
  )
}
