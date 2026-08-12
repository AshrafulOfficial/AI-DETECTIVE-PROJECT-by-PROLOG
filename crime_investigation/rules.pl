% ======================================================================
% rules.pl
% Core inference rules: motive, access/opportunity, evidence linkage,
% alibi verification, contradiction detection, witness reliability.
% Demonstrates: rules, unification, negation as failure (\+), recursion
% over lists, and compound reasoning built from simple facts.
% ======================================================================

:- module(rules, [
    has_motive/2,
    has_access/2,
    present_at_scene/2,
    evidence_linked/2,
    evidence_list/3,
    alibi_contradiction/2,
    alibi_invalid/2,
    alibi_valid/2,
    no_alibi/2,
    witness_conflict/2,
    reliable_witness/2,
    strong_suspect/2,
    moderate_suspect/2,
    weak_suspect/2,
    all_suspects_of_case/2
]).

:- use_module(knowledge_base).

% ----------------------------------------------------------------------
% MOTIVE
% ----------------------------------------------------------------------
% has_motive/2: true if the person has any recorded motive in the case.
has_motive(Case, Person) :-
    motive(Case, Person, _).

% ----------------------------------------------------------------------
% ACCESS / OPPORTUNITY
% ----------------------------------------------------------------------
% has_access/2: person was physically at the crime scene at the exact
% hour the crime happened (strongest form of opportunity).
has_access(Case, Person) :-
    crime_scene(Case, Scene),
    crime_time(Case, Time),
    person_location(Person, Scene, Time).

% present_at_scene/2: person was seen at the crime scene at ANY
% recorded hour (broader "was in the area" notion).
present_at_scene(Case, Person) :-
    suspect(Case, Person),
    crime_scene(Case, Scene),
    person_location(Person, Scene, _).

% ----------------------------------------------------------------------
% EVIDENCE LINKAGE
% ----------------------------------------------------------------------
% evidence_linked/2: true if ANY physical/digital evidence ties the
% person to the case (fingerprint, footprint, or CCTV sighting).
evidence_linked(Case, Person) :-
    fingerprint(Case, _, Person).
evidence_linked(Case, Person) :-
    footprint(Case, _, Person).
evidence_linked(Case, Person) :-
    cctv_seen(Case, _, Person, _).

% evidence_list/3: collects ALL evidence tags linking a person to a
% case as a list, e.g. [fingerprint, cctv]. Demonstrates list building
% with findall/3 and recursion-friendly aggregation.
evidence_list(Case, Person, Evidence) :-
    findall(Tag, evidence_tag(Case, Person, Tag), Evidence).

evidence_tag(Case, Person, fingerprint) :- fingerprint(Case, _, Person).
evidence_tag(Case, Person, footprint)   :- footprint(Case, _, Person).
evidence_tag(Case, Person, cctv)        :- cctv_seen(Case, _, Person, _).
evidence_tag(Case, Person, weapon)      :- weapon_found(Case, _, Person).
evidence_tag(Case, Person, behavior)    :- suspicious_behavior(Case, Person, _).
evidence_tag(Case, Person, financial)   :- financial_problem(Case, Person).

% ----------------------------------------------------------------------
% ALIBI VERIFICATION
% ----------------------------------------------------------------------
% alibi_contradiction/2: the person claims to have been somewhere other
% than the crime scene at the crime hour, but evidence (CCTV or a
% witness) places them AT the crime scene at that same hour.
alibi_contradiction(Case, Person) :-
    alibi(Case, Person, ClaimedPlace, ClaimedHour),
    crime_scene(Case, Scene),
    crime_time(Case, Time),
    ClaimedHour =:= Time,
    ClaimedPlace \= Scene,
    once(( cctv_seen(Case, _, Person, Time)
         ; witness_statement(Case, _, Person, Scene, Time)
         )).

% alibi_invalid/2: an alibi that is either contradicted by evidence,
% or that itself places the person AT the crime scene at crime time
% (i.e. the "alibi" doesn't actually excuse them).
alibi_invalid(Case, Person) :-
    alibi_contradiction(Case, Person).
alibi_invalid(Case, Person) :-
    alibi(Case, Person, Scene, Time),
    crime_scene(Case, Scene),
    crime_time(Case, Time).

% alibi_valid/2: person has a stated alibi and it is NOT invalid.
% Uses negation as failure (\+).
alibi_valid(Case, Person) :-
    alibi(Case, Person, _, _),
    \+ alibi_invalid(Case, Person).

% no_alibi/2: suspect never gave any alibi at all.
no_alibi(Case, Person) :-
    suspect(Case, Person),
    \+ alibi(Case, Person, _, _).

% ----------------------------------------------------------------------
% WITNESS ANALYSIS
% ----------------------------------------------------------------------
% witness_conflict/2: a witness statement about a person's location
% disagrees with that person's own alibi at the same hour.
witness_conflict(Case, WitnessId) :-
    witness_statement(Case, WitnessId, Person, WPlace, WHour),
    alibi(Case, Person, APlace, AHour),
    WHour =:= AHour,
    WPlace \= APlace.

% reliable_witness/2: simple educational heuristic -- a witness is
% considered reliable if they were near the scene, and their statement
% does not conflict with itself.
reliable_witness(Case, WitnessId) :-
    witness_near_scene(Case, WitnessId),
    \+ witness_conflict(Case, WitnessId).

% ----------------------------------------------------------------------
% SUSPECT CLASSIFICATION (rule-based, not yet numeric scoring)
% ----------------------------------------------------------------------
% strong_suspect/2: has motive AND access AND linked evidence AND an
% invalid/contradicted alibi.
strong_suspect(Case, Person) :-
    suspect(Case, Person),
    has_motive(Case, Person),
    has_access(Case, Person),
    once(evidence_linked(Case, Person)),
    alibi_invalid(Case, Person).

% moderate_suspect/2: meets some but not all strong-suspect criteria.
moderate_suspect(Case, Person) :-
    suspect(Case, Person),
    \+ strong_suspect(Case, Person),
    once(( has_motive(Case, Person) ; evidence_linked(Case, Person) )),
    present_at_scene(Case, Person).

% weak_suspect/2: a suspect who is neither strong nor moderate.
weak_suspect(Case, Person) :-
    suspect(Case, Person),
    \+ strong_suspect(Case, Person),
    \+ moderate_suspect(Case, Person).

% ----------------------------------------------------------------------
% UTILITY
% ----------------------------------------------------------------------
% all_suspects_of_case/2: collects all suspects in a case as a list.
all_suspects_of_case(Case, Suspects) :-
    findall(P, suspect(Case, P), Suspects).
