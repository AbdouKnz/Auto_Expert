import { ArrowLeft, ClipboardList } from 'lucide-react'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import { iconeCategorie } from '../data/symptoms.js'
import { cn } from '@/lib/utils'
import DiagnosisSummary from './DiagnosisSummary.jsx'
import EmptyState from './EmptyState.jsx'
import RelatedSymptoms from './RelatedSymptoms.jsx'
import SymptomCard from './SymptomCard.jsx'
import { useTraduction } from '@/traduction'

export default function SymptomStep({
  categories,
  categorieActive,
  symptomesCategorie,
  selection,
  symptomesSelectionnes,
  repartition,
  totalSymptomes,
  proches,
  chargementProches,
  erreurProches,
  chargement,
  erreur,
  onChoisirCategorie,
  onBasculerSymptome,
  onAjouterSymptomes,
  onPrecedent,
  onLancer,
  onReinitialiser,
}) {
  const { t } = useTraduction()
  const categorie =
    categories.find((element) => element.code === categorieActive) ?? null
  const Icone = categorie ? iconeCategorie(categorie.code) : ClipboardList

  return (
    <div className="grid gap-6 lg:grid-cols-[minmax(0,1fr)_340px] lg:items-start">
      <div className="space-y-5">
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div className="space-y-1">
            <div className="flex items-center gap-2">
              <span
                className="grid size-8 place-items-center rounded-lg bg-secondary text-primary"
                aria-hidden="true"
              >
                <Icone size={17} />
              </span>
              <h2 className="text-lg font-semibold tracking-tight text-foreground">
                {t('symptomes.titre')}
              </h2>
              {categorie && (
                <Badge variant="secondary" className="px-2 text-[11px]">
                  {categorie.libelle}
                </Badge>
              )}
            </div>
            <p className="max-w-[70ch] text-sm leading-relaxed text-muted-foreground">
              {t('symptomes.description')}
            </p>
          </div>

          <Button variant="outline" onClick={onPrecedent}>
            <ArrowLeft aria-hidden="true" />
            {t('symptomes.changerSysteme')}
          </Button>
        </div>

        <div
          className="flex gap-1.5 overflow-x-auto pb-1"
          role="group"
          aria-label={t('symptomes.ariaSystemes')}
        >
          {categories.map((element) => {
            const active = element.code === categorieActive
            const ElementIcone = iconeCategorie(element.code)

            return (
              <Button
                key={element.code}
                type="button"
                size="sm"
                variant={active ? 'default' : 'outline'}
                aria-pressed={active}
                onClick={() => onChoisirCategorie(element.code)}
                className="h-auto shrink-0 gap-1.5 px-2.5 py-1.5 text-xs whitespace-nowrap"
              >
                <ElementIcone size={13} aria-hidden="true" />
                {element.libelle}
              </Button>
            )
          })}
        </div>

        {symptomesCategorie.length === 0 ? (
          <EmptyState
            icone={ClipboardList}
            titre={t('symptomes.videTitre')}
            description={t('symptomes.videDescription')}
          />
        ) : (
          <div className="grid gap-2 sm:grid-cols-2 xl:grid-cols-3">
            {symptomesCategorie.map((symptome) => (
              <SymptomCard
                key={symptome.code}
                symptome={symptome}
                categorieCode={categorie?.code}
                actif={selection.includes(symptome.code)}
                onBasculer={onBasculerSymptome}
              />
            ))}
          </div>
        )}
      </div>

      <aside
        className="space-y-4 lg:sticky lg:top-24"
        aria-label={t('symptomes.ariaResume')}
      >
        <RelatedSymptoms
          groupes={proches}
          chargement={chargementProches}
          erreur={erreurProches}
          onAjouter={onAjouterSymptomes}
        />

        <DiagnosisSummary
          nombreSelection={selection.length}
          totalDisponible={totalSymptomes}
          repartition={repartition}
          symptomesSelectionnes={symptomesSelectionnes}
          chargement={chargement}
          erreur={erreur}
          onLancer={onLancer}
          onReinitialiser={onReinitialiser}
          onPrecedent={onPrecedent}
        />
      </aside>
    </div>
  )
}
