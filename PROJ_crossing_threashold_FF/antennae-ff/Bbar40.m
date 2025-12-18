(* ::Package:: *)

(* :Title: Bbar40 Antenna                                              			*)

(*
	This software is covered by the GNU General Public License 3.
	Copyright (C) 1990-2020 Rolf Mertig
	Copyright (C) 1997-2020 Frederik Orellana
	Copyright (C) 2014-2020 Vladyslav Shtabovenko
*)

(* :Summary:  Ga^* -> Q Qbar q qbar, QCD, total decay rate, tree    			*)

(* ------------------------------------------------------------------------ *)



(* ::Title:: *)
(*Bbar40 massive antenna*)


(* ::Section:: *)
(*Load FeynCalc and the necessary add-ons or other packages*)


description="Ga^* -> Q Qbar q qbar, QCD, total decay rate, tree";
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


diags = InsertFields[CreateTopologies[0, 1 -> 4], {V[1]} ->
	{F[3, {3}], -F[3, {3}], F[3,{1}], -F[3,{1}]}, InsertionLevel -> {Classes},
	Model -> "SMQCD",ExcludeParticles -> {S[_],V[2],V[3]}];
(*Paint[diags, ColumnsXRows -> {2, 1}, Numbering -> Simple,
	SheetHeader->None,ImageSize->{512,256}];*)
diagden=InsertFields[CreateTopologies[0, 1 -> 2], {V[1]} ->
	{F[3, {1}], -F[3, {1}]}, InsertionLevel -> {Classes},
	Model -> "SMQCD"];
(*diagsmlessver = DiagramExtract[diags,{2,4}];
diagsmivever = DiagramExtract[diags,{6,8}];*)
diagsmlessver = DiagramExtract[diags,{6,8}];
diagsmivever = DiagramExtract[diags,{2,4}];
"Diagrams with massless quarks attached to photon"
Paint[diagsmlessver, ColumnsXRows -> {2, 1}, Numbering -> Simple,
	SheetHeader->None,ImageSize->{512,256}];
"Diagrams with massive quarks attached to photon"
Paint[diagsmivever, ColumnsXRows -> {2, 1}, Numbering -> Simple,
	SheetHeader->None,ImageSize->{512,256}];
"Normalisation"
Paint[diagden, ColumnsXRows -> {2, 1}, Numbering -> Simple,
	SheetHeader->None,ImageSize->{512,256}];	


(* ::Section:: *)
(*Obtain the amplitudes*)


ampmlessver[0] = FCFAConvert[CreateFeynAmp[diagsmlessver], IncomingMomenta->{p},
	OutgoingMomenta->{k1,k2,k3,k4},UndoChiralSplittings->True,
	ChangeDimension->D,
	List->False, SMP->True, Contract->True,DropSumOver->True,
	Prefactor->(3/2)*SMP["e_Q"],FinalSubstitutions -> {SMP["m_u"] -> 0,SMP["m_t"]->SMP["m_q"]}]


ampmivever[0] = FCFAConvert[CreateFeynAmp[diagsmivever], IncomingMomenta->{p},
	OutgoingMomenta->{k1,k2,k3,k4},UndoChiralSplittings->True,
	ChangeDimension->D,
	List->False, SMP->True, Contract->True,DropSumOver->True,
	Prefactor->(3/2)*SMP["e_Q"],FinalSubstitutions -> {SMP["m_u"] -> 0,SMP["m_t"]->SMP["m_q"]}]


ampdenmless[0] = FCFAConvert[CreateFeynAmp[diagden], IncomingMomenta->{p},
	OutgoingMomenta->{l1,l2},UndoChiralSplittings->True,
	ChangeDimension->D,
	List->False, SMP->True, Contract->True,DropSumOver->True,
	Prefactor->(3/2)*SMP["e_Q"],FinalSubstitutions -> {SMP["m_u"] -> 0}]


