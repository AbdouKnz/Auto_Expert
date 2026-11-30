import { ClipboardList, Gauge, TriangleAlert } from 'lucide-react'
import { Card } from '@/components/ui/card'
import { cn } from '@/lib/utils'
import { useTraduction } from '@/traduction'
import { iconeCategorie } from '../../data/symptoms.js'
import { graviteDominante, stylesGravite } from '../../data/gravites.js'

export default function ResumeDiagnostic({ resultats, nombreSymptomes }) {
  const { t } = useTraduction()
  const premiere = resultats[0]
  const categorie = premiere?.categorie ?? null
  const IconeSysteme = categorie ? iconeCategorie(categorie) : Gauge
  const systemesDistincts = new Set(
    resultats.map((resultat) => resultat.categorie).filter(Boolean),
  )
  const autresSystemes = Math.max(0, systemesDistincts.size - 1)
  const priorite = graviteDominante(resultats)
  const stylesPriorite = stylesGravite(priorite)

  const blocs = [
    {
      cle: 'pannes',
      icone: TriangleAlert,
      teinte: 'bg-primary/10 text-primary',
      legende: t('resultats.resume.pannes'),
      valeur: String(resultats.length),
      note: null,
    },
    {
      cle: 'symptomes',
      icone: ClipboardList,
      teinte: 'bg-info/10 text-info',
      legende: t('resultats.resume.symptomes'),
      valeur: String(nombreSymptomes),
      note: null,
    },
    {
      cle: 'systeme',
      icone: IconeSysteme,
      teinte: 'bg-muted text-foreground',
      legende: t('resultats.resume.systeme'),
      valeur: premiere?.categorie_libelle ?? '—',
      note:
        autresSystemes > 0
          ? t('resultats.resume.systemesAutres', { count: autresSystemes })
          : null,
    },
    {
      cle: 'priorite',
      icone: Gauge,
      teinte: stylesPriorite.icone,
      legende: t('resultats.resume.priorite'),
      valeur: priorite ? t(`gravites.${priorite}.libelle`) : '—',
      valeurClasse: priorite ? stylesPriorite.texte : undefined,
      note: null,
    },
  ]

  return (
    <div className="grid grid-cols-2 gap-3 lg:grid-cols-4">
      {blocs.map(({ cle, icone: Icone, teinte, legende, valeur, valeurClasse, note }) => (
        <Card
          key={cle}
          className="gap-0 rounded-xl border-border bg-card py-0 shadow-none"
        >
          <div className="flex items-start gap-3 p-4">
            <span
              className={cn(
                'grid size-9 shrink-0 place-items-center rounded-lg',
                teinte,
              )}
              aria-hidden="true"
            >
              <Icone size={17} />
            </span>
            <div className="min-w-0">
              <p className="text-xs leading-snug text-muted-foreground">{legende}</p>
              <p
                className={cn(
                  'mt-0.5 text-[15px] leading-snug font-semibold break-words text-foreground',
                  valeurClasse,
                )}
              >
                {valeur}
              </p>
              {note && (
                <p className="mt-0.5 text-[11px] leading-snug text-muted-foreground">
                  {note}
                </p>
              )}
            </div>
          </div>
        </Card>
      ))}
    </div>
  )
}
