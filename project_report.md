# AI Detective & Crime Investigation System
### A Rule-Based Expert System for Logical Crime Analysis

**Course:** Artificial Intelligence / Logic Programming
**Technology:** SWI-Prolog
**Type:** Academic Course Project

---

## Abstract

This project presents *AI Detective*, an interactive rule-based expert
system implemented in SWI-Prolog that simulates the logical reasoning
process of a criminal investigation. The system stores facts about
fictional crime cases — suspects, victims, evidence, motives, alibis,
witness statements, and locations — and applies a set of hand-crafted
inference rules to identify possible suspects, verify alibis, detect
contradictions, compute a heuristic suspicion score, and explain its
conclusions in plain language. The project demonstrates core concepts
of Symbolic Artificial Intelligence and Logic Programming, including
facts, rules, unification, backtracking, recursion, list processing,
arithmetic evaluation, and negation as failure, all without relying on
statistical machine learning. All crime cases used in this project are
entirely fictional and were created purely for educational purposes.

---

## 1. Introduction

Artificial Intelligence is often associated today with statistical
machine learning and neural networks. However, a large and
historically significant branch of AI — **Symbolic AI**, also known as
**Good Old-Fashioned AI (GOFAI)** — relies instead on explicit
knowledge representation and logical inference. **Expert systems**,
built using **logic programming** languages such as Prolog, are a
classic application of this approach: a human expert's domain
knowledge is encoded as facts and rules, and the system applies
automated reasoning (backward/forward chaining, unification, and
backtracking) to answer queries and justify its conclusions.

This project applies these ideas to a deliberately engaging domain —
a fictional criminal investigation — because reasoning about suspects,
evidence, motives, and alibis maps naturally onto Prolog's
fact/rule/query model, and produces results that are intuitive to
verify by hand.

## 2. Problem Statement

Manually cross-referencing evidence, motives, alibis, and witness
statements across multiple suspects is tedious and error-prone, even
in small fictional scenarios. There is a need for a system that can:

1. Store investigation facts in a structured, queryable form.
2. Automatically apply logical rules to identify which suspects are
   most consistent with the available evidence.
3. Detect contradictions between what a suspect claims and what the
   evidence shows.
4. Explain *why* it reached a particular conclusion, rather than
   simply outputting a name.

## 3. Objectives

- Design a Prolog knowledge base representing multiple fictional
  crime cases.
- Implement rule-based reasoning for motive, opportunity, evidence
  linkage, and alibi verification.
- Implement a contradiction-detection module comparing alibis, CCTV
  records, and witness statements.
- Implement a transparent, arithmetic evidence-weighted scoring system
  for ranking suspects.
- Implement an explainable-AI ("Why?") module that justifies every
  conclusion in natural language.
- Implement an investigation-recommendation module that suggests
  missing evidence to pursue.
- Provide an interactive console menu and a full case report.
- Demonstrate, and document, the core Prolog/AI concepts used.

## 4. Background

### 4.1 Artificial Intelligence and Expert Systems
An **expert system** is a program that emulates the decision-making
of a human expert within a narrow domain by applying a set of
explicit rules to a knowledge base of facts. Expert systems were among
the first commercially successful AI applications (e.g. MYCIN,
DENDRAL) and remain a clear illustration of **automated reasoning**.

### 4.2 Rule-Based Systems and Knowledge Representation
A rule-based system separates **knowledge** (facts, rules) from the
**inference engine** that processes it. Facts describe what is true
(`suspect(museum_theft, alice).`); rules describe how new facts can be
derived from existing ones (`strong_suspect(Case, Person) :- ...`).

### 4.3 Prolog and Logic Programming
Prolog is a declarative logic-programming language built around
**Horn clauses**. A Prolog program states *what* is true, and the
built-in resolution/unification engine determines *how* to answer a
query, using **backtracking** to explore alternative solutions. This
makes Prolog naturally suited to combinatorial reasoning problems such
as constraint satisfaction, diagnosis, and — as in this project —
investigative reasoning.

## 5. Proposed System

*AI Detective* is structured as a pipeline:

```
Case Creation → Crime Scene Analysis → Victim Analysis →
Suspect Identification → Evidence Collection →
Evidence-Suspect Matching → Motive Analysis →
Alibi Verification → Witness Statement Analysis →
Contradiction Detection → Logical Inference →
Suspect Scoring → Investigation Summary →
Recommended Next Steps
```

