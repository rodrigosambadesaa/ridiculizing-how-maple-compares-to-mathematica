(* Correct, idiomatic Wolfram Language examples *)

ClearAll[collatzStep, hailstoneSequence];

collatzStep[n_Integer?Positive] :=
  If[EvenQ[n], Quotient[n, 2], 3 n + 1];

hailstoneSequence[n_Integer?Positive] :=
  NestWhileList[collatzStep, n, # =!= 1 &];

VerificationTest[
  hailstoneSequence[13],
  {13, 40, 20, 10, 5, 16, 8, 4, 2, 1}
]

ClearAll[myProcedure];

myProcedure[x_Integer] :=
  If[x > 3, 1, 2];

VerificationTest[myProcedure[4], 1]
VerificationTest[myProcedure[2], 2]

ClearAll[plotExplorer];

plotExplorer[] := Manipulate[
  Plot[{Sin[x], Cos[k x]}, {x, 0, 2 Pi},
    PlotLegends -> {"sin(x)", "cos(k x)"},
    PlotRange -> {-1, 1},
    ImageSize -> Large
  ],
  {{k, 1, "k"}, 1, 10, 1, Appearance -> "Labeled"}
];

ClearAll[stableSequence];

stableSequence[n_Integer?NonNegative, p_Integer?Positive : 80] :=
  N[NestList[(1 + #)/2 &, 1/3, n], p];

(* Exact symbolic assumptions *)
FullSimplify[Sqrt[x^2]]
FullSimplify[Sqrt[x^2], x > 0]
