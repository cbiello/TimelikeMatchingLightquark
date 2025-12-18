(* ::Package:: *)

(* ::Title:: *)
(*Virtual photon-gluon scattering to a (MASSLESS) quark-antiquark pair*)


(* ::Section:: *)
(*Load FeynCalc and the necessary add-ons or other packages*)


description="Ga Gl -> Q Qbar, QCD, matrix element squared, tree";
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


<<HypExp`


(* ::Section:: *)
(*Generate Feynman diagrams*)


(* ::Text:: *)
(*Nicer typesetting*)


MakeBoxes[p1,TraditionalForm]:="\!\(\*SubscriptBox[\(p\), \(1\)]\)";
MakeBoxes[p2,TraditionalForm]:="\!\(\*SubscriptBox[\(p\), \(2\)]\)";
MakeBoxes[k1,TraditionalForm]:="\!\(\*SubscriptBox[\(k\), \(1\)]\)";
MakeBoxes[k2,TraditionalForm]:="\!\(\*SubscriptBox[\(k\), \(2\)]\)";


diags = InsertFields[CreateTopologies[0, 2 -> 2], {V[1],V[5]}->
	{F[3, {1}], -F[3, {1}]}, InsertionLevel -> {Classes}, Model -> "SMQCD"];

Paint[diags, ColumnsXRows -> {2, 1}, Numbering -> Simple,
	SheetHeader->None,ImageSize->{512,256}];


(* ::Section:: *)
(*Obtain the amplitude*)


amp[0] = FCFAConvert[CreateFeynAmp[diags], IncomingMomenta->{p1,p2},
	OutgoingMomenta->{k1,k2},UndoChiralSplittings->True,ChangeDimension->D,
	TransversePolarizationVectors->{p2}, List->False, SMP->True,
	Contract->True,DropSumOver->True, Prefactor->3/2]


(* ::Section:: *)
(*Fix the kinematics*)


FCClearScalarProducts[];
SetMandelstam[s, t, u, p1, p2, -k1, -k2, qQ, 0, SMP["m_u"], SMP["m_u"]];


(* ::Section:: *)
(*Square the amplitude*)


(* ::Text:: *)
(*Now come the usual steps, but with some special features. We do not average over the polarizations of the virtual photon, but use the gauge trick for the sum over its polarizations. In this case the sum goes over all 4 unphysical polarizations,  not just 2.*)


ampSquared[0] = 1/(SUNN^2-1)(amp[0] (ComplexConjugate[amp[0]]))//
	FeynAmpDenominatorExplicit//SUNSimplify[#,Explicit->True,
	SUNNToCACF->False]&//FermionSpinSum[#, ExtraFactor -> 1/2]&//
	DiracSimplify//DoPolarizationSums[#,p1,0,
	VirtualBoson->True]&//DoPolarizationSums[#,p2,k1]&//
	TrickMandelstam[#,{s,t,u, 2SMP["m_u"]^2+qQ^2}]&//Simplify


ampSquaredMassless[0] = ampSquared[0]//ReplaceAll[#,{SMP["m_u"] -> 0,SMP["g_s"]^2->(4 Pi SMP["alpha_s"]),SMP["e"]^2->(4 Pi SMP["alpha_fs"])}]&//
	TrickMandelstam[#,{s,t,u,qQ^2}]&


ampSquaredMasslessSUNN3[0] =
	Simplify[ampSquaredMassless[0]/.SUNN->3/.qQ->Sqrt[QQ]]


(*I'm using x3=-2p1p2/QQ where p1 is the incoming momentum, since the initial gluon will move to the final state.*)


sub={s:>QQ*(1-x3),t:>QQ*(1-x1),u:>QQ*(1-x2),x1->2-x2-x3};
ampx[0]=ampSquaredMasslessSUNN3[0]//.sub//Expand//Simplify


(* N^2-1? --> there is an 8 missing related to the color of gluons*)


(* ::Section:: *)
(*New cross section*)


ampSquaredMassless2=ampSquaredMasslessSUNN3[0]/.{D -> 4 - 2*Epsilon}/.{SMP["alpha_s"]:>SMP["alpha_s"]*\[Mu]^Epsilon}


integrand=%/.{t -> ((QQ-s)/2)*(1 - z), u -> ((QQ-s)/2)*(1 + z)}//Simplify


DPStwopart=Pi^((D-2)/2)/Gamma[(D-2)/2]/4/(2Pi)^(D-2)*(Sqrt[s]/2)^(D-4)/.{D -> 4 - 2*Epsilon}//Simplify


DPStwopart*integrand//Simplify


integral1=Integrate[\!\(TraditionalForm\`
\*SuperscriptBox[\((1 - 
\*SuperscriptBox[\(z\), \(2\)])\), \(-Epsilon\)]\)*integrand,{z,-1,1}]


integral2=DPStwopart*integral1//Simplify


(*Discutere del flux factor con leo*)


integralx=Normal[integral2]//.{s:>QQ (1-x3)}
resxexp=Series[integralx,{Epsilon,0,0}]//FullSimplify


(*move from space-like to time-like*)
integralx/.{QQ:>-QQ}
%/.{(-a_*b_)^(1-Epsilon):>a*a^(-Epsilon)*(-b)^(1-Epsilon)};
integralx2=Series[%*x3^(1-2*Epsilon),{Epsilon,0,0}]//FullSimplify;
%/.{QQ^(-Epsilon):>QQ^(-Epsilon)*(Gamma[1-Epsilon]Gamma[1+Epsilon]/Gamma[1-2 Epsilon]/Gamma[1+2 Epsilon]-I Pi Epsilon/Gamma[1-Epsilon]/Gamma[1+Epsilon])}
%//.{Log[QQ*a_]:>Log[QQ]+Log[a],Log[x3*a_]:>Log[x3]+Log[a], Log[(x3-1)*a_]:>Log[1-x3]+Log[-a],Log[1/a_]:>-Log[a]}


resexp/.{x3:>1/x3}//Simplify
resexp2=Series[%*x3^(1-Epsilon),{Epsilon,0,0}]//Simplify


MSbardiv=-1/Epsilon/x3*((x3-2)x3+2)*(Epsilon(EulerGamma-Log[4Pi])-1) SMP["alpha_s"] SMP["alpha_fs"]


resexp2-MSbardiv//Simplify


(* ::Section:: *)
(*Fix Mandelstam...*)


Solve[2 e Sqrt[e^2+Q^2]+2 e^2==Q^2 x3,{e}]


Q^2-2Sqrt[e^2+Q^2]*Sqrt[s]/2+e*Sqrt[s](-cosTh)//.\!\(TraditionalForm\`e -> 
\*FractionBox[\(Q\ x3\), 
SqrtBox[\(4\ x3 + 4\)]]\)//Simplify
%//.{x3:>s/Q^2-1}//FullSimplify






