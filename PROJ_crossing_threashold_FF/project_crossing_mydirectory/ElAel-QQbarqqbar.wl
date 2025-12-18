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


(* ::Section:: *)
(*Generate Feynman diagrams*)


(* ::Text:: *)
(*Nicer typesetting*)


MakeBoxes[p1,TraditionalForm]:="\!\(\*SubscriptBox[\(p\), \(1\)]\)";
MakeBoxes[p2,TraditionalForm]:="\!\(\*SubscriptBox[\(p\), \(2\)]\)";
MakeBoxes[k1,TraditionalForm]:="\!\(\*SubscriptBox[\(k\), \(1\)]\)";
MakeBoxes[k2,TraditionalForm]:="\!\(\*SubscriptBox[\(k\), \(2\)]\)";
MakeBoxes[k3,TraditionalForm]:="\!\(\*SubscriptBox[\(k\), \(3\)]\)";
MakeBoxes[k4,TraditionalForm]:="\!\(\*SubscriptBox[\(k\), \(4\)]\)";


diags2 = InsertFields[CreateTopologies[0, 1 -> 4], {V[1]} ->
	{F[3, {1}], -F[3, {1}], F[4, {3}], -F[4, {3}]}, InsertionLevel -> {Classes}, Model -> "SMQCD",
	ExcludeParticles -> {S[_],V[2]}];

Paint[diags2, ColumnsXRows -> {2, 1}, Numbering -> Simple,
	SheetHeader->None,ImageSize->{512,256}];


diagsonlyg=DiagramExtract[diags2,{2,4,6,8}];
Paint[diagsonlyg, ColumnsXRows -> {2, 1}, Numbering -> Simple,
	SheetHeader->None,ImageSize->{512,256}];


(* ::Section:: *)
(*Obtain the amplitude*)


amp[0] = FCFAConvert[CreateFeynAmp[diagsonlyg], IncomingMomenta->{p},
	OutgoingMomenta->{k1,k2,k3,k4},UndoChiralSplittings->True,ChangeDimension->D,
	List->False, SMP->True, Contract->True, DropSumOver->True, Prefactor->3/2 SMP["e_Q"], FinalSubstitutions -> {SMP["m_u"] -> 0, SMP["m_e"] -> 0,SMP["m_b"]->0}]


(* ::Section:: *)
(*Fix the kinematics*)


FCClearScalarProducts[];
SPD[k1]=0;
SPD[k2]=0;
SPD[k3]=0;
SPD[k4]=0;
SPD[p]=QQ;
SPD[p,k2]=QQ/2*(1-x1);
SPD[p,k1]=QQ/2*(1-x2);
SPD[k1,k3]=QQ/2*x3;
SPD[k2,k3]=QQ/2*x4;
SPD[k3,k4]=QQ/2*x5;
SPD[k1,k2]=QQ/2*(x5+x1+x2-3);
SPD[k1,k4]=SPD[p,k1]-SPD[k2,k1]-SPD[k3,k1];
SPD[k2,k4]=SPD[p,k2]-SPD[k1,k2]-SPD[k3,k2];


(* ::Section:: *)
(*Square the amplitude*)


ampSquared[0]=(amp[0] (ComplexConjugate[amp[0]]))//FeynAmpDenominatorExplicit//SUNSimplify//DoPolarizationSums[#,p,0,
	VirtualBoson->True]&//FermionSpinSum//DiracSimplify


ampSquaredMasslessSUNN3[0] = ampSquared[0]//ReplaceAll[#,{SMP["e"]^2->(4 Pi SMP["alpha_fs"]),SMP["g_s"]^2->(4 Pi SMP["alpha_s"])}]&//SUNSimplify[#,SUNNToCACF->False]&


ampSquaredMasslessSUNN3[0] = ampSquaredMasslessSUNN3[0]/.SUNN->3


(* ::Section:: *)
(*4-body phase space*)


(*from 0311311*)


Omega[d_]:=2*Pi^(d/2)/Gamma[d/2]
R2=1/(2Pi)^(d-2)*Omega[d-1]*1/2^(d-1)/.{d:>4-2Epsilon}//Simplify


N4=R2*(Gamma[1+Epsilon]/(4Pi)^(d/2))^2*(Omega[d-1]/2^(d-1))^2*(4Pi)^d/((2Pi)^(2d-2))*Gamma[2-2Epsilon]^2*Gamma[1-2Epsilon]/(Gamma[1+Epsilon]^2*Gamma[1-Epsilon]^4*Gamma[1/2-Epsilon]^2)


