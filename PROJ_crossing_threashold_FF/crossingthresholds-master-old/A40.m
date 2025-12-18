(* ::Package:: *)

(* :Title: A40 Antenna                                              			*)

(*
	This software is covered by the GNU General Public License 3.
	Copyright (C) 1990-2020 Rolf Mertig
	Copyright (C) 1997-2020 Frederik Orellana
	Copyright (C) 2014-2020 Vladyslav Shtabovenko
*)

(* :Summary:  Ga^* -> Q Qbar g g, QCD, total decay rate, tree    			*)

(* ------------------------------------------------------------------------ *)



(* ::Title:: *)
(*A40 massive antenna*)


(* ::Section:: *)
(*Load FeynCalc and the necessary add-ons or other packages*)


description="Ga^* -> Q Qbar g g, QCD, total decay rate, tree";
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


(* ::Section:: *)
(*Generate Feynman diagrams*)


(* ::Text:: *)
(*Nicer typesetting*)


MakeBoxes[k1,TraditionalForm]:="\!\(\*SubscriptBox[\(k\), \(1\)]\)";
MakeBoxes[k2,TraditionalForm]:="\!\(\*SubscriptBox[\(k\), \(2\)]\)";
MakeBoxes[k3,TraditionalForm]:="\!\(\*SubscriptBox[\(k\), \(3\)]\)";
MakeBoxes[k4,TraditionalForm]:="\!\(\*SubscriptBox[\(k\), \(4\)]\)";
MakeBoxes[l1,TraditionalForm]:="\!\(\*SubscriptBox[\(l\), \(1\)]\)";
MakeBoxes[l2,TraditionalForm]:="\!\(\*SubscriptBox[\(l\), \(2\)]\)";
MakeBoxes[j1,TraditionalForm]:="\!\(\*SubscriptBox[\(j\), \(1\)]\)";
MakeBoxes[j2,TraditionalForm]:="\!\(\*SubscriptBox[\(j\), \(2\)]\)";


(* ::Text:: *)
(*Also for Mandelstam, to check with expressions from LaTeX*)


MakeBoxes[s12,TraditionalForm]:="\!\(\*SubscriptBox[\(s\), \(12\)]\)";
MakeBoxes[s13,TraditionalForm]:="\!\(\*SubscriptBox[\(s\), \(13\)]\)";
MakeBoxes[s14,TraditionalForm]:="\!\(\*SubscriptBox[\(s\), \(14\)]\)";
MakeBoxes[s23,TraditionalForm]:="\!\(\*SubscriptBox[\(s\), \(23\)]\)";
MakeBoxes[s24,TraditionalForm]:="\!\(\*SubscriptBox[\(s\), \(24\)]\)";
MakeBoxes[s34,TraditionalForm]:="\!\(\*SubscriptBox[\(s\), \(34\)]\)";
MakeBoxes[s134,TraditionalForm]:="\!\(\*SubscriptBox[\(s\), \(134\)]\)";
MakeBoxes[s234,TraditionalForm]:="\!\(\*SubscriptBox[\(s\), \(234\)]\)";


diags = InsertFields[CreateTopologies[0, 1 -> 4], {V[1]} ->
	{F[3, {3}], -F[3, {3}], V[5], V[5]}, InsertionLevel -> {Classes},
	Model -> "SMQCD"];
(*Paint[diags, ColumnsXRows -> {2, 1}, Numbering -> Simple,
	SheetHeader->None,ImageSize->{512,256}];*)
diagden=InsertFields[CreateTopologies[0, 1 -> 2], {V[1]} ->
	{F[3, {1}], -F[3, {1}]}, InsertionLevel -> {Classes},
	Model -> "SMQCD"];
diags3g = DiagramExtract[diags,{3,6}];
diags2g124 = DiagramExtract[diags,{1,2,4}];
diags2g578 = DiagramExtract[diags,{5,7,8}];
(*diagsmlessver = DiagramExtract[diags,{2,4}];
diagsmivever = DiagramExtract[diags,{6,8}];*)
"Diagrams with massive quarks attached to photon + two gluons"
Paint[diags, ColumnsXRows -> {2, 1}, Numbering -> Simple,
	SheetHeader->None,ImageSize->{512,256}];
"Normalisation"
Paint[diagden, ColumnsXRows -> {2, 1}, Numbering -> Simple,
	SheetHeader->None,ImageSize->{512,256}];


(* ::Section:: *)
(*Obtain the amplitudes*)


