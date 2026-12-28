#import "@preview/grape-suite:4.0.0": exercise, elements
#import exercise: project, task, subtask, solution
#import elements: definition
#import "@preview/cetz:0.4.2"
#import "@preview/deckz:0.3.1"

#let zju-navy = rgb("#003F88")
#let zju-blue = rgb("#1D5B9B")
#let zju-crimson = rgb("#A61C3C")
#let zju-amber = rgb("#D97706")
#let zju-amber-dark = rgb("#92400E")
#let zju-green = rgb("#15803D")
#let zju-green-soft = rgb("#DCFCE7")
#let zju-red = rgb("#B91C1C")
#let zju-red-soft = rgb("#FEE2E2")
#let slate-dark = rgb("#1E293B")
#let slate-muted = rgb("#64748B")
#let card-bg = rgb("#F8FAFC")

#show: project.with(
  title: [Probability],
  document-title: [Probability],
  university: [Zhejiang University],
  date: datetime(year: 2026, month: 12, day: 28),
  date-format: date => date.display("[month repr:long] [day], [year]"),
  show-solutions: true,
  show-hints: false,
  show-outline: false,
  task-type: [Problem],
  box-solution-title: [Solution],
  box-definition-title: [Definition],
  text-font: ("Atkinson Hyperlegible Next",),
  math-font: ("STIX Two Math",),
  fontsize: 10.5pt,
  colors-primary: zju-navy,
  colors-accent: zju-blue,
  colors-highlight: zju-crimson,
  colors-warning: zju-amber,
  colors-warning-dark: zju-amber-dark,
)

#set par(justify: true, leading: 0.65em)
#set math.equation(numbering: none)
#show figure: set text(style: "normal")

#let callout(title, accent, bg, body) = block(
  width: 100%,
  fill: bg,
  stroke: (left: 3pt + accent, rest: 0.5pt + accent.lighten(70%)),
  radius: (right: 4pt, left: 0pt),
  inset: (x: 11pt, y: 9pt),
  breakable: true,
)[
  #text(weight: "bold", fill: accent, size: 10pt)[#title]
  #v(3pt)
  #body
]

#let badge(label, fg, bg) = box(
  fill: bg,
  stroke: 0.6pt + fg.lighten(40%),
  radius: 3pt,
  inset: (x: 6pt, y: 2.5pt),
  text(size: 8.2pt, weight: "bold", fill: fg)[#label],
)

#let hand-showcase(title, status-label, status-fg, status-bg, cards, caption) = box(
  width: 100%,
  fill: card-bg,
  stroke: 0.8pt + status-fg.lighten(55%),
  radius: 6pt,
  inset: 9pt,
)[
  #grid(
    columns: (1fr, auto),
    column-gutter: 4pt,
    align: (left + horizon, right + horizon),
    text(weight: "bold", size: 8.6pt, fill: slate-dark)[#title],
    badge(status-label, status-fg, status-bg),
  )
  #v(6pt)
  #align(center)[
    #set text(size: 8.5pt)
    #deckz.hand(width: 4.5cm, angle: 16deg, format: "small", ..cards)
  ]
  #v(4pt)
  #align(center)[
    #text(size: 8.5pt, fill: slate-muted)[#caption]
  ]
]

= Counting & Poker Hands (52-Card Deck)

Before solving the card-counting problem, it helps to fix the exact terminology and structure of a standard deck. A standard deck consists of *52 distinct cards*, organized as a Cartesian product of *13 ranks* ($"A", 2, 3, dots, 10, "J", "Q", "K"$) and *4 suits* ($suit.spade, suit.heart, suit.diamond, suit.club$).

