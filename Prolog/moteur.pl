% ============================================================================
% MOTEUR D'INFERENCE - SWI-Prolog
% ----------------------------------------------------------------------------
% Fichier    : moteur.pl
% Role       : point d'entree unique pour Python, justification des regles,
%              calcul du niveau de confiance et validation des entrees.
% Chargement : [connaissances, faits, moteur].
% ============================================================================

:- encoding(utf8).

% Declarations de secours si ce fichier est charge seul.
:- dynamic symptome_present/1.
:- dynamic symptome_absent/1.
:- dynamic batterie_normale/0.

% ============================================================================
% 1. POINT D'ENTREE
% ============================================================================

% diagnostiquer(+Symptomes, -Resultats)
%   Resultats = [resultat(Panne, Gravite, Reparation, Explication,
%                          Confiance, SymptomesDeclencheurs)]
%
% Les faits sont assertes puis retractes dans un setup_call_cleanup :
% aucune contamination entre deux requetes, meme en cas d'erreur.
diagnostiquer(Symptomes, Resultats) :-
    must_be(list, Symptomes),
    valider_symptomes(Symptomes),
    setup_call_cleanup(
        preparer_symptomes(Symptomes),
        findall(resultat(P, G, R, E, C, J),
                ( diagnostic(P),
                  gravite(P, G),
                  reparation(P, R),
                  explication(P, E),
                  confiance(P, C),
                  symptomes_requis(P, J) ),
                Resultats),
        nettoyer_symptomes).

% diagnostiquer(+Symptomes, -Panne, -Explication)
%   Signature d'enumeration demandee pour la console et les tests.
diagnostiquer(Symptomes, Panne, Explication) :-
    diagnostiquer(Symptomes, Resultats),
    member(resultat(Panne, _, _, Explication, _, _), Resultats).

% diagnostiquer_listes(+Symptomes, -Pannes, -Gravites, -Reparations,
%                     -Explications, -Confiances, -Justifications)
%
% Version "plate" destinee au pont Python : pyswip convertit nativement les
% listes d'atomes, de chaines et d'entiers, alors qu'un terme compose
% resultat/6 lui arrive sous forme de chaine difficile a parser.
% Les 7 listes sont alignees sur le meme ordre.
diagnostiquer_listes(Symptomes, Pannes, Gravites, Reparations,
                     Explications, Confiances, Justifications) :-
    diagnostiquer(Symptomes, Resultats),
    findall(P, member(resultat(P, _, _, _, _, _), Resultats), Pannes),
    findall(G, member(resultat(_, G, _, _, _, _), Resultats), Gravites),
    findall(R, member(resultat(_, _, R, _, _, _), Resultats), Reparations),
    findall(E, member(resultat(_, _, _, E, _, _), Resultats), Explications),
    findall(C, member(resultat(_, _, _, _, C, _), Resultats), Confiances),
    findall(J, member(resultat(_, _, _, _, _, J), Resultats), Justifications).

