# Task 3: a command language parsed with a PEG.
# Self-check from assignments/automata-peg: janet peg/test.janet
#
# Write the grammar from the spec as rules of one PEG. Convert numbers,
# escapes and durations with captures inside the grammar, so that :main
# captures exactly one value: the finished dictionary.

(defn- assemble [cmd items]
  (def t @{:command cmd})
  (each item items
    (when (tuple? item)
      (put t (first item) (in item 1))))
  (table/to-struct t))

(def grammar
  (peg/compile
    ~{:ws (some " ")
      :_ (any " ")
      :wb (+ (> " ") -1)
      :d (range "09")
      :d1-9 (range "19")

      :num (/ '(some :d) ,scan-number)
      :pos-int (/ '(* :d1-9 (any :d)) ,scan-number)

      :year (/ '(repeat 4 :d) ,scan-number)
      :month (/ '(+ (* "0" :d1-9) (* "1" (range "02"))) ,scan-number)
      :day (/ '(+ (* "0" :d1-9) (* (range "12") :d) (* "3" (range "01"))) ,scan-number)
      :hour (/ '(+ (* (range "01") :d) (* "2" (range "03"))) ,scan-number)
      :min (/ '(* (range "05") :d) ,scan-number)

      :date (/ (* :year "-" :month "-" :day :wb)
               ,|{:year $0 :month $1 :day $2})
      :time (/ (* :hour ":" :min :wb)
               ,|{:hour $0 :minute $1})

      :dur (+ (/ (* :num "h" :num "m" :wb) ,|(+ (* $0 60) $1))
              (/ (* :num "h" :wb) ,|(* $0 60))
              (/ (* :num "m" :wb) ,|$0))

      :kw (+ (* "due" :wb) (* "at" :wb) (* "for" :wb))
      :tag (* "#" '(some (+ (range "az") :d "-")) :wb)
      :tags (group (any (* :tag (any (* :ws (> "#"))))))

      :q-esc (+ (/ "\\\"" "\"") (/ "\\\\" "\\"))
      :q-plain '(some (* (not (+ "\"" "\\")) 1))
      :quoted-title (* "\"" (/ (some (+ :q-esc :q-plain)) ,string) "\"" :wb)

      :bword (* (not :kw) (not "#") (some (* (not (+ " " "\"")) 1)))
      :bare-title '(* :bword (any (* :ws (not :kw) (not "#") :bword)))

      :title (+ :quoted-title :bare-title)

      :cap-date (/ :date ,|[:date $0])
      :cap-time (/ :time ,|[:time $0])
      :opt-at   (* :ws "at" :wb :ws :cap-time)
      :opt-due  (* :ws "due" :wb :ws :cap-date (? :opt-at))
      :opt-for  (/ (* :ws "for" :wb :ws :dur) ,|[:duration $0])

      :range (+ (/ (* "today" :wb) ,|(do [:range :today]))
                (/ (* "week"  :wb) ,|(do [:range :week]))
                (/ (* "all"   :wb) ,|(do [:range :all])))

      :cmd-add   (/ (* "add" :wb :ws
                       (/ :title ,|[:title $0])
                       (any (* :ws (> "#")))
                       (/ :tags ,|[:tags $0])
                       (? :opt-due)
                       (? :opt-for))
                    ,|(assemble :add $&))

      :cmd-start (/ (* "start" :wb :ws
                       (/ :title ,|[:title $0])
                       (any (* :ws (> "#")))
                       (/ :tags ,|[:tags $0])
                       (? :opt-at))
                    ,|(assemble :start $&))

      :cmd-stop  (/ (* "stop" :wb (? :opt-at))
                    ,|(assemble :stop $&))

      :cmd-done  (/ (* "done" :wb :ws :pos-int :wb)
                    ,|{:command :done :id $0})

      :cmd-list  (/ (* "list" :wb
                       (? (* :ws :range))
                       (any (* :ws (> "#")))
                       (/ :tags ,|[:tags $0]))
                    ,|(assemble :list $&))

      :main (* :_ (+ :cmd-add :cmd-start :cmd-stop :cmd-done :cmd-list) :_ -1)}))

(defn parse
  "The command `line` as a dictionary, or nil when it is not a command."
  [line]
  (first (peg/match grammar line)))