#figure(
  box(
    width: 100%,
    fill: card-bg,
    stroke: 0.7pt + zju-navy.lighten(75%),
    radius: 6pt,
    inset: 11pt,
  )[
    #grid(
      columns: (auto, 1fr),
      column-gutter: 16pt,
      align: (center + horizon, left + horizon),
      [
        #set text(size: 9pt)
        #deckz.deck("AS", angle: 70deg, height: 0.9cm, format: "small")
        #v(4pt)
        #text(size: 8.5pt, weight: "bold", fill: zju-navy)[52-Card Deck]
      ],
      [
        #text(weight: "bold", size: 9.8pt, fill: zju-navy)[Structure of a Standard Deck & a 5-Card "Hand"]
        #v(4pt)
        #set text(size: 9.2pt)
        - *13 Ranks (values):* A, 2, 3, 4, 5, 6, 7, 8, 9, 10, J, Q, K.
        - *4 Suits:* Spades (#text(fill: black)[$suit.spade$]), Clubs (#text(fill: black)[$suit.club$]), Hearts (#text(fill: zju-red)[$suit.heart$]), Diamonds (#text(fill: zju-red)[$suit.diamond$]).
        - *What is a "hand"?* A *5-card hand* is an *unordered* subset of 5 cards dealt to a player. Rearranging the same 5 cards in your hand produces the *same* hand.
        - *What is "1 pair with 3 other cards having different values"?* The 5 cards must follow the exact rank-frequency pattern *(2, 1, 1, 1)*: one rank appears twice, and the other three cards have three mutually distinct ranks that also differ from the pair's rank. Repeated *suits* are allowed.
      ],
    )
  ],
  caption: [Anatomy of a 52-card deck and the precise meaning of a 5-card "one-pair" hand.],
)

#figure(
  grid(
    columns: (1fr, 1fr),
    gutter: 9pt,
    hand-showcase(
      "One Pair — Pattern (2, 1, 1, 1)",
      "VALID",
      zju-green,
      zju-green-soft,
      ("AH", "AS", "5D", "9C", "KH"),
      [One pair of Aces; 5, 9, K are all distinct (sharing $suit.heart$ is fine).],
    ),
    hand-showcase(
      "Three of a Kind — Pattern (3, 1, 1)",
      "EXCLUDED",
      zju-red,
      zju-red-soft,
      ("AH", "AS", "AD", "5C", "9H"),
      [A third card matches the pair's rank (Ace).],
    ),
    hand-showcase(
      "Two Pairs — Pattern (2, 2, 1)",
      "EXCLUDED",
      zju-red,
      zju-red-soft,
      ("AH", "AS", "5D", "5C", "KH"),
      [Two of the remaining three cards share a rank (5).],
    ),
    hand-showcase(
      "Full House — Pattern (3, 2)",
      "EXCLUDED",
      zju-red,
      zju-red-soft,
      ("AH", "AS", "5D", "5C", "5H"),
      [All three remaining cards share the same rank (5).],
    ),
  ),
  caption: [Visual comparison between a valid one-pair hand and hands excluded by the "3 other cards having different values" condition.],
)

#task(title: [5-Card Poker Hands from a 52-Card Deck])[
  Consider a standard deck of 52 playing cards.
][
  #subtask(show-points: false)[Draw 5 cards at random. How many possible outcomes (5-card hands) are there?]
  #subtask(show-points: false)[How many 5-card hands consist of *1 pair* together with *3 other cards having different values*?]
]

