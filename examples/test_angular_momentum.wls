#!/usr/bin/env wolframscript
(* Test: Angular Momentum Operators *)

scriptDir = If[$InputFileName =!= "", DirectoryName[$InputFileName], Directory[]];
Get[FileNameJoin[{ParentDirectory[scriptDir], "DiracQ", "DiracQV1.m"}]];

passed = 0;
failed = 0;

test[name_, result_, expected_] := Module[{ok},
    ok = Simplify[result - expected] === 0;
    If[ok,
        passed++; Print["  PASS: ", name],
        failed++; Print["  FAIL: ", name];
        Print["    Expected: ", expected];
        Print["    Got:      ", result]
    ]
];

Print["=== Test: Angular Momentum ===\n"];

(* [J_x, J_y] = I*hbar**J_z (and cyclic) *)
(* Note: result uses NonCommutativeMultiply since J is an operator *)
test["[J[i,x], J[i,y]] = I*hbar**J[i,z]",
    Commutator[J[i, x], J[i, y]],
    I \[HBar] J[i, z]
];

test["[J[i,y], J[i,z]] = I*hbar*J[i,x]",
    Commutator[J[i, y], J[i, z]],
    I \[HBar] J[i, x]
];

test["[J[i,z], J[i,x]] = I*hbar*J[i,y]",
    Commutator[J[i, z], J[i, x]],
    I \[HBar] J[i, y]
];

(* Same-component commutator vanishes *)
test["[J[i,x], J[i,x]] = 0",
    Commutator[J[i, x], J[i, x]],
    0
];

(* Different sites: result is I*hbar*delta[i,j]**J[i,z] *)
(* This is correct -- the package uses delta functions rather than assuming i!=j *)
test["[J[i,x], J[j,y]] = I*hbar*delta[i,j]*J[i,z]",
    Commutator[J[i, x], J[j, y]],
    I \[HBar] \[Delta][i, j] J[i, z]
];

(* Products on the same site have no simplification rule that holds for every spin, *)
(* so they must stay as products (J_x^2 is not 1, and J_x J_y is not I hbar/2 J_z) *)
test["ProductQ[J[i,x], J[i,x]] stays a product",
    ProductQ[J[i, x], J[i, x]],
    J[i, x] ** J[i, x]
];

test["ProductQ[J[i,x], J[i,y]] stays a product",
    ProductQ[J[i, x], J[i, y]],
    J[i, x] ** J[i, y]
];

test["ProductQ[J[i,x,g], J[i,y,g]] stays a product (same species)",
    ProductQ[J[i, x, g], J[i, y, g]],
    J[i, x, g] ** J[i, y, g]
];

test["{J[i,x], J[i,y]} = J[i,x]**J[i,y] + J[i,y]**J[i,x]",
    AntiCommutator[J[i, x], J[i, y]],
    J[i, x] ** J[i, y] + J[i, y] ** J[i, x]
];

(* Commutators with products of J *)
test["[J[i,x]**J[i,x], J[i,z]] = -I*hbar*(J[i,x]**J[i,y] + J[i,y]**J[i,x])",
    Commutator[J[i, x] ** J[i, x], J[i, z]],
    -I \[HBar] (J[i, x] ** J[i, y] + J[i, y] ** J[i, x])
];

test["[J[i,x,g]**J[i,x,g], J[i,z,g]] = -I*hbar*(J[i,x,g]**J[i,y,g] + J[i,y,g]**J[i,x,g])",
    Commutator[J[i, x, g] ** J[i, x, g], J[i, z, g]],
    -I \[HBar] (J[i, x, g] ** J[i, y, g] + J[i, y, g] ** J[i, x, g])
];

test["[J[1,x]**J[2,x], J[1,z]] = -I*hbar*J[1,y]**J[2,x] (different sites)",
    Commutator[J[1, x] ** J[2, x], J[1, z]],
    -I \[HBar] J[1, y] ** J[2, x]
];

(* The Casimir operator commutes with every component *)
casimir = J[i, x] ** J[i, x] + J[i, y] ** J[i, y] + J[i, z] ** J[i, z];
Do[
    test["[J^2, J[i," <> ToString[dir] <> "]] = 0",
        SimplifyQ[Commutator[casimir, J[i, dir]]],
        0
    ],
    {dir, {x, y, z}}
];

(* Compare with explicit matrices (hbar = 1) for several spins *)
spinMatrices[s_] := Module[{jz, jp},
    jz = DiagonalMatrix[Range[s, -s, -1]];
    jp = DiagonalMatrix[Table[Sqrt[s (s + 1) - m (m + 1)], {m, s - 1, -s, -1}], 1];
    <|x -> (jp + Transpose[jp])/2, y -> (jp - Transpose[jp])/(2 I), z -> jz|>
];
toMatrix[expr_, mats_] := Expand[expr] /. {
    NonCommutativeMultiply[ops__] :> Dot @@ ({ops} /. J[1, dir_] :> mats[dir]),
    J[1, dir_] :> mats[dir]
} /. \[HBar] -> 1;
matrixCheck[a_, b_, s_] := Module[{mats = spinMatrices[s], ma, mb},
    ma = toMatrix[a, mats];
    mb = toMatrix[b, mats];
    Simplify[toMatrix[Commutator[a, b], mats] - (ma . mb - mb . ma)] === ConstantArray[0, {2 s + 1, 2 s + 1}]
];
lmg = -h J[1, z] - \[Lambda] J[1, x] ** J[1, x];
cases = {
    {"[J_x J_x, J_y]", J[1, x] ** J[1, x], J[1, y]},
    {"[J_x J_y, J_z]", J[1, x] ** J[1, y], J[1, z]},
    {"[J_x J_x, J_z J_z]", J[1, x] ** J[1, x], J[1, z] ** J[1, z]},
    {"[H_LMG, J_x]", lmg, J[1, x]},
    {"[H_LMG, J_y]", lmg, J[1, y]},
    {"[H_LMG, J_z]", lmg, J[1, z]}
};
Do[
    test[case[[1]] <> " matches the matrices for spin 1/2, 1, 3/2, 2",
        Boole[And @@ Table[matrixCheck[case[[2]], case[[3]], s], {s, {1/2, 1, 3/2, 2}}]],
        1
    ],
    {case, cases}
];

Print["\n=== Results: ", passed, " passed, ", failed, " failed ==="];
Exit[If[failed > 0, 1, 0]]
