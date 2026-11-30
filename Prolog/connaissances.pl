% ============================================================================
% SYSTEME EXPERT DE DIAGNOSTIC AUTOMOBILE
% Base de connaissances - SWI-Prolog
% ----------------------------------------------------------------------------
% Fichier    : connaissances.pl
% Contenu    : composants, symptomes, regles de diagnostic, reparations,
%              niveaux de gravite, explications, donnees d'affichage
%              (categories, libelles) et fiches descriptives enrichies
%              (systeme, composants, controles, prevention, pieces, cout,
%              duree, pannes associees).
% Chargement : [connaissances, faits, moteur].
% ============================================================================

:- encoding(utf8).

% ----------------------------------------------------------------------------
% 0. PREDICATS PARTAGES AVEC LA BASE DE FAITS
% ----------------------------------------------------------------------------
% Ces declarations permettent de charger ce fichier seul, sans warning
% "Unknown procedure". Elles sont egalement presentes dans faits.pl :
% une double declaration dynamic est parfaitement legale en SWI-Prolog.

:- dynamic vehicule/5.
:- dynamic symptome_present/1.
:- dynamic symptome_absent/1.
:- dynamic batterie_normale/0.

% Les fiches descriptives sont regroupees par systeme : leurs clauses ne sont
% donc pas contigues. Cette declaration evite les avertissements de SWI-Prolog.
:- discontiguous categorie_panne/2.
:- discontiguous composant_panne/2.
:- discontiguous controle/2.
:- discontiguous prevention/2.
:- discontiguous piece/2.
:- discontiguous cout/2.
:- discontiguous duree/2.
:- discontiguous panne_associee/2.

% ============================================================================
% 1. COMPOSANTS AUTOMOBILES
% ============================================================================

composant(batterie).
composant(alternateur).
composant(demarreur).
composant(faisceau_electrique).
composant(fusible).
composant(phare).
composant(capteur).
composant(calculateur).
composant(bougies).
composant(bobine_allumage).
composant(injecteurs).
composant(pompe_carburant).
composant(filtre_carburant).
composant(reservoir).
composant(moteur).
composant(arbre_a_cames).
composant(chaine_distribution).
composant(soupapes).
composant(poussoirs_hydrauliques).
composant(support_moteur).
composant(joint_culasse).
composant(culasse).
composant(segments).
composant(filtre_air).
composant(turbo).
composant(durite_admission).
composant(vanne_egr).
composant(collecteur_admission).
composant(radiateur).
composant(thermostat).
composant(ventilateur).
composant(pompe_eau).
composant(durite_refroidissement).
composant(bouchon_radiateur).
composant(radiateur_chauffage).
composant(plaquettes_frein).
composant(disques_frein).
composant(maitre_cylindre).
composant(etrier_frein).
composant(cylindre_roue).
composant(frein_a_main).
composant(assistance_freinage).
composant(embrayage).
composant(butee_embrayage).
composant(boite_vitesses).
composant(cardan).
composant(amortisseur).
composant(ressort).
composant(rotule).
composant(silent_bloc).
composant(barre_stabilisatrice).
composant(bras_suspension).
composant(pneu).
composant(cremaillere_direction).
composant(direction_assistee).
composant(colonne_direction).
composant(catalyseur).
composant(sonde_lambda).
composant(filtre_particules).
composant(silencieux).
composant(circuit_echappement).
composant(compresseur_clim).
composant(evaporateur).
composant(filtre_habitacle).
composant(circuit_clim).
composant(capteur_abs).
composant(calculateur_airbag).
composant(capteur_esp).
composant(combine_instrument).
composant(antidemarrage).
composant(radar_aide_conduite).

% ============================================================================
% 2. SYMPTOMES
% ============================================================================

% --- Electrique ---
symptome(ne_demarre_pas).
symptome(demarrage_lent).
symptome(bruit_cliquetis).
symptome(voyant_batterie).
symptome(batterie_faible).
symptome(batterie_normale).
symptome(voyant_moteur).
symptome(eclairage_faible).
symptome(phares_grilles).
symptome(consommateur_fantome).
symptome(alternateur_bruit).
symptome(fusible_grille).

% --- Moteur et allumage ---
symptome(demarrage_difficile).
symptome(fumee_noire).
symptome(fumee_blanche).
symptome(fumee_bleue).
symptome(surchauffe).
symptome(perte_puissance).
symptome(vibrations).
symptome(consommation_elevee).
symptome(moteur_broute).
symptome(ralenti_instable).
symptome(fuite_huile).
symptome(consommation_huile).
symptome(bruit_moteur_anormal).
symptome(calage_ralenti).
symptome(bruit_soupapes).
symptome(rates_allumage).

% --- Carburant ---
symptome(odeur_carburant).
symptome(fuite_carburant).
symptome(pompe_carburant_bruyante).
symptome(difficulte_demarrage_a_chaud).
symptome(coupures_moteur).
symptome(moteur_cale_en_acceleration).
symptome(cliquetis_injection).
symptome(ralenti_riche).

% --- Admission et turbo ---
symptome(sifflement_turbo).
symptome(perte_puissance_acceleration).
symptome(fumee_noire_a_l_acceleration).
symptome(ralenti_eleve).
symptome(bruit_admission).
symptome(durite_admission_endommagee).
symptome(a_coups_acceleration).

% --- Refroidissement ---
symptome(fuite_liquide_refroidissement).
symptome(temperature_instable).
symptome(ventilateur_ne_fonctionne_pas).
symptome(bruit_pompe_eau).
symptome(liquide_refroidissement_sale).
symptome(chauffage_inefficace).
symptome(vapeur_capot).
symptome(niveau_liquide_baisse).

% --- Freinage ---
symptome(freinage_faible).
symptome(bruit_freinage).
symptome(pedale_molle).
symptome(perte_liquide_frein).
symptome(vibrations_freinage).
symptome(pedale_dure).
symptome(frein_a_main_inefficace).
symptome(voyant_frein_allume).
symptome(voiture_tire_au_freinage).

% --- Transmission ---
symptome(embrayage_glisse).
symptome(difficultes_changement_vitesse).
symptome(bruit_boite).
symptome(fuite_huile_boite).
symptome(passage_vitesse_brutal).
symptome(patinage_boite_auto).
symptome(voyant_boite).
symptome(vibrations_en_acceleration).
symptome(point_mort_embrayage_haut).

% --- Suspension ---
symptome(bruit_suspension).
symptome(tenue_route_degradee).
symptome(usure_pneus_irreguliere).
symptome(amortisseur_fuit).
symptome(vehicule_s_affaisse).
symptome(rebonds_excessifs).
symptome(bruit_ressort).
symptome(bruit_rotule).

% --- Direction ---
symptome(volant_dur).
symptome(jeu_direction).
symptome(tirage_a_droite).
symptome(bruit_direction).
symptome(fuite_liquide_direction).
symptome(volant_qui_vibre).
symptome(direction_floue).

% --- Echappement et depollution ---
symptome(fumee_excessive).
symptome(bruit_echappement).
symptome(voyant_antipollution).
symptome(odeur_oeuf_pourri).
symptome(sifflement_echappement).
symptome(fumee_grise).
symptome(silencieux_desserre).

% --- Climatisation ---
symptome(clim_ne_refroidit_pas).
symptome(odeur_habitacle).
symptome(buee_persistante).
symptome(clim_souffle_chaud).
symptome(bruit_compresseur_clim).
symptome(fuite_gaz_clim).

% --- Electronique et aide a la conduite ---
symptome(voyant_abs).
symptome(voyant_airbag).
symptome(capteur_defaillant).
symptome(ecran_defaillant).
symptome(voyant_esp).
symptome(radar_defaillant).
symptome(cle_non_reconnue).
symptome(voyant_defaut_clignotant).

% ============================================================================
% 3. REGLES DE DIAGNOSTIC
% ----------------------------------------------------------------------------
% Chaque regle est une conjonction de symptome_present/1 (et eventuellement
% batterie_normale). Cette forme est obligatoire : moteur.pl introspecte le
% corps de la clause avec clause/2 et symptomes_requis/2 pour produire la
% justification et le niveau de confiance.
% ============================================================================

% --- Electrique ---

diagnostic(batterie_dechargee) :-
    symptome_present(voyant_batterie),
    symptome_present(ne_demarre_pas).

% Note : la regle exige deux declencheurs distincts, conformement au contrat
% de la base (2 a 4 symptome_present/1 par regle). Le voyant batterie est le
% compagnon naturel d une batterie faible et figure dans le scenario de
% reference (faits.pl, tests.pl, README).
diagnostic(batterie_faible) :-
    symptome_present(batterie_faible),
    symptome_present(voyant_batterie).

diagnostic(alternateur_defectueux) :-
    symptome_present(voyant_batterie),
    symptome_present(batterie_faible).

% Note : batterie_normale/0 doit etre explicitement asserte dans faits.pl
% (fait dynamique). Sans cet assert, la regle ne se declenche pas.
diagnostic(demarreur_defectueux) :-
    symptome_present(ne_demarre_pas),
    symptome_present(bruit_cliquetis),
    batterie_normale.

diagnostic(probleme_connexion_batterie) :-
    symptome_present(demarrage_lent),
    symptome_present(bruit_cliquetis).

diagnostic(eclairage_deficient) :-
    symptome_present(eclairage_faible),
    symptome_present(batterie_faible).

diagnostic(phares_grilles) :-
    symptome_present(phares_grilles),
    symptome_present(eclairage_faible).

diagnostic(consommateur_fantome) :-
    symptome_present(consommateur_fantome),
    symptome_present(batterie_faible).

diagnostic(alternateur_bruyant) :-
    symptome_present(alternateur_bruit),
    symptome_present(voyant_batterie).

diagnostic(circuit_fusible_defectueux) :-
    symptome_present(fusible_grille),
    symptome_present(eclairage_faible).

% --- Moteur et allumage ---

diagnostic(bougies_defectueuses) :-
    symptome_present(moteur_broute),
    symptome_present(demarrage_difficile).

diagnostic(probleme_allumage) :-
    symptome_present(ralenti_instable),
    symptome_present(moteur_broute).

diagnostic(bobine_allumage_defectueuse) :-
    symptome_present(voyant_moteur),
    symptome_present(moteur_broute).

diagnostic(probleme_joint_culasse) :-
    symptome_present(fumee_blanche),
    symptome_present(surchauffe).

diagnostic(usure_segments_moteur) :-
    symptome_present(fumee_bleue),
    symptome_present(consommation_huile).

diagnostic(probleme_lubrification) :-
    symptome_present(fuite_huile),
    symptome_present(bruit_cliquetis).

diagnostic(probleme_reglage_moteur) :-
    symptome_present(consommation_elevee),
    symptome_present(ralenti_instable).

diagnostic(injecteurs_defectueux) :-
    symptome_present(fumee_noire),
    symptome_present(consommation_elevee).

diagnostic(usure_chaine_distribution) :-
    symptome_present(bruit_moteur_anormal),
    symptome_present(bruit_soupapes).

diagnostic(soupapes_usees) :-
    symptome_present(bruit_soupapes),
    symptome_present(perte_puissance).

diagnostic(poussoirs_hydrauliques_bruyants) :-
    symptome_present(bruit_moteur_anormal),
    symptome_present(ralenti_instable).

diagnostic(support_moteur_use) :-
    symptome_present(vibrations),
    symptome_present(bruit_moteur_anormal).

diagnostic(usure_arbre_a_cames) :-
    symptome_present(bruit_moteur_anormal),
    symptome_present(perte_puissance),
    symptome_present(rates_allumage).

diagnostic(culasse_fissuree) :-
    symptome_present(fumee_blanche),
    symptome_present(fuite_liquide_refroidissement),
    symptome_present(surchauffe).

diagnostic(calage_moteur_aleatoire) :-
    symptome_present(calage_ralenti),
    symptome_present(rates_allumage).

% --- Carburant ---

diagnostic(pompe_carburant_defectueuse) :-
    symptome_present(ne_demarre_pas),
    symptome_present(odeur_carburant).

diagnostic(fuite_carburant) :-
    symptome_present(odeur_carburant),
    symptome_present(fuite_carburant).

diagnostic(probleme_consommation) :-
    symptome_present(consommation_elevee),
    symptome_present(voyant_moteur).

diagnostic(probleme_filtre_carburant) :-
    symptome_present(perte_puissance),
    symptome_present(moteur_broute).

diagnostic(pompe_carburant_bruyante) :-
    symptome_present(pompe_carburant_bruyante),
    symptome_present(moteur_cale_en_acceleration).

diagnostic(prise_d_air_carburant) :-
    symptome_present(difficulte_demarrage_a_chaud),
    symptome_present(ralenti_instable).

diagnostic(injection_encrassee) :-
    symptome_present(cliquetis_injection),
    symptome_present(ralenti_riche),
    symptome_present(coupures_moteur).

diagnostic(circuit_carburant_bouche) :-
    symptome_present(difficulte_demarrage_a_chaud),
    symptome_present(coupures_moteur).

% --- Admission et turbo ---

diagnostic(probleme_filtre_air) :-
    symptome_present(perte_puissance),
    symptome_present(fumee_noire).

diagnostic(turbo_defectueux) :-
    symptome_present(sifflement_turbo),
    symptome_present(perte_puissance_acceleration).

diagnostic(durite_admission_percee) :-
    symptome_present(durite_admission_endommagee),
    symptome_present(ralenti_eleve).

diagnostic(fuite_admission) :-
    symptome_present(bruit_admission),
    symptome_present(ralenti_instable).

diagnostic(vanne_egr_encrassee) :-
    symptome_present(fumee_noire_a_l_acceleration),
    symptome_present(a_coups_acceleration).

diagnostic(collecteur_admission_encrasse) :-
    symptome_present(perte_puissance_acceleration),
    symptome_present(fumee_noire_a_l_acceleration).

diagnostic(circuit_suralimentation_perce) :-
    symptome_present(bruit_admission),
    symptome_present(fumee_noire_a_l_acceleration).

% --- Refroidissement ---

diagnostic(radiateur_defectueux) :-
    symptome_present(surchauffe),
    symptome_present(fuite_liquide_refroidissement).

diagnostic(thermostat_defectueux) :-
    symptome_present(surchauffe),
    symptome_present(temperature_instable).

diagnostic(ventilateur_defectueux) :-
    symptome_present(surchauffe),
    symptome_present(ventilateur_ne_fonctionne_pas).

diagnostic(pompe_eau_defectueuse) :-
    symptome_present(surchauffe),
    symptome_present(bruit_pompe_eau).

diagnostic(fuite_durite_refroidissement) :-
    symptome_present(fuite_liquide_refroidissement),
    symptome_present(niveau_liquide_baisse).

diagnostic(liquide_refroidissement_use) :-
    symptome_present(liquide_refroidissement_sale),
    symptome_present(temperature_instable).

diagnostic(radiateur_chauffage_bouche) :-
    symptome_present(chauffage_inefficace),
    symptome_present(temperature_instable).

diagnostic(bouchon_radiateur_defectueux) :-
    symptome_present(vapeur_capot),
    symptome_present(niveau_liquide_baisse).

diagnostic(manque_liquide_refroidissement) :-
    symptome_present(niveau_liquide_baisse),
    symptome_present(surchauffe),
    symptome_present(vapeur_capot).

% --- Freinage ---

diagnostic(plaquettes_usees) :-
    symptome_present(bruit_freinage),
    symptome_present(freinage_faible).

diagnostic(probleme_maitre_cylindre) :-
    symptome_present(pedale_molle),
    symptome_present(freinage_faible).