#solution[
  *Part (1): Total number of 5-card hands.*

  Because the order in which the 5 cards are drawn does not matter, each 5-card hand is an unordered subset of size 5 chosen from 52 cards:
  $ binom(52, 5) = C_(52)^5 = (52 times 51 times 50 times 49 times 48) / (5 times 4 times 3 times 2 times 1) = 2,598,960. $

  *Part (2): Number of 1-pair hands (Multiplication Principle).*

  We construct a valid one-pair hand in four independent counting stages:

  + *Choose the rank of the pair:* There are 13 ranks available, giving $C_(13)^1 = 13$ choices.
  + *Choose 2 suits for that pair:* From the 4 suits of the chosen rank, select 2 unordered suits:
    $ C_4^2 = 4! / (2! dot 2!) = 6. $
    Combining stages 1 and 2 gives $13 times C_4^2 = 13 times 6 = 78$ distinct pairs.

  #figure(
    cetz.canvas(length: 1.05cm, {
      import cetz.draw: *
      let suits = (
        (x: 0, sym: text(fill: zju-red, size: 15pt)[$suit.diamond$], name: "Diamonds", col: zju-red),
        (x: 2.3, sym: text(fill: slate-dark, size: 15pt)[$suit.club$], name: "Clubs", col: slate-dark),
        (x: 4.6, sym: text(fill: zju-red, size: 15pt)[$suit.heart$], name: "Hearts", col: zju-red),
        (x: 6.9, sym: text(fill: slate-dark, size: 15pt)[$suit.spade$], name: "Spades", col: slate-dark),
      )

      let edges = (
        (0, 1, 0.75, zju-blue),
        (1, 2, 0.75, zju-blue),
        (2, 3, 0.75, zju-blue),
        (0, 2, 1.35, zju-navy),
        (1, 3, 1.35, zju-navy),
        (0, 3, 2.00, zju-crimson),
      )

      for (i, j, h, col) in edges {
        let x1 = suits.at(i).x
        let x2 = suits.at(j).x
        let xm = (x1 + x2) / 2
        bezier((x1, 0.48), (x2, 0.48), (xm, 0.48 + h), stroke: 1.1pt + col)
      }

      for s in suits {
        circle((s.x, 0), radius: 0.45, fill: white, stroke: 1.2pt + s.col)
        content((s.x, 0), s.sym)
        content((s.x, -0.78), text(size: 8.5pt, fill: slate-muted)[#s.name])
      }

      content((3.45, 2.28), box(fill: white, inset: 3pt, text(size: 9pt, weight: "bold", fill: zju-navy)[$C_4^2 = 6$ unordered suit pairs]))
    }),
    caption: [All $C_4^2 = 6$ unordered pairs of suits for a fixed rank (complete graph $K_4$ on the 4 suits).],
  )

  + *Choose 3 distinct ranks for the remaining cards:* To avoid forming three of a kind, two pairs, or a full house, we must choose 3 *different* ranks from the remaining $13 - 1 = 12$ ranks:
    $ C_(12)^3 = (12 times 11 times 10) / (3 times 2 times 1) = 220. $
  + *Choose 1 suit for each of the 3 remaining cards:* Because the 3 ranks chosen in Stage 3 are strictly distinct, each card independently picks 1 of the 4 suits:
    $ (C_4^1)^3 = 4^3 = 64. $

  By the Multiplication Principle, the total number of valid one-pair hands is:
  $ C_(13)^1 times C_4^2 times C_(12)^3 times (C_4^1)^3 = 13 times 6 times 220 times 64 = 78 times 220 times 64 = 1,098,240. $

  #figure(
    cetz.canvas(length: 1cm, {
      import cetz.draw: *

      rect((-0.35, -0.15), (3.85, 2.35), radius: 0.18, fill: zju-navy.lighten(93%), stroke: 0.9pt + zju-navy.lighten(40%))
      content((1.75, 2.02), text(size: 8.4pt, weight: "bold", fill: zju-navy)[Pair Slot (same rank)])
      content((1.05, 0.92), text(size: 8.5pt, deckz.small("AH")))
      content((2.45, 0.92), text(size: 8.5pt, deckz.small("AS")))

      content((4.4, 1.1), text(size: 14pt, weight: "bold", fill: slate-muted)[$times$])

      rect((4.95, -0.15), (10.55, 2.35), radius: 0.18, fill: zju-blue.lighten(92%), stroke: 0.9pt + zju-blue.lighten(40%))
      content((7.75, 2.02), text(size: 8.4pt, weight: "bold", fill: zju-blue)[3 Distinct Kicker Ranks])
      content((6.05, 0.92), text(size: 8.5pt, deckz.small("5D")))
      content((7.75, 0.92), text(size: 8.5pt, deckz.small("9C")))
      content((9.45, 0.92), text(size: 8.5pt, deckz.small("KH")))

      line((1.75, -0.25), (1.75, -0.75), mark: (end: ">"), stroke: 0.9pt + zju-navy)
      content((1.75, -1.25), align(center)[
        #text(size: 9pt, weight: "bold", fill: zju-navy)[$C_(13)^1 times C_4^2 = 78$] \
        #text(size: 7.8pt, fill: slate-muted)[not ordered]
      ])

      line((7.75, -0.25), (7.75, -0.75), mark: (end: ">"), stroke: 0.9pt + zju-blue)
      content((7.75, -1.25), align(center)[
        #text(size: 9pt, weight: "bold", fill: zju-blue)[$C_(12)^3 times (C_4^1)^3 = 220 times 64$] \
        #text(size: 7.8pt, fill: slate-muted)[ranks not ordered; suits assigned per rank]
      ])
    }),
    caption: [Slot-by-slot construction of a one-pair hand illustrating how each combinatorial factor maps to the cards.],
  )
]

