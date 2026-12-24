"""python -I auto.py <copia> <dificultad> [faccion 1-8]: la partida se juega sola; compra en orden lo que puede pagar."""
import sys,pathlib,re,os
g,dif,fac=sys.argv[1],sys.argv[2],int((sys.argv+['1'])[3])
p=pathlib.Path(g)/'_work/Data/Scripts/Content/Story/TowerDefense.d'; t=p.read_bytes().decode('ascii').replace('\r\n','\n')
v=re.search(r'TD_ElegirDificultad \("%s", (\d+), (\d+), (\d+), (\d+), (\d+)\)'%dif,t).groups()
# las torres, de mejor a peor sitio: numero de la lista de compras -> TD_TORRE_nn del mapa
TO={6:7,7:10,11:11,10:9,3:6,8:4,2:5,4:8,1:3,5:1,9:2,12:12}
pc=lambda c,n:f'TD_PrecioContrato ({c}, {n})'
arq=lambda n:(f'TD_TORRE_{TO[n]:02d}','TD_PRECIO_ARQUERO','TD_UsarArquero ()'); bal=lambda n:(f'TD_TORRE_{TO[n]:02d}','TD_PRECIO_BALLESTERO','TD_UsarBallestero ()')
mag=lambda q,k,n:(f'TD_TORRE_{TO[n]:02d}',pc('TD_CLASE_'+q.upper(),k),f'TD_Usar{q}{k} ()'); luc=lambda q,k,n:(f'TD_CAMINO_{n:02d}',pc('TD_CLASE_'+q.upper(),k),f'TD_Usar{q}{k} ()')
C=[arq(6),luc('Paladin',1,12),arq(7),luc('Paladin',1,13),mag('Fuego',1,11),('','TD_PRECIO_MINA','DIA_TD_Construir_Mina ()'),bal(10),arq(6),arq(7),luc('Paladin',2,11),mag('Hielo',2,3),
   ('','TD_PRECIO_TALLER','DIA_TD_Construir_Herreria ()'),('','TD_PRECIO_REFUERZO * (TD_MejorasRefuerzo + 1)','DIA_TD_Refuerzo_Info ()'),bal(10),arq(6),luc('Templario',2,10),('','TD_PRECIO_TALLER','DIA_TD_Construir_Gremio ()'),('','TD_PRECIO_PUNTERIA * (TD_MejorasPunteria + 1)','DIA_TD_Punteria_Info ()'),
   mag('Agua',2,8),luc('Paladin',3,12),bal(10),arq(7),('','TD_PRECIO_REFUERZO * (TD_MejorasRefuerzo + 1)','DIA_TD_Refuerzo_Info ()'),('','TD_PRECIO_PUNTERIA * (TD_MejorasPunteria + 1)','DIA_TD_Punteria_Info ()'),luc('Paladin',3,13),mag('Fuego',3,2),luc('Mercenario',3,9),mag('Hielo',3,4),
   bal(1),bal(1),bal(1),luc('Pirata',3,8),bal(5),bal(5),bal(5),mag('Nigromante',3,9),luc('Templario',3,7),('','TD_PRECIO_REFUERZO * (TD_MejorasRefuerzo + 1)','DIA_TD_Refuerzo_Info ()'),mag('Agua',3,12),luc('Paladin',3,6)]
def usa(item,cual,aiv,quien):
    s=f'	if (Npc_HasItems (hero, {item}) > 0) {{\n'
    for q in quien: s+=f'		self = Hlp_GetNpc ({q}); if (Hlp_IsValidNpc (self)) {{ if (self.aivar[AIV_TD_Clase] > 0) && (self.aivar[{aiv}] < 3) {{ TD_MejorarTropa ({cual}, self.aivar[{aiv}], 2); A_Usadas = A_Usadas + 1; self = Hlp_GetNpc (yo); return; }}; }};\n'
    return s+'	};\n'
