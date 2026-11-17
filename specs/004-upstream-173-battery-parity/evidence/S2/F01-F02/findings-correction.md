# S2-F01 / S2-F02 correction evidence

F01: isolate the production replay eligibility predicate and assert unequal wait identities independently of consumed-wait refusal.

F02: observe actual WriteBehind deadlines, retained IO, quota, publication progression and actual page/write-class order against an identical reference fixture.

The original end-to-end mask tests and kept-head tests remain registered and unchanged except for strengthening.

Only four authorized paths changed. Seven affected gates require fresh execution; five original gates retain their prior evidence. No gate was waived.

Result: PASS
Failure: None
Independent finding disposition remains pending.
