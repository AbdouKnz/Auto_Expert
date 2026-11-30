import {
  AccordionContent,
  AccordionItem,
  AccordionTrigger,
} from '@/components/ui/accordion'
import { Badge } from '@/components/ui/badge'
import { iconeCategorie } from '../data/symptoms.js'
import { cn } from '@/lib/utils'
import SymptomCard from './SymptomCard.jsx'

export default function CategorySection({
  categorie,
  selection,
  onBasculerSymptome,
}) {
  const Icone = iconeCategorie(categorie.code)
  const nombreSelectionnes = categorie.symptomes.filter((symptome) =>
    selection.includes(symptome.code),
  ).length
  const total = categorie.symptomes.length

  return (
    <AccordionItem
      value={categorie.code}
      className="overflow-hidden rounded-xl border border-border bg-card shadow-sm last:border-b"
    >
      <AccordionTrigger className="items-center gap-3 px-4 py-3.5 hover:no-underline sm:px-5 [&>svg]:mt-0">
        <span className="flex min-w-0 flex-1 items-center gap-3">
          <span
            className="grid size-9 shrink-0 place-items-center rounded-lg bg-secondary text-primary"
            aria-hidden="true"
          >
            <Icone size={19} />
          </span>

          <span className="min-w-0 flex-1">
            <span className="block truncate text-[15px] font-semibold text-foreground">
              {categorie.libelle}
            </span>
            <span className="mt-0.5 block text-xs font-normal text-muted-foreground">
              {nombreSelectionnes > 0
                ? `${nombreSelectionnes} sélectionné${nombreSelectionnes > 1 ? 's' : ''} sur ${total}`
                : `${total} symptôme${total > 1 ? 's' : ''}`}
            </span>
          </span>

          <Badge
            variant={nombreSelectionnes > 0 ? 'default' : 'secondary'}
            className={cn(
              'shrink-0 px-2 py-0.5 text-[11px] tabular-nums',
              nombreSelectionnes === 0 && 'text-muted-foreground',
            )}
          >
            {nombreSelectionnes > 0 ? nombreSelectionnes : total}
          </Badge>
        </span>
      </AccordionTrigger>

      <AccordionContent className="px-4 pb-4 sm:px-5">
        <div className="grid gap-2 border-t border-border pt-4 sm:grid-cols-2 xl:grid-cols-3">
          {categorie.symptomes.map((symptome) => (
            <SymptomCard
              key={symptome.code}
              symptome={symptome}
              categorieCode={categorie.code}
              actif={selection.includes(symptome.code)}
              onBasculer={onBasculerSymptome}
            />
          ))}
        </div>
      </AccordionContent>
    </AccordionItem>
  )
}
