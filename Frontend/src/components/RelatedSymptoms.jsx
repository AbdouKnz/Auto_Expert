import { AlertTriangle, Lightbulb, Loader2, Plus } from 'lucide-react'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from '@/components/ui/card'
import { useTraduction } from '@/traduction'

export default function RelatedSymptoms({
  groupes,
  chargement,
  erreur,
  onAjouter,
}) {
  const { t } = useTraduction()
  return (
    <Card className="gap-4 py-5 shadow-sm">
      <CardHeader className="px-5">
        <div className="flex items-center gap-3">
          <span
            className="grid size-9 place-items-center rounded-xl bg-secondary text-primary"
            aria-hidden="true"
          >
            <Lightbulb size={18} />
          </span>
          <div className="min-w-0">
            <CardTitle className="text-base font-semibold text-foreground">
              <h2>{t('associes.titre')}</h2>
            </CardTitle>
            <CardDescription className="mt-1">
              {t('associes.description')}
            </CardDescription>
          </div>
        </div>
      </CardHeader>

      <CardContent className="space-y-4 px-5">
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
            {t('associes.chargement')}
          </p>
        )}

        {erreur && (
          <p
            className="flex items-start gap-2 rounded-lg border border-destructive/30 bg-destructive/5 px-3 py-2 text-xs leading-relaxed text-destructive-texte"
            role="alert"
          >
            <AlertTriangle
              size={14}
              className="mt-0.5 shrink-0"
              aria-hidden="true"
            />
            {erreur}
          </p>
        )}

        {!chargement && !erreur && groupes.length === 0 && (
          <p className="rounded-lg border border-dashed border-border bg-muted/40 px-3 py-2.5 text-sm text-muted-foreground">
            {t('associes.vide')}
          </p>
        )}

        {groupes.length > 0 && (
          <div className="max-h-[22rem] space-y-4 overflow-y-auto pr-1">
            {groupes.map((groupe) => (
              <section key={groupe.code} className="space-y-2">
                <p className="text-xs font-medium text-foreground">
                  {t('associes.pour')} <span className="font-semibold">{groupe.libelle}</span>
                </p>

                <ul className="flex flex-wrap gap-1.5">
                  {groupe.suggestions.map((suggestion) => {
                    const piste = suggestion.pannes?.[0]?.libelle

                    return (
                      <li key={suggestion.code}>
                        <Button
                          type="button"
                          variant="outline"
                          size="sm"
                          className="h-auto max-w-full justify-start gap-1 px-2.5 py-1.5 text-left text-xs whitespace-normal"
                          title={
                            piste
                              ? t('associes.completePiste', { piste })
                              : t('associes.ajouter')
                          }
                          onClick={() => onAjouter([suggestion.code])}
                        >
                          <Plus size={12} aria-hidden="true" />
                          <span>{suggestion.libelle}</span>
                          {suggestion.categorie_libelle && (
                            <Badge
                              variant="secondary"
                              className="ml-1 px-1.5 py-0 text-[10px] font-normal"
                            >
                              {suggestion.categorie_libelle}
                            </Badge>
                          )}
                        </Button>
                      </li>
                    )
                  })}
                </ul>

                {(() => {
                  const pistes = [
                    ...new Set(
                      groupe.suggestions.flatMap((suggestion) =>
                        (suggestion.pannes ?? []).map((panne) => panne.libelle),
                      ),
                    ),
                  ]

                  if (pistes.length === 0) return null

                  return (
                    <p className="text-[11px] leading-relaxed text-muted-foreground">
                      {t('associes.pistes', { pistes: pistes.join(', ') })}
                    </p>
                  )
                })()}
              </section>
            ))}
          </div>
        )}
      </CardContent>
    </Card>
  )
}
