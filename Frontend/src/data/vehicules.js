// Catalogue local utilisé uniquement pour le suivi de l’intervention :
// ces valeurs ne sont jamais transmises au moteur d’inférence.
export const MARQUES = [
  {
    libelle: 'Renault',
    modeles: ['Clio', 'Twingo', 'Captur', 'Mégane', 'Kadjar', 'Scénic', 'Espace'],
  },
  {
    libelle: 'Peugeot',
    modeles: ['208', '308', '2008', '3008', '5008', '508', 'Partner'],
  },
  {
    libelle: 'Citroën',
    modeles: ['C1', 'C3', 'C4', 'C5 Aircross', 'Berlingo'],
  },
  {
    libelle: 'Dacia',
    modeles: ['Sandero', 'Duster', 'Logan', 'Spring', 'Jogger'],
  },
  {
    libelle: 'Volkswagen',
    modeles: ['Polo', 'Golf', 'Passat', 'T-Roc', 'Tiguan', 'Touran'],
  },
  {
    libelle: 'Ford',
    modeles: ['Fiesta', 'Focus', 'Puma', 'Kuga', 'Mondeo'],
  },
  {
    libelle: 'Opel',
    modeles: ['Corsa', 'Astra', 'Mokka', 'Crossland', 'Insignia'],
  },
  {
    libelle: 'Toyota',
    modeles: ['Aygo', 'Yaris', 'Corolla', 'C-HR', 'RAV4'],
  },
  {
    libelle: 'Nissan',
    modeles: ['Micra', 'Juke', 'Qashqai', 'X-Trail'],
  },
  {
    libelle: 'Fiat',
    modeles: ['500', 'Panda', 'Tipo', '500X'],
  },
  {
    libelle: 'Seat',
    modeles: ['Ibiza', 'Leon', 'Arona', 'Ateca'],
  },
  {
    libelle: 'Škoda',
    modeles: ['Fabia', 'Octavia', 'Kamiq', 'Kodiaq'],
  },
  {
    libelle: 'Mercedes-Benz',
    modeles: ['Classe A', 'Classe B', 'Classe C', 'GLA', 'GLC'],
  },
  {
    libelle: 'BMW',
    modeles: ['Série 1', 'Série 3', 'Série 5', 'X1', 'X3'],
  },
  {
    libelle: 'Audi',
    modeles: ['A1', 'A3', 'A4', 'Q2', 'Q3'],
  },
  {
    libelle: 'Hyundai',
    modeles: ['i10', 'i20', 'i30', 'Kona', 'Tucson'],
  },
  {
    libelle: 'Kia',
    modeles: ['Picanto', 'Rio', 'Ceed', 'Niro', 'Sportage'],
  },
]

export const MOTORISATIONS = [
  'essence',
  'diesel',
  'hybride_essence',
  'hybride_rechargeable',
  'electrique',
  'gpl',
]

const ANNEE_COURANTE = new Date().getFullYear()
const PREMIERE_ANNEE = 1990

export const ANNEES = Array.from(
  { length: ANNEE_COURANTE - PREMIERE_ANNEE + 1 },
  (_, index) => String(ANNEE_COURANTE - index),
)

export function modelesPourMarque(marque) {
  const entree = MARQUES.find((candidate) => candidate.libelle === marque)
  return entree?.modeles ?? []
}