% diagnostiquer_plausible_listes(+Symptomes, -Pannes, -Gravites, -Reparations,
%                                 -Explications, -Confiances, -Declencheurs,
%                                 -Manquants, -Couvertures)
%
% Diagnostic elargi : chaque regle est notee selon la proportion de ses
% conditions satisfaites. Utilise uniquement lorsque le diagnostic exact ne
% renvoie aucun resultat. Les listes sont alignees sur le meme ordre.
diagnostiquer_plausible_listes(Symptomes, Pannes, Gravites, Reparations,
                               Explications, Confiances, Declencheurs,
                               Manquants, Couvertures) :-
    must_be(list, Symptomes),
    valider_symptomes(Symptomes),
    setup_call_cleanup(
        preparer_symptomes(Symptomes),
        findall(candidat(P, G, R, E, C, D, M, Cov),
                ( clause(diagnostic(P), _),
                  gravite(P, G),
                  reparation(P, R),
                  explication(P, E),
                  conditions_requises(P, Conditions),
                  length(Conditions, Total),
                  findall(Cond, ( member(Cond, Conditions),
                                  condition_satisfaite(Cond) ), Satisfaites),
                  length(Satisfaites, N),
                  N > 0,
                  Cov is (N * 100) // Total,
                  Cov >= 50,
                  C0 is 45 + 15 * N,
                  ( C0 > 95 -> C = 95 ; C = C0 ),
                  findall(S, ( member(Cond, Conditions),
                               \+ condition_satisfaite(Cond),
                               condition_observee(Cond, S) ), M0),
                  sort(M0, M),
                  findall(S, ( member(symptome_present(S), Satisfaites) ), D0),
                  sort(D0, D)
                ),
                Candidats),
        nettoyer_symptomes),
    findall(P, member(candidat(P, _, _, _, _, _, _, _), Candidats), Pannes),
    findall(G, member(candidat(_, G, _, _, _, _, _, _), Candidats), Gravites),
    findall(R, member(candidat(_, _, R, _, _, _, _, _), Candidats), Reparations),
    findall(E, member(candidat(_, _, _, E, _, _, _, _), Candidats), Explications),
    findall(C, member(candidat(_, _, _, _, C, _, _, _), Candidats), Confiances),
    findall(D, member(candidat(_, _, _, _, _, D, _, _), Candidats), Declencheurs),
    findall(M, member(candidat(_, _, _, _, _, _, M, _), Candidats), Manquants),
    findall(Cov, member(candidat(_, _, _, _, _, _, _, Cov), Candidats), Couvertures).

% ============================================================================
% 2. GESTION DES FAITS TEMPORAIRES
% ============================================================================

preparer_symptomes(Symptomes) :-
    nettoyer_symptomes,
    forall(member(S, Symptomes), assertz_symptome(S)).

assertz_symptome(batterie_normale) :-
    !,
    assertz(batterie_normale).
assertz_symptome(S) :-
    assertz(symptome_present(S)).

nettoyer_symptomes :-
    retractall(symptome_present(_)),
    retractall(batterie_normale).

% ============================================================================
% 3. VALIDATION DES ENTREES
% ============================================================================

symptome_valide(S) :-
    symptome(S).
symptome_valide(batterie_normale).

symptomes_invalides(Symptomes, Invalides) :-
    findall(S, (member(S, Symptomes), \+ symptome_valide(S)), I0),
    sort(I0, Invalides).

valider_symptomes(Symptomes) :-
    symptomes_invalides(Symptomes, Invalides),
    ( Invalides == []
    -> true
    ; throw(error(symptome_inconnu(Invalides), diagnostiquer/2))
    ).

% symptomes_incoherents(+Presents, +Absents, -Incoherents)
symptomes_incoherents(Presents, Absents, Incoherents) :-
    must_be(list, Presents),
    must_be(list, Absents),
    intersection(Presents, Absents, I0),
    sort(I0, Incoherents).

% ============================================================================
% 4. JUSTIFICATION DES REGLES
% ============================================================================

% Symptomes effectivement requis par la regle (sans batterie_normale).
symptomes_requis(Panne, Symptomes) :-
    clause(diagnostic(Panne), Body),
    findall(S, condition_symptome(Body, S), Ss0),
    sort(Ss0, Symptomes).

condition_symptome(symptome_present(S), S).
condition_symptome((A, B), S) :-
    ( condition_symptome(A, S)
    ; condition_symptome(B, S)
    ).

% Toutes les conditions de la regle, y compris les faits speciaux
% comme batterie_normale.
conditions_requises(Panne, Conditions) :-
    clause(diagnostic(Panne), Body),
    findall(C, condition_atom(Body, C), Cs0),
    sort(Cs0, Conditions).

condition_atom(symptome_present(S), symptome_present(S)).
condition_atom(batterie_normale, batterie_normale).
condition_atom((A, B), C) :-
    ( condition_atom(A, C)
    ; condition_atom(B, C)
    ).

% Etat observable correspondant a une condition de regle.
condition_observee(symptome_present(S), S).
condition_observee(batterie_normale, batterie_normale).

