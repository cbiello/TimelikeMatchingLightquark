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
(*Quark-antiquark production with a real gluon emission from the decay of a virtual photon - massive*)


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


(* ::Section:: *)
(*Generate Feynman diagrams*)


(* ::Text:: *)
(*Nicer typesetting*)


MakeBoxes[k1,TraditionalForm]:="\!\(\*SubscriptBox[\(k\), \(1\)]\)";
MakeBoxes[k2,TraditionalForm]:="\!\(\*SubscriptBox[\(k\), \(2\)]\)";
MakeBoxes[k3,TraditionalForm]:="\!\(\*SubscriptBox[\(k\), \(3\)]\)";


diags = InsertFields[CreateTopologies[0, 1 -> 3], {V[1]} ->
	{F[3, {1}], -F[3, {1}], V[5]}, InsertionLevel -> {Classes},
	Model -> "SMQCD"];
Paint[diags, ColumnsXRows -> {2, 1}, Numbering -> Simple,
	SheetHeader->None,ImageSize->{512,256}];


(* ::Section:: *)
(*Obtain the amplitude*)


amp[0] = FCFAConvert[CreateFeynAmp[diags], IncomingMomenta->{p},
	OutgoingMomenta->{k1,k2,k3},UndoChiralSplittings->True,
	ChangeDimension->4,
	List->False, SMP->True, Contract->True,DropSumOver->True,
	Prefactor->3/2 SMP["e_Q"],FinalSubstitutions->{SMP["m_u"]->SMP["m_q"]}]


(* ::Section:: *)
(*Fix the kinematics*)


FCClearScalarProducts[];
SP[k1]=SMP["m_q"]^2;
SP[k2]=SMP["m_q"]^2;
SP[k3]=0;
SP[k1,k2]=QQ/2(1-x3);
SP[k1,k3]=QQ/2(1-x2);
SP[k2,k3]=QQ/2(1-x1);


(* ::Section:: *)
(*Square the amplitude*)


ampSquared[0] =(amp[0] (ComplexConjugate[amp[0]]))//SUNSimplify//
	DoPolarizationSums[#,p,0,
	VirtualBoson->True]&//DoPolarizationSums[#,k3,0,
	VirtualBoson->True]&//FermionSpinSum//
	DiracSimplify//FeynAmpDenominatorExplicit//Simplify


ampSquaredMassless[0] = ampSquared[0]//ReplaceAll[#,{
x1->2-x2-x3,SMP["e"]^2->(4 Pi SMP["alpha_fs"]),SMP["g_s"]^2->(4 Pi SMP["alpha_s"])}]&//
Simplify//SUNSimplify[#,SUNNToCACF->False]&


ampSquaredMasslessSUNN3[0] = ampSquaredMassless[0]/.SUNN->3


(* ::Section:: *)
(*Total decay rate*)


pref= QQ/(128 Pi^3 ) 1/(2 Sqrt[QQ])


normBorn = 3 SMP["alpha_fs"] SMP["e_Q"]^2 Sqrt[QQ]


(* ::Text:: *)
(*Differential cross-section normalized w.r.t to the Born cross-section 1/sigma_0 d sigma / (d x1 d x3)*)


normDiffCrossSection=ampSquaredMasslessSUNN3[0] pref/normBorn


(* ::Text:: *)
(*This integral is divergent for x3->1-x2 and x2->1. The source of these divergences are infrared (when the gluon energy*)
(*approaches 0)  and collinear (when the gluon and quark become collinear) singularities.*)


normDiffCrossSection


(* ::Text:: *)
(*Boundary conditions for x2 integration*)


$Assumptions={0<x2<1,0<x3<1,\[Rho]>0};


tmpsyst1=Solve[(2-x2-x3)^2-x2^2-x3^2-2x3 Sqrt[x2^2-\[Rho]]==0,{x2}]//Simplify;
down=x2/.Normal[tmpsyst1[[1]][[1]]]
tmpsyst2=Solve[(2-x2-x3)^2-x2^2-x3^2+2x3 Sqrt[x2^2-\[Rho]]==0,{x2}]//Simplify;
up=x2/.Normal[tmpsyst2[[2]][[1]]]


tmpIntegral=Integrate[normDiffCrossSection,{x2,down,up}]


tmpIntegralbis=Normal[tmpIntegral]/.{QQ->4SMP["m_q"]^2/\[Rho]}//FullSimplify


dsigmahhbarg=Normal[Series[tmpIntegralbis,{\[Rho],0,0}]]//FullSimplify


(* ::Text:: *)
(*To get rid of the singularities we must also include the virtual contributions to the cross-section!*)


(* ::Section:: *)
(*Check the final results*)


knownres=SMP["alpha_s"]/(2*Pi)*2*4/3*(1+(1-x3)^2)/x3*(Log[4/\[Rho]]+Log[1-x3]-1);
FullSimplify[knownres-dsigmahhbarg]