diagnostic(fuite_circuit_freinage) :-
    symptome_present(pedale_molle),
    symptome_present(perte_liquide_frein).

diagnostic(disques_frein_uses) :-
    symptome_present(vibrations),
    symptome_present(freinage_faible).

diagnostic(etrier_freine_bloque) :-
    symptome_present(voiture_tire_au_freinage),
    symptome_present(bruit_freinage).

diagnostic(assistance_freinage_defectueuse) :-
    symptome_present(pedale_dure),
    symptome_present(freinage_faible).

diagnostic(frein_a_main_mal_regle) :-
    symptome_present(frein_a_main_inefficace),
    symptome_present(voyant_frein_allume).

diagnostic(disque_de_frein_voile) :-
    symptome_present(vibrations_freinage),
    symptome_present(voiture_tire_au_freinage).

diagnostic(cylindre_de_roue_fuyard) :-
    symptome_present(perte_liquide_frein),
    symptome_present(bruit_freinage).

diagnostic(liquide_frein_charge_d_eau) :-
    symptome_present(pedale_molle),
    symptome_present(voyant_frein_allume).

% --- Transmission ---

diagnostic(embrayage_use) :-
    symptome_present(embrayage_glisse),
    symptome_present(perte_puissance).

diagnostic(probleme_boite_vitesses) :-
    symptome_present(difficultes_changement_vitesse),
    symptome_present(bruit_cliquetis).

diagnostic(bruit_boite_vitesses) :-
    symptome_present(bruit_boite),
    symptome_present(difficultes_changement_vitesse).

diagnostic(fuite_boite_vitesses) :-
    symptome_present(fuite_huile_boite),
    symptome_present(difficultes_changement_vitesse).

diagnostic(boite_automatique_patine) :-
    symptome_present(patinage_boite_auto),
    symptome_present(passage_vitesse_brutal).

diagnostic(cardan_use) :-
    symptome_present(vibrations_en_acceleration),
    symptome_present(a_coups_acceleration).

diagnostic(butee_embrayage_use) :-
    symptome_present(bruit_boite),
    symptome_present(point_mort_embrayage_haut).

diagnostic(boite_automatique_defaillante) :-
    symptome_present(voyant_boite),
    symptome_present(passage_vitesse_brutal).

% --- Suspension ---

diagnostic(amortisseurs_uses) :-
    symptome_present(bruit_suspension),
    symptome_present(rebonds_excessifs).

diagnostic(amortisseur_fuyard) :-
    symptome_present(amortisseur_fuit),
    symptome_present(tenue_route_degradee).

diagnostic(ressorts_affaisses) :-
    symptome_present(vehicule_s_affaisse),
    symptome_present(bruit_ressort).

diagnostic(rotules_usees) :-
    symptome_present(bruit_rotule),
    symptome_present(tenue_route_degradee).

diagnostic(silent_blocs_uses) :-
    symptome_present(bruit_suspension),
    symptome_present(tenue_route_degradee).

diagnostic(usure_pneus_anormale) :-
    symptome_present(usure_pneus_irreguliere),
    symptome_present(rebonds_excessifs).

diagnostic(barre_stabilisatrice_defectueuse) :-
    symptome_present(bruit_ressort),
    symptome_present(bruit_suspension).

diagnostic(bras_de_suspension_use) :-
    symptome_present(bruit_rotule),
    symptome_present(usure_pneus_irreguliere).

% --- Direction ---

diagnostic(cremaillere_de_direction_fuyarde) :-
    symptome_present(fuite_liquide_direction),
    symptome_present(volant_dur).

diagnostic(direction_assistee_defaillante) :-
    symptome_present(volant_dur),
    symptome_present(bruit_direction).

diagnostic(rotules_de_direction_usees) :-
    symptome_present(jeu_direction),
    symptome_present(direction_floue).

diagnostic(colonne_de_direction_use) :-
    symptome_present(jeu_direction),
    symptome_present(volant_qui_vibre).

diagnostic(geometrie_a_regler) :-
    symptome_present(tirage_a_droite),
    symptome_present(usure_pneus_irreguliere).

% --- Echappement et depollution ---

diagnostic(fuite_echappement) :-
    symptome_present(bruit_echappement),
    symptome_present(sifflement_echappement).

diagnostic(catalyseur_defectueux) :-
    symptome_present(voyant_antipollution),
    symptome_present(odeur_oeuf_pourri).

diagnostic(sonde_lambda_defectueuse) :-
    symptome_present(voyant_antipollution),
    symptome_present(consommation_elevee).

diagnostic(filtre_a_particules_bouche) :-
    symptome_present(fumee_excessive),
    symptome_present(perte_puissance).

diagnostic(silencieux_perce) :-
    symptome_present(bruit_echappement),
    symptome_present(silencieux_desserre).

diagnostic(circuit_depollution_defectueux) :-
    symptome_present(voyant_antipollution),
    symptome_present(fumee_grise).

diagnostic(echappement_obstrue) :-
    symptome_present(fumee_excessive),
    symptome_present(sifflement_echappement).

% --- Climatisation ---

diagnostic(recharge_gaz_clim) :-
    symptome_present(clim_ne_refroidit_pas),
    symptome_present(clim_souffle_chaud).

diagnostic(fuite_gaz_climatisation) :-
    symptome_present(fuite_gaz_clim),
    symptome_present(clim_ne_refroidit_pas).

diagnostic(compresseur_clim_defectueux) :-
    symptome_present(bruit_compresseur_clim),
    symptome_present(clim_souffle_chaud).

diagnostic(filtre_habitacle_encrasse) :-
    symptome_present(odeur_habitacle),
    symptome_present(buee_persistante).

diagnostic(evaporateur_encrasse) :-
    symptome_present(odeur_habitacle),
    symptome_present(clim_ne_refroidit_pas).

% --- Electronique et aide a la conduite ---

diagnostic(capteur_abs_defectueux) :-
    symptome_present(voyant_abs),
    symptome_present(capteur_defaillant).

diagnostic(calculateur_airbag_defaillant) :-
    symptome_present(voyant_airbag),
    symptome_present(capteur_defaillant).

diagnostic(capteur_esp_defectueux) :-
    symptome_present(voyant_esp),
    symptome_present(capteur_defaillant).

diagnostic(combine_instrument_defaillant) :-
    symptome_present(ecran_defaillant),
    symptome_present(capteur_defaillant).

diagnostic(antidemarrage_defaillant) :-
    symptome_present(cle_non_reconnue),
    symptome_present(voyant_defaut_clignotant).

diagnostic(radar_aide_conduite_defaillant) :-
    symptome_present(radar_defaillant),
    symptome_present(ecran_defaillant).

% ============================================================================
% 4. BASE DE REPARATION
% ============================================================================

reparation(batterie_dechargee,
    'Tester et recharger ou remplacer la batterie.').

reparation(batterie_faible,
    'Tester la capacité et les connexions de la batterie.').

reparation(alternateur_defectueux,
    'Controler la tension de charge et reparer l alternateur.').

reparation(demarreur_defectueux,
    'Controler le démarreur, le relais et les connexions.').

reparation(probleme_connexion_batterie,
    'Nettoyer et resserrer les connexions électriques.').

reparation(eclairage_deficient,
    'Controler le circuit de charge et l état des ampoules.').

reparation(phares_grilles,
    'Remplacer les optiques et vérifier le relais d éclairage.').

reparation(consommateur_fantome,
    'Mesurer le courant de repos et isoler le consommateur fautif.').

reparation(alternateur_bruyant,
    'Verifier les roulements et la courroie de l alternateur.').

reparation(circuit_fusible_defectueux,
    'Localiser le court-circuit puis remplacer le fusible.').

reparation(bougies_defectueuses,
    'Controler et remplacer les bougies.').

reparation(probleme_allumage,
    'Controler le système d allumage.').

reparation(bobine_allumage_defectueuse,
    'Tester et remplacer la bobine si nécessaire.').

reparation(probleme_joint_culasse,
    'Effectuer un test de compression et verifier le joint de culasse.').

reparation(usure_segments_moteur,
    'Inspecter les segments et les cylindres du moteur.').

reparation(probleme_lubrification,
    'Verifier le niveau d huile et rechercher les fuites.').

reparation(probleme_reglage_moteur,
    'Effectuer un diagnostic électronique du moteur.').

reparation(injecteurs_defectueux,
    'Nettoyer et controler les injecteurs.').

reparation(usure_chaine_distribution,
    'Controler le jeu et le tendeur de la chaine de distribution.').

reparation(soupapes_usees,
    'Effectuer un test d étanchéité et rectifier les sièges de soupapes.').

reparation(poussoirs_hydrauliques_bruyants,
    'Verifier la pression d huile et remplacer les poussoirs bruyants.').

reparation(support_moteur_use,
    'Remplacer le support moteur détérioré.').

reparation(usure_arbre_a_cames,
    'Controler les cames et remplacer l arbre si nécessaire.').

reparation(culasse_fissuree,
    'Faire éprouver la culasse et la remplacer si elle est fissurée.').

reparation(calage_moteur_aleatoire,
    'Controler l allumage, l alimentation et les capteurs moteur.').

reparation(pompe_carburant_defectueuse,
    'Verifier la pression de carburant et la pompe.').

reparation(fuite_carburant,
    'Localiser et réparer la fuite avant toute utilisation.').

reparation(probleme_consommation,
    'Effectuer un diagnostic électronique et vérifier les injecteurs.').

reparation(probleme_filtre_carburant,
    'Remplacer le filtre a carburant.').

reparation(pompe_carburant_bruyante,
    'Mesurer la pression d alimentation et remplacer la pompe.').

reparation(prise_d_air_carburant,
    'Controler les durites et les raccords du circuit d admission.').

reparation(injection_encrassee,
    'Nettoyer le circuit d injection et remplacer le filtre.').

reparation(circuit_carburant_bouche,
    'Souffler le circuit et remplacer le filtre a carburant.').

reparation(probleme_filtre_air,
    'Nettoyer ou remplacer le filtre a air.').

reparation(turbo_defectueux,
    'Controler le jeu de l axe et la pression de suralimentation.').

reparation(durite_admission_percee,
    'Remplacer la durite percée et effacer les défauts.').

reparation(fuite_admission,
    'Localiser la prise d air et remplacer le joint concerné.').

reparation(vanne_egr_encrassee,
    'Nettoyer ou remplacer la vanne EGR.').

reparation(collecteur_admission_encrasse,
    'Décalaminer le collecteur d admission.').

reparation(circuit_suralimentation_perce,
    'Controler l étanchéité du circuit de suralimentation.').

reparation(radiateur_defectueux,
    'Controler les fuites et remplacer le radiateur si nécessaire.').

reparation(thermostat_defectueux,
    'Tester et remplacer le thermostat.').

reparation(ventilateur_defectueux,
    'Verifier le fusible, le relais et le ventilateur.').

reparation(pompe_eau_defectueuse,
    'Controler et remplacer la pompe a eau.').

reparation(fuite_durite_refroidissement,
    'Remplacer la durite et purger le circuit.').

reparation(liquide_refroidissement_use,
    'Rincer le circuit et remplacer le liquide de refroidissement.').

reparation(radiateur_chauffage_bouche,
    'Rincer ou remplacer le radiateur de chauffage.').

reparation(bouchon_radiateur_defectueux,
    'Remplacer le bouchon et tester la mise en pression.').

reparation(manque_liquide_refroidissement,
    'Compléter le niveau et rechercher la fuite.').

reparation(plaquettes_usees,
    'Remplacer les plaquettes de frein.').

reparation(probleme_maitre_cylindre,
    'Inspecter et remplacer le maitre-cylindre si nécessaire.').

reparation(fuite_circuit_freinage,
    'Localiser et réparer la fuite hydraulique.').

reparation(disques_frein_uses,
    'Controler et remplacer les disques de frein.').

reparation(etrier_freine_bloque,
    'Nettoyer ou remplacer l étrier et purger le circuit.').

reparation(assistance_freinage_defectueuse,
    'Controler la pompe a vide ou le mastervac.').

reparation(frein_a_main_mal_regle,
    'Regler le frein a main et controler les cables.').

reparation(disque_de_frein_voile,
    'Controler le voile des disques et les remplacer si hors cote.').

reparation(cylindre_de_roue_fuyard,
    'Remplacer le cylindre de roue et purger le circuit.').

reparation(liquide_frein_charge_d_eau,
    'Purger et remplacer le liquide de frein.').

reparation(embrayage_use,
    'Inspecter le disque et le mécanisme d embrayage.').

reparation(probleme_boite_vitesses,
    'Controler la boite de vitesses et son huile.').

reparation(bruit_boite_vitesses,
    'Controler les roulements et le niveau d huile de boite.').

reparation(fuite_boite_vitesses,
    'Remplacer les joints spi et compléter le niveau.').

reparation(boite_automatique_patine,
    'Controler la pression hydraulique et l huile de boite automatique.').

reparation(cardan_use,
    'Remplacer le cardan ou son joint homocinetique.').

reparation(butee_embrayage_use,
    'Remplacer la butée et le kit d embrayage.').

reparation(boite_automatique_defaillante,
    'Lire les défauts et controler le calculateur de boite.').

reparation(amortisseurs_uses,
    'Remplacer les amortisseurs par paire.').

reparation(amortisseur_fuyard,
    'Remplacer l amortisseur fuyard et controler son vis-à-vis.').

reparation(ressorts_affaisses,
    'Remplacer les ressorts affaissés par paire.').

reparation(rotules_usees,
    'Remplacer les rotules et controler le jeu de train.').

reparation(silent_blocs_uses,
    'Remplacer les silent blocs usés.').

reparation(usure_pneus_anormale,
    'Controler la géométrie et remplacer les pneus usés.').

reparation(barre_stabilisatrice_defectueuse,
    'Remplacer les biellettes et les silent blocs de barre.').

reparation(bras_de_suspension_use,
    'Remplacer le bras de suspension et controler la géométrie.').

reparation(cremaillere_de_direction_fuyarde,
    'Remplacer la cremaillere ou ses joints et purger le circuit.').

reparation(direction_assistee_defaillante,
    'Controler la pompe et la courroie de direction assistée.').

reparation(rotules_de_direction_usees,
    'Remplacer les rotules de direction et régler la géométrie.').

reparation(colonne_de_direction_use,
    'Controler le jeu de la colonne et resserrer les fixations.').

reparation(geometrie_a_regler,
    'Effectuer un parallélisme et un réglage de carrossage.').

reparation(fuite_echappement,
    'Remplacer le joint ou le tronçon d échappement percé.').

reparation(catalyseur_defectueux,
    'Controler la contre-pression et remplacer le catalyseur.').

reparation(sonde_lambda_defectueuse,
    'Tester la sonde lambda et la remplacer si nécessaire.').

reparation(filtre_a_particules_bouche,
    'Effectuer une régénération forcée ou remplacer le filtre.').

reparation(silencieux_perce,
    'Remplacer le silencieux et ses fixations.').

reparation(circuit_depollution_defectueux,
    'Lire les défauts et controler les composants de dépollution.').

reparation(echappement_obstrue,
    'Controler la contre-pression et déboucher la ligne.').

reparation(recharge_gaz_clim,
    'Controler l étanchéité puis recharger le circuit.').

reparation(fuite_gaz_climatisation,
    'Localiser la fuite au traceur et remplacer le joint.').

reparation(compresseur_clim_defectueux,
    'Controler l embrayage du compresseur et le remplacer si nécessaire.').

reparation(filtre_habitacle_encrasse,
    'Remplacer le filtre d habitacle.').

reparation(evaporateur_encrasse,
    'Nettoyer l évaporateur et désinfecter le circuit.').

