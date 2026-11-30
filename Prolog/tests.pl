% ============================================================================
% TESTS UNITAIRES - plunit
% ----------------------------------------------------------------------------
% Fichier    : tests.pl
% Lancement  : swipl -s tests.pl -t run_tests
% ============================================================================

:- encoding(utf8).
:- use_module(library(plunit)).

:- ( prolog_load_context(directory, Dir),
     atom_concat(Dir, '/connaissances.pl', C),
     atom_concat(Dir, '/faits.pl', F),
     atom_concat(Dir, '/moteur.pl', M),
     consult(C),
     consult(F),
     consult(M) ).

% Liste des pannes declenchees pour un jeu de symptomes.
pannes(Symptomes, Pannes) :-
    diagnostiquer(Symptomes, Resultats),
    findall(P, member(resultat(P, _, _, _, _, _), Resultats), Pannes).

% Symptomes a asserter pour rendre une regle satisfiable.
symptomes_declencheurs(Panne, Symptomes) :-
    conditions_requises(Panne, Conditions),
    findall(S, (member(C, Conditions), C = symptome_present(S)), Ss),
    ( memberchk(batterie_normale, Conditions)
    -> append(Ss, [batterie_normale], Symptomes)
    ;  Symptomes = Ss
    ).

:- begin_tests(moteur).

test(batterie_dechargee) :-
    pannes([ne_demarre_pas, bruit_cliquetis, voyant_batterie, batterie_faible], P),
    msort(P, Tri),
    Tri == [alternateur_defectueux, batterie_dechargee, batterie_faible],
    \+ member(demarreur_defectueux, P).

test(demarreur) :-
    pannes([ne_demarre_pas, bruit_cliquetis, batterie_normale], P),
    P == [demarreur_defectueux].

test(moteur) :-
    pannes([fumee_noire, consommation_elevee, perte_puissance], P),
    msort(P, Tri),
    Tri == [injecteurs_defectueux, probleme_filtre_air].

test(refroidissement) :-
    pannes([surchauffe, temperature_instable], P),
    P == [thermostat_defectueux].

test(freinage) :-
    pannes([bruit_freinage, freinage_faible], P),
    P == [plaquettes_usees].

test(transmission) :-
    pannes([embrayage_glisse, perte_puissance], P),
    P == [embrayage_use].

test(suspension) :-
    pannes([bruit_suspension, rebonds_excessifs], P),
    P == [amortisseurs_uses].

test(direction) :-
    pannes([jeu_direction, direction_floue], P),
    P == [rotules_de_direction_usees].

test(echappement) :-
    pannes([voyant_antipollution, odeur_oeuf_pourri], P),
    P == [catalyseur_defectueux].

test(electronique) :-
    pannes([voyant_abs, capteur_defaillant], P),
    P == [capteur_abs_defectueux].

test(admission) :-
    pannes([sifflement_turbo, perte_puissance_acceleration], P),
    P == [turbo_defectueux].

test(climatisation) :-
    pannes([clim_ne_refroidit_pas, clim_souffle_chaud], P),
    P == [recharge_gaz_clim].

test(aucun_symptome) :-
    pannes([], P),
    P == [].

test(justification) :-
    symptomes_requis(batterie_dechargee, Ss),
    Ss == [ne_demarre_pas, voyant_batterie].

test(confiance) :-
    confiance(batterie_dechargee, 75),
    confiance(demarreur_defectueux, 90).

test(isolation) :-
    pannes([ne_demarre_pas, voyant_batterie], _),
    findall(S, symptome_present(S), Restes),
    Restes == [],
    \+ batterie_normale.

test(symptome_inconnu, [error(symptome_inconnu([foo]))]) :-
    diagnostiquer([foo], _).

test(catalogue) :-
    catalogue_pannes(Pannes),
    length(Pannes, 98),
    catalogue_symptomes(Symptomes),
    length(Symptomes, 105),
    categories(Categories),
    length(Categories, 12).

test(listes_plates) :-
    diagnostiquer_listes([ne_demarre_pas, bruit_cliquetis, voyant_batterie,
                          batterie_faible],
                         Pannes, Gravites, Reparations, Explications,
                         Confiances, Justifications),
    length(Pannes, 3),
    length(Gravites, 3),
    length(Reparations, 3),
    length(Explications, 3),
    length(Confiances, 3),
    length(Justifications, 3),
    Pannes == [batterie_dechargee, batterie_faible, alternateur_defectueux],
    Confiances == [75, 75, 75].

% ----------------------------------------------------------------------------
% Controle qualite de la base de connaissances
% ----------------------------------------------------------------------------

test(couverture_symptomes) :-
    findall(S, symptome_orphelin(S), Orphelins),
    Orphelins == [].

test(fiches_completes) :-
    findall(P, ( clause(diagnostic(P), _), \+ panne_complete(P) ), Incompletes),
    Incompletes == [].

test(nombre_de_regles) :-
    findall(P, clause(diagnostic(P), _), Ps),
    sort(Ps, Uniques),
    length(Uniques, 98).

test(regles_coherentes) :-
    forall(clause(diagnostic(P), _),
           ( symptomes_declencheurs(P, Symptomes),
             pannes(Symptomes, Resultats),
             memberchk(P, Resultats) )).

test(pas_de_doublon) :-
    findall(P, clause(diagnostic(P), _), Ps),
    sort(Ps, PannesUniques),
    length(Ps, Np),
    length(PannesUniques, Np),
    findall(L, libelle_panne(_, L), Libelles),
    sort(Libelles, LibellesUniques),
    length(Libelles, Nl),
    length(LibellesUniques, Nl),
    findall(S, symptome_categorie(S, _), Symptomes),
    sort(Symptomes, SymptomesUniques),
    length(Symptomes, Ns),
    length(SymptomesUniques, Ns).

test(fiche_panne) :-
    fiche_panne(batterie_dechargee, categorie, electrique),
    fiche_panne(batterie_dechargee, cout, _),
    fiche_panne(batterie_dechargee, composants, batterie),
    findall(C, fiche_panne(batterie_dechargee, controles, C), Controles),
    Controles \== [].

test(gravites_valides) :-
    forall(gravite(_, G),
           memberchk(G, [critique, elevee, moyenne, faible])).

test(compagnons_surchauffe) :-
    findall(C, compagnon_panne(surchauffe, C, _), Cs0),
    sort(Cs0, Cs),
    memberchk(temperature_instable, Cs),
    memberchk(fuite_liquide_refroidissement, Cs),
    memberchk(ventilateur_ne_fonctionne_pas, Cs).

test(diagnostic_elargi_surchauffe) :-
    diagnostiquer_plausible_listes([surchauffe],
                                   Pannes, _, _, _, _, _,
                                   Manquants, Couvertures),
    memberchk(thermostat_defectueux, Pannes),
    nth1(I, Pannes, thermostat_defectueux),
    nth1(I, Couvertures, 50),
    nth1(I, Manquants, [temperature_instable]),
    !.

test(diagnostic_elargi_batterie) :-
    diagnostiquer_plausible_listes([ne_demarre_pas],
                                   Pannes, _, _, _, _, Declencheurs,
                                   Manquants, Couvertures),
    memberchk(batterie_dechargee, Pannes),
    nth1(I, Pannes, batterie_dechargee),
    nth1(I, Couvertures, 50),
    nth1(I, Declencheurs, [ne_demarre_pas]),
    nth1(I, Manquants, [voyant_batterie]),
    !.

:- end_tests(moteur).
