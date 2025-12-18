(* ::Package:: *)

(* ::Title:: *)
(*Virtual photon-gluon scattering to a (MASSIVE) quark-antiquark pair*)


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


ampSquaredMassiveSUNN3[0] =
	Simplify[ampSquared[0]/.SUNN->3/.qQ->Sqrt[QQ]]


sub={s:>QQ*(1+x3),t:>QQ*(1-x1)+SMP["m_u"]^2,u:>QQ*(1-x2)+SMP["m_u"]^2,x1->2-x2+x3};
ampxM[0]=ampSquaredMassiveSUNN3[0]//.sub//Expand//Simplify


(* ::Section:: *)
(*New cross section*)


ampSquaredMassive2=ampSquaredMassiveSUNN3[0]/.{D -> 4}


integrand=%/.{t -> SMP["m_u"]^2+((QQ-s)/2)*(1 - z), u -> SMP["m_u"]^2+((QQ-s)/2)*(1 + z)}//FullSimplify


DPStwopart=Pi^((D-2)/2)/Gamma[(D-2)/2]/4/(2Pi)^(D-2)*(Sqrt[s]/2)^(D-4)/.{D -> 4 }//Simplify


integral1=Integrate[integrand,{z,-1,1}]


integral2=DPStwopart*integral1//Simplify


(*Discutere del flux factor con leo*)


integralx=Normal[integral2]/2/(s-QQ)/.{s:>QQ (1-x3)}
resxexp=Series[integralx,{Epsilon,0,0}]//FullSimplify


(*move from space-like to time-like*)
integralx/.{QQ:>-QQ}
integralx2=Series[%*x3^(1-Epsilon),{Epsilon,0,0}]/.{x3:>1/x3}//FullSimplify
resexp/.{QQ:>-QQ}
resxexp2=Series[%*x3^(1-Epsilon),{Epsilon,0,0}]/.{x3:>1/x3}//FullSimplify


resexp/.{x3:>1/x3}//Simplify
resexp2=Series[%*x3^(1-Epsilon),{Epsilon,0,0}]//Simplify


MSbardiv=-1/Epsilon/x3*((x3-2)x3+2)*(Epsilon(EulerGamma-Log[4Pi])-1) SMP["alpha_s"] SMP["alpha_fs"]


resexp2-MSbardiv//Simplify


(* ::Section:: *)
(*Cross section*)


ampxeps=ampx[0]/.{D -> 4 - 2*Epsilon}/.x1->2-x2-x3//Simplify


zetasol=Solve[x3^2==x1^2+x2^2+2*x1*x2*z,z]/.{x1->2-x3-x2}//Simplify;
zeta=z/.zetasol[[1]][[1]];
FullSimplify[1-zeta^2];
psfac=((1-x1)(1-x2)(x1+x2-1))^(-Epsilon)/.{x1->2-x3-x2}


$Assumptions={0<x2<1,0<x3<1};
tmpsyst1mles=Solve[(2-x2-x3)^2-x2^2-x3^2-2x3 Sqrt[x2^2-\[Rho]]==0,{x2}]//Simplify;
downless=Limit[x2/.Normal[tmpsyst1mles[[1]][[1]]],{\[Rho]->0}]
tmpsyst2mless=Solve[(2-x2-x3)^2-x2^2-x3^2+2x3 Sqrt[x2^2-\[Rho]]==0,{x2}]//Simplify;
upmless=Limit[x2/.Normal[tmpsyst2mless[[2]][[1]]],{\[Rho]->0}]


tmpIntegral=Integrate[psfac*ampxeps,{x2,downless,upmless}]//Simplify


tmpIntegralbismless=Normal[tmpIntegral]/Gamma[2-2*Epsilon](QQ/\[Mu]^2/4/Pi)^(-Epsilon)
dsigmahathhbar=Normal[Series[tmpIntegralbismless,{Epsilon,0,0}]]//Simplify


dsigmahathhbar/.{Q:>Sqrt[QQ]}//Simplify