reparation(capteur_abs_defectueux,
    'Controler le capteur de roue et son faisceau.').

reparation(calculateur_airbag_defaillant,
    'Lire les défauts airbag et controler les connecteurs.').

reparation(capteur_esp_defectueux,
    'Controler les capteurs de lacet et d angle volant.').

reparation(combine_instrument_defaillant,
    'Controler le combiné et son alimentation.').

reparation(antidemarrage_defaillant,
    'Reprogrammer la cle et controler l antenne antidémarrage.').

reparation(radar_aide_conduite_defaillant,
    'Nettoyer ou remplacer le radar et recalibrer le système.').

% ============================================================================
% 5. NIVEAUX DE GRAVITE
% ============================================================================

gravite(batterie_dechargee, faible).
gravite(batterie_faible, faible).
gravite(alternateur_defectueux, moyenne).
gravite(demarreur_defectueux, moyenne).
gravite(probleme_connexion_batterie, moyenne).
gravite(eclairage_deficient, moyenne).
gravite(phares_grilles, moyenne).
gravite(consommateur_fantome, faible).
gravite(alternateur_bruyant, moyenne).
gravite(circuit_fusible_defectueux, moyenne).
gravite(bougies_defectueuses, moyenne).
gravite(probleme_allumage, moyenne).
gravite(bobine_allumage_defectueuse, moyenne).
gravite(probleme_joint_culasse, critique).
gravite(usure_segments_moteur, elevee).
gravite(probleme_lubrification, critique).
gravite(probleme_reglage_moteur, moyenne).
gravite(injecteurs_defectueux, elevee).
gravite(usure_chaine_distribution, critique).
gravite(soupapes_usees, elevee).
gravite(poussoirs_hydrauliques_bruyants, moyenne).
gravite(support_moteur_use, moyenne).
gravite(usure_arbre_a_cames, elevee).
gravite(culasse_fissuree, critique).
gravite(calage_moteur_aleatoire, elevee).
gravite(pompe_carburant_defectueuse, elevee).
gravite(fuite_carburant, critique).
gravite(probleme_consommation, moyenne).
gravite(probleme_filtre_carburant, moyenne).
gravite(pompe_carburant_bruyante, moyenne).
gravite(prise_d_air_carburant, moyenne).
gravite(injection_encrassee, moyenne).
gravite(circuit_carburant_bouche, elevee).
gravite(probleme_filtre_air, faible).
gravite(turbo_defectueux, elevee).
gravite(durite_admission_percee, moyenne).
gravite(fuite_admission, moyenne).
gravite(vanne_egr_encrassee, moyenne).
gravite(collecteur_admission_encrasse, faible).
gravite(circuit_suralimentation_perce, moyenne).
gravite(radiateur_defectueux, elevee).
gravite(thermostat_defectueux, elevee).
gravite(ventilateur_defectueux, elevee).
gravite(pompe_eau_defectueuse, elevee).
gravite(fuite_durite_refroidissement, elevee).
gravite(liquide_refroidissement_use, faible).
gravite(radiateur_chauffage_bouche, faible).
gravite(bouchon_radiateur_defectueux, moyenne).
gravite(manque_liquide_refroidissement, elevee).
gravite(plaquettes_usees, critique).
gravite(probleme_maitre_cylindre, critique).
gravite(fuite_circuit_freinage, critique).
gravite(disques_frein_uses, critique).
gravite(etrier_freine_bloque, critique).
gravite(assistance_freinage_defectueuse, critique).
gravite(frein_a_main_mal_regle, elevee).
gravite(disque_de_frein_voile, elevee).
gravite(cylindre_de_roue_fuyard, critique).
gravite(liquide_frein_charge_d_eau, critique).
gravite(embrayage_use, moyenne).
gravite(probleme_boite_vitesses, elevee).
gravite(bruit_boite_vitesses, elevee).
gravite(fuite_boite_vitesses, moyenne).
gravite(boite_automatique_patine, elevee).
gravite(cardan_use, elevee).
gravite(butee_embrayage_use, moyenne).
gravite(boite_automatique_defaillante, elevee).
gravite(amortisseurs_uses, moyenne).
gravite(amortisseur_fuyard, moyenne).
gravite(ressorts_affaisses, moyenne).
gravite(rotules_usees, elevee).
gravite(silent_blocs_uses, faible).
gravite(usure_pneus_anormale, faible).
gravite(barre_stabilisatrice_defectueuse, faible).
gravite(bras_de_suspension_use, elevee).
gravite(cremaillere_de_direction_fuyarde, critique).
gravite(direction_assistee_defaillante, critique).
gravite(rotules_de_direction_usees, elevee).
gravite(colonne_de_direction_use, elevee).
gravite(geometrie_a_regler, faible).
gravite(fuite_echappement, moyenne).
gravite(catalyseur_defectueux, moyenne).
gravite(sonde_lambda_defectueuse, faible).
gravite(filtre_a_particules_bouche, elevee).
gravite(silencieux_perce, faible).
gravite(circuit_depollution_defectueux, moyenne).
gravite(echappement_obstrue, elevee).
gravite(recharge_gaz_clim, faible).
gravite(fuite_gaz_climatisation, moyenne).
gravite(compresseur_clim_defectueux, moyenne).
gravite(filtre_habitacle_encrasse, faible).
gravite(evaporateur_encrasse, faible).
gravite(capteur_abs_defectueux, elevee).
gravite(calculateur_airbag_defaillant, elevee).
gravite(capteur_esp_defectueux, moyenne).
gravite(combine_instrument_defaillant, moyenne).
gravite(antidemarrage_defaillant, elevee).
gravite(radar_aide_conduite_defaillant, faible).

% ============================================================================
% 6. EXPLICATIONS
% ============================================================================

explication(batterie_dechargee,
    'Le moteur ne démarre pas et le voyant batterie est allumé.').

explication(batterie_faible,
    'La batterie présente une capacité insuffisante pour assurer un démarrage fiable.').

explication(alternateur_defectueux,
    'Le voyant batterie est allumé et la batterie est faible.').

explication(demarreur_defectueux,
    'Le moteur ne démarre pas, un cliquetis est entendu et la batterie est normale.').

explication(probleme_connexion_batterie,
    'Le démarrage est lent et un cliquetis se fait entendre, signe de connexions oxydées ou desserrées.').

explication(eclairage_deficient,
    'L éclairage faiblit et la batterie est faible, ce qui oriente vers un circuit de charge insuffisant.').

explication(phares_grilles,
    'Les optiques sont altérées alors que l éclairage général paraît faible.').

explication(consommateur_fantome,
    'Un consommateur reste actif à l arrêt et vide progressivement la batterie.').

explication(alternateur_bruyant,
    'Un bruit provient de l alternateur et le voyant batterie est allumé.').

explication(circuit_fusible_defectueux,
    'Un fusible grille et l éclairage devient faible, signe d un court-circuit.').

explication(bougies_defectueuses,
    'Le moteur broute et le démarrage est difficile.').

explication(probleme_allumage,
    'Le ralenti est instable et le moteur broute.').

explication(bobine_allumage_defectueuse,
    'Le voyant moteur est allumé et le moteur broute.').

explication(probleme_joint_culasse,
    'Une fumée blanche est associée à une surchauffe.').

explication(usure_segments_moteur,
    'Une fumée bleue est associée à une consommation d huile élevée.').

explication(probleme_lubrification,
    'Une fuite d huile accompagne un bruit de cliquetis.').

explication(probleme_reglage_moteur,
    'La consommation est élevée et le ralenti est instable.').

explication(injecteurs_defectueux,
    'Une fumée noire accompagne une consommation élevée.').

explication(usure_chaine_distribution,
    'Un bruit moteur anormal s accompagne d un cliquetis au niveau des soupapes.').

explication(soupapes_usees,
    'Un bruit de soupapes accompagne une perte de puissance.').

explication(poussoirs_hydrauliques_bruyants,
    'Le haut moteur est bruyant et le ralenti est instable.').

explication(support_moteur_use,
    'Des vibrations anormales accompagnent un bruit moteur.').

explication(usure_arbre_a_cames,
    'Le moteur est bruyant, perd de la puissance et présente des rates d allumage.').

explication(culasse_fissuree,
    'Une fumée blanche, une fuite de liquide et une surchauffe évoquent une culasse fissurée.').

explication(calage_moteur_aleatoire,
    'Le moteur cale au ralenti et présente des rates d allumage.').

explication(pompe_carburant_defectueuse,
    'Le moteur ne démarre pas et une odeur de carburant est perceptible.').

explication(fuite_carburant,
    'Une odeur de carburant accompagne une fuite de carburant visible.').

explication(probleme_consommation,
    'La consommation est élevée et le voyant moteur est allumé.').

explication(probleme_filtre_carburant,
    'Une perte de puissance accompagne un moteur qui broute.').

explication(pompe_carburant_bruyante,
    'La pompe est bruyante et le moteur cale en accélération.').

explication(prise_d_air_carburant,
    'Le démarrage à chaud est difficile et le ralenti est instable.').

explication(injection_encrassee,
    'Un cliquetis d injection, un ralenti riche et des coupures moteur évoquent des injecteurs encrassés.').

explication(circuit_carburant_bouche,
    'Le démarrage à chaud est difficile et le moteur subit des coupures.').

explication(probleme_filtre_air,
    'Une perte de puissance est associée à une fumée noire.').

explication(turbo_defectueux,
    'Un sifflement de turbo accompagne une perte de puissance à l accélération.').

explication(durite_admission_percee,
    'Une durite d admission est endommagée et le ralenti est élevé.').

explication(fuite_admission,
    'Un bruit d admission accompagne un ralenti instable.').

explication(vanne_egr_encrassee,
    'La fumée noire à l accélération s accompagne d à-coups.').

explication(collecteur_admission_encrasse,
    'La perte de puissance à l accélération s accompagne d une fumée noire.').

explication(circuit_suralimentation_perce,
    'Un bruit d admission accompagne une fumée noire à l accélération.').

explication(radiateur_defectueux,
    'Une surchauffe est associée à une fuite de liquide de refroidissement.').

explication(thermostat_defectueux,
    'Une surchauffe accompagne une température instable.').

explication(ventilateur_defectueux,
    'Le moteur surchauffe et le ventilateur ne fonctionne pas.').

explication(pompe_eau_defectueuse,
    'Une surchauffe est associée à un bruit provenant de la pompe a eau.').

explication(fuite_durite_refroidissement,
    'Une fuite de liquide accompagne une baisse du niveau.').

explication(liquide_refroidissement_use,
    'Le liquide est sale et la température devient instable.').

explication(radiateur_chauffage_bouche,
    'Le chauffage est inefficace et la température moteur reste instable.').

explication(bouchon_radiateur_defectueux,
    'De la vapeur s échappe du capot et le niveau de liquide baisse.').

explication(manque_liquide_refroidissement,
    'Le niveau est bas, le moteur surchauffe et de la vapeur apparaît.').

explication(plaquettes_usees,
    'Un bruit de freinage accompagne un freinage faible.').

explication(probleme_maitre_cylindre,
    'La pédale est molle et le freinage est faible.').

explication(fuite_circuit_freinage,
    'La pédale est molle et une perte de liquide de frein est constatée.').

explication(disques_frein_uses,
    'Des vibrations accompagnent un freinage faible.').

explication(etrier_freine_bloque,
    'Le véhicule tire au freinage et un bruit apparaît.').

explication(assistance_freinage_defectueuse,
    'La pédale est dure et le freinage manque d efficacité.').

explication(frein_a_main_mal_regle,
    'Le frein a main est inefficace et le voyant reste allumé.').

explication(disque_de_frein_voile,
    'Des vibrations au freinage accompagnent une trajectoire qui tire.').

explication(cylindre_de_roue_fuyard,
    'Une perte de liquide de frein accompagne un bruit au freinage.').

explication(liquide_frein_charge_d_eau,
    'La pédale est molle et le voyant de frein est allumé.').

explication(embrayage_use,
    'L embrayage glisse et le véhicule perd de la puissance.').

explication(probleme_boite_vitesses,
    'Les changements de vitesse sont difficiles et un cliquetis se fait entendre.').

explication(bruit_boite_vitesses,
    'La boite est bruyante et les passages de vitesse sont difficiles.').

explication(fuite_boite_vitesses,
    'Une fuite d huile de boite accompagne des passages difficiles.').

explication(boite_automatique_patine,
    'La boite automatique patine et les passages sont brutaux.').

explication(cardan_use,
    'Des vibrations et des à-coups apparaissent en accélération.').

explication(butee_embrayage_use,
    'La boite est bruyante et le point de patinage est anormalement haut.').

explication(boite_automatique_defaillante,
    'Le voyant de boite est allumé et les passages sont brutaux.').

explication(amortisseurs_uses,
    'La suspension est bruyante et le véhicule rebondit excessivement.').

explication(amortisseur_fuyard,
    'Un amortisseur fuit et la tenue de route se dégrade.').

explication(ressorts_affaisses,
    'Le véhicule s affaisse et les ressorts sont bruyants.').

explication(rotules_usees,
    'Une rotule est bruyante et la tenue de route est dégradée.').

explication(silent_blocs_uses,
    'Des bruits de suspension accompagnent une tenue de route dégradée.').

explication(usure_pneus_anormale,
    'Les pneus s usent irrégulièrement et le véhicule rebondit.').

explication(barre_stabilisatrice_defectueuse,
    'Des bruits de ressorts et de suspension apparaissent sur les irrégularités.').

explication(bras_de_suspension_use,
    'Une rotule est bruyante et les pneus s usent irrégulièrement.').

explication(cremaillere_de_direction_fuyarde,
    'Une fuite de liquide de direction accompagne un volant dur.').

explication(direction_assistee_defaillante,
    'Le volant est dur et la direction est bruyante.').

explication(rotules_de_direction_usees,
    'Un jeu de direction accompagne une direction floue.').

explication(colonne_de_direction_use,
    'Un jeu de direction accompagne des vibrations dans le volant.').

explication(geometrie_a_regler,
    'Le véhicule tire à droite et les pneus s usent irrégulièrement.').

explication(fuite_echappement,
    'Un bruit d échappement accompagne un sifflement.').

explication(catalyseur_defectueux,
    'Le voyant antipollution est allumé et une odeur d oeuf pourri apparaît.').

explication(sonde_lambda_defectueuse,
    'Le voyant antipollution est allumé et la consommation augmente.').

explication(filtre_a_particules_bouche,
    'Une fumée excessive accompagne une perte de puissance.').

explication(silencieux_perce,
    'Le silencieux est bruyant et semble desserré.').

explication(circuit_depollution_defectueux,
    'Le voyant antipollution est allumé et une fumée grise apparaît.').

explication(echappement_obstrue,
    'Une fumée excessive accompagne un sifflement d échappement.').

explication(recharge_gaz_clim,
    'La climatisation ne refroidit pas et souffle chaud.').

explication(fuite_gaz_climatisation,
    'Une fuite de gaz est constatée et la climatisation ne refroidit plus.').

explication(compresseur_clim_defectueux,
    'Le compresseur est bruyant et la climatisation souffle chaud.').

explication(filtre_habitacle_encrasse,
    'Une odeur dans l habitacle accompagne une buée persistante.').

explication(evaporateur_encrasse,
    'Une odeur d habitacle accompagne un manque de froid.').

explication(capteur_abs_defectueux,
    'Le voyant ABS est allumé et un capteur est signalé défaillant.').

explication(calculateur_airbag_defaillant,
    'Le voyant airbag est allumé et un capteur est signalé défaillant.').

explication(capteur_esp_defectueux,
    'Le voyant ESP est allumé et un capteur est signalé défaillant.').

