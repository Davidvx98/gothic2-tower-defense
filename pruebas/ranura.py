import sys,pathlib,os
p=pathlib.Path(sys.argv[1])/'_work/Data/Scripts/Content/Story/TowerDefense.d'; t=p.read_bytes().decode('ascii').replace('\r\n','\n')
def r(a,b):
    global t
    assert t.count(a)==1,a; t=t.replace(a,b)
cod='''var int M_Paso;
func string M_Uno (var int n, var string que)
{
	var C_Npc o; o = Hlp_GetNpc (TD_Orco1 + n); que = ConcatStrings (que, " | "); que = ConcatStrings (que, IntToString (n + 1));
	if ((TD_Ranuras & (1 << n)) == 0) { return ConcatStrings (que, " libre"); };
	if (Hlp_IsValidNpc (o) == FALSE) { return ConcatStrings (que, " PERDIDO"); };
	if (Npc_IsDead (o)) { que = ConcatStrings (que, " muerto"); } else { que = ConcatStrings (que, " vivo"); };
	que = ConcatStrings (que, " a "); return ConcatStrings (que, IntToString (Npc_GetDistToWP (o, "TD_CAMINO_05")));
};
func void M_Todos (var string que) { que = ConcatStrings ("MIDE ", que); que = M_Uno (0, que); que = M_Uno (1, que); que = M_Uno (2, que); que = M_Uno (3, que); que = M_Uno (10, que); que = M_Uno (11, que); Snd_Play (que); };
func void M_Mata (var int n) { var C_Npc o; o = Hlp_GetNpc (TD_Orco1 + n); Npc_ChangeAttribute (o, ATR_HITPOINTS, -99999); };
func void M_Tick ()
{
	M_Paso = M_Paso + 1; TD_Preparando = FALSE; TD_PorSalir = 1; TD_Espera = 99;
	if (M_Paso == 2) { TD_Oleada = 2; TD_SacarOrco (FALSE, "TD_CAMINO_05"); };
	if (M_Paso == 3) { TD_SacarOrco (FALSE, "TD_CAMINO_05"); }; if (M_Paso == 4) { TD_SacarOrco (FALSE, "TD_CAMINO_05"); }; if (M_Paso == 5) { TD_SacarOrco (TRUE, "TD_CAMINO_05"); }; if (M_Paso == 6) { TD_SacarOrco (TRUE, "TD_CAMINO_05"); };
	if (M_Paso == 8) { M_Todos ("antes"); M_Mata (1); M_Mata (10); }; if (M_Paso == 9) { M_Todos ("muertos el 2 y el 11"); };
	if (M_Paso == 14) { M_Todos ("6 s despues"); TD_SacarOrco (FALSE, "TD_CAMINO_05"); }; if (M_Paso == 16) { M_Todos ("sale otro, que usa el hueco 2"); M_Mata (0); };
	if (M_Paso == 22) { M_Todos ("muerto el 1, 6 s despues"); M_Mata (1); M_Mata (2); M_Mata (11); }; if (M_Paso == 28) { M_Todos ("todos muertos"); Snd_Play ("AUTO FIN x"); };
};
'''
r('func int ZS_TD_Chaman_Loop ()\n{\n',cod+'func int ZS_TD_Chaman_Loop ()\n{\n'); r('	TD_TickControl ();\n','	TD_TickControl ();\n	M_Tick ();\n')
r('	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n','	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n	TD_Dificultad = "Normal"; TD_PctVida = 100; TD_PctFuerza = 100; TD_PctOro = 100; TD_Pausa = 90; TD_Faccion = 1; Wld_InsertNpc (TD_Guardian, "TD_GUARDIAN");\n')
q=p.with_name('x.tmp'); q.write_bytes(t.replace('\n','\r\n').encode('ascii')); os.replace(q,p)
