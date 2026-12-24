"""python -I lideres.py <copia>: cada lider con cada arma pega 30 s a un muneco (cerca) o le dispara (lejos); registra el dano."""
import sys,pathlib,os
p=pathlib.Path(sys.argv[1])/'_work/Data/Scripts/Content/Story/TowerDefense.d'; t=p.read_bytes().decode('ascii').replace('\r\n','\n')
def r(a,b):
    global t
    assert t.count(a)==1,a; t=t.replace(a,b)
C=[tuple(map(int,c)) for c in os.environ['CASOS'].split()]     # faccion, una mano, arco, lejos: 1000 = Hagen, dos manos, ballesta, cerca
D=int(sys.argv[2]) if len(sys.argv)>2 else 46
cod='''instance M_Muneco (Mst_Default_OrcWarrior)
{
	name = "Muneco"; attribute[ATR_HITPOINTS_MAX] = 1000000; attribute[ATR_HITPOINTS] = 1000000; attribute[ATR_STRENGTH] = 95;
	protection[PROT_EDGE] = 150; protection[PROT_BLUNT] = 150; protection[PROT_POINT] = 40; protection[PROT_MAGIC] = 40; protection[PROT_FIRE] = 40;
	aivar[AIV_TD_Clase] = TD_ORCO_GUERRERO; aivar[AIV_TD_Oro] = 1;
	start_aistate = ZS_TD_Orco; fight_tactic = FAI_ORC; B_SetVisuals_OrcWarrior (); EquipItem (self, ItMw_2H_OrcAxe_03);
};
func void ZS_M_Quieto () { Npc_SetPercTime (self, 1); Npc_PercEnable (self, PERC_ASSESSDAMAGE, TD_Golpeado); if (Npc_GetDistToWP (self, "TD_GUARDIAN") < 500) { other = Hlp_GetNpc (TD_Guardian); AI_SetWalkmode (self, NPC_WALK); AI_GotoNpc (self, other); }; };
func int ZS_M_Quieto_Loop ()
{
	other = Hlp_GetNpc (TD_Guardian);
	if (Hlp_IsValidNpc (other))
	{
		if (Npc_GetDistToNpc (self, other) < 700) && (Npc_GetDistToNpc (self, other) > 140) { AI_SetWalkmode (self, NPC_RUN); AI_GotoNpc (self, other); AI_TurnToNpc (self, other); return LOOP_CONTINUE; };
	};
	AI_Wait (self, 0.3); return LOOP_CONTINUE;
};
func void ZS_M_Quieto_End () { };
var int M_Paso; var int M_Antes; var int M_Primero; var int M_Ultimo; var int M_Vida; var int M_Golpes;
func void M_Di (var string que, var int n) { que = ConcatStrings ("MIDE ", que); que = ConcatStrings (que, " "); que = ConcatStrings (que, IntToString (n)); Snd_Play (que); };
func void M_Fin (var string que)
{
	var C_Npc m; m = Hlp_GetNpc (M_Muneco); que = ConcatStrings (que, IntToString (M_Ultimo - M_Primero)); que = ConcatStrings (que, " "); que = ConcatStrings (que, IntToString (M_Golpes)); M_Di (que, M_Antes - m.attribute[ATR_HITPOINTS]);
};
func void M_Pon (var int fac, var int una, var int arco)
{
	Wld_RemoveNpc (TD_Guardian); Wld_RemoveNpc (M_Muneco);
	TD_Faccion = fac; TD_LiderUnaMano = una; TD_LiderArco = arco; TD_LiderApurado = FALSE;
	Wld_InsertNpc (TD_Guardian, "TD_GUARDIAN");
};
func void M_Tick ()
{
	var C_Npc m; M_Paso = M_Paso + 1; m = Hlp_GetNpc (TD_Guardian); if (Hlp_IsValidNpc (m)) { m.attribute[ATR_HITPOINTS] = m.attribute[ATR_HITPOINTS_MAX]; TD_LiderApurado = TRUE; }; m = Hlp_GetNpc (M_Muneco);
	if (Hlp_IsValidNpc (m)) { if (m.attribute[ATR_HITPOINTS] < M_Vida) { if (M_Primero == 0) { M_Primero = M_Paso; M_Antes = m.attribute[ATR_HITPOINTS]; }; M_Ultimo = M_Paso; M_Golpes = M_Golpes + 1; }; M_Vida = m.attribute[ATR_HITPOINTS]; };
'''
for i,(f,u,a,l) in enumerate(C):
    b=4+i*D
    cod+=f'	if (M_Paso == {b}) {{ M_Pon ({f}, {u}, {a}); }};\n	if (M_Paso == {b+2}) {{ Wld_InsertNpc (M_Muneco, "{"TD_PASO_57" if l else "TD_NUCLEO"}"); }};\n	if (M_Paso == {b+5}) {{ m = Hlp_GetNpc (M_Muneco); M_Antes = m.attribute[ATR_HITPOINTS]; M_Vida = M_Antes; M_Primero = 0; M_Golpes = 0; }};\n	if (M_Paso == {b+D-1}) {{ m = Hlp_GetNpc (M_Muneco); M_Fin ("fac{f} {"una" if u else "dos"} {"arco" if a else "ballesta"} {"lejos" if l else "cerca"} "); }};\n'
cod+='};\n'
r('func int ZS_TD_Chaman_Loop ()\n{\n',cod+'func int ZS_TD_Chaman_Loop ()\n{\n')
r('	TD_TickControl ();\n','	TD_TickControl ();\n	M_Tick ();\n')
r('	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n','	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n	TD_Dificultad = "Normal"; TD_PctVida = 100; TD_PctFuerza = 100; TD_PctOro = 100; TD_Pausa = 9000; TD_Faccion = 1; Wld_InsertNpc (TD_Guardian, "TD_GUARDIAN");\n')
r('	if (C_NpcIsDown (lider))','	if (FALSE)')
q=p.with_name('x.tmp'); q.write_bytes(t.replace('\n','\r\n').encode('ascii')); os.replace(q,p); print(len(C),'medidas,',4+len(C)*D,'s de juego')
