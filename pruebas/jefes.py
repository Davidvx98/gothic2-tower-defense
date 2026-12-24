import sys,pathlib,os
p=pathlib.Path(sys.argv[1])/'_work/Data/Scripts/Content/Story/TowerDefense.d'; t=p.read_bytes().decode('ascii').replace('\r\n','\n')
def r(a,b):
    global t
    assert t.count(a)==1,a; t=t.replace(a,b)
cod='''var int M_Paso;
func void M_Ver (var string que, var int jefe)
{
	var C_Npc n; n = Hlp_GetNpc (jefe); que = ConcatStrings ("MIDE ", que);
	que = ConcatStrings (que, " vida "); que = ConcatStrings (que, IntToString ((n.attribute[ATR_HITPOINTS] * 100) / n.attribute[ATR_HITPOINTS_MAX]));
	que = ConcatStrings (que, " llamadas "); que = ConcatStrings (que, IntToString (n.aivar[AIV_TD_Tecnica]));
	que = ConcatStrings (que, " inmortal "); que = ConcatStrings (que, IntToString (n.flags));
	que = ConcatStrings (que, " filo "); que = ConcatStrings (que, IntToString (n.protection[PROT_EDGE]));
	que = ConcatStrings (que, " vivos "); que = ConcatStrings (que, IntToString (TD_Vivos)); que = ConcatStrings (que, " por venir "); que = ConcatStrings (que, IntToString (TD_Refuerzos));
	Snd_Play (que);
};
func void M_Cuantos (var string que)
{
	Npc_PerceiveAll (self); que = ConcatStrings ("MIDE ", que);
	if (Wld_DetectNpc (self, TD_Brujo1, NOFUNC, GIL_ORC)) { que = ConcatStrings (que, " chaman corriente: "); que = ConcatStrings (que, other.name); que = ConcatStrings (que, " muerto "); que = ConcatStrings (que, IntToString (Npc_IsDead (other))); } else { que = ConcatStrings (que, " sin chaman corriente"); };
	que = ConcatStrings (que, " cuerpo por quitar "); que = ConcatStrings (que, IntToString (TD_Ranuras)); Snd_Play (que);
};
func void M_Pct (var int jefe, var int pct) { var C_Npc n; n = Hlp_GetNpc (jefe); n.attribute[ATR_HITPOINTS] = (n.attribute[ATR_HITPOINTS_MAX] / 100) * pct; };
func void M_Limpia () { Npc_PerceiveAll (self); if (Wld_DetectNpc (self, -1, ZS_TD_Orco, GIL_ORC)) || (Wld_DetectNpc (self, -1, ZS_TD_PeleaBestia, GIL_ORC)) { other.flags = 0; Npc_ChangeAttribute (other, ATR_HITPOINTS, -999999); }; };
func void M_Tick ()
{
	M_Paso = M_Paso + 1; TD_Preparando = FALSE; TD_PorSalir = 0; if (TD_Refuerzos == 0) { TD_Espera = 99; } else if (TD_Espera > 3) { TD_Espera = 1; };
	var C_Npc l; l = Hlp_GetNpc (TD_Guardian); l.attribute[ATR_HITPOINTS] = 5000;
'''
b=2
for ol,j in ((3,'TD_OrcoGranChaman'),(5,'TD_OrcoGeneral'),(8,'TD_OrcoCaudillo')):
    def en(s,c):
        global cod
        cod+=f'	if (M_Paso == {b+s}) {{ {c} }};\n'
    en(0,f'TD_Oleada = {ol}; TD_Refuerzos = 0; TD_Vivos = 1; Wld_InsertNpc ({j}, "TD_CAMINO_08");')
    en(3,f'M_Ver ("{j} nuevo", {j}); M_Pct ({j}, 59);'); en(6,f'M_Ver ("{j} al 59", {j});'); en(12,f'M_Ver ("{j} 9 s despues", {j}); M_Cuantos ("{j}"); M_Pct ({j}, 29);'); en(16,f'M_Ver ("{j} al 29", {j});'); en(27,f'M_Ver ("{j} al final", {j});')
    for s in range(28,38): en(s,'M_Limpia ();')
    en(44,f'M_Cuantos ("{j} limpio"); M_Ver ("{j} limpio", {j});'); b+=46
cod+=f'	if (M_Paso == {b}) {{ Snd_Play ("AUTO FIN jefes"); }};\n}};\n'
r('func int ZS_TD_Chaman_Loop ()\n{\n',cod+'func int ZS_TD_Chaman_Loop ()\n{\n')
r('	TD_TickControl ();\n','	TD_TickControl ();\n	M_Tick ();\n')
r('	else if (TD_Vivos <= 0)\n','	else if (FALSE)\n')
r('	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n','	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n	TD_Dificultad = "Normal"; TD_PctVida = 100; TD_PctFuerza = 100; TD_PctOro = 100; TD_Pausa = 90; TD_Faccion = 1; Wld_InsertNpc (TD_Guardian, "TD_GUARDIAN");\n')
q=p.with_name('x.tmp'); q.write_bytes(t.replace('\n','\r\n').encode('ascii')); os.replace(q,p); print('puesta',b,'s')