explication(combine_instrument_defaillant,
    'L écran est défaillant et un capteur est signalé.').

explication(antidemarrage_defaillant,
    'La cle n est pas reconnue et le voyant de défaut clignote.').

explication(radar_aide_conduite_defaillant,
    'Le radar est défaillant et l écran affiche une erreur.').

% ============================================================================
% 7. DONNEES D'AFFICHAGE POUR L'API ET L'INTERFACE
% ----------------------------------------------------------------------------
% Ces faits ne participent pas a l'inference : ils servent a l'affichage des
% libelles et au regroupement des symptomes par systeme dans l'interface.
% ============================================================================

% --- Categories de symptomes ---

symptome_categorie(ne_demarre_pas, electrique).
symptome_categorie(demarrage_lent, electrique).
symptome_categorie(bruit_cliquetis, electrique).
symptome_categorie(voyant_batterie, electrique).
symptome_categorie(batterie_faible, electrique).
symptome_categorie(batterie_normale, electrique).
symptome_categorie(voyant_moteur, electrique).
symptome_categorie(eclairage_faible, electrique).
symptome_categorie(phares_grilles, electrique).
symptome_categorie(consommateur_fantome, electrique).
symptome_categorie(alternateur_bruit, electrique).
symptome_categorie(fusible_grille, electrique).

symptome_categorie(demarrage_difficile, moteur).
symptome_categorie(fumee_noire, moteur).
symptome_categorie(fumee_blanche, moteur).
symptome_categorie(fumee_bleue, moteur).
symptome_categorie(surchauffe, moteur).
symptome_categorie(perte_puissance, moteur).
symptome_categorie(vibrations, moteur).
symptome_categorie(consommation_elevee, moteur).
symptome_categorie(moteur_broute, moteur).
symptome_categorie(ralenti_instable, moteur).
symptome_categorie(fuite_huile, moteur).
symptome_categorie(consommation_huile, moteur).
symptome_categorie(bruit_moteur_anormal, moteur).
symptome_categorie(calage_ralenti, moteur).
symptome_categorie(bruit_soupapes, moteur).
symptome_categorie(rates_allumage, moteur).

symptome_categorie(odeur_carburant, carburant).
symptome_categorie(fuite_carburant, carburant).
symptome_categorie(pompe_carburant_bruyante, carburant).
symptome_categorie(difficulte_demarrage_a_chaud, carburant).
symptome_categorie(coupures_moteur, carburant).
symptome_categorie(moteur_cale_en_acceleration, carburant).
symptome_categorie(cliquetis_injection, carburant).
symptome_categorie(ralenti_riche, carburant).

symptome_categorie(sifflement_turbo, admission).
symptome_categorie(perte_puissance_acceleration, admission).
symptome_categorie(fumee_noire_a_l_acceleration, admission).
symptome_categorie(ralenti_eleve, admission).
symptome_categorie(bruit_admission, admission).
symptome_categorie(durite_admission_endommagee, admission).
symptome_categorie(a_coups_acceleration, admission).

symptome_categorie(fuite_liquide_refroidissement, refroidissement).
symptome_categorie(temperature_instable, refroidissement).
symptome_categorie(ventilateur_ne_fonctionne_pas, refroidissement).
symptome_categorie(bruit_pompe_eau, refroidissement).
symptome_categorie(liquide_refroidissement_sale, refroidissement).
symptome_categorie(chauffage_inefficace, refroidissement).
symptome_categorie(vapeur_capot, refroidissement).
symptome_categorie(niveau_liquide_baisse, refroidissement).

symptome_categorie(freinage_faible, freinage).
symptome_categorie(bruit_freinage, freinage).
symptome_categorie(pedale_molle, freinage).
symptome_categorie(perte_liquide_frein, freinage).
symptome_categorie(vibrations_freinage, freinage).
symptome_categorie(pedale_dure, freinage).
symptome_categorie(frein_a_main_inefficace, freinage).
symptome_categorie(voyant_frein_allume, freinage).
symptome_categorie(voiture_tire_au_freinage, freinage).

symptome_categorie(embrayage_glisse, transmission).
symptome_categorie(difficultes_changement_vitesse, transmission).
symptome_categorie(bruit_boite, transmission).
symptome_categorie(fuite_huile_boite, transmission).
symptome_categorie(passage_vitesse_brutal, transmission).
symptome_categorie(patinage_boite_auto, transmission).
symptome_categorie(voyant_boite, transmission).
symptome_categorie(vibrations_en_acceleration, transmission).
symptome_categorie(point_mort_embrayage_haut, transmission).

symptome_categorie(bruit_suspension, suspension).
symptome_categorie(tenue_route_degradee, suspension).
symptome_categorie(usure_pneus_irreguliere, suspension).
symptome_categorie(amortisseur_fuit, suspension).
symptome_categorie(vehicule_s_affaisse, suspension).
symptome_categorie(rebonds_excessifs, suspension).
symptome_categorie(bruit_ressort, suspension).
symptome_categorie(bruit_rotule, suspension).

symptome_categorie(volant_dur, direction).
symptome_categorie(jeu_direction, direction).
symptome_categorie(tirage_a_droite, direction).
symptome_categorie(bruit_direction, direction).
symptome_categorie(fuite_liquide_direction, direction).
symptome_categorie(volant_qui_vibre, direction).
symptome_categorie(direction_floue, direction).

symptome_categorie(fumee_excessive, echappement).
symptome_categorie(bruit_echappement, echappement).
symptome_categorie(voyant_antipollution, echappement).
symptome_categorie(odeur_oeuf_pourri, echappement).
symptome_categorie(sifflement_echappement, echappement).
symptome_categorie(fumee_grise, echappement).
symptome_categorie(silencieux_desserre, echappement).

symptome_categorie(clim_ne_refroidit_pas, climatisation).
symptome_categorie(odeur_habitacle, climatisation).
symptome_categorie(buee_persistante, climatisation).
symptome_categorie(clim_souffle_chaud, climatisation).
symptome_categorie(bruit_compresseur_clim, climatisation).
symptome_categorie(fuite_gaz_clim, climatisation).

symptome_categorie(voyant_abs, electronique).
symptome_categorie(voyant_airbag, electronique).
symptome_categorie(capteur_defaillant, electronique).
symptome_categorie(ecran_defaillant, electronique).
symptome_categorie(voyant_esp, electronique).
symptome_categorie(radar_defaillant, electronique).
symptome_categorie(cle_non_reconnue, electronique).
symptome_categorie(voyant_defaut_clignotant, electronique).

% --- Libelles des categories ---

libelle_categorie(electrique, 'Électrique').
libelle_categorie(moteur, 'Moteur et allumage').
libelle_categorie(carburant, 'Carburant').
libelle_categorie(admission, 'Admission et turbo').
libelle_categorie(refroidissement, 'Refroidissement').
libelle_categorie(freinage, 'Freinage').
libelle_categorie(transmission, 'Transmission').
libelle_categorie(suspension, 'Suspension').
libelle_categorie(direction, 'Direction').
libelle_categorie(echappement, 'Échappement et dépollution').
libelle_categorie(climatisation, 'Climatisation').
libelle_categorie(electronique, 'Électronique et aides').

% --- Libelles des symptomes ---

libelle_symptome(ne_demarre_pas, 'Le moteur ne démarre pas').
libelle_symptome(demarrage_lent, 'Démarrage lent').
libelle_symptome(bruit_cliquetis, 'Bruit de cliquetis').
libelle_symptome(voyant_batterie, 'Voyant batterie allumé').
libelle_symptome(batterie_faible, 'Batterie faible').
libelle_symptome(batterie_normale, 'Batterie en bon état').
libelle_symptome(voyant_moteur, 'Voyant moteur allumé').
libelle_symptome(eclairage_faible, 'Éclairage faible').
libelle_symptome(phares_grilles, 'Phares ternes ou griffés').
libelle_symptome(consommateur_fantome, 'Batterie qui se vide à l arrêt').
libelle_symptome(alternateur_bruit, 'Bruit provenant de l alternateur').
libelle_symptome(fusible_grille, 'Fusible qui grille').

libelle_symptome(demarrage_difficile, 'Démarrage difficile').
libelle_symptome(fumee_noire, 'Fumée noire').
libelle_symptome(fumee_blanche, 'Fumée blanche').
libelle_symptome(fumee_bleue, 'Fumée bleue').
libelle_symptome(surchauffe, 'Surchauffe moteur').
libelle_symptome(perte_puissance, 'Perte de puissance').
libelle_symptome(vibrations, 'Vibrations').
libelle_symptome(consommation_elevee, 'Consommation élevée').
libelle_symptome(moteur_broute, 'Le moteur broute').
libelle_symptome(ralenti_instable, 'Ralenti instable').
libelle_symptome(fuite_huile, 'Fuite d huile').
libelle_symptome(consommation_huile, 'Consommation d huile').
libelle_symptome(bruit_moteur_anormal, 'Bruit moteur anormal').
libelle_symptome(calage_ralenti, 'Calage au ralenti').
libelle_symptome(bruit_soupapes, 'Cliquetis de soupapes').
libelle_symptome(rates_allumage, 'Ratés d allumage').

libelle_symptome(odeur_carburant, 'Odeur de carburant').
libelle_symptome(fuite_carburant, 'Fuite de carburant').
libelle_symptome(pompe_carburant_bruyante, 'Pompe à carburant bruyante').
libelle_symptome(difficulte_demarrage_a_chaud, 'Démarrage difficile à chaud').
libelle_symptome(coupures_moteur, 'Coupures moteur').
libelle_symptome(moteur_cale_en_acceleration, 'Moteur qui cale en accélération').
libelle_symptome(cliquetis_injection, 'Cliquetis d injection').
libelle_symptome(ralenti_riche, 'Ralenti trop riche').

libelle_symptome(sifflement_turbo, 'Sifflement du turbo').
libelle_symptome(perte_puissance_acceleration, 'Perte de puissance à l accélération').
libelle_symptome(fumee_noire_a_l_acceleration, 'Fumée noire à l accélération').
libelle_symptome(ralenti_eleve, 'Ralenti élevé').
libelle_symptome(bruit_admission, 'Bruit d admission').
libelle_symptome(durite_admission_endommagee, 'Durite d admission endommagée').
libelle_symptome(a_coups_acceleration, 'À-coups à l accélération').

libelle_symptome(fuite_liquide_refroidissement, 'Fuite de liquide de refroidissement').
libelle_symptome(temperature_instable, 'Température instable').
libelle_symptome(ventilateur_ne_fonctionne_pas, 'Ventilateur ne fonctionne pas').
libelle_symptome(bruit_pompe_eau, 'Bruit de pompe à eau').
libelle_symptome(liquide_refroidissement_sale, 'Liquide de refroidissement sale').
libelle_symptome(chauffage_inefficace, 'Chauffage inefficace').
libelle_symptome(vapeur_capot, 'Vapeur qui s échappe du capot').
libelle_symptome(niveau_liquide_baisse, 'Niveau de liquide qui baisse').

libelle_symptome(freinage_faible, 'Freinage faible').
libelle_symptome(bruit_freinage, 'Bruit au freinage').
libelle_symptome(pedale_molle, 'Pédale de frein molle').
libelle_symptome(perte_liquide_frein, 'Perte de liquide de frein').
libelle_symptome(vibrations_freinage, 'Vibrations au freinage').
libelle_symptome(pedale_dure, 'Pédale de frein dure').
libelle_symptome(frein_a_main_inefficace, 'Frein à main inefficace').
libelle_symptome(voyant_frein_allume, 'Voyant de frein allumé').
libelle_symptome(voiture_tire_au_freinage, 'Le véhicule tire au freinage').

libelle_symptome(embrayage_glisse, 'Embrayage qui glisse').
libelle_symptome(difficultes_changement_vitesse, 'Changements de vitesse difficiles').
libelle_symptome(bruit_boite, 'Bruit de boîte de vitesses').
libelle_symptome(fuite_huile_boite, 'Fuite d huile de boîte').
libelle_symptome(passage_vitesse_brutal, 'Passages de vitesse brutaux').
libelle_symptome(patinage_boite_auto, 'Boîte automatique qui patine').
libelle_symptome(voyant_boite, 'Voyant de boîte allumé').
libelle_symptome(vibrations_en_acceleration, 'Vibrations en accélération').
libelle_symptome(point_mort_embrayage_haut, 'Point de patinage très haut').

libelle_symptome(bruit_suspension, 'Bruit de suspension').
libelle_symptome(tenue_route_degradee, 'Tenue de route dégradée').
libelle_symptome(usure_pneus_irreguliere, 'Usure irrégulière des pneus').
libelle_symptome(amortisseur_fuit, 'Amortisseur qui fuit').
libelle_symptome(vehicule_s_affaisse, 'Véhicule affaissé d un côté').
libelle_symptome(rebonds_excessifs, 'Rebonds excessifs').
libelle_symptome(bruit_ressort, 'Bruit de ressorts').
libelle_symptome(bruit_rotule, 'Bruit de rotule').

libelle_symptome(volant_dur, 'Volant dur').
libelle_symptome(jeu_direction, 'Jeu dans la direction').
libelle_symptome(tirage_a_droite, 'Le véhicule tire à droite').
libelle_symptome(bruit_direction, 'Bruit de direction').
libelle_symptome(fuite_liquide_direction, 'Fuite de liquide de direction').
libelle_symptome(volant_qui_vibre, 'Volant qui vibre').
libelle_symptome(direction_floue, 'Direction floue').

libelle_symptome(fumee_excessive, 'Fumée excessive').
libelle_symptome(bruit_echappement, 'Bruit d échappement').
libelle_symptome(voyant_antipollution, 'Voyant antipollution allumé').
libelle_symptome(odeur_oeuf_pourri, 'Odeur d oeuf pourri').
libelle_symptome(sifflement_echappement, 'Sifflement à l échappement').
libelle_symptome(fumee_grise, 'Fumée grise').
libelle_symptome(silencieux_desserre, 'Silencieux desserré').

libelle_symptome(clim_ne_refroidit_pas, 'Climatisation qui ne refroidit pas').
libelle_symptome(odeur_habitacle, 'Odeur dans l habitacle').
libelle_symptome(buee_persistante, 'Buée persistante').
libelle_symptome(clim_souffle_chaud, 'Climatisation qui souffle chaud').
libelle_symptome(bruit_compresseur_clim, 'Bruit du compresseur de climatisation').
libelle_symptome(fuite_gaz_clim, 'Fuite de gaz de climatisation').

libelle_symptome(voyant_abs, 'Voyant ABS allumé').
libelle_symptome(voyant_airbag, 'Voyant airbag allumé').
libelle_symptome(capteur_defaillant, 'Capteur défaillant').
libelle_symptome(ecran_defaillant, 'Écran ou affichage défaillant').
libelle_symptome(voyant_esp, 'Voyant ESP allumé').
libelle_symptome(radar_defaillant, 'Radar d aide à la conduite défaillant').
libelle_symptome(cle_non_reconnue, 'Clé non reconnue').
libelle_symptome(voyant_defaut_clignotant, 'Voyant de défaut clignotant').

% --- Libelles des pannes ---

libelle_panne(batterie_dechargee, 'Batterie déchargée').
libelle_panne(batterie_faible, 'Batterie faible').
libelle_panne(alternateur_defectueux, 'Alternateur défectueux').
libelle_panne(demarreur_defectueux, 'Démarreur défectueux').
libelle_panne(probleme_connexion_batterie, 'Connexions de batterie défectueuses').
libelle_panne(eclairage_deficient, 'Circuit d éclairage déficient').
libelle_panne(phares_grilles, 'Phares ternes ou griffés').
libelle_panne(consommateur_fantome, 'Consommateur fantôme').
libelle_panne(alternateur_bruyant, 'Alternateur bruyant').
libelle_panne(circuit_fusible_defectueux, 'Circuit de fusible défectueux').