x3plus=(1-lam1)[lam3*lam4+lam2*(1-lam3)(1-lam4)+2Sqrt[lam2*lam3*(1-lam3)*lam4*(1-lam4)]];
x3minus=(1-lam1)[lam3*lam4+lam2*(1-lam3)(1-lam4)-2Sqrt[lam2*lam3*(1-lam3)*lam4*(1-lam4)]];


Subxtolambda={x1:>lam1, x2:>lam2+lam3(1-lam1)(1-lam2),x3:>lam5(x3plus-x3minus)+x3minus,x4:>lam1(1-lam2)lam4,x5:>lam1 lam2,x3plus:>(1-lam1)[lam3*lam4+lam2*(1-lam3)(1-lam4)+2Sqrt[lam2*lam3*(1-lam3)*lam4*(1-lam4)]],x3minus:>(1-lam1)[lam3*lam4+lam2*(1-lam3)(1-lam4)-2Sqrt[lam2*lam3*(1-lam3)*lam4*(1-lam4)]]}


ampSquaredMasslessSUNN3[0] //.Subxtolambda//Simplify


(* ::Section:: *)
(*Total cross-section*)


(* ::Text:: *)
(*The differential cross-section d sigma/ d Omega is given by*)


prefac1=1/(64 Pi^2 s);


integral1=(Factor[ampSquaredMasslessSUNN3[0]/.{t->-s/2(1-Cos[Th]),u->-s/2(1+Cos[Th]),
SMP["e"]^4->(4 Pi SMP["alpha_fs"])^2}])


diffXSection1= prefac1 integral1


(* ::Text:: *)
(*The differential cross-section d sigma/ d t d phi is given by*)


prefac2=1/(128 Pi^2 s)


integral2=Simplify[ampSquaredMasslessSUNN3[0]/(s/4) /.{u-> -s-t,
SMP["e"]^4->(4 Pi SMP["alpha_fs"])^2}]


diffXSection2=prefac2 integral2


(* ::Text:: *)
(*The total cross-section. We see that integrating both expressions gives the same result*)


2 Pi Integrate[diffXSection1 Sin[Th],{Th,0,Pi}]


crossSectionTotal=2 Pi Integrate[diffXSection2,{t,-s,0}]


(* ::Text:: *)
(*Notice that up to the overall factor color factor 3 and the quark electric charge squared this result is identical to the total cross-section for the muon production in electron-positron annihilation.*)


crossSectionTotalQED=4*Pi*SMP["alpha_fs"]^2/3/s


(* ::Text:: *)
(*Taking the ratio of the two gives us the famous R-ration prediction of the parton mode, where the summation over the quark flavors in front of the charge squared is understood*)


crossSectionTotal/crossSectionTotalQED


quarkCharges={ eq[u|c|t]->2/3,eq[d|s|b]->-1/3};


(* ::Text:: *)
(*Depending on the available center of mass energy, we may not be able to produce all the existing*)
(*quark flavors. Below 3 GeV (roughly twice the mass of the charm quark) we have only up, down and strange quarks and the R-ratio is given by*)


Sum[3 eq[i]^2,{i,{u,d,s}}]/.quarkCharges


(* ::Text:: *)
(*At higher energies but below 9 GeV (roughly twice the mass of the bottom quark) we also have the *)
(*contribution from the charm quark*)


Sum[3 eq[i]^2,{i,{u,d,s,c}}]/.quarkCharges


(* ::Text:: *)
(*At even higher energies the bottom quark must also be taken into account*)


Sum[3 eq[i]^2,{i,{u,d,s,c,b}}]/.quarkCharges


(* ::Text:: *)
(*At some point we finally reach sufficiently high energies to produce the top quark*)


Sum[3 eq[i]^2,{i,{u,d,s,c,b,t}}]/.quarkCharges


(* ::Section:: *)
(*Check the final results*)


knownResults = {
	(6*(t^2 + u^2)*SMP["e"]^4*SMP["e_Q"]^2)/(s^2),
	(4*Pi*SMP["alpha_fs"]^2*SMP["e_Q"]^2)/s
};
FCCompareResults[{ampSquaredMasslessSUNN3[0],crossSectionTotal},
knownResults,
Text->{"\tCompare to CalcHEP and to Field, \
Applications of Perturbative QCD, Eq. 2.1.15:",
"CORRECT.","WRONG!"}, Interrupt->{Hold[Quit[1]],Automatic}]
Print["\tCPU Time used: ", Round[N[TimeUsed[],3],0.001], " s."];



