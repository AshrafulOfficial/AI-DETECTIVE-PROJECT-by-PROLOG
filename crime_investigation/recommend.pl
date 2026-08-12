% ======================================================================
% recommend.pl
% Suggests what the detective should investigate next, based on gaps
% in the current knowledge base for a case (missing evidence types,
% suspects with no alibi, etc.).
% ======================================================================

:- module(recommend, [
    recommend_investigation/2,
    all_recommendations/2
]).

:- use_module(knowledge_base).
:- use_module(rules).

% ----------------------------------------------------------------------
% Case-wide gaps: no fingerprint evidence collected at all.
% ----------------------------------------------------------------------
recommend_investigation(Case, fingerprint_analysis) :-
    crime(Case, _),
    \+ fingerprint(Case, _, _).

recommend_investigation(Case, check_cctv) :-
    crime(Case, _),
    \+ cctv_seen(Case, _, _, _).

recommend_investigation(Case, compare_footprints) :-
    crime(Case, _),
    \+ footprint(Case, _, _).

recommend_investigation(Case, interview_more_witnesses) :-
    crime(Case, _),
    findall(W, witness_statement(Case, W, _, _, _), Ws),
    length(Ws, N),
    N < 2.

% ----------------------------------------------------------------------
% Per-suspect gaps.
% ----------------------------------------------------------------------
recommend_investigation(Case, verify_alibi(Person)) :-
    suspect(Case, Person),
    no_alibi(Case, Person).

recommend_investigation(Case, investigate_motive(Person)) :-
    suspect(Case, Person),
    \+ has_motive(Case, Person),
    ( evidence_linked(Case, Person) ; has_access(Case, Person) ).

recommend_investigation(Case, recheck_evidence(Person)) :-
    suspect(Case, Person),
    has_motive(Case, Person),
    \+ evidence_linked(Case, Person).

% ----------------------------------------------------------------------
% all_recommendations/2: collects every recommendation for a case as
% a list (useful for the full report).
% ----------------------------------------------------------------------
all_recommendations(Case, Recs) :-
    findall(R, recommend_investigation(Case, R), Recs0),
    sort(Recs0, Recs).   % remove duplicates