libelle_panne(bougies_defectueuses, 'Bougies défectueuses').
libelle_panne(probleme_allumage, 'Système d allumage défectueux').
libelle_panne(bobine_allumage_defectueuse, 'Bobine d allumage défectueuse').
libelle_panne(probleme_joint_culasse, 'Joint de culasse défectueux').
libelle_panne(usure_segments_moteur, 'Usure des segments moteur').
libelle_panne(probleme_lubrification, 'Problème de lubrification').
libelle_panne(probleme_reglage_moteur, 'Réglage moteur incorrect').
libelle_panne(injecteurs_defectueux, 'Injecteurs défectueux').
libelle_panne(usure_chaine_distribution, 'Chaîne de distribution usée').
libelle_panne(soupapes_usees, 'Soupapes usées').
libelle_panne(poussoirs_hydrauliques_bruyants, 'Poussoirs hydrauliques bruyants').
libelle_panne(support_moteur_use, 'Support moteur usé').
libelle_panne(usure_arbre_a_cames, 'Arbre à cames usé').
libelle_panne(culasse_fissuree, 'Culasse fissurée').
libelle_panne(calage_moteur_aleatoire, 'Calages moteur aléatoires').

libelle_panne(pompe_carburant_defectueuse, 'Pompe à carburant défectueuse').
libelle_panne(fuite_carburant, 'Fuite de carburant').
libelle_panne(probleme_consommation, 'Consommation excessive').
libelle_panne(probleme_filtre_carburant, 'Filtre à carburant obstrué').
libelle_panne(pompe_carburant_bruyante, 'Pompe à carburant bruyante').
libelle_panne(prise_d_air_carburant, 'Prise d air dans le circuit carburant').
libelle_panne(injection_encrassee, 'Circuit d injection encrassé').
libelle_panne(circuit_carburant_bouche, 'Circuit de carburant bouché').

libelle_panne(probleme_filtre_air, 'Filtre à air obstrué').
libelle_panne(turbo_defectueux, 'Turbocompresseur défectueux').
libelle_panne(durite_admission_percee, 'Durite d admission percée').
libelle_panne(fuite_admission, 'Fuite d admission d air').
libelle_panne(vanne_egr_encrassee, 'Vanne EGR encrassée').
libelle_panne(collecteur_admission_encrasse, 'Collecteur d admission encrassé').
libelle_panne(circuit_suralimentation_perce, 'Circuit de suralimentation percé').

libelle_panne(radiateur_defectueux, 'Radiateur défectueux').
libelle_panne(thermostat_defectueux, 'Thermostat défectueux').
libelle_panne(ventilateur_defectueux, 'Ventilateur défectueux').
libelle_panne(pompe_eau_defectueuse, 'Pompe à eau défectueuse').
libelle_panne(fuite_durite_refroidissement, 'Durite de refroidissement fuyarde').
libelle_panne(liquide_refroidissement_use, 'Liquide de refroidissement usé').
libelle_panne(radiateur_chauffage_bouche, 'Radiateur de chauffage bouché').
libelle_panne(bouchon_radiateur_defectueux, 'Bouchon de radiateur défectueux').
libelle_panne(manque_liquide_refroidissement, 'Manque de liquide de refroidissement').

libelle_panne(plaquettes_usees, 'Plaquettes de frein usées').
libelle_panne(probleme_maitre_cylindre, 'Maître-cylindre défectueux').
libelle_panne(fuite_circuit_freinage, 'Fuite du circuit de freinage').
libelle_panne(disques_frein_uses, 'Disques de frein usés').
libelle_panne(etrier_freine_bloque, 'Étrier de frein bloqué').
libelle_panne(assistance_freinage_defectueuse, 'Assistance de freinage défectueuse').
libelle_panne(frein_a_main_mal_regle, 'Frein à main mal réglé').
libelle_panne(disque_de_frein_voile, 'Disque de frein voilé').
libelle_panne(cylindre_de_roue_fuyard, 'Cylindre de roue fuyard').
libelle_panne(liquide_frein_charge_d_eau, 'Liquide de frein chargé d eau').

libelle_panne(embrayage_use, 'Embrayage usé').
libelle_panne(probleme_boite_vitesses, 'Boîte de vitesses défectueuse').
libelle_panne(bruit_boite_vitesses, 'Boîte de vitesses bruyante').
libelle_panne(fuite_boite_vitesses, 'Fuite d huile de boîte').
libelle_panne(boite_automatique_patine, 'Boîte automatique qui patine').
libelle_panne(cardan_use, 'Cardan usé').
libelle_panne(butee_embrayage_use, 'Butée d embrayage usée').
libelle_panne(boite_automatique_defaillante, 'Boîte automatique défaillante').

libelle_panne(amortisseurs_uses, 'Amortisseurs usés').
libelle_panne(amortisseur_fuyard, 'Amortisseur fuyard').
libelle_panne(ressorts_affaisses, 'Ressorts affaissés').
libelle_panne(rotules_usees, 'Rotules de suspension usées').
libelle_panne(silent_blocs_uses, 'Silent blocs usés').
libelle_panne(usure_pneus_anormale, 'Usure anormale des pneus').
libelle_panne(barre_stabilisatrice_defectueuse, 'Barre stabilisatrice défectueuse').
libelle_panne(bras_de_suspension_use, 'Bras de suspension usé').

libelle_panne(cremaillere_de_direction_fuyarde, 'Crémaillère de direction fuyarde').
libelle_panne(direction_assistee_defaillante, 'Direction assistée défaillante').
libelle_panne(rotules_de_direction_usees, 'Rotules de direction usées').
libelle_panne(colonne_de_direction_use, 'Colonne de direction usée').
libelle_panne(geometrie_a_regler, 'Géométrie à régler').

libelle_panne(fuite_echappement, 'Fuite d échappement').
libelle_panne(catalyseur_defectueux, 'Catalyseur défectueux').
libelle_panne(sonde_lambda_defectueuse, 'Sonde lambda défectueuse').
libelle_panne(filtre_a_particules_bouche, 'Filtre à particules bouché').
libelle_panne(silencieux_perce, 'Silencieux percé').
libelle_panne(circuit_depollution_defectueux, 'Circuit de dépollution défectueux').
libelle_panne(echappement_obstrue, 'Échappement obstrué').

libelle_panne(recharge_gaz_clim, 'Recharge de gaz de climatisation').
libelle_panne(fuite_gaz_climatisation, 'Fuite de gaz de climatisation').
libelle_panne(compresseur_clim_defectueux, 'Compresseur de climatisation défectueux').
libelle_panne(filtre_habitacle_encrasse, 'Filtre d habitacle encrassé').
libelle_panne(evaporateur_encrasse, 'Évaporateur encrassé').

libelle_panne(capteur_abs_defectueux, 'Capteur ABS défectueux').
libelle_panne(calculateur_airbag_defaillant, 'Calculateur airbag défaillant').
libelle_panne(capteur_esp_defectueux, 'Capteur ESP défectueux').
libelle_panne(combine_instrument_defaillant, 'Combiné d instruments défaillant').
libelle_panne(antidemarrage_defaillant, 'Antidémarrage défaillant').
libelle_panne(radar_aide_conduite_defaillant, 'Radar d aide à la conduite défaillant').

% ============================================================================
% 8. FICHES DESCRIPTIVES ENRICHIES
% ----------------------------------------------------------------------------
% Predicats independants de l'inference : moteur.pl les expose via fiche_panne/3.
% ============================================================================

% --- Electrique ---

categorie_panne(batterie_dechargee, electrique).
composant_panne(batterie_dechargee, batterie).
controle(batterie_dechargee, 'Mesurer la tension de repos et la chute de tension au demarrage.').
prevention(batterie_dechargee, 'Controler la batterie et les bornes a chaque entretien.').
piece(batterie_dechargee, 'Batterie 12 V').
cout(batterie_dechargee, '80-180 EUR').  duree(batterie_dechargee, '30 min').
panne_associee(batterie_dechargee, batterie_faible).

categorie_panne(batterie_faible, electrique).
composant_panne(batterie_faible, batterie).
controle(batterie_faible, 'Test de charge sous contrainte et controle des connexions.').
prevention(batterie_faible, 'Eviter les courts trajets repetes et les consommateurs inutiles.').
piece(batterie_faible, 'Batterie 12 V').
cout(batterie_faible, '90-190 EUR').  duree(batterie_faible, '30 min').
panne_associee(batterie_faible, alternateur_defectueux).

categorie_panne(alternateur_defectueux, electrique).
composant_panne(alternateur_defectueux, alternateur).
controle(alternateur_defectueux, 'Mesurer la tension de charge moteur tournant.').
prevention(alternateur_defectueux, 'Controler la courroie et la tension de charge.').
piece(alternateur_defectueux, 'Alternateur').
cout(alternateur_defectueux, '250-600 EUR').  duree(alternateur_defectueux, '1 h 30').
panne_associee(alternateur_defectueux, batterie_dechargee).

categorie_panne(demarreur_defectueux, electrique).
composant_panne(demarreur_defectueux, demarreur).
controle(demarreur_defectueux, 'Tester le courant de demarrage et le relais.').
prevention(demarreur_defectueux, 'Ne pas maintenir le demarreur en action inutilement.').
piece(demarreur_defectueux, 'Demarreur').
cout(demarreur_defectueux, '200-450 EUR').  duree(demarreur_defectueux, '1 h 30').
panne_associee(demarreur_defectueux, probleme_connexion_batterie).

categorie_panne(probleme_connexion_batterie, electrique).
composant_panne(probleme_connexion_batterie, faisceau_electrique).
composant_panne(probleme_connexion_batterie, batterie).
controle(probleme_connexion_batterie, 'Mesurer la chute de tension entre la borne et le demarreur.').
prevention(probleme_connexion_batterie, 'Nettoyer les bornes et les proteger de la corrosion.').
piece(probleme_connexion_batterie, 'Borne et cable de masse').
cout(probleme_connexion_batterie, '20-80 EUR').  duree(probleme_connexion_batterie, '30 min').
panne_associee(probleme_connexion_batterie, demarreur_defectueux).

categorie_panne(eclairage_deficient, electrique).
composant_panne(eclairage_deficient, alternateur).
composant_panne(eclairage_deficient, phare).
controle(eclairage_deficient, 'Verifier la tension aux ampoules et l etat du circuit.').
prevention(eclairage_deficient, 'Remplacer les ampoules par paire.').
piece(eclairage_deficient, 'Ampoules et relais').
cout(eclairage_deficient, '15-70 EUR').  duree(eclairage_deficient, '30 min').
panne_associee(eclairage_deficient, alternateur_defectueux).

categorie_panne(phares_grilles, electrique).
composant_panne(phares_grilles, phare).
controle(phares_grilles, 'Controler la transparence des optiques et le reglage des feux.').
prevention(phares_grilles, 'Polir les optiques et eviter les produits abrasifs.').
piece(phares_grilles, 'Optique de phare').
cout(phares_grilles, '60-250 EUR').  duree(phares_grilles, '1 h').
panne_associee(phares_grilles, eclairage_deficient).

categorie_panne(consommateur_fantome, electrique).
composant_panne(consommateur_fantome, faisceau_electrique).
composant_panne(consommateur_fantome, batterie).
controle(consommateur_fantome, 'Mesurer le courant de repos puis isoler le circuit en defaut.').
prevention(consommateur_fantome, 'Couper les accessoires avant l arret du moteur.').
piece(consommateur_fantome, 'Relais ou module fautif').
cout(consommateur_fantome, '40-150 EUR').  duree(consommateur_fantome, '1 h 30').
panne_associee(consommateur_fantome, batterie_faible).

categorie_panne(alternateur_bruyant, electrique).
composant_panne(alternateur_bruyant, alternateur).
controle(alternateur_bruyant, 'Controler les roulements et l alignement de la courroie.').
prevention(alternateur_bruyant, 'Remplacer la courroie aux intervalles prevus.').
piece(alternateur_bruyant, 'Roulement et courroie').
cout(alternateur_bruyant, '80-300 EUR').  duree(alternateur_bruyant, '1 h').
panne_associee(alternateur_bruyant, alternateur_defectueux).

categorie_panne(circuit_fusible_defectueux, electrique).
composant_panne(circuit_fusible_defectueux, fusible).
composant_panne(circuit_fusible_defectueux, faisceau_electrique).
controle(circuit_fusible_defectueux, 'Rechercher le court-circuit puis tester le circuit protege.').
prevention(circuit_fusible_defectueux, 'Ne pas surcharger les circuits ni changer le calibre des fusibles.').
piece(circuit_fusible_defectueux, 'Fusible et porte-fusible').
cout(circuit_fusible_defectueux, '10-60 EUR').  duree(circuit_fusible_defectueux, '30 min').
panne_associee(circuit_fusible_defectueux, eclairage_deficient).

% --- Moteur et allumage ---

categorie_panne(bougies_defectueuses, moteur).
composant_panne(bougies_defectueuses, bougies).
controle(bougies_defectueuses, 'Demonter et examiner les bougies, mesurer l ecartement.').
prevention(bougies_defectueuses, 'Remplacer les bougies selon le kilometrage preconise.').
piece(bougies_defectueuses, 'Jeu de bougies').
cout(bougies_defectueuses, '40-120 EUR').  duree(bougies_defectueuses, '45 min').
panne_associee(bougies_defectueuses, probleme_allumage).

categorie_panne(probleme_allumage, moteur).
composant_panne(probleme_allumage, bobine_allumage).
composant_panne(probleme_allumage, bougies).
controle(probleme_allumage, 'Controler l avance et la qualite de l etincelle.').
prevention(probleme_allumage, 'Entretenir le circuit d allumage a chaque revision.').
piece(probleme_allumage, 'Kit d allumage').
cout(probleme_allumage, '80-250 EUR').  duree(probleme_allumage, '1 h').
panne_associee(probleme_allumage, bobine_allumage_defectueuse).

categorie_panne(bobine_allumage_defectueuse, moteur).
composant_panne(bobine_allumage_defectueuse, bobine_allumage).
controle(bobine_allumage_defectueuse, 'Tester la resistance et la commande des bobines.').
prevention(bobine_allumage_defectueuse, 'Eviter les projections d eau sur le circuit d allumage.').
piece(bobine_allumage_defectueuse, 'Bobine d allumage').
cout(bobine_allumage_defectueuse, '60-200 EUR').  duree(bobine_allumage_defectueuse, '45 min').
panne_associee(bobine_allumage_defectueuse, probleme_allumage).

categorie_panne(probleme_joint_culasse, moteur).
composant_panne(probleme_joint_culasse, joint_culasse).
composant_panne(probleme_joint_culasse, culasse).
controle(probleme_joint_culasse, 'Test de compression et analyse des gaz dans le liquide.').
prevention(probleme_joint_culasse, 'Surveiller la temperature et le niveau de liquide.').
piece(probleme_joint_culasse, 'Joint de culasse').
cout(probleme_joint_culasse, '800-2000 EUR').  duree(probleme_joint_culasse, '8 h').
panne_associee(probleme_joint_culasse, culasse_fissuree).

categorie_panne(usure_segments_moteur, moteur).
composant_panne(usure_segments_moteur, segments).
composant_panne(usure_segments_moteur, moteur).
controle(usure_segments_moteur, 'Mesurer la compression et la consommation d huile.').
prevention(usure_segments_moteur, 'Respecter les vidanges et eviter les hauts regimes a froid.').
piece(usure_segments_moteur, 'Segments et joints').
cout(usure_segments_moteur, '1200-3000 EUR').  duree(usure_segments_moteur, '12 h').
panne_associee(usure_segments_moteur, usure_arbre_a_cames).