The user interacts with the system through a text-based console menu,
selecting a fictional case and then requesting different kinds of
analysis (suspect list, evidence, ranking, explanation, full report).

## 6. System Architecture

```
                     User / Detective
                            |
                  Interactive Console Menu (menu.pl)
                            |
                     Case Management
                    (current_case/1, dynamic)
                            |
                  Knowledge Base (knowledge_base.pl)
                            |
                    Inference Engine (rules.pl)
              ┌─────────────┼──────────────────────┐
      Evidence Analysis  Motive Analysis     Alibi Verification
              │             │                       │
      Witness Analysis  Contradiction Detection  Suspect Scoring
              │             │                       │      (scoring.pl)
              └─────────────┴──────────────────────┘
                            |
             Reasoning & Explanation Engine (explain.pl)
                            |
             Crime Reconstruction (reconstruct.pl)
                            |
             Investigation Result + Recommendations (recommend.pl)
                            |
                      Full Investigation Report
                          (menu.pl: full_report/1)
```

Each box corresponds to one Prolog module (`.pl` file), keeping the
knowledge base separate from the reasoning rules, the reasoning rules
separate from the scoring/explanation layer, and all of them separate
from the user-interface (menu) layer. This separation of concerns
mirrors good expert-system design: knowledge base, inference engine,
and user interface are independent and individually replaceable.

## 7. Knowledge Representation

Facts are represented as simple Prolog predicates, each tagged with a
`Case` identifier so that multiple, independent fictional cases can
coexist in the same knowledge base:

```prolog
crime(museum_theft, theft).
victim(museum_theft, john).
crime_scene(museum_theft, museum).
crime_time(museum_theft, 21).

suspect(museum_theft, alice).
relationship(alice, john, employee).

person_location(alice, museum, 21).
fingerprint(museum_theft, e1, alice).
cctv_seen(museum_theft, e3, alice, 21).

motive(museum_theft, alice, financial).
alibi(museum_theft, alice, home, 21).

witness_statement(museum_theft, w1, alice, museum, 21).
```

Two complete fictional cases are included: **"The Museum Diamond
Theft"** (3 suspects) and **"The Vanishing Laptop"** (3 suspects), each
with an independent set of suspects, evidence, motives, and alibis.

## 8. Rule-Based Reasoning

The inference layer (`rules.pl`) builds progressively more complex
conclusions from the base facts:

```prolog
has_motive(Case, Person) :- motive(Case, Person, _).

has_access(Case, Person) :-
    crime_scene(Case, Scene), crime_time(Case, Time),
    person_location(Person, Scene, Time).

evidence_linked(Case, Person) :- fingerprint(Case, _, Person).
evidence_linked(Case, Person) :- footprint(Case, _, Person).
evidence_linked(Case, Person) :- cctv_seen(Case, _, Person, _).

strong_suspect(Case, Person) :-
    suspect(Case, Person),
    has_motive(Case, Person),
    has_access(Case, Person),
    once(evidence_linked(Case, Person)),
    alibi_invalid(Case, Person).
```

`strong_suspect/2` is a compound rule: it only succeeds when **all
four** underlying conditions (motive, access, evidence, invalid alibi)
are simultaneously true — a direct Prolog expression of conjunctive
logical reasoning. `moderate_suspect/2` and `weak_suspect/2` classify
everyone else using **negation as failure** (`\+ strong_suspect(...)`).

## 9. Evidence Analysis and Alibi Verification

**Alibi contradiction** is detected by comparing what a suspect
*claims* (`alibi/4`) against what independent evidence (CCTV or a
witness) records for the same hour:

```prolog
alibi_contradiction(Case, Person) :-
    alibi(Case, Person, ClaimedPlace, ClaimedHour),
    crime_scene(Case, Scene), crime_time(Case, Time),
    ClaimedHour =:= Time,
    ClaimedPlace \= Scene,
    once(( cctv_seen(Case, _, Person, Time)
         ; witness_statement(Case, _, Person, Scene, Time)
         )).
```

