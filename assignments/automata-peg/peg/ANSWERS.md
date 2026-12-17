# Task 3: answers

Answer in a few sentences each, in your own words.

1. Is the set of valid command lines a regular language? Argue why or why not. If it is, why is a PEG still a good tool for this task?

   Answer: Yes, it is a regular language because there is no unbounded nesting (like arbitrarily deep brackets) and all fields, tags, dates, and durations follow fixed finite patterns. Even so, a PEG is great here because rules stay readable, word boundaries are easy to enforce, and captures convert text into numbers, lists, and structs right during parsing.

2. `add Pay rent due 2026-02-31` parses, but there is no 31 February. Is that a problem of syntax or of semantics? Where would you check it, and why not in the grammar?

   Answer: It is a semantics issue: the date matches the YYYY-MM-DD format, but February 31 does not exist on the calendar. Check it in application code after parsing (handling month lengths and leap years), not in the grammar, which should focus on syntax structure rather than calendar logic.

3. What happens with `for 1h30m` if DURATION tries `Nh` before `NhMm`? Explain it with how ordered choice and the full-line match work.

   Answer: Ordered choice picks Nh first and consumes 1h, leaving 30m behind. Because ordered choice commits to the first match and full-line matching requires reaching the end (-1) after valid token boundaries, the leftover 30m fails the match and parse returns nil.

4. A context-free grammar can be ambiguous: one string, two parse trees. Why can a PEG never return two different results for one input? What does it give up in exchange?

   Answer: A PEG uses ordered choice where the first matching alternative wins, giving a single deterministic parse path for any input. In exchange, it gives up true ambiguity and becomes sensitive to rule ordering (placing a broader or shorter match first can shadow a more specific one).

Sources and help used (if any): Course materials and assistance from an AI assistant.
