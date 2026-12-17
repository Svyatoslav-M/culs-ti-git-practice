# Task 2: from NFA to DFA.
# Self-check from assignments/automata-peg: janet nfa/test.janet
# Bonus self-check: janet nfa/test-epsilon.janet
#
# Choose your own representation of an NFA. `nfa->dfa` returns a DFA in
# your own task 1 representation, so it runs on the functions imported here.

(import ../dfa/dfa)

(def- ba (first "a"))
(def- bb (first "b"))

(defn- canon [xs]
  (tuple ;(sorted (distinct xs))))

(defn- step-set [nfa states b]
  (def acc @[])
  (each s states
    (each nxt (or (get-in nfa [:trans s b]) @[])
      (array/push acc nxt)))
  (canon acc))

(defn- accepts-set? [nfa states]
  (some (fn [s] (get-in nfa [:accept s])) states))

(defn nfa-accepts? [nfa input]
  (var states (canon [(nfa :start)]))
  (var ok true)
  (for i 0 (length input)
    (when ok
      (def b (in input i))
      (if (get-in nfa [:alpha b])
        (set states (step-set nfa states b))
        (set ok false))))
  (if ok (not (not (accepts-set? nfa states))) false))

(defn nfa->dfa [nfa]
  (def alpha (nfa :alpha))
  (def syms (sorted (keys alpha)))
  (def start (canon [(nfa :start)]))
  (def queue @[start])
  (def seen @{start true})
  (def dfa-accept @{})
  (def dfa-trans @{})
  (var i 0)

  (while (< i (length queue))
    (def cur (in queue i))
    (++ i)
    (when (accepts-set? nfa cur)
      (put dfa-accept cur true))
    (def row @{})
    (each b syms
      (def nxt (step-set nfa cur b))
      (put row b nxt)
      (unless (get seen nxt)
        (put seen nxt true)
        (array/push queue nxt)))
    (put dfa-trans cur row))

  {:states (tuple ;queue)
   :alphabet alpha
   :start start
   :accept dfa-accept
   :transitions dfa-trans})

(def third-from-end-a
  {:alpha @{ba true bb true}
   :start :q0
   :accept {:q3 true}
   :trans {:q0 @{ba @[:q0 :q1] bb @[:q0]}
           :q1 @{ba @[:q2] bb @[:q2]}
           :q2 @{ba @[:q3] bb @[:q3]}
           :q3 @{}}})

(def ends-with-ab-nfa
  {:alpha @{ba true bb true}
   :start :p0
   :accept {:p2 true}
   :trans {:p0 @{ba @[:p0 :p1] bb @[:p0]}
           :p1 @{bb @[:p2]}
           :p2 @{}}})

# Bonus: ε-NFAs for a*b* and for a+ | b+, over {a, b}.
(def a-star-b-star nil) # TODO (bonus)
(def a-plus-or-b-plus nil) # TODO (bonus)