categorie_panne(probleme_lubrification, moteur).
composant_panne(probleme_lubrification, moteur).
controle(probleme_lubrification, 'Mesurer la pression d huile et rechercher les fuites.').
prevention(probleme_lubrification, 'Controler le niveau et remplacer le filtre a huile.').
piece(probleme_lubrification, 'Filtre a huile et joint').
cout(probleme_lubrification, '60-200 EUR').  duree(probleme_lubrification, '45 min').
panne_associee(probleme_lubrification, usure_segments_moteur).

categorie_panne(probleme_reglage_moteur, moteur).
composant_panne(probleme_reglage_moteur, calculateur).
composant_panne(probleme_reglage_moteur, moteur).
controle(probleme_reglage_moteur, 'Lire les valeurs en temps reel et controler les reglages.').
prevention(probleme_reglage_moteur, 'Faire les revisions et utiliser le carburant preconise.').
piece(probleme_reglage_moteur, 'Aucune piece').
cout(probleme_reglage_moteur, '60-150 EUR').  duree(probleme_reglage_moteur, '1 h').
panne_associee(probleme_reglage_moteur, calage_moteur_aleatoire).

categorie_panne(injecteurs_defectueux, moteur).
composant_panne(injecteurs_defectueux, injecteurs).
controle(injecteurs_defectueux, 'Tester le debit et la pulverisation des injecteurs.').
prevention(injecteurs_defectueux, 'Remplacer le filtre a carburant regulierement.').
piece(injecteurs_defectueux, 'Injecteurs').
cout(injecteurs_defectueux, '400-1200 EUR').  duree(injecteurs_defectueux, '4 h').
panne_associee(injecteurs_defectueux, injection_encrassee).

categorie_panne(usure_chaine_distribution, moteur).
composant_panne(usure_chaine_distribution, chaine_distribution).
controle(usure_chaine_distribution, 'Controler le tendeur et le calage de la distribution.').
prevention(usure_chaine_distribution, 'Remplacer le kit distribution selon le preconise.').
piece(usure_chaine_distribution, 'Kit de distribution').
cout(usure_chaine_distribution, '500-1000 EUR').  duree(usure_chaine_distribution, '6 h').
panne_associee(usure_chaine_distribution, usure_arbre_a_cames).

categorie_panne(soupapes_usees, moteur).
composant_panne(soupapes_usees, soupapes).
composant_panne(soupapes_usees, culasse).
controle(soupapes_usees, 'Test d étanchéité et examen des sieges de soupapes.').
prevention(soupapes_usees, 'Respecter le jeu aux soupapes et les vidanges.').
piece(soupapes_usees, 'Soupapes et joints').
cout(soupapes_usees, '700-1800 EUR').  duree(soupapes_usees, '10 h').
panne_associee(soupapes_usees, usure_chaine_distribution).

categorie_panne(poussoirs_hydrauliques_bruyants, moteur).
composant_panne(poussoirs_hydrauliques_bruyants, poussoirs_hydrauliques).
controle(poussoirs_hydrauliques_bruyants, 'Ecouter le haut moteur et controler la pression d huile.').
prevention(poussoirs_hydrauliques_bruyants, 'Utiliser l huile preconisee et la remplacer a temps.').
piece(poussoirs_hydrauliques_bruyants, 'Poussoirs hydrauliques').
cout(poussoirs_hydrauliques_bruyants, '300-800 EUR').  duree(poussoirs_hydrauliques_bruyants, '3 h').
panne_associee(poussoirs_hydrauliques_bruyants, probleme_lubrification).

categorie_panne(support_moteur_use, moteur).
composant_panne(support_moteur_use, support_moteur).
controle(support_moteur_use, 'Controler le jeu du support et les vibrations au ralenti.').
prevention(support_moteur_use, 'Eviter les demarrages brutaux et les surcharges.').
piece(support_moteur_use, 'Support moteur').
cout(support_moteur_use, '100-300 EUR').  duree(support_moteur_use, '2 h').
panne_associee(support_moteur_use, probleme_reglage_moteur).

categorie_panne(usure_arbre_a_cames, moteur).
composant_panne(usure_arbre_a_cames, arbre_a_cames).
controle(usure_arbre_a_cames, 'Mesurer les cames et le jeu aux poussoirs.').
prevention(usure_arbre_a_cames, 'Entretien regulier et huile adaptee.').
piece(usure_arbre_a_cames, 'Arbre a cames').
cout(usure_arbre_a_cames, '600-1500 EUR').  duree(usure_arbre_a_cames, '8 h').
panne_associee(usure_arbre_a_cames, soupapes_usees).

categorie_panne(culasse_fissuree, moteur).
composant_panne(culasse_fissuree, culasse).
controle(culasse_fissuree, 'Epreuve d étanchéité de la culasse.').
prevention(culasse_fissuree, 'Ne jamais rouler en surchauffe.').
piece(culasse_fissuree, 'Culasse').
cout(culasse_fissuree, '1200-2500 EUR').  duree(culasse_fissuree, '10 h').
panne_associee(culasse_fissuree, probleme_joint_culasse).

categorie_panne(calage_moteur_aleatoire, moteur).
composant_panne(calage_moteur_aleatoire, calculateur).
composant_panne(calage_moteur_aleatoire, capteur).
controle(calage_moteur_aleatoire, 'Lire les defauts intermittents et controler les capteurs.').
prevention(calage_moteur_aleatoire, 'Controler le circuit d allumage et la qualite du carburant.').
piece(calage_moteur_aleatoire, 'Capteur ou relais').
cout(calage_moteur_aleatoire, '80-300 EUR').  duree(calage_moteur_aleatoire, '1 h 30').
panne_associee(calage_moteur_aleatoire, probleme_allumage).

% --- Carburant ---

categorie_panne(pompe_carburant_defectueuse, carburant).
composant_panne(pompe_carburant_defectueuse, pompe_carburant).
controle(pompe_carburant_defectueuse, 'Mesurer la pression et le debit de carburant.').
prevention(pompe_carburant_defectueuse, 'Changer le filtre a carburant regulierement.').
piece(pompe_carburant_defectueuse, 'Pompe a carburant').
cout(pompe_carburant_defectueuse, '200-500 EUR').  duree(pompe_carburant_defectueuse, '2 h').
panne_associee(pompe_carburant_defectueuse, circuit_carburant_bouche).

categorie_panne(fuite_carburant, carburant).
composant_panne(fuite_carburant, reservoir).
controle(fuite_carburant, 'Mettre le circuit sous pression et localiser la fuite.').
prevention(fuite_carburant, 'Controler les durites et les raccords.').
piece(fuite_carburant, 'Durite et raccords').
cout(fuite_carburant, '40-200 EUR').  duree(fuite_carburant, '1 h').
panne_associee(fuite_carburant, prise_d_air_carburant).

categorie_panne(probleme_consommation, carburant).
composant_panne(probleme_consommation, injecteurs).
composant_panne(probleme_consommation, calculateur).
controle(probleme_consommation, 'Lire les corrections de richesse et verifier la pression.').
prevention(probleme_consommation, 'Entretenir le filtre a air et le filtre a carburant.').
piece(probleme_consommation, 'Filtre a air').
cout(probleme_consommation, '30-120 EUR').  duree(probleme_consommation, '45 min').
panne_associee(probleme_consommation, sonde_lambda_defectueuse).

categorie_panne(probleme_filtre_carburant, carburant).
composant_panne(probleme_filtre_carburant, filtre_carburant).
controle(probleme_filtre_carburant, 'Mesurer la pression avant et apres le filtre.').
prevention(probleme_filtre_carburant, 'Remplacer le filtre selon le kilometrage.').
piece(probleme_filtre_carburant, 'Filtre a carburant').
cout(probleme_filtre_carburant, '30-90 EUR').  duree(probleme_filtre_carburant, '45 min').
panne_associee(probleme_filtre_carburant, circuit_carburant_bouche).

categorie_panne(pompe_carburant_bruyante, carburant).
composant_panne(pompe_carburant_bruyante, pompe_carburant).
controle(pompe_carburant_bruyante, 'Ecouter la pompe et mesurer le debit.').
prevention(pompe_carburant_bruyante, 'Eviter de rouler avec un reservoir presque vide.').
piece(pompe_carburant_bruyante, 'Pompe a carburant').
cout(pompe_carburant_bruyante, '200-500 EUR').  duree(pompe_carburant_bruyante, '2 h').
panne_associee(pompe_carburant_bruyante, injection_encrassee).

categorie_panne(prise_d_air_carburant, carburant).
composant_panne(prise_d_air_carburant, durite_admission).
controle(prise_d_air_carburant, 'Controler les raccords et le serrage des colliers.').
prevention(prise_d_air_carburant, 'Remplacer les durites fissurees.').
piece(prise_d_air_carburant, 'Durite et colliers').
cout(prise_d_air_carburant, '30-120 EUR').  duree(prise_d_air_carburant, '1 h').
panne_associee(prise_d_air_carburant, circuit_carburant_bouche).

categorie_panne(injection_encrassee, carburant).
composant_panne(injection_encrassee, injecteurs).
controle(injection_encrassee, 'Nettoyage aux ultrasons et test de debit.').
prevention(injection_encrassee, 'Utiliser un additif adapte et un carburant de qualite.').
piece(injection_encrassee, 'Joint d injecteur').
cout(injection_encrassee, '120-400 EUR').  duree(injection_encrassee, '2 h 30').
panne_associee(injection_encrassee, injecteurs_defectueux).

categorie_panne(circuit_carburant_bouche, carburant).
composant_panne(circuit_carburant_bouche, filtre_carburant).
composant_panne(circuit_carburant_bouche, reservoir).
controle(circuit_carburant_bouche, 'Mesurer le debit et souffler le circuit.').
prevention(circuit_carburant_bouche, 'Ne pas rouler avec un reservoir tres bas.').
piece(circuit_carburant_bouche, 'Filtre a carburant').
cout(circuit_carburant_bouche, '40-150 EUR').  duree(circuit_carburant_bouche, '1 h 30').
panne_associee(circuit_carburant_bouche, pompe_carburant_defectueuse).

% --- Admission et turbo ---

categorie_panne(probleme_filtre_air, admission).
composant_panne(probleme_filtre_air, filtre_air).
controle(probleme_filtre_air, 'Inspecter le filtre et mesurer la perte de charge.').
prevention(probleme_filtre_air, 'Remplacer le filtre a air a chaque entretien.').
piece(probleme_filtre_air, 'Filtre a air').
cout(probleme_filtre_air, '20-60 EUR').  duree(probleme_filtre_air, '20 min').
panne_associee(probleme_filtre_air, collecteur_admission_encrasse).

categorie_panne(turbo_defectueux, admission).
composant_panne(turbo_defectueux, turbo).
controle(turbo_defectueux, 'Mesurer la pression de suralimentation et le jeu d axe.').
prevention(turbo_defectueux, 'Vidanger regulierement et laisser refroidir le turbo.').
piece(turbo_defectueux, 'Turbocompresseur').
cout(turbo_defectueux, '800-2000 EUR').  duree(turbo_defectueux, '6 h').
panne_associee(turbo_defectueux, circuit_suralimentation_perce).

categorie_panne(durite_admission_percee, admission).
composant_panne(durite_admission_percee, durite_admission).
controle(durite_admission_percee, 'Controler l étanchéité du circuit d admission.').
prevention(durite_admission_percee, 'Remplacer les durites fissurees sans attendre.').
piece(durite_admission_percee, 'Durite d admission').
cout(durite_admission_percee, '40-150 EUR').  duree(durite_admission_percee, '45 min').
panne_associee(durite_admission_percee, fuite_admission).

categorie_panne(fuite_admission, admission).
composant_panne(fuite_admission, collecteur_admission).
composant_panne(fuite_admission, durite_admission).
controle(fuite_admission, 'Test de fumee pour localiser la prise d air.').
prevention(fuite_admission, 'Controler les joints d admission.').
piece(fuite_admission, 'Joint d admission').
cout(fuite_admission, '30-130 EUR').  duree(fuite_admission, '1 h').
panne_associee(fuite_admission, durite_admission_percee).

categorie_panne(vanne_egr_encrassee, admission).
composant_panne(vanne_egr_encrassee, vanne_egr).
controle(vanne_egr_encrassee, 'Controler l ouverture de la vanne et son encrassement.').
prevention(vanne_egr_encrassee, 'Rouler a regime soutenu regulierement.').
piece(vanne_egr_encrassee, 'Vanne EGR').
cout(vanne_egr_encrassee, '150-450 EUR').  duree(vanne_egr_encrassee, '2 h').
panne_associee(vanne_egr_encrassee, collecteur_admission_encrasse).

categorie_panne(collecteur_admission_encrasse, admission).
composant_panne(collecteur_admission_encrasse, collecteur_admission).
controle(collecteur_admission_encrasse, 'Inspecter le collecteur et mesurer le debit d air.').
prevention(collecteur_admission_encrasse, 'Entretenir le filtre a air et la vanne EGR.').
piece(collecteur_admission_encrasse, 'Joint de collecteur').
cout(collecteur_admission_encrasse, '80-250 EUR').  duree(collecteur_admission_encrasse, '3 h').
panne_associee(collecteur_admission_encrasse, vanne_egr_encrassee).

categorie_panne(circuit_suralimentation_perce, admission).
composant_panne(circuit_suralimentation_perce, turbo).
composant_panne(circuit_suralimentation_perce, durite_admission).
controle(circuit_suralimentation_perce, 'Test d étanchéité sous pression du circuit.').
prevention(circuit_suralimentation_perce, 'Controler les colliers et les durites.').
piece(circuit_suralimentation_perce, 'Durite et colliers').
cout(circuit_suralimentation_perce, '40-180 EUR').  duree(circuit_suralimentation_perce, '1 h').
panne_associee(circuit_suralimentation_perce, turbo_defectueux).

% --- Refroidissement ---

categorie_panne(radiateur_defectueux, refroidissement).
composant_panne(radiateur_defectueux, radiateur).
controle(radiateur_defectueux, 'Test de mise en pression et inspection des ailettes.').
prevention(radiateur_defectueux, 'Remplacer le liquide aux intervalles prevus.').
piece(radiateur_defectueux, 'Radiateur').
cout(radiateur_defectueux, '200-600 EUR').  duree(radiateur_defectueux, '3 h').
panne_associee(radiateur_defectueux, fuite_durite_refroidissement).

categorie_panne(thermostat_defectueux, refroidissement).
composant_panne(thermostat_defectueux, thermostat).
controle(thermostat_defectueux, 'Controler l ouverture du thermostat a chaud.').
prevention(thermostat_defectueux, 'Remplacer le liquide et le thermostat ensemble si besoin.').
piece(thermostat_defectueux, 'Thermostat').
cout(thermostat_defectueux, '60-200 EUR').  duree(thermostat_defectueux, '1 h 30').
panne_associee(thermostat_defectueux, liquide_refroidissement_use).

categorie_panne(ventilateur_defectueux, refroidissement).
composant_panne(ventilateur_defectueux, ventilateur).
controle(ventilateur_defectueux, 'Tester le motoventilateur et son relais.').
prevention(ventilateur_defectueux, 'Controler le fonctionnement du ventilateur en ete.').
piece(ventilateur_defectueux, 'Motoventilateur').
cout(ventilateur_defectueux, '150-400 EUR').  duree(ventilateur_defectueux, '1 h 30').
panne_associee(ventilateur_defectueux, thermostat_defectueux).