For example, in *The Museum Diamond Theft*, Alice claims to have been
**at home at 21:00**, but CCTV places her **at the museum at 21:00**
— the system reports this as an alibi contradiction and explains the
specific claimed location, claimed time, and evidence location.

**Witness conflict** is detected the same way, by comparing a
witness's statement about a person's location against that person's
own stated alibi for the same hour (`witness_conflict/2`).

## 10. Suspect Scoring (Evidence-Weighted Heuristic)

> **Important academic note:** this scoring mechanism is a **fictional
> heuristic**, not a statistically validated probability model. It
> exists purely to demonstrate how Prolog's arithmetic (`is/2`) and
> aggregation (`findall/3`, `sum_list/2`) can convert qualitative,
> symbolic facts into a quantitative ranking.

| Evidence / Circumstance | Points |
|---|---|
| Motive | +2 |
| Crime-scene access | +3 |
| Fingerprint match | +5 |
| CCTV sighting | +4 |
| Footprint match | +3 |
| Weapon connection | +5 |
| Invalid/contradicted alibi | +4 |
| Witness statement conflict | +2 |
| Financial problem | +2 |
| Suspicious behavior | +2 |

```prolog
suspect_score(Case, Person, Score) :-
    suspect(Case, Person),
    findall(Pts, score_component(Case, Person, Pts), PtsList),
    sum_list(PtsList, Score).

suspect_level(Score, 'Low Suspicion')       :- Score >= 0,  Score =< 3.
suspect_level(Score, 'Moderate Suspicion')  :- Score >= 4,  Score =< 7.
suspect_level(Score, 'High Suspicion')      :- Score >= 8,  Score =< 12.
suspect_level(Score, 'Very High Suspicion') :- Score >= 13.
```

For *The Museum Diamond Theft*, the system computes:

| Suspect | Score | Risk Level |
|---|---|---|
| Alice | 22 | Very High Suspicion |
| Charlie | 15 | Very High Suspicion |
| Bob | 3 | Low Suspicion |

## 11. Explainable AI

Rather than only returning a name, `why_suspect/2` in `explain.pl`
lists every rule that fired for that person, giving a transparent,
human-readable justification — a direct illustration of
**explainable rule-based inference**:

```
--- Why is alice suspected? (Case: museum_theft) ---
  1. Has a financial motive.
  2. Had access to the crime scene at the time of the crime.
  3. Fingerprint evidence found at the scene matches this person.
  4. CCTV placed this person near the scene at 21:00.
  5. Has a known financial problem (possible motive).
  6. Alibi is inconsistent: claimed to be at home at 21:00, but
     evidence places them at museum.
Total Score: 22  =>  Risk Level: Very High Suspicion
```

This is implemented with a `findall/3` over a set of `reason/3`
clauses, each of which fires only when its corresponding condition is
true — every printed line corresponds directly to a rule that
succeeded.

## 12. Implementation

The system is implemented as seven cooperating Prolog modules:

| Module | Responsibility |
|---|---|
| `knowledge_base.pl` | All case facts |
| `rules.pl` | Motive, access, evidence, alibi, and classification rules |
| `scoring.pl` | Evidence-weighted numeric scoring and ranking |
| `explain.pl` | "Why?" explanation generation |
| `recommend.pl` | Missing-evidence recommendations |
| `reconstruct.pl` | Step-by-step crime reconstruction |
| `menu.pl` | Interactive console menu, dynamic case selection, full report |

`main.pl` loads all modules and exposes `start/0` for interactive use.

## 13. Sample Queries and Outputs

```prolog
?- suspect(museum_theft, X).
X = alice ; X = bob ; X = charlie.

?- strong_suspect(museum_theft, X).
X = alice ; X = charlie.

?- suspect_score(museum_theft, alice, Score).
Score = 22.

?- suspect_level(22, Level).
Level = 'Very High Suspicion'.

?- most_likely_suspect(museum_theft, X).
X = alice.

?- rank_suspects(museum_theft, Ranked).
Ranked = [22-alice, 15-charlie, 3-bob].

?- all_recommendations(laptop_theft, Recs).
Recs = [compare_footprints, interview_more_witnesses,
        investigate_motive(tanvir)].

?- reconstruct_case(museum_theft).
Step 1: alice had a financial motive.
Step 2: alice had access to museum at the time of the crime.
Step 3: Fingerprint evidence at the scene matched alice.
Step 4: alice's stated alibi conflicts with the evidence.
Step 5: alice is assessed to have left museum after the incident.
```

