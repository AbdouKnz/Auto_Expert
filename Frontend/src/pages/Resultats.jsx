import { useEffect, useMemo, useRef, useState } from 'react'
import { ClipboardList, RotateCcw, TriangleAlert } from 'lucide-react'
import { Alert, AlertDescription, AlertTitle } from '@/components/ui/alert'
import { Button } from '@/components/ui/button'
import EmptyState from '../components/EmptyState.jsx'
import DetailPanne from '../components/resultats/DetailPanne.jsx'
import ListePannes, {
  idOnglet,
  idPanneau,
} from '../components/resultats/ListePannes.jsx'
import ResumeDiagnostic from '../components/resultats/ResumeDiagnostic.jsx'
import { useTraduction } from '@/traduction'

export default function Resultats({
  resultats,
  message,
  selection,
  libellesSymptomes,
  onRecommencer,
  onModifierSelection,
  onCompleterSelection,
}) {
  const { t } = useTraduction()
  const [panneChoisie, setPanneChoisie] = useState(null)
  const [statuts, setStatuts] = useState({})
  const controlesRef = useRef(null)

  useEffect(() => {
    setPanneChoisie(null)
    setStatuts({})
  }, [resultats])

  const panneActive = useMemo(
    () =>
      resultats.find((resultat) => resultat.panne === panneChoisie) ??
      resultats[0] ??
      null,
    [resultats, panneChoisie],
  )

  const manquants = useMemo(
    () => [
      ...new Set(
        resultats.flatMap((resultat) => resultat.symptomes_manquants ?? []),
      ),
    ],
    [resultats],
  )

  function commencerControle() {
    if (!panneActive) return
    setStatuts((actuels) => ({ ...actuels, [panneActive.panne]: 'en_cours' }))
    requestAnimationFrame(() => {
      controlesRef.current?.scrollIntoView({
        block: 'center',
        behavior: 'smooth',
      })
      controlesRef.current?.focus({ preventScroll: true })
    })
  }

  function marquerResolu() {
    if (!panneActive) return
    setStatuts((actuels) => ({ ...actuels, [panneActive.panne]: 'termine' }))
  }

  return (
    <section className="space-y-5" aria-labelledby="resultats-titre">
      <header className="flex flex-col gap-4 lg:flex-row lg:items-start lg:justify-between">
        <div className="min-w-0">
          <h2
            id="resultats-titre"
            className="text-xl font-bold tracking-tight text-foreground sm:text-2xl"
          >
            {t('app.resultats.titre')}
          </h2>
          <p className="mt-1 max-w-[70ch] text-sm leading-relaxed text-muted-foreground">
            {t('app.resultats.description')}
          </p>
        </div>

        <div className="flex flex-wrap gap-2">
          <Button variant="outline" onClick={onModifierSelection}>
            <ClipboardList aria-hidden="true" />
            {t('commun.modifierSelection')}
          </Button>
          <Button variant="outline" onClick={onRecommencer}>
            <RotateCcw aria-hidden="true" />
            {t('commun.nouveauDiagnostic')}
          </Button>
        </div>
      </header>

      {resultats.length === 0 ? (
        <EmptyState
          icone={ClipboardList}
          titre={t('resultats.aucuneTitre')}
          description={message ?? t('resultats.aucuneDescription')}
        >
          <Button onClick={onModifierSelection}>
            {t('commun.modifierSelection')}
          </Button>
          <Button variant="outline" onClick={onRecommencer}>
            {t('commun.nouveauDiagnostic')}
          </Button>
        </EmptyState>
      ) : (
        <>
          <ResumeDiagnostic
            resultats={resultats}
            nombreSymptomes={selection.length}
          />

          {manquants.length > 0 && (
            <Alert className="border-warning/40 bg-warning/10 [&>svg]:text-prio-elevee">
              <TriangleAlert aria-hidden="true" />
              <AlertTitle>{t('resultats.affinerTitre')}</AlertTitle>
              <AlertDescription>
                <p>
                  {t('resultats.affinerDescription', {
                    symptomes: manquants
                      .map((code) => libellesSymptomes[code] ?? code)
                      .join(', '),
                  })}
                </p>
                <Button
                  size="sm"
                  variant="outline"
                  onClick={() => onCompleterSelection(manquants)}
                >
                  {t('commun.ajouterSymptomes')}
                </Button>
              </AlertDescription>
            </Alert>
          )}

          <div className="grid gap-4 lg:grid-cols-[minmax(0,35fr)_minmax(0,65fr)] lg:items-start">
            <div className="min-w-0 space-y-3">
              <div className="flex items-baseline justify-between gap-2">
                <h3 className="text-sm font-semibold text-foreground">
                  {t('resultats.liste.titre')}
                </h3>
                <span className="text-xs tabular-nums text-muted-foreground">
                  {resultats.length}
                </span>
              </div>

              <ListePannes
                resultats={resultats}
                panneActive={panneActive?.panne ?? null}
                onSelect={setPanneChoisie}
                statuts={statuts}
              />
            </div>

            {panneActive && (
              <div className="min-w-0">
                <DetailPanne
                  key={panneActive.panne}
                  resultat={panneActive}
                  libellesSymptomes={libellesSymptomes}
                  statut={statuts[panneActive.panne] ?? 'a_faire'}
                  onCommencer={commencerControle}
                  onResoudre={marquerResolu}
                  controlesRef={controlesRef}
                  id={idPanneau(panneActive.panne)}
                  labelledBy={idOnglet(panneActive.panne)}
                />
              </div>
            )}
          </div>
        </>
      )}
    </section>
  )
}
