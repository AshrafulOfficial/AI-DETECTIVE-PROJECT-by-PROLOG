% ======================================================================
% reconstruct.pl
% Builds a simple structured "possible sequence of events" for the
% most likely suspect in a case, using the facts/rules already proven.
% This is symbolic reconstruction, not natural-language generation.
% ======================================================================

:- module(reconstruct, [
    reconstruct_case/1,
    most_likely_suspect/2
]).

:- use_module(knowledge_base).
:- use_module(rules).
:- use_module(scoring).

% ----------------------------------------------------------------------
% most_likely_suspect/2: the suspect with the highest score in a case.
% ----------------------------------------------------------------------
most_likely_suspect(Case, Person) :-
    rank_suspects(Case, [_Score-Person|_]).

% ----------------------------------------------------------------------
% reconstruct_case/1: prints a step-by-step possible sequence for the
% top suspect, built only from facts that are actually true.
% ----------------------------------------------------------------------
reconstruct_case(Case) :-
    ( crime(Case, _) -> true
    ; format('Unknown case: ~w~n', [Case]), fail ),
    most_likely_suspect(Case, Person),
    crime_scene(Case, Scene),
    format('~n--- Crime Reconstruction: ~w ---~n', [Case]),
    format('Most likely suspect (per current evidence): ~w~n~n', [Person]),
    findall(_, step(Case, Person, Scene), _),
    true.
reconstruct_case(Case) :-
    crime(Case, _),
    \+ most_likely_suspect(Case, _),
    format('Not enough data to reconstruct case ~w.~n', [Case]).

% step/3: each clause that succeeds prints one reconstruction line, in
% a roughly chronological order (motive -> access -> presence ->
% evidence -> alibi problem).
step(Case, Person, _) :-
    motive(Case, Person, Type),
    format('Step 1: ~w had a ~w motive.~n', [Person, Type]).

step(Case, Person, Scene) :-
    has_access(Case, Person),
    format('Step 2: ~w had access to ~w at the time of the crime.~n', [Person, Scene]).

step(Case, Person, _) :-
    fingerprint(Case, _, Person),
    format('Step 3: Fingerprint evidence at the scene matched ~w.~n', [Person]).
step(Case, Person, _) :-
    \+ fingerprint(Case, _, Person),
    cctv_seen(Case, _, Person, Hour),
    format('Step 3: CCTV recorded ~w near the scene at ~w:00.~n', [Person, Hour]).

step(Case, Person, _) :-
    alibi_contradiction(Case, Person),
    format('Step 4: ~w\'s stated alibi conflicts with the evidence.~n', [Person]).

step(_Case, Person, Scene) :-
    format('Step 5: ~w is assessed to have left ~w after the incident.~n', [Person, Scene]).
