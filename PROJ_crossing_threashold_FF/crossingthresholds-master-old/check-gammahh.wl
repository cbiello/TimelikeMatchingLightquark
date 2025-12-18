(* ::Package:: *)

(* :Title: Ga-QQbarGl                                              			*)

(*
	This software is covered by the GNU General Public License 3.
	Copyright (C) 1990-2020 Rolf Mertig
	Copyright (C) 1997-2020 Frederik Orellana
	Copyright (C) 2014-2020 Vladyslav Shtabovenko
*)

(* :Summary:  Ga^* -> Q Qbar Gl, QCD, total decay rate, tree    			*)

(* ------------------------------------------------------------------------ *)



(* ::Title:: *)
(*Quark-antiquark production with a real gluon emission from the decay of a virtual photon - massless*)


(* ::Section:: *)
(*Load FeynCalc and the necessary add-ons or other packages*)


description="Ga^* -> Q Qbar Gl, QCD, total decay rate, tree";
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


$MTPath= SetDirectory["/Users/christianbiello/packages/HypExp"]
<<HypExp`


(* ::Section:: *)
(*Generate Feynman diagrams*)


(* ::Text:: *)
(*Nicer typesetting*)


MakeBoxes[k1,TraditionalForm]:="\!\(\*SubscriptBox[\(k\), \(1\)]\)";
MakeBoxes[k2,TraditionalForm]:="\!\(\*SubscriptBox[\(k\), \(2\)]\)";
MakeBoxes[k3,TraditionalForm]:="\!\(\*SubscriptBox[\(k\), \(3\)]\)";


diags = InsertFields[CreateTopologies[0, 1 -> 2], {V[1]} ->
	{F[3, {1}], -F[3, {1}]}, InsertionLevel -> {Classes},
	Model -> "SMQCD"];
Paint[diags, ColumnsXRows -> {2, 1}, Numbering -> Simple,
	SheetHeader->None,ImageSize->{512,256}];


(* ::Section:: *)
(*Obtain the amplitude*)


amp[0] = FCFAConvert[CreateFeynAmp[diags], IncomingMomenta->{p},
	OutgoingMomenta->{k1,k2},UndoChiralSplittings->True,
	ChangeDimension->D,
	List->False, SMP->True, Contract->True,DropSumOver->True,
	Prefactor->3/2 SMP["e_Q"],FinalSubstitutions->{SMP["m_u"]->SMP["m_q"]}]


(* ::Section:: *)
(*Fix the kinematics*)


FCClearScalarProducts[];
SPD[k1]=SMP["m_q"]^2;
SPD[k2]=SMP["m_q"]^2;
SPD[k1,k2]=QQ/2;


(* ::Section:: *)
(*Square the amplitude*)


ampSquared[0] =(amp[0] (ComplexConjugate[amp[0]]))//SUNSimplify//
	DoPolarizationSums[#,p,0,
	VirtualBoson->True, ExtraFactor->1/2]&//FermionSpinSum//
	DiracSimplify//FeynAmpDenominatorExplicit//Simplify


ampSquaredMassless[0] = ampSquared[0]//ReplaceAll[#,{SMP["m_q"] -> 0,
x1->2-x2-x3,SMP["e"]^2->(4 Pi SMP["alpha_fs"]),SMP["g_s"]^2->(4 Pi SMP["alpha_s"])}]&//
Simplify//SUNSimplify[#,SUNNToCACF->False]&


ampSquaredMasslessSUNN3[0] = ampSquaredMassless[0]/.SUNN->3


(* ::Section:: *)
(*Total decay rate*)


R2d= 1/(8Pi)Gamma[1-Epsilon]/Gamma[2-2Epsilon]


1/(2Sqrt[QQ])*R2d*ampSquaredMasslessSUNN3[0]/.{D:>4-2Epsilon}
sigmahhDdim=Series[%,{Epsilon,0,1}]//Simplify (*interessante il termine -1...*)
%/.{Epsilon:>0}