amp3g[0] = FCFAConvert[CreateFeynAmp[diags3g], IncomingMomenta->{p},
	OutgoingMomenta->{k1,k2,k3,k4},UndoChiralSplittings->True,
	ChangeDimension->D,
	List->False, SMP->True, Contract->True,DropSumOver->True,
	Prefactor->(3/2)*SMP["e_Q"],FinalSubstitutions -> {SMP["m_t"]->SMP["m_q"]}]


amp2g124[0] = FCFAConvert[CreateFeynAmp[diags2g124], IncomingMomenta->{p},
	OutgoingMomenta->{k1,k2,k3,k4},UndoChiralSplittings->True,
	ChangeDimension->D,
	List->False, SMP->True, Contract->True,DropSumOver->True,
	Prefactor->(3/2)*SMP["e_Q"],FinalSubstitutions -> {SMP["m_t"]->SMP["m_q"]}]


amp2g578[0] = FCFAConvert[CreateFeynAmp[diags2g578], IncomingMomenta->{p},
	OutgoingMomenta->{k1,k2,k3,k4},UndoChiralSplittings->True,
	ChangeDimension->D,
	List->False, SMP->True, Contract->True,DropSumOver->True,
	Prefactor->(3/2)*SMP["e_Q"],FinalSubstitutions -> {SMP["m_t"]->SMP["m_q"]}]


ampden[0] = FCFAConvert[CreateFeynAmp[diagden], IncomingMomenta->{p},
	OutgoingMomenta->{j1,j2},UndoChiralSplittings->True,
	ChangeDimension->D,
	List->False, SMP->True, Contract->True,DropSumOver->True,
	Prefactor->(3/2)*SMP["e_Q"],FinalSubstitutions -> {SMP["m_u"] -> SMP["m_q"]}]


(* ::Section:: *)
(*Fix the kinematics*)


FCClearScalarProducts[];
SPD[k1]=SMP["m_q"]^2;
SPD[k2]=SMP["m_q"]^2;
SPD[k3]=0;
SPD[k4]=0;
SPD[k1,k2]=s12/2;
SPD[k1,k3]=s13/2;
SPD[k1,k4]=s14/2;
SPD[k2,k3]=s23/2;
SPD[k2,k4]=s24/2;
SPD[k3,k4]=s34/2;
(*For denominator*)
SPD[j1]=SMP["m_q"]^2;
SPD[j2]=SMP["m_q"]^2;
SPD[j1,j2]=(QQ-SPD[j1]-SPD[j2])/2; 


(* ::Section:: *)
(*Square the amplitudes*)


(* ::Text:: *)
(*Numerator*)


ampSquared3g[0] =(amp3g[0] (ComplexConjugate[amp3g[0]]))//SUNSimplify[#,SUNNToCACF -> False]&//
	DoPolarizationSums[#,p,0,
	VirtualBoson->True]&//DoPolarizationSums[#,k3,0,
	VirtualBoson->True]&//DoPolarizationSums[#,k4,0,
	VirtualBoson->True]&//FermionSpinSum//DiracSimplify//FeynAmpDenominatorExplicit//Simplify;


ampSquared2g124[0] =(amp2g124[0] (ComplexConjugate[amp2g124[0]]))//SUNSimplify[#,SUNNToCACF -> False]&//
	DoPolarizationSums[#,p,0,
	VirtualBoson->True]&//DoPolarizationSums[#,k3,0,
	VirtualBoson->True]&//DoPolarizationSums[#,k4,0,
	VirtualBoson->True]&//FermionSpinSum//DiracSimplify//FeynAmpDenominatorExplicit//Simplify;


ampSquared2g578[0] =(amp2g578[0] (ComplexConjugate[amp2g578[0]]))//SUNSimplify[#,SUNNToCACF -> False]&//
	DoPolarizationSums[#,p,0,
	VirtualBoson->True]&//DoPolarizationSums[#,k3,0,
	VirtualBoson->True]&//DoPolarizationSums[#,k4,0,
	VirtualBoson->True]&//FermionSpinSum//DiracSimplify//FeynAmpDenominatorExplicit//Simplify;


ampSquaredint1[0] =(amp3g[0] (ComplexConjugate[amp2g124[0]])+amp2g124[0] (ComplexConjugate[amp3g[0]]))//SUNSimplify[#,Explicit->True,SUNNToCACF -> False]&//
	DoPolarizationSums[#,p,0,
	VirtualBoson->True]&//DoPolarizationSums[#,k3,0,
	VirtualBoson->True]&//DoPolarizationSums[#,k4,0,
	VirtualBoson->True]&//FermionSpinSum//DiracSimplify//FeynAmpDenominatorExplicit//Simplify


