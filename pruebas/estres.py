import sys,pathlib,os
p=pathlib.Path(sys.argv[1])/'_work/Data/Scripts/Content/Story/TowerDefense.d'; t=p.read_bytes().decode('ascii').replace('\r\n','\n')
def r(a,b):
    global t
    assert t.count(a)==1,a; t=t.replace(a,b)
W=[f'TD_CAMINO_{i:02d}' for i in range(1,14)]+[f'TD_TORRE_{i:02d}' for i in range(1,13)]+['TD_NUCLEO','TD_PASO_29','TD_MAESTRO']
cod='var int M_Paso;\nfunc void M_Tick ()\n{\n	M_Paso = M_Paso + 1; TD_Preparando = TRUE; TD_Espera = 99; var int n; n = Hlp_Random (%d);\n'%len(W)+''.join(f'	if (n == {i}) {{ AI_Teleport (hero, "{w}"); }};\n' for i,w in enumerate(W))
cod+=''.join(f'	if (M_Paso == {3+i}) {{ Wld_InsertNpc (TD_Arquero{i+1}, "TD_TORRE_{i+1:02d}"); }};\n' for i in range(5))
CL=['TD_Paladin1','TD_Mercenario1','TD_Pirata1','TD_Templario1']
cod+='	TD_ArmaNueva = 1 + Hlp_Random (3); TD_ArmaduraNueva = 1 + Hlp_Random (3); TD_TecnicaNueva = 1 + Hlp_Random (3);\n'
for i,c in enumerate(CL):
    cod+=f'	if (M_Paso > 12) && (M_Paso % 4 == {i}) {{ TD_ClaseNueva = {i+1}; TD_Enviar ({c}, "TD_CUARTEL", "TD_CAMINO_{10+i:02d}"); }};\n	if (M_Paso > 40) && (M_Paso % 4 == {(i+2)%4}) {{ Wld_RemoveNpc ({c}); }};\n'
cod+='	if (M_Paso % 5 == 0) { TD_Oleada = 1 + Hlp_Random (8); TD_SacarOrco (Hlp_Random (2), "TD_CAMINO_05"); TD_Ranuras = 0; };\n	if (M_Paso % 5 == 3) { Wld_RemoveNpc (TD_Orco1); Wld_RemoveNpc (TD_Brujo1); };\n'
cod+='	if (M_Paso % 50 == 0) { Snd_Play (ConcatStrings ("MIDE saltos ", IntToString (M_Paso))); };\n	if (M_Paso == 300) { Snd_Play ("AUTO FIN estres"); };\n};\n'
r('func int ZS_TD_Chaman_Loop ()\n{\n',cod+'func int ZS_TD_Chaman_Loop ()\n{\n'); r('	TD_TickControl ();\n','	TD_TickControl ();\n	M_Tick ();\n'); r('	TD_CerrarPaso ();\n','')
r('	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n','	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n	TD_Dificultad = "Normal"; TD_PctVida = 100; TD_PctFuerza = 100; TD_PctOro = 100; TD_Pausa = 90; TD_Faccion = 1; Wld_InsertNpc (TD_Guardian, "TD_GUARDIAN");\n')
q=p.with_name('x.tmp'); q.write_bytes(t.replace('\n','\r\n').encode('ascii')); os.replace(q,p)
