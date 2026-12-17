# Task 1: deterministic finite automata.
# Self-check from assignments/automata-peg: janet dfa/test.janet
#
# Choose your own representation of a DFA. The tests only call the three
# functions below and read the four example automata by name.

(defn- in-alphabet?
  [dfa sym]
  (get-in dfa [:alphabet sym] false))

(defn- step-state
  [dfa state sym]
  (when (in-alphabet? dfa sym)
    (get-in dfa [:transitions state sym])))

(defn accepts?
  "True when `dfa` accepts the string `input`, false otherwise. A byte
  outside the alphabet, or a missing transition, rejects: never an error."
  [dfa input]
  (var state (dfa :start))
  (var ok true)
  (for i 0 (length input)
    (when ok
      (def b (in input i))
      (def next-s (step-state dfa state b))
      (if next-s
        (set state next-s)
        (set ok false))))
  (if ok
    (not (not (get-in dfa [:accept state] false)))
    false))

(defn complete?
  "True when `dfa` has a transition for every state and every symbol of its alphabet."
  [dfa]
  (def states (dfa :states))
  (def alpha-keys (keys (dfa :alphabet)))
  (var all-present true)
  (each s states
    (each sym alpha-keys
      (when (nil? (get-in dfa [:transitions s sym]))
        (set all-present false))))
  all-present)

(defn state-count
  "The number of states of `dfa`."
  [dfa]
  (length (dfa :states)))

(def- ba (first "a"))
(def- bb (first "b"))
(def- b0 (first "0"))
(def- b1 (first "1"))

(defn- make-alpha
  [& bytes]
  (def t @{})
  (each b bytes (put t b true))
  t)

(defn- make-accept
  [& states]
  (def t @{})
  (each s states (put t s true))
  t)

# 1. Even number of `a`s over {a, b}. Minimal (2 states), complete.
(def even-as
  {:states [:even :odd]
   :alphabet (make-alpha ba bb)
   :start :even
   :accept (make-accept :even)
   :transitions {:even @{ba :odd bb :even}
                 :odd  @{ba :even bb :odd}}})

# 2. Binary numbers divisible by 3 over {0, 1}. Minimal (3 states), complete.
# Remainder r: reading '0' -> (2*r) mod 3, reading '1' -> (2*r + 1) mod 3.
(def div-by-3
  {:states [:r0 :r1 :r2]
   :alphabet (make-alpha b0 b1)
   :start :r0
   :accept (make-accept :r0)
   :transitions {:r0 @{b0 :r0 b1 :r1}
                 :r1 @{b0 :r2 b1 :r0}
                 :r2 @{b0 :r1 b1 :r2}}})

# 3. Words over {a, b} ending with `ab`. Minimal (3 states), complete.
# :s0 = no recent 'a', :s1 = just saw 'a', :s2 = just saw 'ab'
(def ends-with-ab
  {:states [:s0 :s1 :s2]
   :alphabet (make-alpha ba bb)
   :start :s0
   :accept (make-accept :s2)
   :transitions {:s0 @{ba :s1 bb :s0}
                 :s1 @{ba :s1 bb :s2}
                 :s2 @{ba :s1 bb :s0}}})

# 4. Exactly the word `ab` over {a, b}, no dead state -> incomplete (3 states).
(def exactly-ab
  {:states [:q0 :q1 :q2]
   :alphabet (make-alpha ba bb)
   :start :q0
   :accept (make-accept :q2)
   :transitions {:q0 @{ba :q1}
                 :q1 @{bb :q2}
                 :q2 @{}}})