ampdenmive[0] = FCFAConvert[CreateFeynAmp[diagden], IncomingMomenta->{p},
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
SPD[l1]=0;
SPD[l2]=0;
SPD[j1]=SMP["m_q"]^2;
SPD[j2]=SMP["m_q"]^2;
SPD[l1,l2]=(QQ-SPD[l1]-SPD[l2])/2; 
SPD[j1,j2]=(QQ-SPD[j1]-SPD[j2])/2; 


(* ::Section:: *)
(*Square the amplitudes*)


ampSquaredmlessver[0] =(ampmlessver[0] (ComplexConjugate[ampmlessver[0]]))//SUNSimplify//
	DoPolarizationSums[#,p,0,
	VirtualBoson->True]&//FermionSpinSum//
	DiracSimplify//FeynAmpDenominatorExplicit//Simplify;


ampSquaredmivever[0] =(ampmivever[0] (ComplexConjugate[ampmivever[0]]))//SUNSimplify//
	DoPolarizationSums[#,p,0,
	VirtualBoson->True]&//FermionSpinSum//
	DiracSimplify//FeynAmpDenominatorExplicit//Simplify;


ampSquaredenmless[0] =(ampdenmless[0] (ComplexConjugate[ampdenmless[0]]))//SUNSimplify//
	DoPolarizationSums[#,p,0,
	VirtualBoson->True]&//FermionSpinSum//
	DiracSimplify//FeynAmpDenominatorExplicit//Simplify


ampSquaredenmive[0] =(ampdenmive[0] (ComplexConjugate[ampdenmive[0]]))//SUNSimplify//
	DoPolarizationSums[#,p,0,
	VirtualBoson->True]&//FermionSpinSum//
	DiracSimplify//FeynAmpDenominatorExplicit//Simplify


(* ::Text:: *)
(*Check with eq. (2.4) of https://arxiv.org/pdf/1105.0530.pdf*)


calM0QQbar2=4((1-\[Epsilon])q^2+2m^2);
ourcalM0QQbar2=ampSquaredenmive[0]/SMP["e"]^2/SMP["e_Q"]^2/CA/.{D->4-2\[Epsilon],QQ->q^2,SMP["m_q"]->m};
Simplify[calM0QQbar2-ourcalM0QQbar2]


(* ::Section:: *)
(*Compute the antennas*)


B40=ampSquaredmivever[0]/ampSquaredenmive[0]//Simplify


SetDirectory@NotebookDirectory[]


Export["B40save.mx",B40/CF/SMP["g_s"]^4/.{SMP["m_q"]->m,QQ->q^2}]


Bbar40=ampSquaredmlessver[0]/ampSquaredenmless[0]//Simplify;


(* ::Section:: *)
(*Check the final results*)


(*B40eps0=Series[B40/.{D->4-2\[Epsilon],SMP["m_q"]->m,QQ->q^2},{\[Epsilon],0,0}]/CF/SMP["g_s"]^4/.{s13->s134-s14-s34}/.{s23->s234-s24-s34}//Simplify*)
B40eps0=Series[B40/.{D->4-2\[Epsilon],SMP["m_q"]->m,QQ->q^2},{\[Epsilon],0,0}]/CF/SMP["g_s"]^4//Simplify


(* ::Text:: *)
(*Known result: eq. (2.8) from https://arxiv.org/pdf/1105.0530.pdf *)


B40BBD=1/(q^2+2m^2)*(1/s34/s134^2*(s12*s13+s12*s14+s13*s23+s14*s24)+1/s34/s234^2*(s12*s23+s12*s24+s13*s23+s14*s24)+1/s34^2/s134^2*(2*s12*s13*s14+s13*s14*s24+s14*s13*s23-s13^2*s24-s14^2*s23)+1/s34^2/s234^2*(2*s12*s23*s24+s13*s23*s24+s14*s23*s24-s13*s24^2-s14*s23^2)+1/s34/s134/s234*(2*s12^2+s12*s23+s12*s24+s12*s13+s12*s14)+1/s34^2/s134/s234*(-s13*s24^2-s14*s23^2-s13^2*s24-s14^2*s23+s13*s14*s23+s13*s14*s24+s13*s23*s24+s14*s23*s24-2*s12*s13*s24-2*s12*s14*s23)+2*s12/s134/s234+m^2*(8*s13*s14/s34^2/s134^2+8*s23*s24/s34^2/s234^2-4/s134^2-4/s234^2-2/s34/s134^2*(s12+s23+s24)-2/s34/s234^2*(s12+s13+s14)+2/s34/s134/s234*(4*s12-s13-s14-s24-s23)-8/s34^2/s134/s234*(s14*s23+s13*s24))-m^4*(8/s34/s134^2+8/s34/s234^2))


Simplify[Normal[B40eps0]/2-B40BBD/.{s134->s14+s13+s34}/.{s234->s23+s24+s34}]


(* ::Chapter:: *)
(*Phase-space integration*)


D[Sqrt[pb^2+b^2]-Sqrt[p3^2+m^2]-Sqrt[pb^2+p3^2-2p3*pb*Costhetab3],Costhetab3]
1/%/.{Costhetab3:>1/2/pb/p3*(2*Sqrt[pb^2+b^2]Sqrt[p3^2+m^2]-b^2)}//FullSimplify


D[Sqrt[pa^2+a^2]-p1-Sqrt[pa^2+p1^2-2pa*p1*z],z]
1/%/.{z:>(2*p1*Sqrt[pa^2+a^2]-a^2)/(2pa*p1)}//FullSimplify
(1-z^2)/.{z:>(2*p1*Sqrt[pa^2+a^2]-a^2)/(2pa*p1)}//Expand//Simplify


1/4/(2Pi)^(d-2)*(2Pi)^((d-2)/2)/Gamma[(d-2)/2]/4/(2Pi)^(d-1)//Simplify


sub1={za1:>1/2/pa/p1*Sqrt[2 p1* Sqrt[pa^2+a^2]-a^2],zb3:>1/2/pb/p3*(2Sqrt[p3^2+m^2]Sqrt[pb^2+b^2]-b^2)}
costheta13=-za1*zb3-Sqrt[1-za1^2]Sqrt[1-zb3^2]/.sub1//Simplify
m^2+2*p1*Sqrt[p3^2+m^2]-2*p1*p3*costheta13//FullSimplify









