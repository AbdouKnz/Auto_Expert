import { ArrowRight, Car, Info } from 'lucide-react'
import { Alert, AlertDescription } from '@/components/ui/alert'
import { Button } from '@/components/ui/button'
import { useTraduction } from '@/traduction'
import VehicleForm from './VehicleForm.jsx'

export default function VehicleStep({
  vehicule,
  erreurs,
  onModifier,
  onSuivant,
}) {
  const { t } = useTraduction()

  return (
    <div className="space-y-6">
      <div className="grid gap-5 lg:grid-cols-[minmax(0,1fr)_340px] lg:items-stretch">
        <section className="flex items-start gap-4 rounded-2xl border border-border bg-card p-5 shadow-sm sm:p-6">
          <span
            className="grid size-14 shrink-0 place-items-center rounded-2xl bg-primary text-white shadow-md shadow-black/20"
            aria-hidden="true"
          >
            <Car size={26} />
          </span>
          <div className="min-w-0 space-y-1">
            <h2 className="text-xl font-semibold tracking-tight text-foreground">
              {t('vehicule.introTitre')}
            </h2>
            <p className="max-w-[70ch] text-sm leading-relaxed text-muted-foreground">
              {t('vehicule.introDescription')}
            </p>
          </div>
        </section>

        <aside className="flex">
          <Alert className="h-full w-full rounded-2xl border-primary/20 bg-secondary px-5 py-4 shadow-sm [&>svg]:text-primary">
            <Info aria-hidden="true" />
            <AlertDescription className="leading-relaxed text-foreground/80">
              {t('vehicule.info')}
            </AlertDescription>
          </Alert>
        </aside>
      </div>

      <VehicleForm
        vehicule={vehicule}
        erreurs={erreurs}
        onModifier={onModifier}
      />

      <div className="flex justify-end">
        <Button
          size="lg"
          onClick={onSuivant}
          className="h-12 w-full rounded-xl px-7 text-[15px] hover:-translate-y-0.5 sm:w-auto"
        >
          {t('commun.continuer')}
          <ArrowRight aria-hidden="true" />
        </Button>
      </div>
    </div>
  )
}