#callout(
  "Counting (v1) vs. Probability (v2)",
  zju-crimson,
  zju-crimson.lighten(94%),
)[
  In the lecture notes, two closely related formulas are contrasted:
  #v(3pt)
  #grid(
    columns: (1fr, 1fr),
    gutter: 10pt,
    box(width: 100%, fill: white, stroke: 0.8pt + zju-green, radius: 5pt, inset: 8pt)[
      #badge("v1 — Count (Answers Problem 1(2))", zju-green, zju-green-soft)
      $ C_(13)^1 times C_4^2 times C_(12)^3 times (C_4^1)^3 = 1,098,240 $
      #text(size: 8.8pt, fill: slate-muted)[Counts the *number of favorable 5-card hands*.]
    ],
    box(width: 100%, fill: white, stroke: 0.8pt + zju-blue, radius: 5pt, inset: 8pt)[
      #badge("v2 — Probability", zju-blue, zju-blue.lighten(90%))
      $ (C_(13)^1 times C_4^2 times C_(12)^3 times (C_4^1)^3) / C_(52)^5 = 352 / 833 approx 42.26% $
      #text(size: 8.8pt, fill: slate-muted)[Dividing by $C_(52)^5$ gives the *probability* of dealing one pair.]
    ],
  )
  #v(5pt)
  *Why the "not ordered" annotations matter:*
  - Both $C_4^2$ (suits of the pair) and $C_(12)^3$ (ranks of the 3 kickers) use combinations because rearranging the cards inside a hand does not create a new hand.
  - Multiplying by $(C_4^1)^3 = 4^3$ does *not* introduce overcounting: once $C_(12)^3$ selects 3 *strictly distinct* ranks (say $5 < 9 < "K"$), those three slots are canonically distinguishable by rank, so choosing a suit for the 5, a suit for the 9, and a suit for the K produces a unique unordered triple of cards.
  - *Watch out:* Writing $12 times 4 times 11 times 4 times 10 times 4$ *would* overcount by $3! = 6$, because it orders the 3 kickers. Using $C_(12)^3 times 4^3$ avoids that trap.
]

#pagebreak()

= Basic Definition of Probability & Sample Space ($Omega$)

#definition[
  - The *sample space* $Omega$ is the set of all possible outcomes of a random experiment. Its size (cardinality) is denoted by $|Omega|$.
  - An *event* $A subset.eq Omega$ is any subset of the sample space.
  - When all outcomes in a finite sample space $Omega$ are *equally likely*, the probability of event $A$ is
    $ P(A) = (|A|) / (|Omega|). $
  - *Complement Rule:* If $A^c = Omega backslash A$ is the event that $A$ does not occur, then
    $ P(A) = 1 - P(A^c). $
]

