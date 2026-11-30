import {
  CircleCheck,
  CircleDashed,
  Cog,
  ListChecks,
  Package,
  Search,
  Wrench,
} from 'lucide-react'
import {
  Accordion,
  AccordionContent,
  AccordionItem,
  AccordionTrigger,
} from '@/components/ui/accordion'
import { Badge } from '@/components/ui/badge'
import { Card } from '@/components/ui/card'
import { Progress } from '@/components/ui/progress'
import { Separator } from '@/components/ui/separator'
import { cn } from '@/lib/utils'
import { useTraduction } from '@/traduction'
import { iconeCategorie } from '../../data/symptoms.js'
import { stylesGravite } from '../../data/gravites.js'
import ProchaineAction from './ProchaineAction.jsx'

const TITRE_SECTION =
  'flex items-center gap-2 text-[13px] font-semibold text-foreground'

function lisible(code) {
  const texte = String(code).replace(/_/g, ' ')
  return texte.charAt(0).toUpperCase() + texte.slice(1)
}

export default function DetailPanne({
  resultat,
  libellesSymptomes,
  statut,
  onCommencer,
  onResoudre,
  controlesRef,
  id,
  labelledBy,
}) {
  const { t } = useTraduction()
  const Icone = iconeCategorie(resultat.categorie)
  const styles = stylesGravite(resultat.gravite)
  const confiance = Number(resultat.confiance) || 0
  const exacte = resultat.niveau !== 'elargi'
  const couverture = Number(resultat.couverture) || 0
  const controles = resultat.controles ?? []
  const composants = resultat.composants ?? []
  const preventions = resultat.preventions ?? []
  const pieces = resultat.pieces ?? []
  const declencheurs = resultat.symptomes_declencheurs ?? []
  const manquants = resultat.symptomes_manquants ?? []
  const pannesVoisines = resultat.pannes_associees ?? []
  const autresControles = controles.slice(1)
  const aTechnique =
    Boolean(resultat.justification) ||
    pannesVoisines.length > 0 ||
    resultat.niveau === 'elargi'

  return (
    <div
      role="tabpanel"
      id={id}
      aria-labelledby={labelledBy}
      tabIndex={0}
      className="animate-in rounded-2xl fade-in-0 slide-in-from-bottom-1 duration-200 outline-none motion-reduce:animate-none focus-visible:ring-[3px] focus-visible:ring-ring/40"
    >
      <Card className="gap-0 rounded-2xl py-0">
        <header className="flex items-start gap-3 px-5 pt-5 pb-4 sm:px-6">
          <span
            className={cn(
              'grid size-11 shrink-0 place-items-center rounded-xl',
              styles.icone,
            )}
            aria-hidden="true"
          >
            <Icone size={21} />
          </span>

          <div className="min-w-0 flex-1">
            <div className="flex flex-wrap items-start justify-between gap-2">
              <h2 className="text-lg leading-snug font-semibold break-words text-foreground">
                {resultat.libelle}
              </h2>
              <Badge
                variant="outline"
                className={cn(
                  'shrink-0 px-2.5 py-0.5 text-[11px] font-semibold',
                  styles.badge,
                )}
              >
                {t(`gravites.${resultat.gravite}.libelle`, {}, resultat.gravite)}
              </Badge>
            </div>

            <div className="mt-1.5 flex flex-wrap items-center gap-x-3 gap-y-1 text-xs text-muted-foreground">
              <span className="inline-flex items-center gap-1.5">
                <Cog size={13} aria-hidden="true" />
                {resultat.categorie_libelle}
              </span>
              <span
                className={cn(
                  'inline-flex items-center gap-1',
                  exacte ? 'text-sev-faible-texte' : 'text-prio-elevee',
                )}
              >
                {exacte ? (
                  <CircleCheck size={13} aria-hidden="true" />
                ) : (
                  <CircleDashed size={13} aria-hidden="true" />
                )}
                {exacte
                  ? t('resultat.exacteTitre')
                  : t('resultats.carte.partielle', { couverture })}
              </span>
            </div>
          </div>
        </header>

        <div className="px-5 pb-5 sm:px-6">
          <div className="flex items-baseline justify-between gap-2 text-xs text-muted-foreground">
            <span>{t('resultat.confiance')}</span>
            <strong className="text-sm font-semibold tabular-nums text-foreground">
              {confiance} %
            </strong>
          </div>
          <Progress
            value={confiance}
            aria-label={t('resultat.confianceAria', { confiance })}
            className={cn('mt-2 h-2.5 bg-muted', styles.barre)}
          />
        </div>

        <Separator />

        <div className="space-y-5 px-5 py-5 sm:px-6">
          {resultat.explication && (
            <section>
              <h3 className={TITRE_SECTION}>
                <Search size={15} className="text-primary" aria-hidden="true" />
                {t('resultats.detail.pourquoi')}
              </h3>
              <p className="mt-2 text-sm leading-relaxed break-words text-foreground">
                {resultat.explication}
              </p>
            </section>
          )}

          {(declencheurs.length > 0 || manquants.length > 0) && (
            <section>
              <h3 className={TITRE_SECTION}>
                <ListChecks
                  size={15}
                  className="text-primary"
                  aria-hidden="true"
                />
                {t('resultats.detail.symptomes')}
              </h3>

              {declencheurs.length > 0 && (
                <ul className="mt-2 flex flex-wrap gap-1.5">
                  {declencheurs.map((code) => (
                    <li key={code}>
                      <Badge
                        variant="outline"
                        className="border-border bg-muted/50 font-normal text-foreground"
                      >
                        {libellesSymptomes[code] ?? lisible(code)}
                      </Badge>
                    </li>
                  ))}
                </ul>
              )}

              {manquants.length > 0 && (
                <div className="mt-3">
                  <p className="text-xs font-medium text-prio-elevee">
                    {t('resultats.detail.aVerifier')}
                  </p>
                  <ul className="mt-1.5 flex flex-wrap gap-1.5">
                    {manquants.map((code) => (
                      <li key={code}>
                        <Badge
                          variant="outline"
                          className="border-prio-elevee/35 bg-prio-elevee/10 font-normal text-prio-elevee"
                        >
                          {libellesSymptomes[code] ?? lisible(code)}
                        </Badge>
                      </li>
                    ))}
                  </ul>
                </div>
              )}
            </section>
          )}

          <section
            ref={controlesRef}
            tabIndex={-1}
            aria-labelledby="controle-recommande-titre"
            className="scroll-mt-24 rounded-lg outline-none focus-visible:ring-[3px] focus-visible:ring-ring/30"
          >
            <h3 id="controle-recommande-titre" className={TITRE_SECTION}>
              <Wrench size={15} className="text-primary" aria-hidden="true" />
              {t('resultats.detail.controles')}
            </h3>

            {controles.length > 0 ? (
              <ol className="mt-2.5 space-y-2">
                {controles.map((controle, index) => (
                  <li key={controle} className="flex items-start gap-3">
                    <span
                      className="mt-0.5 grid size-6 shrink-0 place-items-center rounded-full bg-muted text-[11px] font-semibold tabular-nums text-muted-foreground"
                      aria-hidden="true"
                    >
                      {index + 1}
                    </span>
                    <p className="min-w-0 text-sm leading-relaxed break-words text-foreground">
                      {controle}
                    </p>
                  </li>
                ))}
              </ol>
            ) : (
              <p className="mt-2 text-sm text-muted-foreground">
                {t('resultats.detail.aucunControle')}
              </p>
            )}
          </section>

          {resultat.reparation && (
            <section>
              <h3 className={TITRE_SECTION}>
                <Package
                  size={15}
                  className="text-primary"
                  aria-hidden="true"
                />
                {t('resultats.detail.reparation')}
              </h3>
              <p className="mt-2 text-sm leading-relaxed break-words text-foreground">
                {resultat.reparation}
              </p>
            </section>
          )}

          {(resultat.categorie_libelle || composants.length > 0) && (
            <section>
              <h3 className={TITRE_SECTION}>
                <Cog size={15} className="text-primary" aria-hidden="true" />
                {t('resultats.detail.elements')}
              </h3>

              {resultat.categorie_libelle && (
                <p className="mt-2 text-sm text-muted-foreground">
                  {t('resultats.detail.systeme')} :{' '}
                  <span className="font-medium text-foreground">
                    {resultat.categorie_libelle}
                  </span>
                </p>
              )}

              {composants.length > 0 && (
                <ul className="mt-2 flex flex-wrap gap-1.5">
                  {composants.map((code) => (
                    <li key={code}>
                      <Badge
                        variant="outline"
                        className="border-border bg-card font-normal text-foreground"
                      >
                        {t(`donnees.composants.${code}`, {}, lisible(code))}
                      </Badge>
                    </li>
                  ))}
                </ul>
              )}
            </section>
          )}

          <Accordion type="multiple" className="border-t border-border">
            {(preventions.length > 0 ||
              pieces.length > 0 ||
              resultat.cout ||
              resultat.duree) && (
              <AccordionItem value="prevention">
                <AccordionTrigger className="text-[13px] font-semibold hover:no-underline">
                  {t('resultats.detail.prevention')}
                </AccordionTrigger>
                <AccordionContent className="space-y-3">
                  {preventions.length > 0 && (
                    <ul className="list-disc space-y-1 pl-5 text-sm text-foreground marker:text-muted-foreground">
                      {preventions.map((prevention) => (
                        <li key={prevention} className="break-words">
                          {prevention}
                        </li>
                      ))}
                    </ul>
                  )}

                  {pieces.length > 0 && (
                    <ul className="flex flex-wrap gap-1.5">
                      {pieces.map((piece) => (
                        <li key={piece}>
                          <Badge
                            variant="outline"
                            className="gap-1 border-border bg-muted/50 font-normal text-foreground"
                          >
                            <Package size={11} aria-hidden="true" />
                            {piece}
                          </Badge>
                        </li>
                      ))}
                    </ul>
                  )}

                  {(resultat.cout || resultat.duree) && (
                    <dl className="grid grid-cols-2 gap-3 rounded-lg bg-muted/40 px-3 py-2.5">
                      {resultat.cout && (
                        <div>
                          <dt className="text-xs text-muted-foreground">
                            {t('resultat.cout')}
                          </dt>
                          <dd className="text-sm font-semibold text-foreground">
                            {resultat.cout}
                          </dd>
                        </div>
                      )}
                      {resultat.duree && (
                        <div>
                          <dt className="text-xs text-muted-foreground">
                            {t('resultat.duree')}
                          </dt>
                          <dd className="text-sm font-semibold text-foreground">
                            {resultat.duree}
                          </dd>
                        </div>
                      )}
                    </dl>
                  )}
                </AccordionContent>
              </AccordionItem>
            )}

            {aTechnique && (
              <AccordionItem value="technique">
                <AccordionTrigger className="text-[13px] font-semibold hover:no-underline">
                  {t('resultats.detail.techniques')}
                </AccordionTrigger>
                <AccordionContent className="space-y-3 text-sm">
                  {resultat.justification && (
                    <div>
                      <p className="text-xs text-muted-foreground">
                        {t('resultats.detail.justification')}
                      </p>
                      <p className="break-words text-foreground">
                        {resultat.justification}
                      </p>
                    </div>
                  )}

                  {resultat.niveau === 'elargi' && (
                    <div>
                      <p className="text-xs text-muted-foreground">
                        {t('resultats.detail.couverture')}
                      </p>
                      <p className="font-medium text-foreground">{couverture} %</p>
                    </div>
                  )}

                  {pannesVoisines.length > 0 && (
                    <div>
                      <p className="text-xs text-muted-foreground">
                        {t('resultats.detail.pannesVoisines')}
                      </p>
                      <ul className="mt-1 flex flex-wrap gap-1.5">
                        {pannesVoisines.map((code) => (
                          <li key={code}>
                            <Badge
                              variant="outline"
                              className="border-border bg-card font-normal text-foreground"
                            >
                              {t(`donnees.pannes.${code}`, {}, lisible(code))}
                            </Badge>
                          </li>
                        ))}
                      </ul>
                    </div>
                  )}
                </AccordionContent>
              </AccordionItem>
            )}
          </Accordion>

          {autresControles.length > 0 && (
            <p className="text-xs text-muted-foreground">
              {t('resultats.action.autresControles', {
                count: autresControles.length,
              })}
            </p>
          )}

          <ProchaineAction
            controle={controles[0]}
            statut={statut}
            onCommencer={onCommencer}
            onResoudre={onResoudre}
          />
        </div>
      </Card>
    </div>
  )
}
