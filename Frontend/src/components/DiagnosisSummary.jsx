import { Activity, AlertTriangle, ArrowLeft, ClipboardList, Loader2 } from 'lucide-react'
import { Alert, AlertDescription, AlertTitle } from '@/components/ui/alert'
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
  AlertDialogTrigger,
} from '@/components/ui/alert-dialog'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import {
  Card,
  CardContent,
  CardHeader,
  CardTitle,
} from '@/components/ui/card'
import { Progress } from '@/components/ui/progress'
import { Separator } from '@/components/ui/separator'
import { iconeCategorie } from '../data/symptoms.js'
import { useTraduction } from '@/traduction'

export default function DiagnosisSummary({
  nombreSelection,
  totalDisponible,
  repartition,
  symptomesSelectionnes,
  chargement,
  erreur,
  onLancer,
  onReinitialiser,
  onPrecedent,
}) {
  const { t } = useTraduction()
  const pourcentage =
    totalDisponible > 0
      ? Math.min(100, Math.round((nombreSelection / totalDisponible) * 100))
      : 0
  const categoriesActives = repartition.filter((ligne) => ligne.nombre > 0)

  return (
    <Card className="gap-5 py-5 shadow-sm">
      <CardHeader className="px-5">
        <div className="flex items-center gap-3">
          <span
            className="grid size-9 place-items-center rounded-xl bg-secondary text-primary"
            aria-hidden="true"
          >
            <ClipboardList size={18} />
          </span>
          <CardTitle className="text-base font-semibold text-foreground">
            <h2>{t('resume.titre')}</h2>
          </CardTitle>
        </div>
      </CardHeader>

      <CardContent className="space-y-5 px-5">
        <div>
          <div className="flex items-baseline gap-2" aria-live="polite">
            <span className="text-3xl font-bold tracking-tight text-foreground">
              {nombreSelection}
            </span>
            <span className="text-sm text-muted-foreground">
              {t('resume.symptomesSelectionnes', { count: nombreSelection })}
            </span>
          </div>
          <p className="mt-1 text-xs text-muted-foreground">
            {totalDisponible > 0
              ? `sur ${totalDisponible} symptômes disponibles`
              : 'en attente du catalogue'}
          </p>
        </div>

        <Progress
          value={pourcentage}
          aria-label="Progression de la sélection"
          className="h-2"
        />

        <div>
          <h3 className="mb-2 text-[11px] font-semibold tracking-[0.08em] text-muted-foreground uppercase">
            Par catégorie
          </h3>

          {categoriesActives.length === 0 ? (
            <p className="rounded-lg border border-dashed border-border bg-muted/40 px-3 py-2.5 text-sm text-muted-foreground">
              Aucun symptôme sélectionné pour le moment.
            </p>
          ) : (
            <ul className="space-y-1.5">
              {categoriesActives.map(({ code, libelle, nombre }) => {
                const Icone = iconeCategorie(code)

                return (
                  <li
                    key={code}
                    className="flex items-center gap-2 text-sm text-foreground"
                  >
                    <Icone
                      size={14}
                      className="shrink-0 text-primary"
                      aria-hidden="true"
                    />
                    <span className="min-w-0 flex-1 truncate">{libelle}</span>
                    <Badge
                      variant="secondary"
                      className="min-w-6 justify-center px-1.5 text-[11px] font-semibold tabular-nums"
                    >
                      {nombre}
                    </Badge>
                  </li>
                )
              })}
            </ul>
          )}
        </div>

        {symptomesSelectionnes.length > 0 && (
          <div>
            <h3 className="mb-2 text-[11px] font-semibold tracking-[0.08em] text-muted-foreground uppercase">
              Sélection
            </h3>
            <ul className="flex max-h-40 flex-wrap gap-1.5 overflow-y-auto pr-1">
              {symptomesSelectionnes.map((symptome) => (
                <li key={symptome.code}>
                  <Badge
                    variant="outline"
                    className="border-primary/25 bg-secondary font-normal text-secondary-foreground"
                  >
                    {symptome.libelle}
                  </Badge>
                </li>
              ))}
            </ul>
          </div>
        )}

        {erreur && (
          <Alert
            variant="destructive"
            className="border-destructive/30 bg-destructive/5 text-destructive-texte"
          >
            <AlertTriangle aria-hidden="true" />
            <AlertTitle>Le diagnostic a échoué.</AlertTitle>
            <AlertDescription>{erreur}</AlertDescription>
          </Alert>
        )}

        {chargement && (
          <p
            className="flex items-center gap-2 text-sm text-muted-foreground"
            role="status"
            aria-live="polite"
          >
            <Loader2
              size={16}
              className="animate-spin text-primary"
              aria-hidden="true"
            />
            Analyse des symptômes en cours…
          </p>
        )}

        <Separator />

        <div className="flex flex-col gap-2">
          <Button
            size="lg"
            className="w-full"
            disabled={nombreSelection === 0 || chargement}
            onClick={onLancer}
          >
            {chargement ? (
              <>
                <Loader2 className="animate-spin" aria-hidden="true" />
                Analyse en cours…
              </>
            ) : (
              <>
                <Activity aria-hidden="true" />
                Lancer le diagnostic
              </>
            )}
          </Button>

          <AlertDialog>
            <AlertDialogTrigger asChild>
              <Button
                variant="outline"
                className="w-full"
                disabled={nombreSelection === 0 || chargement}
              >
                Réinitialiser
              </Button>
            </AlertDialogTrigger>
            <AlertDialogContent>
              <AlertDialogHeader>
                <AlertDialogTitle>Réinitialiser la sélection ?</AlertDialogTitle>
                <AlertDialogDescription>
                  {t('resume.confirmation', { count: nombreSelection })}
                </AlertDialogDescription>
              </AlertDialogHeader>
              <AlertDialogFooter>
                <AlertDialogCancel>Annuler</AlertDialogCancel>
                <AlertDialogAction
                  variant="destructive"
                  onClick={onReinitialiser}
                >
                  Confirmer
                </AlertDialogAction>
              </AlertDialogFooter>
            </AlertDialogContent>
          </AlertDialog>

          {onPrecedent && (
            <Button
              variant="ghost"
              className="w-full"
              disabled={chargement}
              onClick={onPrecedent}
            >
              <ArrowLeft aria-hidden="true" />
              Retour aux systèmes
            </Button>
          )}
        </div>
      </CardContent>
    </Card>
  )
}
