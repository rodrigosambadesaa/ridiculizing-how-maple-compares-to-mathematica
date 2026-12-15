(* Correct programs compatible with Mathematica 10
   (the version used in most of the Maple brochure comparison).

   This file deliberately avoids recent Wolfram Language conveniences.
*)

ClearAll[collatzStep, hailstoneSequence];

collatzStep[n_Integer?Positive] :=
  If[EvenQ[n], Quotient[n, 2], 3 n + 1];

(* Idiomatic Mathematica 10 solution to the Hailstone example. *)
hailstoneSequence[n_Integer?Positive] :=
  NestWhileList[collatzStep, n, # =!= 1 &];

hailstoneSequence[13]
(* {13, 40, 20, 10, 5, 16, 8, 4, 2, 1} *)

(* Procedural alternative, also valid in Mathematica 10. *)
ClearAll[hailstoneProcedural];

hailstoneProcedural[n_Integer?Positive] := Module[
  {x = n, sequence = {n}},
  While[x =!= 1,
    x = collatzStep[x];
    sequence = Append[sequence, x];
  ];
  sequence
];

VerificationTest[
  hailstoneSequence[13],
  {13, 40, 20, 10, 5, 16, 8, 4, 2, 1}
];

VerificationTest[
  hailstoneProcedural[13],
  hailstoneSequence[13]
];

(* Correct translation of Maple's MyProc example.
   The parameter is called x, not N or n, and the result is returned. *)
ClearAll[myProcedure];

myProcedure[x_Integer] :=
  If[x > 3, 1, 2];

VerificationTest[myProcedure[4], 1];
VerificationTest[myProcedure[2], 2];

(* Version showing output while still returning a useful value. *)
ClearAll[myProcedureWithMessage];

myProcedureWithMessage[x_Integer] := Module[{result},
  result = If[x > 3, 1, 2];
  Print[result];
  result
];

(* Explicitly structured If/Module example. *)
ClearAll[describeInteger];

describeInteger[x_Integer] := Module[{},
  If[x > 3,
    Print[1],
    Print[2]
  ];
  1
];

VerificationTest[describeInteger[4], 1];
VerificationTest[describeInteger[2], 1];

(* Mathematica 10 interactive example. GUIKit is not required. *)
ClearAll[plotExplorer];

plotExplorer[] := Manipulate[
  Plot[Sin[a x], {x, 0, 2 Pi},
    PlotRange -> {-1, 1},
    PlotLabel -> Row[{"a = ", NumberForm[a, {3, 2}]}]
  ],
  {{a, 1, "frequency"}, 0.1, 5,
    Appearance -> "Labeled"}
];

(* A second Manipulate example with two plotted functions. *)
ClearAll[comparisonExplorer];

comparisonExplorer[] := Manipulate[
  Plot[{Sin[x], Cos[k x]}, {x, 0, 2 Pi},
    PlotLegends -> {"sin(x)", "cos(k x)"},
    PlotRange -> {-1, 1},
    ImageSize -> Large
  ],
  {{k, 1, "k"}, 1, 10, 1,
    Appearance -> "Labeled"}
];

(* Assumptions: the general result is correct, and the restricted
   result follows after stating the domain. *)
generalRoot = FullSimplify[Sqrt[x^2]];
positiveRoot = FullSimplify[Sqrt[x^2], x > 0];

realNorm = FullSimplify[
  Norm[{a, b, c}],
  Element[{a, b, c}, Reals]
];

(* Exact arithmetic and arbitrary-precision output. *)
exactValue = 1/3;
fiftyDigitValue = N[exactValue, 50];

ClearAll[stableSequence];

stableSequence[n_Integer?NonNegative, p_Integer?Positive : 80] :=
  N[NestList[(1 + #)/2 &, 1/3, n], p];

(* Reproducible timing in Mathematica 10. *)
RepeatedTiming[
  Expand[(x + y + z)^20];
];

(* The important point is to compare equal mathematical results. *)
sameResultQ[left_, right_] :=
  TrueQ[Simplify[left - right] === 0];
