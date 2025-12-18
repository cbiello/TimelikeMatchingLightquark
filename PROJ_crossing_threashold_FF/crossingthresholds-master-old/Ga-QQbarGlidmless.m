(* ::Package:: *)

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


<<HypExp`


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
	ChangeDimension->D,
	List->False, SMP->True, Contract->True,DropSumOver->True,
	Prefactor->3/2 SMP["e_Q"],FinalSubstitutions->{SMP["m_u"]->SMP["m_q"]}]


(* ::Section:: *)
(*Fix the kinematics*)


FCClearScalarProducts[];
SPD[k1]=SMP["m_q"]^2;
SPD[k2]=SMP["m_q"]^2;
SPD[k3]=0;
SPD[k1,k2]=QQ/2(1-x3);
SPD[k1,k3]=QQ/2(1-x2);
SPD[k2,k3]=QQ/2(1-x1);


(* ::Section:: *)
(*Square the amplitude*)


(*19.05 CB: Includerei un prefattore 1/2 quando sommiamo sulle polarizzazioni del fotone iniziale, poi basta essere consistenti con il Born gamma*->hh *)


ampSquared[0] =(amp[0] (ComplexConjugate[amp[0]]))//SUNSimplify//
	DoPolarizationSums[#,p,0,
	VirtualBoson->True,ExtraFactor->1/2]&//DoPolarizationSums[#,k3,0,
	VirtualBoson->True]&//FermionSpinSum//
	DiracSimplify//FeynAmpDenominatorExplicit//Simplify


ampSquaredMassless[0] = ampSquared[0]//ReplaceAll[#,{SMP["m_q"] -> 0,
x1->2-x2-x3,SMP["e"]^2->(4 Pi SMP["alpha_fs"]),SMP["g_s"]^2->(4 Pi SMP["alpha_s"])}]&//
Simplify//SUNSimplify[#,SUNNToCACF->False]&


ampSquaredMasslessSUNN3[0] = ampSquaredMassless[0]/.SUNN->3


(* ::Section:: *)
(*Total decay rate*)


pref= QQ/(128 Pi^3 ) 1/(2 Sqrt[QQ])


(* ::Text:: *)
(*19.05 CB: non dobbiamo usare il Born 4-dim (normBorn), ma la versione d-dimensionale*)
(*A differenza di H -> hh nel nostro caso gamma* -> hh \[EGrave] un bosone vettore per cui il suo born produce un prefattore (D - 2)/2 che ci stavamo perdendo, *)
(*non presente nel caso scalare, tutto il resto \[EGrave] il contributo di spazio fasi 1->2 in D-dimensioni. Per il prefattore aggiuntivo, ho allegato il notebook per gamma*->qq in d-dim da cui ho estratto l'espressione che qui trovi in normBorn2*)


normBorn = 3 SMP["alpha_fs"] SMP["e_Q"]^2 Sqrt[QQ]/2 (*wrong*)


normBorn2=3 SMP["alpha_fs"] SMP["e_Q"]^2*(2-2Epsilon)*Gamma[1-Epsilon]QQ^(1/2)/Gamma[2-2*Epsilon]/4 (*d-dim*)
%/.{Epsilon:>0}


(* ::Text:: *)
(*Differential cross-section normalized w.r.t to the Born cross-section 1/sigma_0 d sigma / (d x1 d x3)*)


normDiffCrossSection=ampSquaredMasslessSUNN3[0] pref/normBorn2/.{D -> 4 - 2*Epsilon}


(* ::Text:: *)
(*Phase space angular integration*)


zetasol=Solve[x3^2==x1^2+x2^2+2*x1*x2*z,z]/.{x1->2-x3-x2}//Simplify;
zeta=z/.zetasol[[1]][[1]];
FullSimplify[1-zeta^2];
psfac=((1-x1)(1-x2)(x1+x2-1))^(-Epsilon)/.{x1->2-x3-x2}


(* ::Text:: *)
(*Boundary conditions for x2 integration*)


$Assumptions={0<x2<1,0<x3<1};


tmpsyst1mles=Solve[(2-x2-x3)^2-x2^2-x3^2-2x3 Sqrt[x2^2-\[Rho]]==0,{x2}]//Simplify;
downless=Limit[x2/.Normal[tmpsyst1mles[[1]][[1]]],{\[Rho]->0}]
tmpsyst2mless=Solve[(2-x2-x3)^2-x2^2-x3^2+2x3 Sqrt[x2^2-\[Rho]]==0,{x2}]//Simplify;
upmless=Limit[x2/.Normal[tmpsyst2mless[[2]][[1]]],{\[Rho]->0}]


tmpIntegral=Integrate[psfac*normDiffCrossSection,{x2,downless,upmless}]//Simplify


tmpIntegralbismless=Normal[tmpIntegral]/Gamma[2-2*Epsilon](QQ/\[Mu]^2/4/Pi)^(-Epsilon)


dsigmahathhbarg=Normal[Series[tmpIntegralbismless,{Epsilon,0,0}]]//Simplify


(* ::Section:: *)
(*Check the final results*)


knownres=SMP["alpha_s"]/(2*Pi)*2*4/3*(1+(1-x3)^2)/x3*(2Log[x3]+Log[1-x3]+Log[QQ/\[Mu]^2]);
FullSimplify[knownres-dsigmahathhbarg]
Collect[%/(4/3/CF)//Expand//Simplify,Epsilon] (*giusto per confrontarla con GammaMS nella tesi (eq. 2.24)*)
Cbareps=(4*Pi*Exp[-EulerGamma])^(Epsilon);
Pgq=2/x3-2+x3;
calA30=QQ^(-Epsilon)(-1/Epsilon*Pgq+Log[x3](4/x3+2*x3-4)-Log[1-x3](-2/x3-x3+2))
dsigcalA30=SMP["alpha_s"]/(2*Pi)*2*4/3*Series[Cbareps*\[Mu]^(-2*Epsilon)*calA30,{Epsilon,0,0}]//Simplify(*pref. from (A.5) Gehrmann Stagnitto*)
FullSimplify[dsigcalA30-dsigmahathhbarg]


(* ::Text:: *)
(*Conclusion: we can take the integrated antennas from Thomas and Giovanni and add in front \mu^(-2eps) for NLO and \mu^(-4eps) for NNLO (RR, RV and VV) to obtain scale dependence. *)
