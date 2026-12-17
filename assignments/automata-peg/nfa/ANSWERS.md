# Task 2: answers

Answer in a few sentences each, in your own words.

1. Your representation: how do you write an NFA, and how is a DFA state named after a set of NFA states? Did you have to change task 1 for it?

   Answer: I represent an NFA as a dictionary with :alpha (byte set), :start (start state keyword), :accept (table of accepting states), and :trans (nested tables mapping state -> byte -> array of target states). A DFA state is named using a sorted tuple of NFA state names (e.g., (:q0 :q1)), because tuples in Janet act as value-based table keys. I did not need to change dfa/accepts? or dfa/state-count, only made sure the returned DFA uses the same keys (:states, :alphabet, :start, :accept, :transitions) that Task 1 expects.

2. An NFA with n states can need a DFA with up to 2ⁿ states. Why exactly 2ⁿ, and why is that an upper bound?

   Answer: A set of n NFA states has 2ⁿ possible subsets (the power set). Because subset construction forms DFA states out of subsets of NFA states, there cannot be more than 2ⁿ distinct DFA states, making 2ⁿ a strict upper bound.

3. Why does `third-from-end-a` need all 8 states, so that no smaller DFA exists? Hint: what must the DFA remember about the last three symbols? Find two words that end in different states and a suffix that tells them apart.

   Answer: To know whether the third symbol from the end is a once the string is long enough, the DFA must distinguish the 2³ = 8 possible recent histories/patterns over the last three positions (or equivalent residual languages). For example, the words "aaa" and "aab" end in different states: appending the suffix "bb" makes "aaabb" accepted (third from end is a) while "aabbb" is rejected (third from end is b).

4. Your construction builds only reachable subsets. For `third-from-end-a`, how many of the 16 subsets of {q0, q1, q2, q3} are never reached, and why do all reached ones contain q0?

   Answer: Out of 2⁴ = 16 subsets, 8 subsets are reachable and 8 are never reached. Every reached subset contains :q0 because :q0 is in the start subset and has self-loops on both a and b, so it never drops out of the active set.

5. Bonus only: what is the ε-closure, and where in `nfa-accepts?` and `nfa->dfa` did you have to apply it?

   Answer:

Sources and help used (if any): Course materials and discussion with AI assistant.
