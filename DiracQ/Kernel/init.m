(* ::Package:: *)

(* initialization file for the package DiracQ_V1` *)
(* The Jupyter kernel has a hidden front end, so DiracQ would open its palette there
   and leave the list of active operators empty, and every commutator would be 0.
   Hiding $FrontEnd while loading makes DiracQ activate all built-in operators, as
   in wolframscript. *)
If[MemberQ[$CommandLine, "ScriptInstall"],
  Block[{$FrontEnd = Null}, Get["DiracQ`DiracQV1`"]],
  Get["DiracQ`DiracQV1`"]
]