MG=[f'TD_Mago{TO[n]}' for n in (11,3,8,2)]; LU=['TD_Paladin1','TD_Paladin2','TD_Templario1','TD_Mercenario1']
MEJ='''func void A_Num (var string s, var int n) { s = ConcatStrings (s, " "); s = ConcatStrings (s, IntToString (n)); Snd_Play (s); };
var int A_Usadas;
func void A_Curar ()
{
	var C_Npc l; l = Hlp_GetNpc (TD_Guardian); var int pct; pct = (l.attribute[ATR_HITPOINTS] * 100) / l.attribute[ATR_HITPOINTS_MAX]; TD_DiaCurar = DIA_TD_Curar;
	if (pct < 40) && (TD_CuraGastada == FALSE) && (Npc_HasItems (hero, ItMi_Gold) >= TD_PrecioCura (TD_PRECIO_CURA_TOTAL)) { A_Num ("AUTO cura TOTAL con", l.attribute[ATR_HITPOINTS]); DIA_TD_Curar_Total (); }
	else if (pct < 33) && (Npc_HasItems (hero, ItMi_Gold) >= TD_PrecioCura (TD_PRECIO_CURA_3)) { A_Num ("AUTO cura 500 con", l.attribute[ATR_HITPOINTS]); DIA_TD_Curar_3 (); };
};
func void A_Mejoras ()
{
	var C_Npc yo; yo = Hlp_GetNpc (self);
	A_Curar ();
	if (TD_NivelHerreria > 0) && (A_Armas > 0) { CreateInvItems (hero, ItMi_Gold, A_Armas); A_Vendido = A_Vendido + A_Armas; A_Armas = 0; };
'''+usa('TD_MejoraArma',1,'AIV_TD_Arma',MG+LU)+usa('TD_MejoraTecnica',3,'AIV_TD_Tecnica',MG+LU)+usa('TD_MejoraArmadura',2,'AIV_TD_Armadura',LU+MG)+'''	self = Hlp_GetNpc (yo);
};
'''
cod=MEJ+'''var int TD_Paso; var int A_Compra; var int A_Fase; var int A_Prep; var int A_Seg; var int A_Min;
func void A_Di (var string s) { Snd_Play (s); };
func void A_Resumen (var string que)
{
	var C_Npc l; l = Hlp_GetNpc (TD_Guardian); var string s;
	s = ConcatStrings ("AUTO ", que); s = ConcatStrings (s, " oleada "); s = ConcatStrings (s, IntToString (TD_Oleada)); s = ConcatStrings (s, " seg "); s = ConcatStrings (s, IntToString (A_Seg));
	s = ConcatStrings (s, " vivos "); s = ConcatStrings (s, IntToString (TD_Vivos)); s = ConcatStrings (s, " porsalir "); s = ConcatStrings (s, IntToString (TD_PorSalir));
	s = ConcatStrings (s, " lider "); s = ConcatStrings (s, IntToString (l.attribute[ATR_HITPOINTS])); s = ConcatStrings (s, " oro "); s = ConcatStrings (s, IntToString (Npc_HasItems (hero, ItMi_Gold))); s = ConcatStrings (s, " compras "); s = ConcatStrings (s, IntToString (A_Compra));
	Snd_Play (s);
};
func void A_Buscar ()
{
	Npc_PerceiveAll (self);
	if (Wld_DetectNpc (self, -1, NOFUNC, GIL_ORC) == FALSE) { Snd_Play ("AUTO ORCO ninguno a la vista del chaman"); return; };
	var string s; s = ConcatStrings ("AUTO ORCO ", other.name); s = ConcatStrings (s, " junto a "); s = ConcatStrings (s, Npc_GetNearestWP (other));
	s = ConcatStrings (s, " a "); s = ConcatStrings (s, IntToString (Npc_GetDistToWP (other, Npc_GetNearestWP (other)))); s = ConcatStrings (s, " lider a "); s = ConcatStrings (s, IntToString (Npc_GetDistToWP (other, "TD_GUARDIAN")));
	s = ConcatStrings (s, " oro "); s = ConcatStrings (s, IntToString (other.aivar[AIV_TD_Oro]));
	if (Npc_IsInState (other, ZS_TD_Orco)) { s = ConcatStrings (s, " ANDANDO"); };
	if (Npc_IsInState (other, ZS_TD_PeleaBestia)) { s = ConcatStrings (s, " PELEANDO"); };
	if (Npc_IsInState (other, ZS_Dead)) { s = ConcatStrings (s, " MUERTO"); };
	if (Npc_IsInState (other, ZS_Unconscious)) { s = ConcatStrings (s, " INCONSCIENTE"); };
	s = ConcatStrings (s, " tiempo "); s = ConcatStrings (s, IntToString (Npc_GetStateTime (other))); s = ConcatStrings (s, " cuerpo "); s = ConcatStrings (s, IntToString (Npc_GetBodyState (other)));
	Snd_Play (s);
};
func int A_Precio ()
{
'''+''.join(f'	if (A_Compra == {i}) {{ return {c[1]}; }};\n' for i,c in enumerate(C))+'''	return 99999;
};
func void A_Ir ()
{
'''+''.join(f'	if (A_Compra == {i}) {{ AI_Teleport (hero, "{c[0]}"); }};\n' for i,c in enumerate(C) if c[0])+'''};
func void A_Hacer ()
{
'''+''.join(f'	if (A_Compra == {i}) {{ {"" if c[0] == "" else f"Npc_RemoveInvItems (hero, ItMi_Gold, {c[1]}); "}{c[2]}; }};\n' for i,c in enumerate(C))+'''};
func void TD_Auto ()
{
	TD_Paso = TD_Paso + 1;
	if (TD_Preparando)
	{
		if (A_Prep == 0) { A_Resumen ("COMPRA"); };
		A_Prep = A_Prep + 1; A_Seg = 0; A_Mejoras ();
		if (A_Fase == 1) { A_Hacer (); A_Num ("AUTO compra", A_Compra); A_Compra = A_Compra + 1; A_Fase = 2; return; };
		if (A_Fase == 2) { A_Fase = 0; return; };
		if (Npc_HasItems (hero, ItMi_Gold) >= A_Precio ()) { A_Ir (); A_Fase = 1; return; };
		if (A_Prep == ESPERA - 3) { AI_Teleport (hero, "TD_PLAZA"); };
		if (A_Prep >= ESPERA) { A_Prep = 0; TD_Preparando = FALSE; TD_Espera = 1; A_Resumen ("EMPIEZA"); };
		return;
	};
	A_Seg = A_Seg + 1;
	if (A_Seg % 10 == 0) && (TD_Terminado == FALSE) { A_Curar (); };		// tarda lo que un jugador en ir a la base y volver
	if (A_Seg % 10 == 0) || (TD_Terminado) { A_Resumen ("va"); };
	if (A_Seg > 110) && (A_Seg % 20 == 0) { A_Buscar (); };
};
'''.replace('ESPERA - 3','32').replace('ESPERA','35')
def r(a,b):
    global t
    assert t.count(a)==1,(a,t.count(a)); t=t.replace(a,b)
