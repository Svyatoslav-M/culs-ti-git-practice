# Task 1: answers

Answer in a few sentences each, in your own words.

1. Your representation: how do you write Q, Σ, δ, q₀ and F? Why did you choose it?

   Answer: I store each DFA as a struct with :states (vector of keywords for Q), :alphabet (table mapping byte values to true for Σ), :transitions (nested tables state -> byte -> next-state for δ), :start (keyword for q₀), and :accept (table of accepting states for F). I chose this because everything for an automaton sits in one value, byte lookup is fast and simple, and checking completeness or membership is straightforward.

2. Why is the empty word accepted by `even-as` and `div-by-3`? Which state does your automaton end in on it?

   Answer: Zero as is an even number (0), and the empty binary word represents value 0, which is divisible by 3. On the empty word no transitions are taken, so both automata stay in their initial accepting states: :even for even-as and :r0 for div-by-3.

3. `exactly-ab` is incomplete. Add the missing dead state on paper. Which transitions lead to it? Compare two choices for a byte outside Σ: rejecting it, as `accepts?` must, or raising an error. Why is rejecting consistent with the definition of a language over Σ?

   Answer: With a :dead state, missing transitions go to :dead (:q0 on b, :q1 on a, :q2 on a and b, plus :dead looping to :dead on a and b). Rejecting a byte outside Σ returns false, whereas raising an error crashes or aborts evaluation on unexpected input. Rejecting fits the formal definition because a language over Σ is a subset of Σ*, so any word containing symbols outside Σ is simply not in the language.

4. Why can `div-by-3` not have fewer than 3 states? Give, for each pair of its states, a word that is accepted from one state and rejected from the other.

   Answer: There are three possible remainders modulo 3 (0, 1, 2), and reading 0 or 1 updates the remainder deterministically (2r mod 3 and (2r + 1) mod 3), so the three remainder states cannot be merged without breaking acceptance. Distinguishing words for each pair:

:r0 vs :r1: "" is accepted from :r0 (0) and rejected from :r1 (1).

:r0 vs :r2: "" is accepted from :r0 (0) and rejected from :r2 (2).

:r1 vs :r2: "1" is accepted from :r1 (2*1 + 1 = 3, divisible by 3) and rejected from :r2 (2*2 + 1 = 5, not divisible by 3).

Sources and help used (if any): Course materials and discussion with AI assistant.
