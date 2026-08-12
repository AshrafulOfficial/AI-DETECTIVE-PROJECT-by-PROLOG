% ======================================================================
% knowledge_base.pl
% Fictional facts for the AI Detective & Crime Investigation System.
% All cases, people, and evidence below are entirely fictional and
% created only for educational demonstration of Prolog / rule-based
% reasoning. Nothing here represents real forensic procedure.
% ======================================================================

:- module(knowledge_base, [
    case_title/2,
    all_cases/1,
    crime/2,
    victim/2,
    crime_scene/2,
    crime_time/2,
    suspect/2,
    relationship/3,
    person_location/3,
    fingerprint/3,
    footprint/3,
    cctv_seen/4,
    weapon_found/3,
    stolen_object/2,
    financial_problem/2,
    suspicious_behavior/3,
    motive/3,
    alibi/4,
    witness_statement/5,
    witness_knows_victim/2,
    witness_near_scene/2
]).

:- discontiguous
       ( crime/2, victim/2, crime_scene/2, crime_time/2, suspect/2,
         relationship/3, person_location/3, fingerprint/3, cctv_seen/4,
         stolen_object/2, suspicious_behavior/3, motive/3, alibi/4,
         witness_statement/5, witness_knows_victim/2, witness_near_scene/2
       ).

% weapon_found/3 has no facts in either fictional case (theft cases,
% not violent crimes) -- declared dynamic so calls to it simply fail
% instead of raising an existence_error.
:- dynamic weapon_found/3.

% ----------------------------------------------------------------------
% CASE LIST (used by the menu to let the user pick a case)
% ----------------------------------------------------------------------
case_title(museum_theft, 'The Museum Diamond Theft').
case_title(laptop_theft, 'The Vanishing Laptop').

all_cases([museum_theft, laptop_theft]).

% ======================================================================
% CASE 1: museum_theft  -- "The Museum Diamond Theft"
% ======================================================================

crime(museum_theft, theft).
victim(museum_theft, jahid).
crime_scene(museum_theft, museum).
crime_time(museum_theft, 21).   % 21:00 (9 PM), used as an hour 0-23

suspect(museum_theft, ashraful).
suspect(museum_theft, rakib).
suspect(museum_theft, kamal).

relationship(ashraful,   jahid, employee).
relationship(rakib,      jahid, friend).
relationship(kamal,      jahid, rival).

% --- Movements: person_location(Person, Place, Hour) ---
person_location(ashraful,   museum,     20).
person_location(ashraful,   museum,     21).
person_location(rakib,      restaurant, 20).
person_location(rakib,      restaurant, 21).
person_location(kamal,      museum,     21).

% --- Physical / digital / behavioral evidence ---
% fingerprint(Case, EvidenceId, Person)
fingerprint(museum_theft, e1, ashraful).
% footprint(Case, EvidenceId, Person)
footprint(museum_theft, e2, rakib).
% cctv_seen(Case, EvidenceId, Person, Hour)
cctv_seen(museum_theft, e3, ashraful, 21).
cctv_seen(museum_theft, e3, kamal,    21).
% weapon_found(Case, EvidenceId, Person)  -- not used in a theft case
% stolen_object(Case, Object)
stolen_object(museum_theft, diamond).
% financial_problem(Case, Person)
financial_problem(museum_theft, ashraful).
% suspicious_behavior(Case, Person, Description)
suspicious_behavior(museum_theft, kamal, 'argued with victim one week before theft').

% --- Motive ---
motive(museum_theft, ashraful, financial).
motive(museum_theft, kamal,    revenge).

% --- Alibi: alibi(Case, Person, ClaimedPlace, ClaimedHour) ---
alibi(museum_theft, ashraful, home,       21).
alibi(museum_theft, rakib,    restaurant, 21).
alibi(museum_theft, kamal,    museum,     21).   % Kamal admits presence

% --- Witness statements: witness_statement(Case, WitnessId, AboutPerson, Place, Hour) ---
witness_statement(museum_theft, w1, ashraful, museum, 21).
witness_statement(museum_theft, w2, rakib,    restaurant, 21).

% witness_knows_victim(Case, WitnessId)
witness_knows_victim(museum_theft, w1).
% witness_near_scene(Case, WitnessId)
witness_near_scene(museum_theft, w1).


% ======================================================================
% CASE 2: laptop_theft -- "The Vanishing Laptop"
% ======================================================================

crime(laptop_theft, theft).
victim(laptop_theft, sara).
crime_scene(laptop_theft, lab).
crime_time(laptop_theft, 15).   % 3 PM

suspect(laptop_theft, rafi).
suspect(laptop_theft, mina).
suspect(laptop_theft, tanvir).

relationship(rafi,   sara, classmate).
relationship(mina,   sara, labmate).
relationship(tanvir, sara, stranger).

person_location(rafi,   lab,     14).
person_location(rafi,   lab,     15).
person_location(mina,   library, 14).
person_location(mina,   library, 15).
person_location(tanvir, lab,     15).

fingerprint(laptop_theft, e4, rafi).
cctv_seen(laptop_theft, e5, rafi,   15).
stolen_object(laptop_theft, laptop).
suspicious_behavior(laptop_theft, rafi, 'was seen selling a similar laptop online next day').

motive(laptop_theft, rafi, financial).

alibi(laptop_theft, rafi,   lab,     15).  % Rafi admits being in lab (weak alibi)
alibi(laptop_theft, mina,   library, 15).
alibi(laptop_theft, tanvir, lab,     15).

witness_statement(laptop_theft, w3, tanvir, lab, 15).
witness_knows_victim(laptop_theft, w3).
witness_near_scene(laptop_theft, w3).
