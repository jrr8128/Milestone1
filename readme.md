# Referee Assignment for Insurance Claims Using Answer Set Programming

This project models an insurance referee assignment problem in **Answer Set Programming (ASP)** using **Clingo**. The goal is to assign exactly one referee to each insurance claim while satisfying hard domain constraints and optimizing for better overall assignments. It highlights declarative modeling, constraint encoding, solver-guided optimization, and debugging in a nontrivial logic program.

## Overview

Each claim must be assigned to one eligible referee. Referees have workload limits, region and case-type preferences, and may be internal or external. Cases also differ by damage amount and eligibility restrictions. Because these constraints interact, assignments must be evaluated globally rather than case by case. This project encodes those relationships in ASP so Clingo can search for valid stable models and optimize among them using weak constraints.

## What the model enforces

### Hard constraints
- Exactly one referee is assigned to each case
- Referee workload limits are not exceeded
- Region and case-type restrictions are enforced
- External referees are excluded from cases they are not allowed to handle
- Missing preference data is treated explicitly rather than assumed permissive through an `allowed` predicate

### Optimization goals
Among valid assignments, the solver minimizes penalties related to:
- preference mismatches
- workload imbalance
- external payment imbalance

## My contribution

This project was completed individually. I designed and implemented the full Clingo encoding, organized the domain predicates, translated the written specification into logical constraints, and tested the model against all provided sample instances. I also used helper predicates and `#show`-based debugging to inspect intermediate values and refine the encoding. 

## Key implementation details

I developed the model incrementally:
1. built the assignment rule and hard constraints first
2. validated smaller instances
3. added weak constraints for optimization
4. debugged intermediate penalty terms and aggregates

During refinement, I fixed issues involving:
- collapsed penalty terms caused by identical signatures
- dropped aggregate values
- missing preference facts being treated too permissively

These were addressed by adding distinguishing arguments and introducing an explicit `allowed` predicate.

## Results

The final encoding matched the expected optimized assignments for all ten sample instances. Internal referees were consistently assigned to high-damage cases, invalid pairings were excluded, and workload limits were respected. Most instances solved quickly, while one took longer because several feasible assignments had very similar total penalties, which forced Clingo to explore more of the search space before confirming the optimum. 

## What I learned

This project improved my practical understanding of:
- translating natural-language requirements into ASP rules
- handling aggregates and their edge cases
- modeling explicit prohibitions in declarative systems
- using weak constraints effectively
- debugging solver behavior through incremental modeling and intermediate output inspection

## Tech stack

- Answer Set Programming (ASP)
- Clingo