#callout(
  "Notation Note",
  zju-navy,
  zju-navy.lighten(94%),
)[
  Write $|Omega| = 165$ (or $\# Omega = 165$) for the *number* of outcomes, rather than $Omega = 165$. The symbol $Omega$ itself represents a *set* of outcomes (such as $\{ "GGG", "BBB", dots \}$ when tracking color sequences, or all 3-element subsets of the 11 labeled balls).
]

#task(title: [Drawing Balls Without Replacement])[
  An urn contains *6 green balls* and *5 blue balls* (11 balls in total). We draw *3 balls without replacement*.
][
  #figure(
    cetz.canvas(length: 0.90cm, {
      import cetz.draw: *

      let draw-ball(pos, base-col, light-col, label) = {
        circle(pos, radius: 0.33, fill: gradient.radial(light-col, base-col, focal-center: (32%, 30%)), stroke: 0.8pt + base-col.darken(25%))
        content(pos, text(size: 7.5pt, weight: "bold", style: "normal", fill: white)[#label])
      }

      bezier((-1.85, 2.38), (-1.85, -0.85), (-1.96, 0.75), stroke: 1.6pt + slate-dark)
      bezier((1.85, 2.38), (1.85, -0.85), (1.96, 0.75), stroke: 1.6pt + slate-dark)
      bezier((-1.85, -0.85), (1.85, -0.85), (-1.55, -1.75), (1.55, -1.75), stroke: 1.6pt + slate-dark)
      line((-2.05, 2.38), (-1.68, 2.38), stroke: 1.6pt + slate-dark)
      line((1.68, 2.38), (2.05, 2.38), stroke: 1.6pt + slate-dark)

      let greens = ((-0.92, 1.65), (0.0, 1.65), (0.92, 1.65), (-0.92, 0.85), (0.0, 0.85), (0.92, 0.85))
      for (idx, p) in greens.enumerate() {
        draw-ball(p, rgb("#16A34A"), rgb("#86EFAC"), "G" + str(idx + 1))
      }

      let blues = ((-0.92, 0.05), (0.0, 0.05), (0.92, 0.05), (-0.48, -0.75), (0.48, -0.75))
      for (idx, p) in blues.enumerate() {
        draw-ball(p, rgb("#2563EB"), rgb("#93C5FD"), "B" + str(idx + 1))
      }

      line((2.35, 0.55), (4.55, 0.55), mark: (end: ">"), stroke: 1.4pt + zju-navy)
      content((3.45, 1.05), text(size: 8.5pt, weight: "bold", style: "normal", fill: zju-navy)[Draw 3 balls])
      content((3.45, 0.08), text(size: 8pt, style: "normal", fill: slate-muted)[without replacement])

      rect((4.85, -0.50), (9.05, 1.60), radius: 0.2, fill: card-bg, stroke: (dash: "dashed", paint: zju-navy.lighten(30%), thickness: 1pt))
      content((6.95, 1.22), text(size: 8.5pt, weight: "bold", style: "normal", fill: zju-navy)[Sample of 3 Balls])
      draw-ball((5.75, 0.25), rgb("#2563EB"), rgb("#93C5FD"), "B")
      draw-ball((6.95, 0.25), rgb("#2563EB"), rgb("#93C5FD"), "B")
      draw-ball((8.15, 0.25), rgb("#16A34A"), rgb("#86EFAC"), "G")
      content((6.95, -0.92), text(size: 8pt, style: "normal", fill: slate-muted)[Total: 6 Green + 5 Blue = 11 balls])
    }),
    caption: [Experiment setup: an urn containing 6 green balls and 5 blue balls, drawing 3 without replacement.],
  )

  #subtask(show-points: false)[What is the size of the sample space $|Omega|$?]
  #subtask(show-points: false)[What is $P(A)$, where $A$ is the event that the draw includes balls of *different colors* (i.e., at least one green and at least one blue ball)?]
  #subtask(show-points: false)[What is $P(B)$, where $B$ is the event of drawing *at least 1 green ball* ($>= 1$ green ball)?]
]

#solution[
  *Part (1): Size of the sample space $|Omega|$.*

  Treating the 11 balls as distinguishable and taking unordered 3-ball subsets:
  $ |Omega| = C_(11)^3 = 11! / (3! dot 8!) = (11 times 10 times 9) / (3 times 2 times 1) = 165. $

  *Part (2): Probability $P(A)$ of drawing balls of different colors.*

  Since only two colors exist in the urn, having "balls of different colors" is logically identical to *not* drawing 3 balls of the same color (neither `GGG` nor `BBB`). We show two equivalent ways to compute $P(A)$:

  *Method A — Complement Rule (fastest, completing the right-margin work in the notes):*
  - Number of ways to draw 3 green balls: $binom(6, 3) = (6 times 5 times 4) / (3 times 2 times 1) = 20$.
  - Number of ways to draw 3 blue balls: $binom(5, 3) = (5 times 4) / (2 times 1) = 10$.
  - Probability that all 3 balls have the *same* color:
    $ P(A^c) = P("all green") + P("all blue") = (20 + 10) / 165 = 30 / 165 = 6 / 33 = 2 / 11. $
  - Subtracting from 1:
    $ P(A) = 1 - P(A^c) = 1 - 2 / 11 = 9 / 11. $

  *Method B — Direct Ordered Enumeration (and Combinatorial Check):*
  - *1 Green & 2 Blue:* There are $binom(3, 1) = 3$ ordered sequences (`GBB`, `BGB`, `BBG`), each occurring with probability
    $ 6 / 11 times 5 / 10 times 4 / 9 = 4 / 33 quad arrow.r.double quad P("1G, 2B") = 3 times 4 / 33 = 12 / 33. $
  - *2 Green & 1 Blue:* There are $binom(3, 2) = 3$ ordered sequences (`GGB`, `GBG`, `BGG`), each occurring with probability
    $ 6 / 11 times 5 / 10 times 5 / 9 = 5 / 33 quad arrow.r.double quad P("2G, 1B") = 3 times 5 / 33 = 15 / 33. $
  - Summing all 6 ordered sequences in $A$:
    $ P(A) = 12 / 33 + 15 / 33 = 27 / 33 = 9 / 11. $
    (Equivalently, using unordered combinations: $P(A) = (binom(6, 1) binom(5, 2) + binom(6, 2) binom(5, 1)) / binom(11, 3) = (60 + 75) / 165 = 135 / 165 = 9 / 11$.)

  #figure(
    cetz.canvas(length: 1.0cm, {
      import cetz.draw: *

      let mini-seq(x, y, seq, border-col, bg-col, tag) = {
        rect((x - 1.62, y - 0.85), (x + 1.62, y + 0.80), radius: 0.16, fill: bg-col, stroke: 0.9pt + border-col)
        let offsets = (-0.66, 0.0, 0.66)
        for (k, ch) in seq.clusters().enumerate() {
          let c = if ch == "G" { rgb("#16A34A") } else { rgb("#2563EB") }
          circle((x + offsets.at(k), y + 0.38), radius: 0.21, fill: c, stroke: 0.6pt + c.darken(25%))
          content((x + offsets.at(k), y + 0.38), text(size: 6.8pt, weight: "bold", fill: white)[#ch])
        }
        content((x, y - 0.02), anchor: "north", text(size: 7.6pt, fill: slate-dark)[#tag])
      }

      content((5.25, 5.15), text(size: 9.2pt, weight: "bold", fill: zju-navy)[Complete Partition of All 8 Ordered Color Sequences])

      content((1.70, 4.22), anchor: "south", text(size: 8.3pt, weight: "bold", fill: slate-muted)[$A^c$: Same color ($2/11$)])
      mini-seq(1.70, 3.25, "GGG", slate-muted, rgb("#F1F5F9"), [$P = 20/165 = 4/33$])
      mini-seq(1.70, 1.25, "BBB", slate-muted, rgb("#F1F5F9"), [$P = 10/165 = 2/33$])

      content((5.25, 4.22), anchor: "south", text(size: 8.3pt, weight: "bold", fill: zju-green)[$A$: 1G & 2B ($12/33$)])
      mini-seq(5.25, 3.25, "GBB", zju-amber, zju-amber.lighten(88%), [$4/33$ (in notes)])
      mini-seq(5.25, 1.25, "BGB", zju-green, zju-green-soft, [$4/33$ (missing!)])
      mini-seq(5.25, -0.75, "BBG", zju-green, zju-green-soft, [$4/33$ (missing!)])

      content((8.80, 4.22), anchor: "south", text(size: 8.3pt, weight: "bold", fill: zju-blue)[$A$: 2G & 1B ($15/33$)])
      mini-seq(8.80, 3.25, "GBG", zju-amber, zju-amber.lighten(88%), [$5/33$ (in notes)])
      mini-seq(8.80, 1.25, "GGB", zju-blue, zju-blue.lighten(88%), [$5/33$ (missing!)])
      mini-seq(8.80, -0.75, "BGG", zju-blue, zju-blue.lighten(88%), [$5/33$ (missing!)])
    }),
    caption: [All 8 ordered 3-ball color sequences: only 2 of the 6 sequences belonging to $A$ were summed in the original handwritten calculation.],
  )

  #callout(
    "Original Note's Answer of 3/11 Was Wrong",
    zju-amber-dark,
    zju-amber.lighten(89%),
  )[
    In the original handwritten notes, Part (2) was computed as
    $ P("GBB") + P("GBG") = (6 / 11 times 5 / 10 times 4 / 9) + (6 / 11 times 5 / 10 times 5 / 9) = 4 / 33 + 5 / 33 = 3 / 11. $
    *Why this is incorrect:* Multiplying sequential draw probabilities tracks *specific draw positions*. Thus $P("GBB")$ only counts *"Green 1st, Blue 2nd, Blue 3rd"*, omitting the equally likely reorderings `BGB` and `BBG`. Likewise, $P("GBG")$ omits `GGB` and `BGG`. Because each mixed composition has $3$ valid orderings, summing only 2 of the 6 sequences undercounts by a factor of $3$:
    $ P(A) = 3 times 3 / 11 = 9 / 11. $
    Notice also that the right-margin calculation in the notes already found $30 / 165 = 2 / 11 = P(A^c)$; it only missed the final complement step $1 - 2 / 11 = 9 / 11$.
  ]

  #v(4pt)
  *Part (3): Probability $P(B)$ of drawing at least 1 green ball.*

  The complementary event $B^c$ is drawing *zero* green balls, meaning all 3 balls are blue (`BBB`):
  $ P(B^c) = P("BBB") = 5 / 11 times 4 / 10 times 3 / 9 = 2 / 33. $
  By the complement rule:
  $ P(B) = 1 - P("BBB") = 1 - 2 / 33 = 31 / 33. $
]

#pagebreak()

= Conceptual Remark: Disjoint vs. Independent Events

A classic misconception in introductory probability is assuming that *disjoint* (mutually exclusive) events are automatically *independent*. In reality, these two notions live at fundamentally different levels: *disjointness* is a pure *set-theoretic* property, whereas *independence* is a property of the *probability measure* $P$.

#figure(
  cetz.canvas(length: 0.90cm, {
    import cetz.draw: *

    rect((0.0, 0.0), (6.3, 4.35), radius: 0.18, fill: card-bg, stroke: 1.1pt + slate-dark)
    content((0.45, 3.96), text(size: 10pt, weight: "bold", fill: slate-dark)[$Omega$])
    content((3.15, 3.96), text(size: 9pt, weight: "bold", fill: zju-crimson)[Disjoint Events])

    circle((1.90, 2.22), radius: 1.02, fill: zju-navy.lighten(82%), stroke: 1.2pt + zju-navy)
    content((1.90, 2.22), text(size: 11pt, weight: "bold", fill: zju-navy)[$A$])

    circle((4.40, 2.22), radius: 1.02, fill: zju-crimson.lighten(82%), stroke: 1.2pt + zju-crimson)
    content((4.40, 2.22), text(size: 11pt, weight: "bold", fill: zju-crimson)[$B$])

    content((3.15, 0.55), text(size: 8.2pt, fill: slate-dark)[$A inter B = emptyset arrow.r.double P(B mid(|) A) = 0$])

    rect((6.9, 0.0), (13.6, 4.35), radius: 0.18, fill: card-bg, stroke: 1.1pt + slate-dark)
    content((7.35, 3.96), text(size: 10pt, weight: "bold", fill: slate-dark)[$Omega$])
    content((10.25, 3.96), text(size: 9pt, weight: "bold", fill: zju-green)[Independent Events])

    rect((8.0, 1.15), (12.8, 3.25), fill: white, stroke: 0.8pt + slate-muted)
    rect((8.0, 2.20), (10.4, 3.25), fill: zju-navy.lighten(82%), stroke: 0.8pt + slate-muted)
    rect((10.4, 2.20), (12.8, 3.25), fill: gradient.linear(zju-navy.lighten(72%), rgb("#7C3AED").lighten(74%), zju-crimson.lighten(72%), angle: 45deg), stroke: 1.2pt + rgb("#6D28D9"))
    rect((10.4, 1.15), (12.8, 2.20), fill: zju-crimson.lighten(82%), stroke: 0.8pt + slate-muted)

    content((9.2, 2.725), text(size: 9.2pt, fill: zju-navy)[$\{1\}$])
    content((11.6, 2.725), text(size: 9.2pt, weight: "bold", fill: rgb("#5B21B6"))[$\{2\}$])
    content((9.2, 1.675), text(size: 9.2pt, fill: slate-muted)[$\{4\}$])
    content((11.6, 1.675), text(size: 9.2pt, fill: zju-crimson)[$\{3\}$])

    content((7.55, 2.725), text(size: 9.2pt, weight: "bold", fill: zju-navy)[$A$])
    content((11.6, 3.52), text(size: 9.2pt, weight: "bold", fill: zju-crimson)[$B$])

    content((10.25, 0.55), text(size: 8.0pt, fill: slate-dark)[$P(A inter B) = 1/4 = 1/2 dot 1/2 = P(A) P(B)$])
  }),
  caption: [Left: Disjoint events never overlap, creating maximal negative dependence. Right: Uniform probability on $Omega = \{1,2,3,4\}$ with $A=\{1,2\}$ and $B=\{2,3\}$; independence requires a precise proportional overlap.],
)

#figure(
  table(
    columns: (auto, 1fr, 1fr),
    inset: 5.5pt,
    align: (left, left, left),
    stroke: 0.5pt + slate-muted.lighten(50%),
    fill: (_, y) => if y == 0 { zju-navy.lighten(90%) } else { none },
    [*Aspect*], [*Disjoint (Mutually Exclusive)*], [*Independent*],
    [*Definition*], [$A inter B = emptyset$], [$P(A inter B) = P(A) P(B)$],
    [*Depends on $P$?*], [No — purely set-theoretic.], [Yes — depends directly on the probability measure $P$.],
    [*Probabilistic meaning*], [If $A$ occurs, $B$ cannot occur ($P(B mid(|) A) = 0$).], [Knowing $A$ occurred does not change the chance of $B$ ($P(B mid(|) A) = P(B)$).],
    [*Key formula*], [Union simplifies: $P(A union B) = P(A) + P(B)$.], [Intersection simplifies: $P(A inter B) = P(A) P(B)$.],
  ),
  caption: [Side-by-side comparison of disjointness and independence.],
)

