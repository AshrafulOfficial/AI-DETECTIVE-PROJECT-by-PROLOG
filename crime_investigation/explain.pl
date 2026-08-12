% ======================================================================
% explain.pl
% Explainable-AI layer. Instead of just printing a name, the system
% justifies WHY a person is suspicious by listing which rules fired.
% ======================================================================

:- module(explain, [
    reason_for_suspicion/3,
    why_suspect/2,
    explain_score/2
]).

:- use_module(knowledge_base).
:- use_module(rules).
:- use_module(scoring).

% ----------------------------------------------------------------------
% reason_for_suspicion/3: collects a list of human-readable reason
% strings explaining why a person is (or isn't) suspicious in a case.
% ----------------------------------------------------------------------
reason_for_suspicion(Case, Person, Reasons) :-
    findall(Reason, reason(Case, Person, Reason), Reasons).

reason(Case, Person, Reason) :-
    motive(Case, Person, Type),
    format(atom(Reason), 'Has a ~w motive.', [Type]).
reason(Case, Person, 'Had access to the crime scene at the time of the crime.') :-
    has_access(Case, Person).
reason(Case, Person, 'Fingerprint evidence found at the scene matches this person.') :-
    fingerprint(Case, _, Person).
reason(Case, Person, Reason) :-
    cctv_seen(Case, _, Person, Hour),
    format(atom(Reason), 'CCTV placed this person near the scene at ~w:00.', [Hour]).
reason(Case, Person, 'Footprint evidence at the scene matches this person.') :-
    footprint(Case, _, Person).
reason(Case, Person, 'A weapon linked to the crime was traced to this person.') :-
    weapon_found(Case, _, Person).
reason(Case, Person, 'Has a known financial problem (possible motive).') :-
    financial_problem(Case, Person).
reason(Case, Person, Reason) :-
    suspicious_behavior(Case, Person, Desc),
    format(atom(Reason), 'Exhibited suspicious behavior: ~w.', [Desc]).
reason(Case, Person, Reason) :-
    alibi_contradiction(Case, Person),
    alibi(Case, Person, Place, Hour),
    crime_scene(Case, Scene),
    format(atom(Reason),
        'Alibi is inconsistent: claimed to be at ~w at ~w:00, but evidence places them at ~w.',
        [Place, Hour, Scene]).
reason(Case, Person, 'Alibi places them AT the crime scene during the crime -- it does not clear them.') :-
    alibi(Case, Person, Scene, Time),
    crime_scene(Case, Scene),
    crime_time(Case, Time),
    \+ alibi_contradiction(Case, Person).
reason(Case, Person, 'No alibi was ever provided for this person.') :-
    no_alibi(Case, Person).

% ----------------------------------------------------------------------
% why_suspect/2: prints a full explanation to the console.
% ----------------------------------------------------------------------
why_suspect(Case, Person) :-
    ( suspect(Case, Person)
    -> true
    ;  format('~w is not a listed suspect in case ~w.~n', [Person, Case]), fail
    ),
    suspect_score(Case, Person, Score),
    suspect_level(Score, Level),
    format('~n--- Why is ~w suspected? (Case: ~w) ---~n', [Person, Case]),
    reason_for_suspicion(Case, Person, Reasons),
    ( Reasons == []
    -> format('  No supporting evidence or motive was found for ~w.~n', [Person])
    ;  print_numbered(Reasons, 1)
    ),
    format('Total Score: ~w  =>  Risk Level: ~w~n', [Score, Level]).
why_suspect(_, _).  % always succeed even if the "fail" branch above ran

print_numbered([], _).
print_numbered([R|Rs], N) :-
    format('  ~w. ~w~n', [N, R]),
    N1 is N + 1,
    print_numbered(Rs, N1).

% ----------------------------------------------------------------------
% explain_score/2: prints just the numeric score breakdown for a
% person, without the free-text reasons.
% ----------------------------------------------------------------------
explain_score(Case, Person) :-
    suspect_score(Case, Person, Score),
    suspect_level(Score, Level),
    format('~w -> Score: ~w (~w)~n', [Person, Score, Level]).
