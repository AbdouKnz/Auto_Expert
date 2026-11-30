import { Calendar, Car, Cog } from 'lucide-react'
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from '@/components/ui/card'
import { Label } from '@/components/ui/label'
import StaggeredDropdown from '@/components/ui/animated-staggered-dropdown'
import { useTraduction } from '@/traduction'
import {
  ANNEES,
  MARQUES,
  MOTORISATIONS,
  modelesPourMarque,
} from '../data/vehicules.js'

function Champ({ id, label, aide, erreur, children }) {
  const aideId = `${id}-aide`

  return (
    <div className="grid min-w-0 grid-cols-1 gap-1.5">
      <Label
        htmlFor={id}
        className="text-[11px] font-semibold tracking-[0.06em] text-muted-foreground uppercase"
      >
        {label}
        <span className="ml-1 text-destructive-texte" aria-hidden="true">
          *
        </span>
      </Label>
      {children}
      {erreur ? (
        <span
          className="text-xs font-medium text-destructive-texte"
          id={aideId}
          role="alert"
        >
          {erreur}
        </span>
      ) : (
        aide && (
          <span className="text-xs text-muted-foreground" id={aideId}>
            {aide}
          </span>
        )
      )}
    </div>
  )
}

function descriptionErreur(erreur, id) {
  return erreur ? `${id}-aide` : undefined
}

export default function VehicleForm({ vehicule, erreurs = {}, onModifier }) {
  const { t } = useTraduction()
  const modeles = modelesPourMarque(vehicule.marque)
  const optionsMotorisations = MOTORISATIONS.map((code) => ({
    value: code,
    label: t(`vehicule.motorisations.${code}`),
  }))

  function changerMarque(valeur) {
    if (valeur === vehicule.marque) return
    onModifier('marque', valeur)
    onModifier('modele', '')
  }

  return (
    <Card className="gap-0 rounded-[20px] border-border py-0 shadow-[0_1px_2px_rgba(15,23,42,0.04),0_14px_30px_-22px_rgba(24,24,27,0.18)] dark:shadow-[0_1px_2px_rgba(0,0,0,0.5),0_18px_40px_-24px_rgba(0,0,0,0.9)]">
      <CardHeader className="px-6 pt-6 pb-5">
        <div className="flex items-start gap-3">
          <span
            className="grid size-12 shrink-0 place-items-center rounded-2xl bg-light-blue text-primary"
            aria-hidden="true"
          >
            <Car size={24} />
          </span>
          <div className="min-w-0">
            <CardTitle className="text-lg font-semibold text-foreground">
              <h2 id="vehicule-titre">{t('vehicule.formulaireTitre')}</h2>
            </CardTitle>
            <CardDescription className="mt-1">
              {t('vehicule.formulaireDescription')}
            </CardDescription>
          </div>
        </div>
      </CardHeader>

      <CardContent className="px-6 pb-6">
        <div
          className="grid gap-4 sm:grid-cols-2 2xl:grid-cols-4"
          aria-labelledby="vehicule-titre"
        >
          <Champ
            id="vehicule-marque"
            label={t('vehicule.champs.marque')}
            erreur={erreurs.marque}
          >
            <StaggeredDropdown
              id="vehicule-marque"
              value={vehicule.marque}
              options={MARQUES.map(({ libelle }) => libelle)}
              placeholder={t('vehicule.placeholders.marque')}
              icone={Car}
              onValueChange={changerMarque}
              aria-invalid={Boolean(erreurs.marque)}
              aria-describedby={descriptionErreur(
                erreurs.marque,
                'vehicule-marque',
              )}
            />
          </Champ>

          <Champ
            id="vehicule-modele"
            label={t('vehicule.champs.modele')}
            erreur={erreurs.modele}
          >
            <StaggeredDropdown
              id="vehicule-modele"
              value={vehicule.modele}
              options={modeles}
              placeholder={
                vehicule.marque
                  ? t('vehicule.placeholders.modele')
                  : t('vehicule.placeholders.modeleSansMarque')
              }
              icone={Car}
              onValueChange={(valeur) => onModifier('modele', valeur)}
              disabled={!vehicule.marque}
              aria-invalid={Boolean(erreurs.modele)}
              aria-describedby={descriptionErreur(
                erreurs.modele,
                'vehicule-modele',
              )}
            />
          </Champ>

          <Champ
            id="vehicule-annee"
            label={t('vehicule.champs.annee')}
            erreur={erreurs.annee}
          >
            <StaggeredDropdown
              id="vehicule-annee"
              value={vehicule.annee}
              options={ANNEES}
              placeholder={t('vehicule.placeholders.annee')}
              icone={Calendar}
              onValueChange={(valeur) => onModifier('annee', valeur)}
              aria-invalid={Boolean(erreurs.annee)}
              aria-describedby={descriptionErreur(
                erreurs.annee,
                'vehicule-annee',
              )}
            />
          </Champ>

          <Champ
            id="vehicule-motorisation"
            label={t('vehicule.champs.motorisation')}
            erreur={erreurs.motorisation}
          >
            <StaggeredDropdown
              id="vehicule-motorisation"
              value={vehicule.motorisation}
              options={optionsMotorisations}
              placeholder={t('vehicule.placeholders.motorisation')}
              icone={Cog}
              onValueChange={(valeur) => onModifier('motorisation', valeur)}
              aria-invalid={Boolean(erreurs.motorisation)}
              aria-describedby={descriptionErreur(
                erreurs.motorisation,
                'vehicule-motorisation',
              )}
            />
          </Champ>
        </div>
      </CardContent>
    </Card>
  )
}