categorie_panne(pompe_eau_defectueuse, refroidissement).
composant_panne(pompe_eau_defectueuse, pompe_eau).
controle(pompe_eau_defectueuse, 'Controler le jeu, la fuite et la courroie de pompe.').
prevention(pompe_eau_defectueuse, 'Remplacer la pompe avec la distribution.').
piece(pompe_eau_defectueuse, 'Pompe a eau').
cout(pompe_eau_defectueuse, '150-400 EUR').  duree(pompe_eau_defectueuse, '3 h').
panne_associee(pompe_eau_defectueuse, fuite_durite_refroidissement).

categorie_panne(fuite_durite_refroidissement, refroidissement).
composant_panne(fuite_durite_refroidissement, durite_refroidissement).
controle(fuite_durite_refroidissement, 'Test de pression du circuit de refroidissement.').
prevention(fuite_durite_refroidissement, 'Controler les durites et les colliers.').
piece(fuite_durite_refroidissement, 'Durite et colliers').
cout(fuite_durite_refroidissement, '30-120 EUR').  duree(fuite_durite_refroidissement, '1 h').
panne_associee(fuite_durite_refroidissement, radiateur_defectueux).

categorie_panne(liquide_refroidissement_use, refroidissement).
composant_panne(liquide_refroidissement_use, radiateur).
controle(liquide_refroidissement_use, 'Analyser le liquide et rincer le circuit.').
prevention(liquide_refroidissement_use, 'Remplacer le liquide tous les 4 ans.').
piece(liquide_refroidissement_use, 'Liquide de refroidissement').
cout(liquide_refroidissement_use, '50-120 EUR').  duree(liquide_refroidissement_use, '1 h').
panne_associee(liquide_refroidissement_use, thermostat_defectueux).

categorie_panne(radiateur_chauffage_bouche, refroidissement).
composant_panne(radiateur_chauffage_bouche, radiateur_chauffage).
controle(radiateur_chauffage_bouche, 'Controler le debit dans le radiateur de chauffage.').
prevention(radiateur_chauffage_bouche, 'Remplacer le liquide et purger le circuit.').
piece(radiateur_chauffage_bouche, 'Radiateur de chauffage').
cout(radiateur_chauffage_bouche, '150-500 EUR').  duree(radiateur_chauffage_bouche, '4 h').
panne_associee(radiateur_chauffage_bouche, liquide_refroidissement_use).

categorie_panne(bouchon_radiateur_defectueux, refroidissement).
composant_panne(bouchon_radiateur_defectueux, bouchon_radiateur).
controle(bouchon_radiateur_defectueux, 'Tester la pression d ouverture du bouchon.').
prevention(bouchon_radiateur_defectueux, 'Remplacer le bouchon a chaque remplacement de radiateur.').
piece(bouchon_radiateur_defectueux, 'Bouchon de radiateur').
cout(bouchon_radiateur_defectueux, '10-40 EUR').  duree(bouchon_radiateur_defectueux, '15 min').
panne_associee(bouchon_radiateur_defectueux, manque_liquide_refroidissement).

categorie_panne(manque_liquide_refroidissement, refroidissement).
composant_panne(manque_liquide_refroidissement, radiateur).
controle(manque_liquide_refroidissement, 'Completer puis rechercher la fuite sous pression.').
prevention(manque_liquide_refroidissement, 'Controler le niveau a froid chaque mois.').
piece(manque_liquide_refroidissement, 'Liquide de refroidissement').
cout(manque_liquide_refroidissement, '20-80 EUR').  duree(manque_liquide_refroidissement, '30 min').
panne_associee(manque_liquide_refroidissement, fuite_durite_refroidissement).

% --- Freinage ---

categorie_panne(plaquettes_usees, freinage).
composant_panne(plaquettes_usees, plaquettes_frein).
controle(plaquettes_usees, 'Mesurer l epaisseur des plaquettes.').
prevention(plaquettes_usees, 'Controler les freins a chaque revision.').
piece(plaquettes_usees, 'Jeu de plaquettes').
cout(plaquettes_usees, '80-250 EUR').  duree(plaquettes_usees, '1 h').
panne_associee(plaquettes_usees, disques_frein_uses).

categorie_panne(probleme_maitre_cylindre, freinage).
composant_panne(probleme_maitre_cylindre, maitre_cylindre).
controle(probleme_maitre_cylindre, 'Test d étanchéité du maitre-cylindre.').
prevention(probleme_maitre_cylindre, 'Remplacer le liquide de frein aux intervalles prevus.').
piece(probleme_maitre_cylindre, 'Maitre-cylindre').
cout(probleme_maitre_cylindre, '200-500 EUR').  duree(probleme_maitre_cylindre, '3 h').
panne_associee(probleme_maitre_cylindre, liquide_frein_charge_d_eau).

categorie_panne(fuite_circuit_freinage, freinage).
composant_panne(fuite_circuit_freinage, cylindre_roue).
composant_panne(fuite_circuit_freinage, etrier_frein).
controle(fuite_circuit_freinage, 'Inspecter les durites et les raccords sous pression.').
prevention(fuite_circuit_freinage, 'Controler le niveau et l etat des flexibles.').
piece(fuite_circuit_freinage, 'Flexible de frein').
cout(fuite_circuit_freinage, '60-250 EUR').  duree(fuite_circuit_freinage, '2 h').
panne_associee(fuite_circuit_freinage, cylindre_de_roue_fuyard).

categorie_panne(disques_frein_uses, freinage).
composant_panne(disques_frein_uses, disques_frein).
controle(disques_frein_uses, 'Mesurer l epaisseur et le voile des disques.').
prevention(disques_frein_uses, 'Remplacer disques et plaquettes ensemble.').
piece(disques_frein_uses, 'Jeu de disques').
cout(disques_frein_uses, '150-450 EUR').  duree(disques_frein_uses, '2 h').
panne_associee(disques_frein_uses, plaquettes_usees).

categorie_panne(etrier_freine_bloque, freinage).
composant_panne(etrier_freine_bloque, etrier_frein).
controle(etrier_freine_bloque, 'Controler le coulissement de l etrier et la temperature de roue.').
prevention(etrier_freine_bloque, 'Graisser les guides a chaque changement de plaquettes.').
piece(etrier_freine_bloque, 'Etrier de frein').
cout(etrier_freine_bloque, '200-550 EUR').  duree(etrier_freine_bloque, '2 h 30').
panne_associee(etrier_freine_bloque, disque_de_frein_voile).

categorie_panne(assistance_freinage_defectueuse, freinage).
composant_panne(assistance_freinage_defectueuse, assistance_freinage).
controle(assistance_freinage_defectueuse, 'Controler la pompe a vide et le mastervac.').
prevention(assistance_freinage_defectueuse, 'Faire verifier l assistance des que la pedale durcit.').
piece(assistance_freinage_defectueuse, 'Pompe a vide').
cout(assistance_freinage_defectueuse, '250-700 EUR').  duree(assistance_freinage_defectueuse, '4 h').
panne_associee(assistance_freinage_defectueuse, probleme_maitre_cylindre).

categorie_panne(frein_a_main_mal_regle, freinage).
composant_panne(frein_a_main_mal_regle, frein_a_main).
controle(frein_a_main_mal_regle, 'Controler la course du levier et l efficacite sur banc.').
prevention(frein_a_main_mal_regle, 'Faire regler le frein a main a chaque revision.').
piece(frein_a_main_mal_regle, 'Cables de frein a main').
cout(frein_a_main_mal_regle, '50-180 EUR').  duree(frein_a_main_mal_regle, '1 h').
panne_associee(frein_a_main_mal_regle, plaquettes_usees).

categorie_panne(disque_de_frein_voile, freinage).
composant_panne(disque_de_frein_voile, disques_frein).
controle(disque_de_frein_voile, 'Mesurer le voile des disques au comparateur.').
prevention(disque_de_frein_voile, 'Eviter les freinages violents a chaud.').
piece(disque_de_frein_voile, 'Jeu de disques').
cout(disque_de_frein_voile, '150-450 EUR').  duree(disque_de_frein_voile, '2 h').
panne_associee(disque_de_frein_voile, disques_frein_uses).

categorie_panne(cylindre_de_roue_fuyard, freinage).
composant_panne(cylindre_de_roue_fuyard, cylindre_roue).
controle(cylindre_de_roue_fuyard, 'Inspecter les cylindres de roue arriere.').
prevention(cylindre_de_roue_fuyard, 'Remplacer le liquide de frein regulierement.').
piece(cylindre_de_roue_fuyard, 'Cylindre de roue').
cout(cylindre_de_roue_fuyard, '60-180 EUR').  duree(cylindre_de_roue_fuyard, '2 h').
panne_associee(cylindre_de_roue_fuyard, fuite_circuit_freinage).

categorie_panne(liquide_frein_charge_d_eau, freinage).
composant_panne(liquide_frein_charge_d_eau, maitre_cylindre).
controle(liquide_frein_charge_d_eau, 'Mesurer le taux d humidite du liquide de frein.').
prevention(liquide_frein_charge_d_eau, 'Remplacer le liquide de frein tous les 2 ans.').
piece(liquide_frein_charge_d_eau, 'Liquide de frein').
cout(liquide_frein_charge_d_eau, '50-120 EUR').  duree(liquide_frein_charge_d_eau, '1 h').
panne_associee(liquide_frein_charge_d_eau, probleme_maitre_cylindre).

% --- Transmission ---

categorie_panne(embrayage_use, transmission).
composant_panne(embrayage_use, embrayage).
controle(embrayage_use, 'Controler le point de patinage et l epaisseur du disque.').
prevention(embrayage_use, 'Eviter de garder le pied sur la pedale d embrayage.').
piece(embrayage_use, 'Kit d embrayage').
cout(embrayage_use, '400-1000 EUR').  duree(embrayage_use, '5 h').
panne_associee(embrayage_use, butee_embrayage_use).

categorie_panne(probleme_boite_vitesses, transmission).
composant_panne(probleme_boite_vitesses, boite_vitesses).
controle(probleme_boite_vitesses, 'Controler le niveau d huile et les passages.').
prevention(probleme_boite_vitesses, 'Remplacer l huile de boite aux intervalles prevus.').
piece(probleme_boite_vitesses, 'Huile de boite').
cout(probleme_boite_vitesses, '80-300 EUR').  duree(probleme_boite_vitesses, '1 h 30').
panne_associee(probleme_boite_vitesses, bruit_boite_vitesses).

categorie_panne(bruit_boite_vitesses, transmission).
composant_panne(bruit_boite_vitesses, boite_vitesses).
controle(bruit_boite_vitesses, 'Ecouter la boite au ralenti et en charge.').
prevention(bruit_boite_vitesses, 'Surveiller le niveau d huile de boite.').
piece(bruit_boite_vitesses, 'Roulement de boite').
cout(bruit_boite_vitesses, '500-1500 EUR').  duree(bruit_boite_vitesses, '8 h').
panne_associee(bruit_boite_vitesses, probleme_boite_vitesses).

categorie_panne(fuite_boite_vitesses, transmission).
composant_panne(fuite_boite_vitesses, boite_vitesses).
controle(fuite_boite_vitesses, 'Localiser la fuite et controler le niveau.').
prevention(fuite_boite_vitesses, 'Controler les joints spi a chaque vidange.').
piece(fuite_boite_vitesses, 'Joint spi').
cout(fuite_boite_vitesses, '60-250 EUR').  duree(fuite_boite_vitesses, '2 h').
panne_associee(fuite_boite_vitesses, bruit_boite_vitesses).

categorie_panne(boite_automatique_patine, transmission).
composant_panne(boite_automatique_patine, boite_vitesses).
controle(boite_automatique_patine, 'Lire les defauts et mesurer la pression hydraulique.').
prevention(boite_automatique_patine, 'Remplacer l huile de boite automatique selon le preconise.').
piece(boite_automatique_patine, 'Huile et crepine').
cout(boite_automatique_patine, '150-500 EUR').  duree(boite_automatique_patine, '2 h').
panne_associee(boite_automatique_patine, boite_automatique_defaillante).

categorie_panne(cardan_use, transmission).
composant_panne(cardan_use, cardan).
controle(cardan_use, 'Controler le jeu des joints homocinetiques.').
prevention(cardan_use, 'Verifier les soufflets a chaque entretien.').
piece(cardan_use, 'Cardan').
cout(cardan_use, '200-500 EUR').  duree(cardan_use, '3 h').
panne_associee(cardan_use, support_moteur_use).

categorie_panne(butee_embrayage_use, transmission).
composant_panne(butee_embrayage_use, butee_embrayage).
controle(butee_embrayage_use, 'Ecouter la butee pedale enfoncee.').
prevention(butee_embrayage_use, 'Remplacer la butee avec le kit d embrayage.').
piece(butee_embrayage_use, 'Butée d embrayage').
cout(butee_embrayage_use, '200-600 EUR').  duree(butee_embrayage_use, '5 h').
panne_associee(butee_embrayage_use, embrayage_use).

categorie_panne(boite_automatique_defaillante, transmission).
composant_panne(boite_automatique_defaillante, boite_vitesses).
composant_panne(boite_automatique_defaillante, calculateur).
controle(boite_automatique_defaillante, 'Diagnostic electronique de la boite.').
prevention(boite_automatique_defaillante, 'Entretien de l huile et du refroidisseur de boite.').
piece(boite_automatique_defaillante, 'Calculateur de boite').
cout(boite_automatique_defaillante, '400-1500 EUR').  duree(boite_automatique_defaillante, '4 h').
panne_associee(boite_automatique_defaillante, boite_automatique_patine).

% --- Suspension ---

categorie_panne(amortisseurs_uses, suspension).
composant_panne(amortisseurs_uses, amortisseur).
controle(amortisseurs_uses, 'Tester l amortissement et l étanchéité des amortisseurs.').
prevention(amortisseurs_uses, 'Remplacer les amortisseurs par paire tous les 80000 km.').
piece(amortisseurs_uses, 'Paire d amortisseurs').
cout(amortisseurs_uses, '300-800 EUR').  duree(amortisseurs_uses, '4 h').
panne_associee(amortisseurs_uses, amortisseur_fuyard).

categorie_panne(amortisseur_fuyard, suspension).
composant_panne(amortisseur_fuyard, amortisseur).
controle(amortisseur_fuyard, 'Inspecter les traces de fuite sur les corps d amortisseur.').
prevention(amortisseur_fuyard, 'Controler les amortisseurs a chaque revision.').
piece(amortisseur_fuyard, 'Amortisseur').
cout(amortisseur_fuyard, '150-400 EUR').  duree(amortisseur_fuyard, '2 h').
panne_associee(amortisseur_fuyard, amortisseurs_uses).

categorie_panne(ressorts_affaisses, suspension).
composant_panne(ressorts_affaisses, ressort).
controle(ressorts_affaisses, 'Mesurer la hauteur de caisse des deux cotes.').
prevention(ressorts_affaisses, 'Eviter les surcharges repetees.').
piece(ressorts_affaisses, 'Paire de ressorts').
cout(ressorts_affaisses, '250-600 EUR').  duree(ressorts_affaisses, '4 h').
panne_associee(ressorts_affaisses, amortisseurs_uses).

categorie_panne(rotules_usees, suspension).
composant_panne(rotules_usees, rotule).
controle(rotules_usees, 'Controler le jeu des rotules de suspension.').
prevention(rotules_usees, 'Remplacer les rotules des qu un jeu apparait.').
piece(rotules_usees, 'Rotule de suspension').
cout(rotules_usees, '100-300 EUR').  duree(rotules_usees, '3 h').
panne_associee(rotules_usees, bras_de_suspension_use).