r('func int ZS_TD_Chaman_Loop ()\n{\n',cod+'func int ZS_TD_Chaman_Loop ()\n{\n')
r('	TD_TickControl ();\n','	TD_TickControl ();\n	TD_Auto ();\n')
r('	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n','	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n	TD_Dificultad = "%s"; TD_PctVida = %s; TD_PctFuerza = %s; TD_PctOro = %s; TD_OrcosExtra = %s; TD_Pausa = 0; TD_Faccion = %d; Wld_InsertNpc (TD_Guardian, "TD_GUARDIAN");\n'%((dif,)+v[:4]+(fac,)))
r('		AI_Teleport (other, Npc_GetNextWP (other));\n','		AI_Teleport (other, Npc_GetNextWP (other)); Snd_Play (ConcatStrings ("AUTO ORCO desatascado JUNTO a ", Npc_GetNearestWP (other)));\n')
for g,x in ('TRUE','VICTORIA'),('FALSE','DERROTA'): r('TD_Acabar (%s);\n'%g,'TD_Acabar (%s); Snd_Play ("AUTO FIN %s");\n'%(g,x))
# K="TD_VIDA_POR_OLEADA=200 ...": otros valores para las constantes de la copia
for kv in os.environ.get('K','').split():
    k,v=kv.split('='); ok=0
    for f in p.parent.glob('TD_*.d'):
        s=f.read_bytes().decode('ascii'); s2,n=re.subn(r'(const int %s\s*=\s*)-?\d+'%k,r'\g<1>'+v,s)
        if n: w=f.with_name('y.tmp'); w.write_bytes(s2.encode('ascii')); os.replace(w,f); ok+=n
    assert ok==1,(k,ok)
