(* ::Package:: *)

(* ::Title:: *)
(*Quark-antiquark production from the decay of a virtual photon - massive*)


(* ::Section:: *)
(*Load FeynCalc and the necessary add-ons or other packages*)


description="El Ael -> Q Qbar, QCD, total cross section, tree";
If[ $FrontEnd === Null,
	$FeynCalcStartupMessages = False;
	Print[description];
];
If[ $Notebooks === False,
	$FeynCalcStartupMessages = False
];
$LoadAddOns={"FeynArts"};
<<FeynCalc`
$FAVerbose = 0;

FCCheckVersion[9,3,1];


SetMandelstam[s,{pa,pb,pc,pd,pe},{0,0,0,0,mh}];


subeps={\!\(TraditionalForm\`Eps[Momentum[xa_], Momentum[xb_], Momentum[xc_], Momentum[xd_]] :> \ I/4*tr5[xa, xb, xc, xd]\)}
TOsingletr5={tr5[pa,pb,pc,pd]:>tr5, tr5[pa,pb,pc,pe]:>-tr5, tr5[pa,pb,pd,pe]:>tr5, tr5[pa,pc,pd,pe]:>-tr5}


needtr1=1/2*(Tr[(1+GA5) . GS[pa] . GS[pb] . GS[pc] . GS[pd]])/.subeps/.TOsingletr5
needtr1alt=1/2*(Tr[GS[pa] . GS[pb] . GS[pc] . GS[pd]]+tr5abcd);
needtr2=1/2*(Tr[(1+GA5) . GS[pa] . GS[pc] . GS[pd] . GS[pa] . GS[pe] . GS[pb]])/.subeps/.TOsingletr5
needtr3=1/2*(Tr[(1+GA5) . GS[pa] . GS[pd] . GS[pe] . GS[pb]])/.subeps/.TOsingletr5
needtr4=1/2*(Tr[(1-GA5) . GS[pa] . (GS[pb]+GS[pc]) . (GS[pa]+GS[pe]) . GS[pe] . GS[pb] . GS[pc]])/.subeps/.TOsingletr5
needtr5=1/2*(Tr[(1-GA5) . GS[pa] . GS[pe] . GS[pb] . GS[pc]])/.subeps/.TOsingletr5


s[1,3]->2*SP[pa,pc]//Simplify


s[1,4]->2*SP[pa,pd]/.{mh:>Sqrt[s[5]]}//Simplify


x1=s[1,2]/.{mh:>Sqrt[s[5]]};
x2=-needtr1/s[1,2]/s[3,4]/.{mh:>Sqrt[s[5]]};
x3=needtr2/s[1,3]/needtr3/.{mh:>Sqrt[s[5]],s[1,3]->2*SP[pa,pc]//Simplify};
x4=s[2,3]/s[1,2]/.{mh:>Sqrt[s[5]]};
x5=-needtr4/s[2,3]/needtr5/.{mh:>Sqrt[s[5]]};
x6=s[4,5]/s[1,2]/.{mh:>Sqrt[s[5]]};
setx={ex[1]->x1,ex[2]->x2,ex[3]->x3,ex[4]->x4,ex[5]->x5,ex[6]->x6}


SetDirectory["/Users/christianbiello/Desktop"];
Export["ex2sijcorr.m",setx]


(*Numerical test*)
numericalsij={s[1, 2] -> 49/576, s[2, 3] -> -15337/2048, s[3, 4] -> 63/4,
  s[4, 5] -> -288491/38912, s[1, 5] -> 455/64, s[5] -> 7, tr5 -> I 49*Sqrt[50998583]/1400832};
ex[1]/.setx/.numericalsij//ComplexExpand(*correct*)
ex[2]/.setx/.numericalsij//Simplify//ComplexExpand(*correct*)
ex[3]/.setx/.numericalsij//Simplify//ComplexExpand(*correct*)
ex[4]/.setx/.numericalsij//Simplify//ComplexExpand(*correct*)
ex[5]/.setx/.numericalsij//Simplify//ComplexExpand(*correct*)
ex[6]/.setx/.numericalsij//Simplify//ComplexExpand(*correct*)


(*Calculations of the needed Mandelstams for the permutation 3<->4*)
mods={smod[2,3]->2*SP[pb,pd]//Simplify,smod[4,5]->2*SP[pc,pe]+s[5]//Simplify}


sijcomp={s[1, 2] -> 49/576, s[2, 3] -> -15337/2048, s[3, 4] -> 63/4,
  s[4, 5] -> -288491/38912, s[1, 5] -> 455/64, s[5] -> 7, tr5 -> I 49 Sqrt[50998583]/1400832};
  mods/.sijcomp


(*calculation of tr5 from a set of momenta*)


ContractLeviCivita[p1_, p2_, p3_, p4_] := 
 Module[{s, LeviCivita, ContractedExpression, SimplifiedExpression}, 
  s = 12; LeviCivita := LeviCivitaTensor[4];
  ContractedExpression = 
   Sum[LeviCivita[[a, b, c, d]] p1[[a]] p2[[b]] p3[[c]] p4[[d]], {a, 
     4}, {b, 4}, {c, 4}, {d, 4}];
  SimplifiedExpression = FullSimplify[ContractedExpression];
  SimplifiedExpression]
MDot[k1_,k2_]:= k1[[1]]*k2[[1]]-k1[[2]]*k2[[2]]-k1[[3]]*k2[[3]]-k1[[4]]*k2[[4]];
MSq[k1_]:= MDot[k1,k1];


MDot[k1_List, k2_List] := k1[[1]]*k2[[1]] - k1[[2]]*k2[[2]] - k1[[3]]*k2[[3]] - k1[[4]]*k2[[4]];
MSq[k_List] := MDot[k, k]//Simplify;
k = {k0, k1, k2, k3};
s[1,2]->MSq[p1+p2]
Gram={{MSq[p1+p1],MSq[p1+p2],MSq[p1+p3],MSq[p1+p4]},{MSq[p2+p1],MSq[p2+p2],MSq[p2+p3],MSq[p2+p4]},{MSq[p3+p1],MSq[p3+p2],MSq[p3+p3],MSq[p3+p4]},{MSq[p4+p1],MSq[p4+p2],MSq[p4+p3],MSq[p4+p4]}}
Det[Gram]//N


parnum = {s -> 1, \[Phi] -> 1/10, y1 -> 3/5,
   mH -> 1/10, \[Theta] ->
   ArcCos[1 + 2/(y1 y2)*(1 - y1 - y2 - mH^2/s)], y2-> 39/60};
p1 = y1 Sqrt[s]/2*{1, 1, 0, 0} /.parnum;
p2 = y2 Sqrt[s]/2*{1, Cos[\[Theta]], -Sin[\[Theta]] Sin[\[Phi]], -Sin[\[Theta]] Cos[\[Phi]]} //.parnum;
p3 = Sqrt[s]/2*{-1, 0, 0, -1} /.parnum;
p4 = Sqrt[s]/2*{-1, 0, 0, 1} /.parnum;
p5 = -p1 - p2 - p3 - p4 /.parnum;
4I*ContractLeviCivita[p1, p2, p3, p4]
%^2//N



