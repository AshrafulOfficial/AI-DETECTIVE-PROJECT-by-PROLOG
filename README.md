# AI Detective & Crime Investigation System
### A Rule-Based Expert System for Logical Crime Analysis (SWI-Prolog)

> **Disclaimer:** This is an educational Artificial Intelligence / Logic
> Programming course project. It is **not** a real forensic or
> law-enforcement tool. All cases, people, and evidence are entirely
> fictional and were created only to demonstrate rule-based reasoning,
> knowledge representation, and explainable AI in Prolog.

---

## 1. What This Project Does

The system simulates a detective's investigation. Given a knowledge
base of facts (suspects, evidence, motives, alibis, witness
statements), a Prolog inference engine reasons about:

- Who had a **motive**
- Who had **access / opportunity**
- Who is linked by **physical/digital evidence**
- Whose **alibi is invalid or contradicted**
- Where **witness statements conflict**
- A **weighted suspicion score** and risk ranking for every suspect
- A plain-language **explanation** of *why* a suspect is suspicious
  ("Why?" / explainable AI)
- A simple **crime reconstruction** (step-by-step sequence)
- What evidence the detective should **investigate next**

Everything is symbolic, rule-based reasoning — there is no machine
learning involved.

## 2. Requirements

- [SWI-Prolog](https://www.swi-prolog.org/) 8.x or 9.x

## 3. How to Run

From inside the `crime_investigation/` folder:

```bash
swipl main.pl
```

Then, at the Prolog prompt, start the interactive menu:

```prolog
?- start.
```

Or skip the menu and run queries directly, e.g.:

```prolog
?- full_report(museum_theft).
?- why_suspect(museum_theft, alice).
?- rank_suspects(laptop_theft, Ranking).
```

## 4. Available Cases

| Case atom       | Title                     |
|------------------|---------------------------|
| `museum_theft`   | The Museum Diamond Theft  |
| `laptop_theft`   | The Vanishing Laptop      |

## 5. Project Structure

```
crime_investigation/
├── main.pl            entry point, loads every module
├── knowledge_base.pl   all case facts (suspects, evidence, alibis...)
├── rules.pl             core inference rules (motive, access, alibi...)
├── scoring.pl            weighted evidence scoring + ranking
├── explain.pl             explainable-AI "why?" module
├── recommend.pl            investigation-recommendation module
├── reconstruct.pl           crime reconstruction module
├── menu.pl                  interactive console menu + full_report/1
├── test/
│   └── test_cases.pl         15 sample test queries
├── report/
│   └── project_report.md      full academic project report
└── README.md
```

## 6. Interactive Menu Options

```
1.  List Cases
2.  Select Case
3.  List Suspects
4.  View Evidence
5.  Analyze Suspects (strong/moderate/weak)
6.  Check Alibis
7.  Detect Contradictions
8.  Show Suspect Ranking
9.  Reconstruct Crime
10. Investigation Recommendations
11. Full Investigation Report
12. Why is X suspected? (explain)
0.  Exit
```

## 7. Running the Test Suite

```bash
swipl -g run_tests -t halt test/test_cases.pl
```

This runs 15 sample queries covering every module and prints their
results to the console.

## 8. Core Prolog Concepts Demonstrated

| Concept | Where |
|---|---|
| Facts | `knowledge_base.pl` |
| Rules | `rules.pl`, `recommend.pl` |
| Unification | throughout (e.g. matching `Case`, `Person` across facts) |
| Backtracking | `rank_suspects/2`, menu enumeration |
| Recursion | `print_numbered/2`, `print_ranked/2` (list traversal) |
| Lists & list processing | `findall/3`, `sum_list/2`, `sort/4` |
| Arithmetic (`is/2`) | `scoring.pl` |
| Comparison operators | `suspect_level/2` |
| Negation as failure (`\+`) | `alibi_valid/2`, `no_alibi/2`, `weak_suspect/2` |
| Dynamic predicates | `current_case/1` in `menu.pl` |
| `once/1` for determinism | `alibi_contradiction/2`, `strong_suspect/2` |
| Aggregation | `findall/3` + `sum_list/2` in `scoring.pl` |
| I/O (`format/2`, `read/1`) | `menu.pl` |

## 9. Important Academic Note

This system uses **Rule-Based Expert System / Symbolic AI / Automated
Reasoning** techniques only. It does **not** use machine learning.
Any "score" or "most likely suspect" it produces is a heuristic result
of the predefined knowledge base and inference rules — **not** a real
determination of guilt.
