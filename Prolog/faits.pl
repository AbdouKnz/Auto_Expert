% ============================================================================
% SYSTEME EXPERT DE DIAGNOSTIC AUTOMOBILE
% Base de faits - SWI-Prolog
% ----------------------------------------------------------------------------
% Fichier    : faits.pl
% Contenu    : informations du vehicule, symptomes observes/absents et etat
%              des composants pour le diagnostic en cours.
% Chargement : [connaissances, faits].
% ============================================================================

:- encoding(utf8).

% ============================================================================
% 1. DECLARATION DES PREDICATS DYNAMIQUES
% ============================================================================
% Ces memes declarations figurent dans connaissances.pl afin que chaque
% fichier puisse etre charge independamment sans warning.

:- dynamic vehicule/5.
:- dynamic symptome_present/1.
:- dynamic symptome_absent/1.
:- dynamic batterie_normale/0.

% ============================================================================
% 2. INFORMATIONS DU VEHICULE
% ============================================================================

% Format :
% vehicule(ID, MARQUE, MODELE, ANNEE, CARBURANT).

vehicule(voiture_001, renault, clio, 2018, diesel).

% ============================================================================
% 3. SYMPTOMES OBSERVES
% ============================================================================

symptome_present(ne_demarre_pas).
symptome_present(bruit_cliquetis).
symptome_present(voyant_batterie).
symptome_present(batterie_faible).

% ============================================================================
% 4. SYMPTOMES ABSENTS
% ============================================================================
% Ces faits ne sont utilises par aucune regle de diagnostic : le moteur
% Prolog applique deja l'hypothese du monde ferme (un symptome non declare
% present est considere absent). Ils sont conserves pour l'affichage et
% l'explication cote backend.

symptome_absent(surchauffe).
symptome_absent(fumee_noire).
symptome_absent(fumee_blanche).

% ============================================================================
% 5. ETAT DES COMPOSANTS
% ============================================================================

% Batterie normale ou non selon le diagnostic.
% ATTENTION : batterie_normale/0 est un fait dynamique 0-aire. Il n'est PAS
% deduit automatiquement. Tant qu'il n'est pas asserte, la regle
% diagnostic(demarreur_defectueux) ne peut pas se declencher.
%
% Pour l'activer :
%   assertz(batterie_normale).
%
% Pour voiture_001, la batterie est faible (symptome_present(batterie_faible)),
% donc on laisse volontairement ce fait commente.
%
% batterie_normale.

% ============================================================================
% 6. AUTRES EXEMPLES DE FAITS (commentes)
% ============================================================================

% Exemple 2 : Probleme moteur

% vehicule(voiture_002, peugeot, 208, 2020, essence).
% symptome_present(fumee_noire).
% symptome_present(consommation_elevee).
% symptome_present(perte_puissance).

% Exemple 3 : Probleme de refroidissement

% vehicule(voiture_003, volkswagen, golf, 2017, diesel).
% symptome_present(surchauffe).
% symptome_present(temperature_instable).

% Exemple 4 : Probleme de freinage

% vehicule(voiture_004, renault, megane, 2019, essence).
% symptome_present(bruit_freinage).
% symptome_present(freinage_faible).

% Exemple 5 : Probleme de transmission

% vehicule(voiture_005, ford, focus, 2016, diesel).
% symptome_present(embrayage_glisse).
% symptome_present(perte_puissance).

% ============================================================================
% 7. CONTEXTE VEHICULE (kilometrage, mise en circulation)
% ----------------------------------------------------------------------------
% Faits documentaires : aucune regle de diagnostic ne les lit. Ils preparent
% un branchement futur du formulaire vehicule au moteur d'inference.

kilometrage(voiture_001, 84500).
annee_mise_circulation(voiture_001, 2018).

% ============================================================================
% 8. ETAT DES COMPOSANTS
% ----------------------------------------------------------------------------
% Etats autorises : bon, use, defaillant.

etat_composant(batterie, use).
etat_composant(alternateur, defaillant).
etat_composant(demarreur, bon).
etat_composant(bougies, bon).
etat_composant(plaquettes_frein, use).
etat_composant(amortisseur, bon).
etat_composant(pneu, bon).

% ============================================================================
% 9. HISTORIQUE D ENTRETIEN
% ----------------------------------------------------------------------------
% Format : entretien(Vehicule, Type, Date, Kilometrage).

entretien(voiture_001, vidange, '2025-06-14', 81000).
entretien(voiture_001, filtres, '2025-06-14', 81000).
entretien(voiture_001, freins, '2024-11-02', 72000).
entretien(voiture_001, controle_technique, '2026-02-18', 83000).

% ============================================================================
% 10. SCENARIOS D EXEMPLE (commentes)
% ============================================================================

% Exemple 6 : Suspension

% vehicule(voiture_006, renault, captur, 2019, essence).
% symptome_present(bruit_suspension).
% symptome_present(rebonds_excessifs).
% symptome_present(bruit_rotule).

% Exemple 7 : Direction

% vehicule(voiture_007, peugeot, 308, 2020, diesel).
% symptome_present(jeu_direction).
% symptome_present(direction_floue).
% symptome_present(tirage_a_droite).

% Exemple 8 : Echappement et depollution

% vehicule(voiture_008, citroen, c4, 2017, diesel).
% symptome_present(voyant_antipollution).
% symptome_present(odeur_oeuf_pourri).
% symptome_present(fumee_grise).

% Exemple 9 : Climatisation

% vehicule(voiture_009, volkswagen, golf, 2021, essence).
% symptome_present(clim_ne_refroidit_pas).
% symptome_present(odeur_habitacle).
% symptome_present(buee_persistante).

% Exemple 10 : Electronique et aide a la conduite

% vehicule(voiture_010, ford, puma, 2022, essence).
% symptome_present(voyant_abs).
% symptome_present(capteur_defaillant).
% symptome_present(voyant_esp).

% ============================================================================
% FIN DE LA BASE DE FAITS
% ============================================================================
