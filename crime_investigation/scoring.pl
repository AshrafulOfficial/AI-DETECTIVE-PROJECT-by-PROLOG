% ======================================================================
% scoring.pl
% Fictional heuristic evidence-weighting system. This is NOT a
% statistically valid probability model -- it is a simple educational
% scoring scheme built with Prolog arithmetic (is/2) to demonstrate how
% symbolic facts can be converted into a numeric ranking.
% ======================================================================

:- module(scoring, [
    suspect_score/3,
    suspect_level/2,
    rank_suspects/2
]).

:- use_module(knowledge_base).
:- use_module(rules).
:- use_module(library(lists)).

% ----------------------------------------------------------------------
% POINT VALUES for each type of evidence / circumstance.
% ----------------------------------------------------------------------
points(motive,         2).
points(access,         3).
points(fingerprint,    5).
points(cctv,           4).
points(footprint,      3).
points(weapon,         5).
points(invalid_alibi,  4).
points(witness_conflict, 2).
points(financial,      2).
points(behavior,       2).

% ----------------------------------------------------------------------
% score_component/3: succeeds once for every criterion that is TRUE
% for a given (Case, Person), yielding that criterion's point value.
% Using multiple clauses + findall lets us "sum only what applies"
% without hand-writing a long chain of if-then-else.
% ----------------------------------------------------------------------
score_component(Case, Person, Pts) :-
    has_motive(Case, Person), points(motive, Pts).
score_component(Case, Person, Pts) :-
    has_access(Case, Person), points(access, Pts).
score_component(Case, Person, Pts) :-
    fingerprint(Case, _, Person), points(fingerprint, Pts).
score_component(Case, Person, Pts) :-
    cctv_seen(Case, _, Person, _), points(cctv, Pts).
score_component(Case, Person, Pts) :-
    footprint(Case, _, Person), points(footprint, Pts).
score_component(Case, Person, Pts) :-
    weapon_found(Case, _, Person), points(weapon, Pts).
score_component(Case, Person, Pts) :-
    alibi_invalid(Case, Person), points(invalid_alibi, Pts).
score_component(Case, Person, Pts) :-
    witness_statement(Case, WId, Person, _, _),
    witness_conflict(Case, WId),
    points(witness_conflict, Pts).
score_component(Case, Person, Pts) :-
    financial_problem(Case, Person), points(financial, Pts).
score_component(Case, Person, Pts) :-
    suspicious_behavior(Case, Person, _), points(behavior, Pts).

% ----------------------------------------------------------------------
% suspect_score/3: total score = sum of every applicable component.
% ----------------------------------------------------------------------
suspect_score(Case, Person, Score) :-
    suspect(Case, Person),
    findall(Pts, score_component(Case, Person, Pts), PtsList),
    sum_list(PtsList, Score).

% ----------------------------------------------------------------------
% suspect_level/2: converts a numeric score into a risk category.
% 0-3 Low | 4-7 Moderate | 8-12 High | 13+ Very High
% ----------------------------------------------------------------------
suspect_level(Score, 'Low Suspicion')       :- Score >= 0,  Score =< 3.
suspect_level(Score, 'Moderate Suspicion')  :- Score >= 4,  Score =< 7.
suspect_level(Score, 'High Suspicion')      :- Score >= 8,  Score =< 12.
suspect_level(Score, 'Very High Suspicion') :- Score >= 13.

% ----------------------------------------------------------------------
% rank_suspects/2: returns Person-Score pairs for a case, sorted from
% highest to lowest score. Demonstrates list processing + sorting.
% ----------------------------------------------------------------------
rank_suspects(Case, RankedList) :-
    findall(Score-Person,
            ( suspect(Case, Person), suspect_score(Case, Person, Score) ),
            Pairs),
    sort(0, @>=, Pairs, RankedList).