#callout(
  "Key Takeaway: Non-Trivial Disjoint Events Are Never Independent",
  zju-navy,
  zju-navy.lighten(94%),
)[
  Suppose $A$ and $B$ are both *disjoint* and *independent*. Then:
  $ P(A) P(B) = P(A inter B) = P(emptyset) = 0. $
  Hence $A$ and $B$ can be simultaneously disjoint and independent *if and only if* $P(A) = 0$ or $P(B) = 0$. Whenever $P(A) > 0$ and $P(B) > 0$, disjointness implies $P(A) P(B) > 0 != 0 = P(A inter B)$, so the two events are strictly *dependent*.

  *Measure-dependence check:* On $Omega = \{1, 2, 3, 4\}$ with $A = \{1, 2\}$ and $B = \{2, 3\}$ (clearly not disjoint):
  - Under the uniform measure $P(\{k\}) = 1/4$: $P(A) = P(B) = 1/2$ and $P(A inter B) = 1/4 = P(A) P(B)$ $arrow.r$ *independent*.
  - Under the weighted measure $P(\{1\}) = P(\{3\}) = 0.1$, $P(\{2\}) = P(\{4\}) = 0.4$: still $P(A) = P(B) = 0.5$, but now $P(A inter B) = 0.4 != 0.25$ $arrow.r$ *not independent*, even though the underlying sets did not change at all.
]
