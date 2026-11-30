import CategoryStep from '../components/CategoryStep.jsx'
import SymptomStep from '../components/SymptomStep.jsx'
import VehicleStep from '../components/VehicleStep.jsx'
import WizardStepper from '../components/WizardStepper.jsx'

export default function NewDiagnosis({ diagnostic, onLancer }) {
  const {
    etape,
    allerEtape,
    suivant,
    precedent,
    categoriesDisponibles,
    categorieActive,
    symptomesCategorie,
    totalSymptomes,
    chargementCatalogue,
    erreurCatalogue,
    rechargerCatalogue,
    selection,
    symptomesSelectionnes,
    repartition,
    basculerSymptome,
    ajouterSymptomes,
    reinitialiser,
    proches,
    chargementProches,
    erreurProches,
    vehicule,
    modifierVehicule,
    erreursVehicule,
    choisirCategorie,
    chargement,
    erreur,
  } = diagnostic

  return (
    <div className="space-y-6">
      <WizardStepper etape={etape} onAller={allerEtape} />

      {etape === 'vehicule' && (
        <VehicleStep
          vehicule={vehicule}
          erreurs={erreursVehicule}
          onModifier={modifierVehicule}
          onSuivant={suivant}
        />
      )}

      {etape === 'categorie' && (
        <CategoryStep
          categories={categoriesDisponibles}
          categorieActive={categorieActive}
          chargement={chargementCatalogue}
          erreur={erreurCatalogue}
          onRecharger={rechargerCatalogue}
          onChoisir={choisirCategorie}
          onPrecedent={precedent}
          onSuivant={suivant}
        />
      )}

      {etape === 'symptomes' && (
        <SymptomStep
          categories={categoriesDisponibles}
          categorieActive={categorieActive}
          symptomesCategorie={symptomesCategorie}
          selection={selection}
          symptomesSelectionnes={symptomesSelectionnes}
          repartition={repartition}
          totalSymptomes={totalSymptomes}
          proches={proches}
          chargementProches={chargementProches}
          erreurProches={erreurProches}
          chargement={chargement}
          erreur={erreur}
          onChoisirCategorie={choisirCategorie}
          onBasculerSymptome={basculerSymptome}
          onAjouterSymptomes={ajouterSymptomes}
          onPrecedent={precedent}
          onLancer={onLancer}
          onReinitialiser={reinitialiser}
        />
      )}
    </div>
  )
}