categorie_panne(silent_blocs_uses, suspension).
composant_panne(silent_blocs_uses, silent_bloc).
controle(silent_blocs_uses, 'Controler le jeu et l etat des silent blocs.').
prevention(silent_blocs_uses, 'Eviter les chocs et les routes degradees a vive allure.').
piece(silent_blocs_uses, 'Silent blocs').
cout(silent_blocs_uses, '80-300 EUR').  duree(silent_blocs_uses, '3 h').
panne_associee(silent_blocs_uses, barre_stabilisatrice_defectueuse).

categorie_panne(usure_pneus_anormale, suspension).
composant_panne(usure_pneus_anormale, pneu).
controle(usure_pneus_anormale, 'Controler la geometrie et la pression des pneus.').
prevention(usure_pneus_anormale, 'Verifier la pression des pneus chaque mois.').
piece(usure_pneus_anormale, 'Pneus').
cout(usure_pneus_anormale, '200-600 EUR').  duree(usure_pneus_anormale, '2 h').
panne_associee(usure_pneus_anormale, geometrie_a_regler).

categorie_panne(barre_stabilisatrice_defectueuse, suspension).
composant_panne(barre_stabilisatrice_defectueuse, barre_stabilisatrice).
controle(barre_stabilisatrice_defectueuse, 'Controler les biellettes et les silent blocs de barre.').
prevention(barre_stabilisatrice_defectueuse, 'Remplacer les biellettes des qu elles claquent.').
piece(barre_stabilisatrice_defectueuse, 'Biellettes de barre').
cout(barre_stabilisatrice_defectueuse, '60-200 EUR').  duree(barre_stabilisatrice_defectueuse, '1 h 30').
panne_associee(barre_stabilisatrice_defectueuse, silent_blocs_uses).

categorie_panne(bras_de_suspension_use, suspension).
composant_panne(bras_de_suspension_use, bras_suspension).
controle(bras_de_suspension_use, 'Controler le jeu du bras et ses silent blocs.').
prevention(bras_de_suspension_use, 'Controler le train avant a chaque revision.').
piece(bras_de_suspension_use, 'Bras de suspension').
cout(bras_de_suspension_use, '200-500 EUR').  duree(bras_de_suspension_use, '4 h').
panne_associee(bras_de_suspension_use, rotules_usees).

% --- Direction ---

categorie_panne(cremaillere_de_direction_fuyarde, direction).
composant_panne(cremaillere_de_direction_fuyarde, cremaillere_direction).
controle(cremaillere_de_direction_fuyarde, 'Localiser la fuite et controler le jeu de cremaillere.').
prevention(cremaillere_de_direction_fuyarde, 'Controler le niveau de liquide de direction.').
piece(cremaillere_de_direction_fuyarde, 'Cremaillere de direction').
cout(cremaillere_de_direction_fuyarde, '500-1200 EUR').  duree(cremaillere_de_direction_fuyarde, '5 h').
panne_associee(cremaillere_de_direction_fuyarde, direction_assistee_defaillante).

categorie_panne(direction_assistee_defaillante, direction).
composant_panne(direction_assistee_defaillante, direction_assistee).
controle(direction_assistee_defaillante, 'Mesurer la pression de la pompe de direction.').
prevention(direction_assistee_defaillante, 'Controler la courroie et le niveau de liquide.').
piece(direction_assistee_defaillante, 'Pompe de direction assistee').
cout(direction_assistee_defaillante, '300-800 EUR').  duree(direction_assistee_defaillante, '3 h').
panne_associee(direction_assistee_defaillante, cremaillere_de_direction_fuyarde).

categorie_panne(rotules_de_direction_usees, direction).
composant_panne(rotules_de_direction_usees, rotule).
controle(rotules_de_direction_usees, 'Controler le jeu des rotules de direction.').
prevention(rotules_de_direction_usees, 'Faire controler le train avant regulierement.').
piece(rotules_de_direction_usees, 'Rotules de direction').
cout(rotules_de_direction_usees, '100-300 EUR').  duree(rotules_de_direction_usees, '2 h').
panne_associee(rotules_de_direction_usees, geometrie_a_regler).

categorie_panne(colonne_de_direction_use, direction).
composant_panne(colonne_de_direction_use, colonne_direction).
controle(colonne_de_direction_use, 'Controler le jeu et les fixations de colonne.').
prevention(colonne_de_direction_use, 'Eviter les chocs sur le volant.').
piece(colonne_de_direction_use, 'Colonne de direction').
cout(colonne_de_direction_use, '300-800 EUR').  duree(colonne_de_direction_use, '4 h').
panne_associee(colonne_de_direction_use, rotules_de_direction_usees).

categorie_panne(geometrie_a_regler, direction).
composant_panne(geometrie_a_regler, pneu).
controle(geometrie_a_regler, 'Mesurer le parallelisme et le carrossage.').
prevention(geometrie_a_regler, 'Ne pas heurter les trottoirs et controler apres un choc.').
piece(geometrie_a_regler, 'Aucune piece').
cout(geometrie_a_regler, '60-150 EUR').  duree(geometrie_a_regler, '1 h').
panne_associee(geometrie_a_regler, usure_pneus_anormale).

% --- Echappement et depollution ---

categorie_panne(fuite_echappement, echappement).
composant_panne(fuite_echappement, circuit_echappement).
controle(fuite_echappement, 'Localiser la fuite et controler les joints.').
prevention(fuite_echappement, 'Controler la ligne a chaque revision.').
piece(fuite_echappement, 'Joint d echappement').
cout(fuite_echappement, '30-150 EUR').  duree(fuite_echappement, '1 h').
panne_associee(fuite_echappement, silencieux_perce).

categorie_panne(catalyseur_defectueux, echappement).
composant_panne(catalyseur_defectueux, catalyseur).
controle(catalyseur_defectueux, 'Mesurer la contre-pression et les valeurs de sonde.').
prevention(catalyseur_defectueux, 'Corriger les defauts moteur sans attendre.').
piece(catalyseur_defectueux, 'Catalyseur').
cout(catalyseur_defectueux, '400-1200 EUR').  duree(catalyseur_defectueux, '3 h').
panne_associee(catalyseur_defectueux, sonde_lambda_defectueuse).

categorie_panne(sonde_lambda_defectueuse, echappement).
composant_panne(sonde_lambda_defectueuse, sonde_lambda).
controle(sonde_lambda_defectueuse, 'Analyser le signal de la sonde lambda.').
prevention(sonde_lambda_defectueuse, 'Remplacer la sonde selon le preconise.').
piece(sonde_lambda_defectueuse, 'Sonde lambda').
cout(sonde_lambda_defectueuse, '100-300 EUR').  duree(sonde_lambda_defectueuse, '1 h').
panne_associee(sonde_lambda_defectueuse, catalyseur_defectueux).

categorie_panne(filtre_a_particules_bouche, echappement).
composant_panne(filtre_a_particules_bouche, filtre_particules).
controle(filtre_a_particules_bouche, 'Mesurer la charge du filtre et lancer une regeneration.').
prevention(filtre_a_particules_bouche, 'Rouler regulierement sur route pour regenerer le filtre.').
piece(filtre_a_particules_bouche, 'Filtre a particules').
cout(filtre_a_particules_bouche, '600-1800 EUR').  duree(filtre_a_particules_bouche, '4 h').
panne_associee(filtre_a_particules_bouche, vanne_egr_encrassee).

categorie_panne(silencieux_perce, echappement).
composant_panne(silencieux_perce, silencieux).
controle(silencieux_perce, 'Inspecter le silencieux et ses fixations.').
prevention(silencieux_perce, 'Remplacer le silencieux des qu il perce.').
piece(silencieux_perce, 'Silencieux').
cout(silencieux_perce, '120-400 EUR').  duree(silencieux_perce, '2 h').
panne_associee(silencieux_perce, fuite_echappement).

categorie_panne(circuit_depollution_defectueux, echappement).
composant_panne(circuit_depollution_defectueux, catalyseur).
composant_panne(circuit_depollution_defectueux, sonde_lambda).
controle(circuit_depollution_defectueux, 'Lire les defauts et controler la chaine de depollution.').
prevention(circuit_depollution_defectueux, 'Entretenir le moteur et utiliser le carburant preconise.').
piece(circuit_depollution_defectueux, 'Sonde ou catalyseur').
cout(circuit_depollution_defectueux, '150-800 EUR').  duree(circuit_depollution_defectueux, '2 h').
panne_associee(circuit_depollution_defectueux, catalyseur_defectueux).

categorie_panne(echappement_obstrue, echappement).
composant_panne(echappement_obstrue, circuit_echappement).
composant_panne(echappement_obstrue, filtre_particules).
controle(echappement_obstrue, 'Mesurer la contre-pression dans la ligne.').
prevention(echappement_obstrue, 'Traiter les defauts de combustion rapidement.').
piece(echappement_obstrue, 'Troncon d echappement').
cout(echappement_obstrue, '150-600 EUR').  duree(echappement_obstrue, '2 h').
panne_associee(echappement_obstrue, filtre_a_particules_bouche).

% --- Climatisation ---

categorie_panne(recharge_gaz_clim, climatisation).
composant_panne(recharge_gaz_clim, circuit_clim).
controle(recharge_gaz_clim, 'Controler l étanchéité puis recharger le circuit.').
prevention(recharge_gaz_clim, 'Faire tourner la climatisation regulierement.').
piece(recharge_gaz_clim, 'Gaz refrigerant').
cout(recharge_gaz_clim, '80-200 EUR').  duree(recharge_gaz_clim, '1 h').
panne_associee(recharge_gaz_clim, fuite_gaz_climatisation).

categorie_panne(fuite_gaz_climatisation, climatisation).
composant_panne(fuite_gaz_climatisation, circuit_clim).
controle(fuite_gaz_climatisation, 'Rechercher la fuite au traceur UV.').
prevention(fuite_gaz_climatisation, 'Utiliser la climatisation au moins une fois par mois.').
piece(fuite_gaz_climatisation, 'Joint et gaz').
cout(fuite_gaz_climatisation, '120-350 EUR').  duree(fuite_gaz_climatisation, '2 h').
panne_associee(fuite_gaz_climatisation, recharge_gaz_clim).

categorie_panne(compresseur_clim_defectueux, climatisation).
composant_panne(compresseur_clim_defectueux, compresseur_clim).
controle(compresseur_clim_defectueux, 'Controler l embrayage et la pression du compresseur.').
prevention(compresseur_clim_defectueux, 'Ne pas laisser la climatisation inactive trop longtemps.').
piece(compresseur_clim_defectueux, 'Compresseur de climatisation').
cout(compresseur_clim_defectueux, '500-1200 EUR').  duree(compresseur_clim_defectueux, '3 h').
panne_associee(compresseur_clim_defectueux, recharge_gaz_clim).

categorie_panne(filtre_habitacle_encrasse, climatisation).
composant_panne(filtre_habitacle_encrasse, filtre_habitacle).
controle(filtre_habitacle_encrasse, 'Inspecter le filtre d habitacle.').
prevention(filtre_habitacle_encrasse, 'Remplacer le filtre d habitacle chaque annee.').
piece(filtre_habitacle_encrasse, 'Filtre d habitacle').
cout(filtre_habitacle_encrasse, '25-70 EUR').  duree(filtre_habitacle_encrasse, '20 min').
panne_associee(filtre_habitacle_encrasse, evaporateur_encrasse).

categorie_panne(evaporateur_encrasse, climatisation).
composant_panne(evaporateur_encrasse, evaporateur).
controle(evaporateur_encrasse, 'Controler l etat et l odeur de l evaporateur.').
prevention(evaporateur_encrasse, 'Nettoyer le circuit de climatisation chaque annee.').
piece(evaporateur_encrasse, 'Nettoyant de circuit').
cout(evaporateur_encrasse, '60-180 EUR').  duree(evaporateur_encrasse, '1 h 30').
panne_associee(evaporateur_encrasse, filtre_habitacle_encrasse).

% --- Electronique et aide a la conduite ---

categorie_panne(capteur_abs_defectueux, electronique).
composant_panne(capteur_abs_defectueux, capteur_abs).
controle(capteur_abs_defectueux, 'Lire les defauts et controler le signal des capteurs de roue.').
prevention(capteur_abs_defectueux, 'Nettoyer les capteurs et verifier les faisceaux.').
piece(capteur_abs_defectueux, 'Capteur ABS').
cout(capteur_abs_defectueux, '80-250 EUR').  duree(capteur_abs_defectueux, '1 h 30').
panne_associee(capteur_abs_defectueux, capteur_esp_defectueux).

categorie_panne(calculateur_airbag_defaillant, electronique).
composant_panne(calculateur_airbag_defaillant, calculateur_airbag).
controle(calculateur_airbag_defaillant, 'Lire les defauts airbag et controler les connecteurs.').
prevention(calculateur_airbag_defaillant, 'Ne jamais debrancher un airbag sous tension.').
piece(calculateur_airbag_defaillant, 'Calculateur airbag').
cout(calculateur_airbag_defaillant, '300-900 EUR').  duree(calculateur_airbag_defaillant, '2 h').
panne_associee(calculateur_airbag_defaillant, combine_instrument_defaillant).

categorie_panne(capteur_esp_defectueux, electronique).
composant_panne(capteur_esp_defectueux, capteur_esp).
controle(capteur_esp_defectueux, 'Controler les capteurs de lacet et d angle volant.').
prevention(capteur_esp_defectueux, 'Faire recalibrer le systeme apres intervention.').
piece(capteur_esp_defectueux, 'Capteur ESP').
cout(capteur_esp_defectueux, '150-400 EUR').  duree(capteur_esp_defectueux, '2 h').
panne_associee(capteur_esp_defectueux, capteur_abs_defectueux).

categorie_panne(combine_instrument_defaillant, electronique).
composant_panne(combine_instrument_defaillant, combine_instrument).
controle(combine_instrument_defaillant, 'Controler l alimentation et les soudures du combine.').
prevention(combine_instrument_defaillant, 'Eviter les variations de tension.').
piece(combine_instrument_defaillant, 'Combine d instruments').
cout(combine_instrument_defaillant, '300-1000 EUR').  duree(combine_instrument_defaillant, '3 h').
panne_associee(combine_instrument_defaillant, radar_aide_conduite_defaillant).

categorie_panne(antidemarrage_defaillant, electronique).
composant_panne(antidemarrage_defaillant, antidemarrage).
controle(antidemarrage_defaillant, 'Controler l antenne et reprogrammer les cles.').
prevention(antidemarrage_defaillant, 'Ne pas utiliser de cle non adaptee.').
piece(antidemarrage_defaillant, 'Antenne antidemarrage').
cout(antidemarrage_defaillant, '100-400 EUR').  duree(antidemarrage_defaillant, '1 h 30').
panne_associee(antidemarrage_defaillant, combine_instrument_defaillant).

categorie_panne(radar_aide_conduite_defaillant, electronique).
composant_panne(radar_aide_conduite_defaillant, radar_aide_conduite).
controle(radar_aide_conduite_defaillant, 'Nettoyer le radar et lancer un recalibrage.').
prevention(radar_aide_conduite_defaillant, 'Maintenir le pare-chocs et le radar propres.').
piece(radar_aide_conduite_defaillant, 'Radar').
cout(radar_aide_conduite_defaillant, '300-900 EUR').  duree(radar_aide_conduite_defaillant, '2 h').
panne_associee(radar_aide_conduite_defaillant, capteur_esp_defectueux).

% ============================================================================
% FIN DE LA BASE DE CONNAISSANCES
% ============================================================================