%/.{D->4,N->3}//Simplify


ampSquaredint2[0] =(amp3g[0] (ComplexConjugate[amp2g578[0]])+amp2g578[0] (ComplexConjugate[amp3g[0]]))//SUNSimplify[#,SUNNToCACF -> False]&//
	DoPolarizationSums[#,p,0,
	VirtualBoson->True]&//DoPolarizationSums[#,k3,0,
	VirtualBoson->True]&//DoPolarizationSums[#,k4,0,
	VirtualBoson->True]&//FermionSpinSum//DiracSimplify//FeynAmpDenominatorExplicit//Simplify


ampSquaredint3[0] =(amp2g124[0] (ComplexConjugate[amp2g578[0]])+amp2g578[0] (ComplexConjugate[amp2g124[0]]))//SUNSimplify[#,SUNNToCACF -> False]&//
	DoPolarizationSums[#,p,0,
	VirtualBoson->True]&//DoPolarizationSums[#,k3,0,\[AliasDelimiter]\[AliasDelimiter]
	VirtualBoson->True]&//DoPolarizationSums[#,k4,0,
	VirtualBoson->True]&//FermionSpinSum//DiracSimplify//FeynAmpDenominatorExplicit//Simplify


(* ::Text:: *)
(*Denominator*)


ampSquareden[0] =(ampden[0] (ComplexConjugate[ampden[0]]))//SUNSimplify[#,SUNNToCACF -> False]&//
	DoPolarizationSums[#,p,0,
	VirtualBoson->True]&//FermionSpinSum//
	DiracSimplify//FeynAmpDenominatorExplicit//Simplify


(* ::Text:: *)
(*Check with eq. (2.18) of https://arxiv.org/pdf/1309.6887.pdf*)


calM0QQbar2=4((1-\[Epsilon])q^2+2m^2);
ourcalM0QQbar2=ampSquareden[0]/SMP["e"]^2/SMP["e_Q"]^2/SUNN/.{D->4-2\[Epsilon],QQ->q^2,SMP["m_q"]->m};
Simplify[calM0QQbar2-ourcalM0QQbar2]


(* ::Section:: *)
(*Compute the antennas*)


M23g=Collect[ampSquared3g[0]/ampSquareden[0]/(SUNN^2-1)/SMP["g_s"]^4/.{QQ->q^2,SMP["m_q"]->m}//Simplify,SUNN];


M22g124=Collect[ampSquared2g124[0]/ampSquareden[0]/(SUNN^2-1)/SMP["g_s"]^4/.{QQ->q^2,SMP["m_q"]->m}//Simplify,SUNN];


M22g578=Collect[ampSquared2g578[0]/ampSquareden[0]/(SUNN^2-1)/SMP["g_s"]^4/.{QQ->q^2,SMP["m_q"]->m}//Simplify,SUNN];


M2intreal=Collect[ampSquaredint3[0]/ampSquareden[0]/(SUNN^2-1)/SMP["g_s"]^4/.{QQ->q^2,SMP["m_q"]->m}//Simplify,SUNN]


(* ::Text:: *)
(*Multiply by N^2 since CoefficientList works with a Polynomial (extra factor N somewhere?)*)


A40andAtilde40=CoefficientList[(M23g+M22g124+M22g578+M2intreal)*SUNN^2//Simplify,SUNN]
Length[A40andAtilde40]


A40=A40andAtilde40[[3]]/2
Atilde40=A40andAtilde40[[1]];


(* ::Section:: *)
(*Check the final results*)


A40eps0=Normal[Series[A40/.{D->4-2\[Epsilon]},{\[Epsilon],0,0}]]//Simplify


Atilde40eps0=Normal[Series[Atilde40/.{D->4-2\[Epsilon]},{\[Epsilon],0,0}]]//Simplify;


(* ::Text:: *)
(*Known result: eq. (A.1) and (A.2) from https://arxiv.org/pdf/1309.6887.pdf*)


FullSimplify[Atilde40eps0-Atilde40BBD/.{s1342->q^2,s134->s14+s13+s34,s234->s23+s24+s34}];


diff=Simplify[A40eps0-A40BBDpaper/.{s134->s14+s13+s34,s234->s23+s24+s34,s1234->2*q^2,mQ->m}];
Coefficient[Coefficient[A40BBDpaper,1/(4*mQ^2+s1234)],mQ^6]
Coefficient[Coefficient[diff,1/(2m^2+q^2)],m^6]//FullSimplify



