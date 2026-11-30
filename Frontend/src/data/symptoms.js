import {
  Activity,
  Battery,
  BatteryCharging,
  Car,
  CircuitBoard,
  CircleAlert,
  Cog,
  Compass,
  Droplets,
  Engine,
  Fan,
  Fuel,
  Gauge,
  Snowflake,
  Thermometer,
  Waves,
  Wind,
  Zap,
} from 'lucide-react'

// Règle métier existante : deux symptômes ne peuvent pas être sélectionnés
// ensemble. Les codes sont ceux du backend, inchangés.
export const INCOMPATIBLES = {
  batterie_normale: 'batterie_faible',
  batterie_faible: 'batterie_normale',
}

// Métadonnées purement visuelles, indexées par les codes renvoyés par
// /api/symptomes. Aucune donnée métier n'est dupliquée ici.
const ICONES_CATEGORIES = {
  electrique: Zap,
  moteur: Engine,
  carburant: Fuel,
  admission: Wind,
  refroidissement: Thermometer,
  freinage: Gauge,
  transmission: Cog,
  suspension: Waves,
  direction: Compass,
  echappement: Wind,
  climatisation: Snowflake,
  electronique: CircuitBoard,
}

const ICONES_SYMPTOMES = {
  ne_demarre_pas: Engine,
  demarrage_difficile: Gauge,
  demarrage_lent: Battery,
  bruit_cliquetis: Zap,
  fumee_noire: Wind,
  fumee_blanche: Wind,
  fumee_bleue: Wind,
  surchauffe: Thermometer,
  perte_puissance: Gauge,
  vibrations: Activity,
  freinage_faible: Gauge,
  voyant_batterie: Battery,
  batterie_faible: Battery,
  batterie_normale: BatteryCharging,
  consommation_elevee: Fuel,
  moteur_broute: Engine,
  bruit_freinage: Gauge,
  pedale_molle: CircleAlert,
  embrayage_glisse: Cog,
  fuite_huile: Droplets,
  fuite_liquide_refroidissement: Droplets,
  temperature_instable: Thermometer,
  difficultes_changement_vitesse: Cog,
  odeur_carburant: Fuel,
  ralenti_instable: Activity,
  perte_liquide_frein: Droplets,
  voyant_moteur: CircleAlert,
  consommation_huile: Droplets,
  ventilateur_ne_fonctionne_pas: Fan,
  bruit_pompe_eau: Droplets,
  fuite_carburant: Fuel,
  bruit_suspension: Activity,
  tenue_route_degradee: Gauge,
  usure_pneus_irreguliere: CircleAlert,
  amortisseur_fuit: Droplets,
  volant_dur: Gauge,
  fuite_liquide_direction: Droplets,
  voyant_abs: CircleAlert,
  voyant_airbag: CircleAlert,
  cle_non_reconnue: Zap,
  clim_ne_refroidit_pas: Snowflake,
  odeur_habitacle: Wind,
  buee_persistante: Wind,
  fumee_excessive: Wind,
  voyant_antipollution: CircleAlert,
  sifflement_turbo: Wind,
}

export function iconeCategorie(code) {
  return ICONES_CATEGORIES[code] ?? Car
}

export function iconeSymptome(code, categorieCode) {
  return ICONES_SYMPTOMES[code] ?? iconeCategorie(categorieCode)
}
