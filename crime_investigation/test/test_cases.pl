% ======================================================================
% test_cases.pl
% Run with:  swipl -g run_tests -t halt test/test_cases.pl
% (run from the crime_investigation/ folder)
% Demonstrates 15 representative queries covering every major module.
% ======================================================================

:- use_module('../knowledge_base').
:- use_module('../rules').
:- use_module('../scoring').
:- use_module('../explain').
:- use_module('../recommend').
:- use_module('../reconstruct').
:- use_module(library(solution_sequences)).

run_tests :-
    format('~n============ TEST 1: List all suspects, case 1 ============~n'),
    forall(distinct(X, suspect(museum_theft, X)), format('suspect: ~w~n', [X])),

    format('~n============ TEST 2: Who has a motive? ============~n'),
    forall(distinct(X, has_motive(museum_theft, X)), format('has_motive: ~w~n', [X])),

    format('~n============ TEST 3: Who had access? ============~n'),
    forall(distinct(X, has_access(museum_theft, X)), format('has_access: ~w~n', [X])),

    format('~n============ TEST 4: Evidence linkage ============~n'),
    forall(distinct(X, evidence_linked(museum_theft, X)), format('evidence_linked: ~w~n', [X])),

    format('~n============ TEST 5: Alibi validity ============~n'),
    forall(suspect(museum_theft, X),
           ( ( alibi_invalid(museum_theft, X) -> Status = invalid
             ; alibi_valid(museum_theft, X)   -> Status = valid
             ; Status = none ),
             format('~w alibi: ~w~n', [X, Status]) )),

    format('~n============ TEST 6: Strong suspects ============~n'),
    forall(distinct(X, strong_suspect(museum_theft, X)), format('strong_suspect: ~w~n', [X])),

    format('~n============ TEST 7: Suspect scores ============~n'),
    forall(suspect(museum_theft, X),
           ( suspect_score(museum_theft, X, S),
             format('~w score: ~w~n', [X, S]) )),

    format('~n============ TEST 8: suspect_level/2 samples ============~n'),
    forall(member(S, [2, 6, 10, 15]),
           ( suspect_level(S, L), format('score ~w -> ~w~n', [S, L]) )),

    format('~n============ TEST 9: Suspect ranking ============~n'),
    rank_suspects(museum_theft, Ranked),
    format('~w~n', [Ranked]),

    format('~n============ TEST 10: Most likely suspect ============~n'),
    most_likely_suspect(museum_theft, Top),
    format('most_likely_suspect: ~w~n', [Top]),

    format('~n============ TEST 11: Contradiction detection ============~n'),
       ( alibi_contradiction(museum_theft, ashraful)
       -> format('alibi_contradiction(museum_theft, ashraful): TRUE~n')
       ;  format('alibi_contradiction(museum_theft, ashraful): FALSE~n') ),

    format('~n============ TEST 12: Investigation recommendations ============~n'),
    all_recommendations(museum_theft, Recs),
    format('~w~n', [Recs]),

    format('~n============ TEST 13: Why suspect explanation ============~n'),
       why_suspect(museum_theft, ashraful),

    format('~n============ TEST 14: Crime reconstruction ============~n'),
    reconstruct_case(museum_theft),

    format('~n============ TEST 15: Second case (laptop_theft) ranking ============~n'),
    rank_suspects(laptop_theft, Ranked2),
    format('~w~n', [Ranked2]),

    format('~n============ ALL TESTS COMPLETED ============~n').
