% ======================================================================
% menu.pl
% Interactive console menu + full case report generator.
% Uses a dynamic predicate to remember which case is "selected",
% demonstrating dynamic predicates / mutable state in Prolog.
% ======================================================================

:- module(menu, [
    start/0,
    full_report/1
]).

:- use_module(knowledge_base).
:- use_module(rules).
:- use_module(scoring).
:- use_module(explain).
:- use_module(recommend).
:- use_module(reconstruct).

:- dynamic current_case/1.

% ----------------------------------------------------------------------
% ENTRY POINT
% ----------------------------------------------------------------------
start :-
    format('~n=========================================~n'),
    format(' AI DETECTIVE & CRIME INVESTIGATION SYSTEM~n'),
    format(' (Educational Rule-Based Expert System -- SWI-Prolog)~n'),
    format(' All cases and evidence are fictional.~n'),
    format('=========================================~n'),
    menu_loop.

menu_loop :-
    print_menu,
    read(Choice),
    ( handle_choice(Choice) -> true ; true ),
    ( Choice == 0 -> true ; menu_loop ).

print_menu :-
    ( current_case(C) -> format('~n[Current case: ~w]~n', [C]) ; format('~n[No case selected]~n', []) ),
    format('1. List Cases~n'),
    format('2. Select Case~n'),
    format('3. List Suspects~n'),
    format('4. View Evidence~n'),
    format('5. Analyze Suspects (strong/moderate/weak)~n'),
    format('6. Check Alibis~n'),
    format('7. Detect Contradictions~n'),
    format('8. Show Suspect Ranking~n'),
    format('9. Reconstruct Crime~n'),
    format('10. Investigation Recommendations~n'),
    format('11. Full Investigation Report~n'),
    format('12. Why is X suspected? (explain)~n'),
    format('0. Exit~n'),
    format('Enter choice: ').

% ----------------------------------------------------------------------
% CHOICE HANDLERS
% ----------------------------------------------------------------------
handle_choice(1) :- list_cases.
handle_choice(2) :- select_case.
handle_choice(3) :- with_case(list_suspects).
handle_choice(4) :- with_case(view_evidence).
handle_choice(5) :- with_case(analyze_suspects).
handle_choice(6) :- with_case(check_alibis).
handle_choice(7) :- with_case(detect_contradictions).
handle_choice(8) :- with_case(show_ranking).
handle_choice(9) :- with_case(reconstruct_case).
handle_choice(10) :- with_case(show_recommendations).
handle_choice(11) :- with_case(full_report).
handle_choice(12) :- with_case(ask_why).
handle_choice(0) :- format('~nExiting. Goodbye, Detective.~n').
handle_choice(_) :- format('Invalid choice, try again.~n').

% with_case/1: runs Goal(Case) only if a case is selected.
with_case(Goal) :-
    ( current_case(Case)
    -> G =.. [Goal, Case], call(G)
    ;  format('No case selected. Choose option 2 first.~n')
    ).

% ----------------------------------------------------------------------
% OPTION 1: LIST CASES
% ----------------------------------------------------------------------
list_cases :-
    all_cases(Cases),
    format('~nAvailable Cases:~n'),
    forall(member(C, Cases), (case_title(C, T), format('  - ~w : ~w~n', [C, T]))).

% ----------------------------------------------------------------------
% OPTION 2: SELECT CASE
% ----------------------------------------------------------------------
select_case :-
    list_cases,
    format('~nType the case atom (e.g. museum_theft.) and press Enter: '),
    read(Case),
    ( crime(Case, _)
    -> retractall(current_case(_)), asserta(current_case(Case)),
       format('Case "~w" selected.~n', [Case])
    ;  format('Unknown case.~n')
    ).

% ----------------------------------------------------------------------
% OPTION 3: LIST SUSPECTS
% ----------------------------------------------------------------------
list_suspects(Case) :-
    all_suspects_of_case(Case, Suspects),
    format('~nSuspects in ~w:~n', [Case]),
    forall(member(S, Suspects), format('  - ~w~n', [S])).

% ----------------------------------------------------------------------
% OPTION 4: VIEW EVIDENCE
% ----------------------------------------------------------------------
view_evidence(Case) :-
    format('~nEvidence in ~w:~n', [Case]),
    all_suspects_of_case(Case, Suspects),
    forall(member(S, Suspects),
           ( evidence_list(Case, S, Ev),
             format('  ~w: ~w~n', [S, Ev]) )).

% ----------------------------------------------------------------------
% OPTION 5: ANALYZE SUSPECTS
% ----------------------------------------------------------------------
analyze_suspects(Case) :-
    format('~nSuspect Classification for ~w:~n', [Case]),
    all_suspects_of_case(Case, Suspects),
    forall(member(S, Suspects), print_classification(Case, S)).

print_classification(Case, S) :-
    ( strong_suspect(Case, S)   -> Class = 'STRONG'
    ; moderate_suspect(Case, S) -> Class = 'MODERATE'
    ; Class = 'WEAK' ),
    format('  ~w -> ~w SUSPECT~n', [S, Class]).