## 14. Testing and Results

`test/test_cases.pl` runs 15 automated queries covering every module:
suspect listing, motive detection, access detection, evidence
linkage, alibi validity, strong-suspect classification, scoring,
level classification, ranking, most-likely-suspect, contradiction
detection, recommendations, explanation, reconstruction, and a second
independent case. All 15 queries were executed successfully in
SWI-Prolog 9.0.4 with no errors and no duplicate/spurious solutions
(duplicate backtracking paths were resolved using `once/1` and
`distinct/2`, an important correctness lesson in Prolog rule design —
a predicate meant to represent a yes/no property must be written so it
does not succeed more than once for the same arguments).

For *The Vanishing Laptop*, the system correctly ranks Rafi highest
(fingerprint + CCTV + financial motive + suspicious behavior + an
alibi that places him at the scene), consistent with the fictional
scenario designed for this case.

## 15. Limitations

- The knowledge base is static; facts must be added by editing the
  Prolog source rather than through a data-entry interface.
- The scoring weights are fixed, hand-chosen constants, not learned or
  statistically validated — they are explicitly a teaching heuristic.
- Time is modeled only as a whole-number hour, so reasoning about
  travel time between locations is not modeled.
- The system has no natural-language understanding; all input is
  structured Prolog terms typed at the console.
- The system cannot handle uncertainty gracefully — a fact is either
  known or unknown, there is no probabilistic reasoning.

## 16. Future Work

- Add a simple `assert/retract`-based interface so new case facts can
  be entered at runtime instead of edited in source files.
- Extend contradiction detection to phone-location and message-record
  evidence types.
- Add time-window reasoning (e.g. travel time between two locations)
  rather than exact-hour matching.
- Add a save/load mechanism for case state.
- Add a minimal Definite Clause Grammar (DCG) front-end so simple
  English questions ("who was at the museum at 9pm?") could be parsed
  into Prolog queries.

## 17. Conclusion

*AI Detective* demonstrates that a compact, well-structured Prolog
program — around 300 lines of core logic across seven modules — can
represent a non-trivial reasoning domain, apply multi-step rule-based
inference, detect contradictions, produce a transparent numeric
ranking, and explain its own conclusions in plain language. It
illustrates the practical strengths of Symbolic AI and Logic
Programming: declarative knowledge representation, automated
backtracking search, and — critically — **explainability**, in
contrast to opaque statistical models. All conclusions the system
reaches are explicitly framed as *"the most likely suspect according
to the system's rules,"* not a real determination of guilt, and every
case, person, and piece of evidence in this project is fictional.

## 18. References

1. Bratko, I. *Prolog Programming for Artificial Intelligence*, 4th
   ed. Addison-Wesley.
2. Clocksin, W. F., & Mellish, C. S. *Programming in Prolog*, 5th ed.
   Springer.
3. Russell, S., & Norvig, P. *Artificial Intelligence: A Modern
   Approach*, 4th ed. Pearson. (Chapters on knowledge-based agents and
   logical reasoning.)
4. SWI-Prolog Reference Manual. https://www.swi-prolog.org/pldoc/doc_for?object=manual
5. Giarratano, J., & Riley, G. *Expert Systems: Principles and
   Programming*, 4th ed. Course Technology.

---

## Appendix A: Suggested Figures for Classroom Presentation

- **Figure 1:** Overall system architecture (Section 6 diagram).
- **Figure 2:** Investigation workflow (Section 5 pipeline diagram).
- **Figure 3:** Knowledge base entity relationships (Case → Suspect →
  Evidence/Motive/Alibi).
- **Figure 4:** Evidence-to-suspect reasoning flow (facts → rules →
  classification).
- **Figure 5:** Suspect scoring process (component points → sum →
  level).
- **Figure 6:** Explainable-AI reasoning flow (`reason/3` clauses →
  `why_suspect/2` output).
- **Figure 7:** Screenshot of the console menu / full report output.

## Appendix B: Classroom Demonstration Plan (5–10 minutes)

1. Briefly introduce the problem and why Prolog fits it (1 min).
2. Run `start.` and show the menu (30 sec).
3. Select `museum_theft` and list suspects/evidence (1 min).
4. Run suspect analysis and show STRONG/MODERATE/WEAK classification
   (1 min).
