import sys,pathlib,os
p=pathlib.Path(sys.argv[1])/'_work/Data/Scripts/Content/Story/TowerDefense.d'; t=p.read_bytes().decode('ascii').replace('\r\n','\n')
def r(a,b):
    global t
    assert t.count(a)==1,a; t=t.replace(a,b)
cod='''var int M_Paso;
func void M_Tick ()
{
	M_Paso = M_Paso + 1; TD_Preparando = TRUE; TD_Espera = 99; var C_Npc o; var string s;
	if (M_Paso == 1) { TD_NivelHerreria = 1; Wld_InsertNpc (TD_Herrero, "TD_HERRERO"); AI_Teleport (hero, "TD_PASO_29");  };
	if (M_Paso == 4) { Wld_InsertItem (ItMw_2H_OrcAxe_03, "TD_PASO_33"); AI_GotoWP (hero, "TD_PASO_33"); };
	if (M_Paso == 20) { AI_Teleport (hero, "TD_MAESTRO"); };
	if (M_Paso == 21) { o = Hlp_GetNpc (TD_Herrero); AI_GotoNpc (hero, o); AI_TurnToNpc (hero, o); };
	if (FALSE) { s = ConcatStrings ("MIDE cuerpo ", IntToString (Npc_HasItems (o, TD_MejoraArma))); s = ConcatStrings (s, " / "); s = ConcatStrings (s, IntToString (Npc_HasItems (o, TD_MejoraArmadura))); s = ConcatStrings (s, " / "); s = ConcatStrings (s, IntToString (Npc_HasItems (o, TD_MejoraTecnica))); s = ConcatStrings (s, " oro "); s = ConcatStrings (s, IntToString (Npc_HasItems (o, ItMi_Gold))); Snd_Play (s); };
	s = ConcatStrings ("MIDE seg ", IntToString (M_Paso)); s = ConcatStrings (s, " mejoras "); s = ConcatStrings (s, IntToString (Npc_HasItems (hero, TD_MejoraArma) + Npc_HasItems (hero, TD_MejoraArmadura) + Npc_HasItems (hero, TD_MejoraTecnica)));
	s = ConcatStrings (s, " hachas "); s = ConcatStrings (s, IntToString (Npc_HasItems (hero, ItMw_2H_OrcAxe_04))); s = ConcatStrings (s, " oro "); s = ConcatStrings (s, IntToString (Npc_HasItems (hero, ItMi_Gold))); Snd_Play (s);
	if (M_Paso == 90) { Snd_Play ("AUTO FIN x"); };
};
'''
r('func int ZS_TD_Chaman_Loop ()\n{\n',cod+'func int ZS_TD_Chaman_Loop ()\n{\n'); r('	TD_TickControl ();\n','	TD_TickControl ();\n	M_Tick ();\n')
r('	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n','	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n	TD_Dificultad = "Normal"; TD_PctVida = 100; TD_PctFuerza = 100; TD_PctOro = 100; TD_Pausa = 90; TD_Faccion = 1; Wld_InsertNpc (TD_Guardian, "TD_GUARDIAN");\n')
q=p.with_name('x.tmp'); q.write_bytes(t.replace('\n','\r\n').encode('ascii')); os.replace(q,p)