% Une condition est satisfaite si le symptome est present, ou si le fait
% special batterie_normale a ete asserte.
condition_satisfaite(symptome_present(S)) :-
    symptome_present(S).
condition_satisfaite(batterie_normale) :-
    batterie_normale.

% compagnon_panne(+Symptome, -Compagnon, -Panne)
%   Symptome qui apparait avec +Symptome dans le corps d'une regle.
%   Sert a proposer les symptomes proches dans l'interface.
compagnon_panne(S, C, P) :-
    clause(diagnostic(P), Body),
    condition_atom(Body, A),
    condition_observee(A, S),
    condition_atom(Body, B),
    condition_observee(B, C),
    S \== C.

nombre_conditions(Panne, N) :-
    conditions_requises(Panne, Conditions),
    length(Conditions, N).

% ============================================================================
% 5. NIVEAU DE CONFIANCE
% ============================================================================
% Heuristique transparente et testable :
%   confiance = 45 + 15 x nombre de conditions, plafonnee a 95.
%   2 conditions -> 75, 3 conditions -> 90.

confiance(Panne, Confiance) :-
    nombre_conditions(Panne, N),
    C0 is 45 + 15 * N,
    ( C0 > 95
    -> Confiance = 95
    ;  Confiance = C0
    ).

% ============================================================================
% 6. EXPLICATION LISIBLE
% ============================================================================

justification(Panne, Texte) :-
    symptomes_requis(Panne, Ss),
    findall(L, (member(S, Ss), libelle_symptome(S, L)), Libelles),
    atomic_list_concat(Libelles, ' + ', Texte).

% ============================================================================
% 7. CATALOGUES POUR L'API
% ============================================================================

catalogue_pannes(Pannes) :-
    findall(panne(P, L, G, R, E),
            ( clause(diagnostic(P), _),
              libelle_panne(P, L),
              gravite(P, G),
              reparation(P, R),
              explication(P, E) ),
            Pannes).

catalogue_symptomes(Symptomes) :-
    findall(symptome(S, C, L),
            ( symptome_categorie(S, C),
              libelle_symptome(S, L) ),
            Symptomes).

categories(Categories) :-
    findall(C, symptome_categorie(_, C), Cs0),
    sort(Cs0, Categories).

% ============================================================================
% 8. FICHES DESCRIPTIVES D'UNE PANNE
% ----------------------------------------------------------------------------
% Point d'entree unique pour le pont Python : chaque clause renvoie une cle
% stable et une valeur atomique, ce que pyswip convertit sans difficulte.
% Les champs absents sont simplement omis : aucun echec d'inference.
% ============================================================================

fiche_panne(P, categorie, V) :- categorie_panne(P, V).
fiche_panne(P, composants, V) :- composant_panne(P, V).
fiche_panne(P, controles, V) :- controle(P, V).
fiche_panne(P, preventions, V) :- prevention(P, V).
fiche_panne(P, pieces, V) :- piece(P, V).
fiche_panne(P, cout, V) :- cout(P, V).
fiche_panne(P, duree, V) :- duree(P, V).
fiche_panne(P, pannes_associees, V) :- panne_associee(P, V).

% ============================================================================
% 9. CONTROLE QUALITE DE LA BASE
% ============================================================================
% Utilitaires utilises par les tests plunit : ils ne participent pas au
% diagnostic et ne modifient aucun fait.

symptome_utilise(S) :-
    clause(diagnostic(_), Body),
    ( condition_atom(Body, symptome_present(S))
    ; S == batterie_normale,
      condition_atom(Body, batterie_normale)
    ).

symptome_orphelin(S) :-
    symptome_categorie(S, _),
    \+ symptome_utilise(S).

panne_complete(P) :-
    clause(diagnostic(P), _),
    libelle_panne(P, _),
    gravite(P, _),
    reparation(P, _),
    explication(P, _),
    categorie_panne(P, _),
    composant_panne(P, _),
    controle(P, _),
    prevention(P, _),
    piece(P, _),
    cout(P, _),
    duree(P, _).

% ============================================================================
% FIN DU MOTEUR D'INFERENCE
% ============================================================================
