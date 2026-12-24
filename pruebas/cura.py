import sys,pathlib,os
p=pathlib.Path(sys.argv[1])/'_work/Data/Scripts/Content/Story/TowerDefense.d'; t=p.read_bytes().decode('ascii').replace('\r\n','\n')
def r(a,b):
    global t
    assert t.count(a)==1,a; t=t.replace(a,b)
cod='''var int M_Paso;
func void M_Ve (var string que) { var C_Npc l; l = Hlp_GetNpc (TD_Guardian); que = ConcatStrings ("MIDE ", que); que = ConcatStrings (que, " vida "); que = ConcatStrings (que, IntToString (l.attribute[ATR_HITPOINTS])); que = ConcatStrings (que, " oro "); que = ConcatStrings (que, IntToString (Npc_HasItems (hero, ItMi_Gold))); que = ConcatStrings (que, " gastada "); que = ConcatStrings (que, IntToString (TD_CuraGastada)); que = ConcatStrings (que, " se ofrece "); que = ConcatStrings (que, IntToString (DIA_TD_Curar_Falta ())); Snd_Play (que); };
func void M_Tick ()
{
	M_Paso = M_Paso + 1; TD_Preparando = TRUE; TD_Espera = 99; var C_Npc l; l = Hlp_GetNpc (TD_Guardian); TD_DiaCurar = DIA_TD_Curar;
	if (M_Paso == 2) { l.attribute[ATR_HITPOINTS] = 2000; CreateInvItems (hero, ItMi_Gold, 3000 - Npc_HasItems (hero, ItMi_Gold)); M_Ve ("empieza"); DIA_TD_Curar_1 (); M_Ve ("100"); DIA_TD_Curar_2 (); M_Ve ("250"); DIA_TD_Curar_3 (); M_Ve ("500"); DIA_TD_Curar_Total (); M_Ve ("total"); };
	if (M_Paso == 3) { l.attribute[ATR_HITPOINTS] = 4900; Npc_RemoveInvItems (hero, ItMi_Gold, Npc_HasItems (hero, ItMi_Gold)); CreateInvItems (hero, ItMi_Gold, 400); DIA_TD_Curar_3 (); M_Ve ("500 sin oro"); TD_PctVida = 160; DIA_TD_Curar_1 (); M_Ve ("100 en Gothic"); Snd_Play (ConcatStrings ("MIDE texto ", TD_TextoCura (TD_CURA_3, TD_PRECIO_CURA_3))); TD_PctVida = 75; Snd_Play (ConcatStrings ("MIDE texto ", TD_TextoCura (TD_CURA_3, TD_PRECIO_CURA_3))); };
	if (M_Paso == 5) { Snd_Play ("AUTO FIN x"); };
};
'''
r('func int ZS_TD_Chaman_Loop ()\n{\n',cod+'func int ZS_TD_Chaman_Loop ()\n{\n'); r('	TD_TickControl ();\n','	TD_TickControl ();\n	M_Tick ();\n')
r('	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n','	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n	TD_Dificultad = "Normal"; TD_PctVida = 100; TD_PctFuerza = 100; TD_PctOro = 100; TD_Pausa = 90; TD_Faccion = 1; Wld_InsertNpc (TD_Guardian, "TD_GUARDIAN");\n')
q=p.with_name('x.tmp'); q.write_bytes(t.replace('\n','\r\n').encode('ascii')); os.replace(q,p)
