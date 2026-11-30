import {
  Steps,
  StepsIndicator,
  StepsItem,
  StepsList,
  StepsSeparator,
  StepsTrigger,
} from '@/components/ui/steps'
import { useTraduction } from '@/traduction'
import { cn } from '@/lib/utils'

const ETAPES = [
  { code: 'vehicule', numero: 1 },
  { code: 'categorie', numero: 2 },
  { code: 'symptomes', numero: 3 },
]

export default function WizardStepper({ etape, onAller }) {
  const { t } = useTraduction()
  const indexCourant = Math.max(
    0,
    ETAPES.findIndex((element) => element.code === etape),
  )

  function gererChangementEtape({ step }) {
    // Les étapes futures restent inaccessibles : l'état vit dans useDiagnosis.
    if (step <= indexCourant) onAller?.(ETAPES[step].code)
  }

  return (
    <nav
      aria-label={t('etapes.aria')}
      className="rounded-2xl border border-border bg-card p-3 shadow-sm sm:p-4"
    >
      <Steps
        count={ETAPES.length}
        step={indexCourant}
        onStepChange={gererChangementEtape}
      >
        <StepsList>
          {ETAPES.map((element, index) => {
            const atteignable = index <= indexCourant

            return (
              <StepsItem key={element.code} index={index}>
                <StepsTrigger
                  disabled={!atteignable}
                  className={cn(
                    'px-1.5 py-1 sm:px-2',
                    atteignable
                      ? 'cursor-pointer hover:bg-secondary/60'
                      : 'cursor-not-allowed',
                  )}
                >
                  <StepsIndicator>{element.numero}</StepsIndicator>
                  <span className="hidden leading-tight font-medium sm:block sm:text-xs lg:text-sm">
                    {t(`etapes.${element.code}`)}
                  </span>
                </StepsTrigger>

                {index < ETAPES.length - 1 && <StepsSeparator />}
              </StepsItem>
            )
          })}
        </StepsList>
      </Steps>
    </nav>
  )
}