% ----------------------------------------------------------------------
% OPTION 6: CHECK ALIBIS
% ----------------------------------------------------------------------
check_alibis(Case) :-
    format('~nAlibi Status for ~w:~n', [Case]),
    all_suspects_of_case(Case, Suspects),
    forall(member(S, Suspects), print_alibi_status(Case, S)).

print_alibi_status(Case, S) :-
    ( no_alibi(Case, S) -> format('  ~w -> NO ALIBI PROVIDED~n', [S])
    ; alibi_invalid(Case, S) -> format('  ~w -> ALIBI INVALID~n', [S])
    ; format('  ~w -> ALIBI VALID~n', [S]) ).

% ----------------------------------------------------------------------
% OPTION 7: DETECT CONTRADICTIONS
% ----------------------------------------------------------------------
detect_contradictions(Case) :-
    format('~nContradictions in ~w:~n', [Case]),
    all_suspects_of_case(Case, Suspects),
    ( forall(member(S, Suspects), report_alibi_contradiction(Case, S)) ; true ),
    ( forall(witness_statement(Case, W, _, _, _), report_witness_conflict(Case, W)) ; true ).

report_alibi_contradiction(Case, S) :-
    ( alibi_contradiction(Case, S)
    -> alibi(Case, S, Place, Hour), crime_scene(Case, Scene),
       format('  ALIBI CONTRADICTION: ~w claimed ~w at ~w:00, but evidence places them at ~w.~n',
              [S, Place, Hour, Scene])
    ;  true ).

report_witness_conflict(Case, W) :-
    ( witness_conflict(Case, W)
    -> format('  WITNESS CONFLICT: statement ~w conflicts with the suspect\'s own alibi.~n', [W])
    ;  true ).

% ----------------------------------------------------------------------
% OPTION 8: SHOW SUSPECT RANKING
% ----------------------------------------------------------------------
show_ranking(Case) :-
    rank_suspects(Case, Ranked),
    format('~nSuspect Ranking for ~w:~n', [Case]),
    print_ranked(Ranked, 1).

print_ranked([], _).
print_ranked([Score-Person|Rest], N) :-
    suspect_level(Score, Level),
    format('  ~w. ~w -- Score: ~w (~w)~n', [N, Person, Score, Level]),
    N1 is N + 1,
    print_ranked(Rest, N1).

% ----------------------------------------------------------------------
% OPTION 9: RECONSTRUCT CRIME  (delegates to reconstruct.pl)
% ----------------------------------------------------------------------
% reconstruct_case/1 already defined & exported by reconstruct.pl

% ----------------------------------------------------------------------
% OPTION 10: RECOMMENDATIONS
% ----------------------------------------------------------------------
show_recommendations(Case) :-
    all_recommendations(Case, Recs),
    format('~nInvestigation Recommendations for ~w:~n', [Case]),
    ( Recs == []
    -> format('  No further leads suggested -- evidence appears complete.~n')
    ;  forall(member(R, Recs), format('  - ~w~n', [R])) ).

% ----------------------------------------------------------------------
% OPTION 11: FULL REPORT
% ----------------------------------------------------------------------
full_report(Case) :-
    crime(Case, CrimeType),
    victim(Case, Victim),
    case_title(Case, Title),
    format('~n=========================================~n'),
    format('CASE INVESTIGATION REPORT~n'),
    format('=========================================~n'),
    format('Case:   ~w~n', [Title]),
    format('Crime:  ~w~n', [CrimeType]),
    format('Victim: ~w~n', [Victim]),
    format('-----------------------------------------~n'),
    format('SUSPECT ANALYSIS~n'),
    format('-----------------------------------------~n'),
    rank_suspects(Case, Ranked),
    print_full_ranked(Case, Ranked, 1),
    format('-----------------------------------------~n'),
    format('CONTRADICTIONS~n'),
    format('-----------------------------------------~n'),
    detect_contradictions(Case),
    format('-----------------------------------------~n'),
    format('RECOMMENDATIONS~n'),
    format('-----------------------------------------~n'),
    show_recommendations(Case),
    format('-----------------------------------------~n'),
    format('CONCLUSION~n'),
    format('-----------------------------------------~n'),
    ( Ranked = [_-Top|_]
    -> format('Most likely suspect according to the system\'s rules: ~w~n', [Top])
    ;  format('No suspect could be determined from current evidence.~n') ),
    format('(This conclusion is a heuristic result of the knowledge base~n'),
    format(' and inference rules -- it is NOT a real determination of guilt.)~n'),
    format('=========================================~n').

print_full_ranked(_, [], _).
print_full_ranked(Case, [Score-Person|Rest], N) :-
    suspect_level(Score, Level),
    format('~n~w. ~w~n', [N, Person]),
    format('Score: ~w~n', [Score]),
    format('Risk Level: ~w~n', [Level]),
    format('Reason:~n'),
    reason_for_suspicion(Case, Person, Reasons),
    forall(member(R, Reasons), format('  - ~w~n', [R])),
    N1 is N + 1,
    print_full_ranked(Case, Rest, N1).

% ----------------------------------------------------------------------
% OPTION 12: WHY IS X SUSPECTED?
% ----------------------------------------------------------------------
ask_why(Case) :-
    format('Enter suspect name (e.g. ashraful.): '),
    read(Person),
    why_suspect(Case, Person).