5. Run contradiction detection — show Alice's alibi conflict (1 min).
6. Show the suspect ranking (30 sec).
7. Run `why_suspect(museum_theft, alice)` — highlight explainability
   (1–2 min).
8. Run `full_report(museum_theft)` (1 min).
9. Briefly repeat one query on the second case to show generality
   (1 min).

## Appendix C: Viva Questions and Answers

1. **Why did you choose Prolog for this project?**
   Prolog is a declarative, logic-based language purpose-built for
   symbolic reasoning, unification, and backtracking search — exactly
   what rule-based expert systems need.

2. **What is an expert system?**
   A program that encodes a human expert's domain knowledge as facts
   and rules, and uses an inference engine to answer queries within
   that domain.

3. **What is a fact in Prolog?**
   A clause with no body that is unconditionally true, e.g.
   `suspect(museum_theft, alice).`

4. **What is a rule in Prolog?**
   A clause of the form `Head :- Body.` meaning "Head is true if Body
   is true."

5. **What is unification?**
   The process by which Prolog matches a query against clause heads,
   binding variables so both sides become identical terms.

6. **What is backtracking?**
   When a goal fails, Prolog automatically retries the previous choice
   point with the next alternative clause or variable binding.

7. **Why use negation as failure (`\+`)?**
   To express "assume false unless it can be proven true" — used here
   for `alibi_valid/2` (an alibi is valid unless we can prove it
   contradicted) and `weak_suspect/2`.

8. **Why use `once/1` in some rules?**
   Some rules (e.g. `alibi_contradiction/2`) are logically a yes/no
   property but have multiple possible proofs (e.g. both CCTV and a
   witness support the same contradiction). `once/1` prevents these
   from producing duplicate solutions on backtracking.

9. **How is recursion used in this project?**
   List-printing helpers (`print_numbered/2`, `print_ranked/2`) and
   the reason-numbering logic recurse over a list, printing one
   element and calling themselves on the tail.

10. **How is suspect scoring implemented?**
    Each applicable evidence/circumstance contributes fixed points via
    `score_component/3`; `findall/3` collects all applicable points
    into a list, and `sum_list/2` totals them.

11. **How does alibi verification work?**
    A stated alibi (`alibi/4`) is compared against the crime scene and
    time; if it conflicts with CCTV or witness evidence for the same
    hour, `alibi_contradiction/2` succeeds.

12. **How does contradiction detection work?**
    Two independent modules: `alibi_contradiction/2` (alibi vs.
    evidence) and `witness_conflict/2` (witness statement vs. the
    suspect's own alibi).

13. **How does the explainable-AI feature work?**
    `reason_for_suspicion/3` collects every `reason/3` clause that
    succeeds for a person, each written as a plain-language sentence
    tied to a specific fact or rule.

14. **What are the system's limitations?**
    Static knowledge base, fixed heuristic weights, whole-hour time
    granularity, no natural language understanding, no uncertainty
    handling. (See Section 15.)

15. **Why is this not machine learning?**
    There is no training data, no statistical model, and no learned
    parameters — every rule and weight is hand-authored by the
    developer, and every conclusion is fully traceable to specific
    facts and rules.

16. **How could this system be extended?**
    Runtime fact entry, more evidence types, time-window reasoning,
    persistence, and a natural-language front-end using DCGs.
    (See Section 16.)

17. **What does `findall/3` do?**
    Collects all solutions of a goal into a list, without leaving
    choice points behind (unlike bare backtracking).

18. **What is the difference between `strong_suspect/2` and
    `moderate_suspect/2`?**
    A strong suspect satisfies *all four* of motive, access, evidence,
    and invalid alibi simultaneously; a moderate suspect satisfies
    only some of the criteria (motive or evidence, plus presence at
    the scene) without meeting every condition.

19. **Why does every case fact include a `Case` argument?**
    So multiple independent fictional cases can share the same
    knowledge base and predicates without their facts colliding.

20. **What ethical framing does the report use for the system's
    output?**
    All conclusions are explicitly worded as *"most likely suspect
    according to the system's rules"* rather than a real
    determination of guilt, and every case is stated to be fictional.