f=p.with_name('TD_Comun.d'); s=f.read_bytes().decode('ascii'); a='func void TD_AlMorir ()\r\n{\r\n'; assert s.count(a)==1
s=s.replace(a,'var int A_Armas; var int A_Vendido; var int A_Caidos;\r\n'+a+'\tif (self.guild == GIL_PAL) { A_Caidos = A_Caidos + 1; };\r\n\tif (self.guild == GIL_ORC) && (self.aivar[AIV_TD_Oro] > 0) { if (Npc_HasItems (self, ItMw_2H_OrcAxe_03)) || (self.aivar[AIV_TD_Clase] == TD_ORCO_GUERRERO) { A_Armas = A_Armas + TD_PRECIO_HACHA; } else if (self.aivar[AIV_TD_Clase] == TD_ORCO_BERSERKER) || (self.aivar[AIV_TD_Clase] == TD_ORCO_ACORAZADO) { A_Armas = A_Armas + TD_PRECIO_ARMA_BUENA; } else if (self.aivar[AIV_TD_Clase] == TD_ORCO_GENERAL) { A_Armas = A_Armas + TD_PRECIO_ARMA_JEFE; }; };\r\n'); a='CreateInvItems (self, TD_MejoraArma + Hlp_Random (3), 1);'; assert s.count(a)==1; s=s.replace(a,'CreateInvItems (hero, TD_MejoraArma + Hlp_Random (3), 1);'); w=f.with_name('y.tmp'); w.write_bytes(s.encode('ascii')); os.replace(w,f)
t=t.replace('s = ConcatStrings (s, " compras ");','s = ConcatStrings (s, " vendido "); s = ConcatStrings (s, IntToString (A_Vendido)); s = ConcatStrings (s, " mejoras "); s = ConcatStrings (s, IntToString (A_Usadas)); s = ConcatStrings (s, " caidos "); s = ConcatStrings (s, IntToString (A_Caidos)); s = ConcatStrings (s, " compras ");')
q=p.with_name('x.tmp'); q.write_bytes(t.replace('\n','\r\n').encode('ascii')); os.replace(q,p); print(dif,v,'faccion',fac,len(C),'compras')
# el duelo y los cuerpos, al registro
f=p.with_name('TD_Orcos.d'); s=f.read_bytes().decode('ascii')
def rr(a,b):
    global s
    assert s.count(a)==1,a; s=s.replace(a,b)
rr('	TD_Duelo = TRUE;\r\n','	TD_Duelo = TRUE;\r\n	A_Dos ("AUTO DUELO jefe", jefe.attribute[ATR_HITPOINTS], lider.attribute[ATR_HITPOINTS]);\r\n')
rr('func int TD_HayCuerpo (','func void A_Dos (var string s, var int a, var int b) { s = ConcatStrings (s, " "); s = ConcatStrings (s, IntToString (a)); s = ConcatStrings (s, " / "); s = ConcatStrings (s, IntToString (b)); Snd_Play (s); };\r\nfunc int TD_HayCuerpo (')
rr('	TD_Enviar (instancia, edificio, puesto);\r\n','	TD_Enviar (instancia, edificio, puesto);\r\n	A_Dos (ConcatStrings ("AUTO RELEVO ", self.name), nivel, instancia);\r\n')
w=f.with_name('y.tmp'); w.write_bytes(s.encode('ascii')); os.replace(w,f)
