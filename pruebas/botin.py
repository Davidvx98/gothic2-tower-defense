"""python -I botin.py <copia>: arcos por nivel, muerte de orcos, cuerpos, botin, venta, control y mejora gratis; cada linea MIDE dice lo que ve."""
import sys,pathlib,os
p=pathlib.Path(sys.argv[1])/'_work/Data/Scripts/Content/Story/TowerDefense.d'; t=p.read_bytes().decode('ascii').replace('\r\n','\n')
def r(a,b):
    global t
    assert t.count(a)==1,a; t=t.replace(a,b)
ARMAS='ItMw_2H_OrcAxe_03','ItMw_2H_OrcAxe_04','ItMw_2H_OrcSword_02','ItMw_Schlachtaxt'
MEJ='TD_MejoraArma','TD_MejoraArmadura','TD_MejoraTecnica'
suma=lambda q,l:' + '.join(f'Npc_HasItems ({q}, {a})' for a in l)
cod=f'''var int M_Paso; var int M_Oro; var int M_Orco; var int M_Jefe;
func void M_Di (var string que, var int n) {{ que = ConcatStrings ("MIDE ", que); que = ConcatStrings (que, " "); que = ConcatStrings (que, IntToString (n)); Snd_Play (que); }};
func void M_Arco (var int quien, var string que)
{{
	var C_Npc a; a = Hlp_GetNpc (quien); var C_Item w;
	if (Npc_IsInFightMode (a, FMODE_FAR)) {{ w = Npc_GetReadiedWeapon (a); que = ConcatStrings (que, " EN LA MANO "); }} else {{ w = Npc_GetEquippedRangedWeapon (a); que = ConcatStrings (que, " colgado "); }};
	if (Hlp_IsValidItem (w)) {{ que = ConcatStrings (que, w.name); M_Di (que, w.damageTotal + a.attribute[ATR_DEXTERITY]); }} else {{ M_Di (ConcatStrings (que, " SIN ARMA"), 0); }};
}};
func void M_Cuerpo (var int quien, var string que)
{{
	var C_Npc a; a = Hlp_GetNpc (quien); if (Hlp_IsValidNpc (a) == FALSE) {{ M_Di (ConcatStrings (que, " YA NO EXISTE"), 0); return; }};
	que = ConcatStrings (que, " limbo a "); que = ConcatStrings (que, IntToString (Npc_GetDistToWP (a, "TD_LIMBO")));
	que = ConcatStrings (que, " muerto "); que = ConcatStrings (que, IntToString (Npc_IsDead (a)));
	que = ConcatStrings (que, " armas "); que = ConcatStrings (que, IntToString ({suma('a',ARMAS)}));
	que = ConcatStrings (que, " mejoras "); que = ConcatStrings (que, IntToString ({suma('a',MEJ)}));
	M_Di (ConcatStrings (que, " seg"), Npc_GetStateTime (a));
}};
func void M_Suelo (var string que)
{{
	var C_Npc l; l = Hlp_GetNpc (TD_Guardian); Npc_PerceiveAll (l);
	if (Wld_DetectItem (l, ITEM_KAT_NF)) {{ que = ConcatStrings (que, " suelo: "); M_Di (ConcatStrings (que, item.name), Npc_GetDistToItem (l, item)); }} else {{ M_Di (ConcatStrings (que, " suelo vacio"), 0); }};
}};
func void M_Matar (var int quien) {{ var C_Npc a; a = Hlp_GetNpc (quien); Npc_ChangeAttribute (a, ATR_HITPOINTS, -99999); }};
func void M_Bolsa (var string que) {{ M_Di (ConcatStrings (que, " armas orcas"), {suma('hero',ARMAS)}); M_Di (ConcatStrings (que, " mejoras"), {suma('hero',MEJ)}); M_Di (ConcatStrings (que, " oro"), Npc_HasItems (hero, ItMi_Gold)); }};
func void M_Tick ()
{{
	var C_Npc n; M_Paso = M_Paso + 1; TD_Preparando = FALSE; TD_PorSalir = 1; TD_Espera = 99;
'''
def en(s,c): 
    global cod
    cod+=f'	if (M_Paso == {s}) {{ {c} }};\n'
en(2,'TD_Oleada = 5; TD_Enviar (TD_Arquero6, "TD_CUARTEL", "TD_TORRE_06"); TD_Enviar (TD_Ballestero7, "TD_CUARTEL", "TD_TORRE_07"); TD_Enviar (TD_Paladin1, "TD_CUARTEL", "TD_CAMINO_12");')
en(3,'n = Hlp_GetNpc (TD_Arquero6); AI_Teleport (n, "TD_TORRE_06"); n = Hlp_GetNpc (TD_Ballestero7); AI_Teleport (n, "TD_TORRE_07"); n = Hlp_GetNpc (TD_Paladin1); AI_Teleport (n, "TD_CAMINO_12"); AI_Teleport (hero, "TD_TORRE_06");')
en(6,'M_Arco (TD_Arquero6, "arquero n1"); M_Arco (TD_Ballestero7, "ballestero n1"); CreateInvItems (hero, TD_MejoraArma, 2); TD_UsarMejoraArma (); Npc_RemoveInvItems (hero, TD_MejoraArma, 1);')
en(9,'M_Arco (TD_Arquero6, "arquero n2"); Wld_InsertNpc (TD_OrcoBerserker, "TD_CAMINO_07"); n = Hlp_GetNpc (TD_OrcoBerserker); n.attribute[ATR_HITPOINTS] = 9000; n.attribute[ATR_HITPOINTS_MAX] = 9000; AI_Teleport (hero, "TD_TORRE_06");')
for s in range(11,24): en(s,'M_Arco (TD_Arquero6, "arquero peleando");')
en(15,'TD_UsarMejoraArma (); Npc_RemoveInvItems (hero, TD_MejoraArma, 1); TD_UsarArquero ();')
en(16,'M_Di ("arquero al tope: contratos devueltos", Npc_HasItems (hero, TD_ContratoArquero)); AI_Teleport (hero, "TD_TORRE_07");')
en(18,'TD_UsarBallestero ();'); en(20,'M_Arco (TD_Ballestero7, "ballestero n2"); TD_UsarBallestero ();')
en(24,'M_Arco (TD_Ballestero7, "ballestero n3"); M_Di ("contratos de ballestero devueltos", Npc_HasItems (hero, TD_ContratoBallestero)); M_Bolsa ("antes del especial"); M_Matar (TD_OrcoBerserker);')
en(25,'M_Bolsa ("tras el especial"); M_Cuerpo (TD_OrcoBerserker, "especial");')
en(28,'M_Cuerpo (TD_OrcoBerserker, "especial");')
en(29,'M_Cuerpo (TD_OrcoBerserker, "especial"); M_Suelo ("especial"); TD_SacarOrco (FALSE, "TD_NUCLEO");')
en(34,'M_Suelo ("guerrero vivo"); n = Hlp_GetNpc (TD_Orco1); M_Di ("guerrero con el arma en la mano", Npc_IsInFightMode (n, FMODE_MELEE)); M_Matar (TD_Orco1);')
for s in (35,36,37,38,39,40,42): en(s,'M_Cuerpo (TD_Orco1, "guerrero a los %d"); M_Suelo ("guerrero");'%(s-34))
en(41,'TD_SacarOrco (FALSE, "TD_INICIO"); TD_SacarOrco (FALSE, "TD_CAMINO_05"); TD_SacarOrco (FALSE, "TD_CAMINO_09");')
en(43,'Wld_InsertNpc (TD_OrcoAcorazado, "TD_INICIO"); TD_SacarOrco (FALSE, "TD_INICIO");'); en(45,'M_Matar (TD_Orco1); M_Matar (TD_OrcoAcorazado);')
en(50,'M_Cuerpo (TD_Orco1, "guerrero andando"); M_Cuerpo (TD_OrcoAcorazado, "acorazado andando");')
en(51,'n = Hlp_GetNpc (TD_Orco1); M_Di ("queda algun cuerpo", TD_Ranuras); CreateInvItems (hero, ItMw_2H_OrcAxe_03, 3); CreateInvItems (hero, ItMw_2H_OrcSword_02, 1); CreateInvItems (hero, ItMw_Schlachtaxt, 1); M_Bolsa ("bolsa"); n = Hlp_GetNpc (TD_Paladin1); TD_TomarControl (n);')
en(56,'M_Bolsa ("controlando"); var C_Item w; w = Npc_GetEquippedMeleeWeapon (hero); if (Hlp_IsValidItem (w)) { M_Di (ConcatStrings ("lleva ", w.name), w.damageTotal); }; CreateInvItems (hero, ItMw_2H_OrcAxe_04, 1); TD_PideSoltar = TRUE;')
en(62,'M_Di ("controla", TD_Controlando); M_Bolsa ("al soltar"); M_Di ("venta vale", TD_OroArmas ()); DIA_TD_Armas_Info (); M_Bolsa ("vendidas"); M_Di ("sale la opcion", DIA_TD_Armas_Precio ());')
en(64,'CreateInvItems (hero, TD_MejoraArma, 2); CreateInvItems (hero, TD_MejoraTecnica, 1); self = Hlp_GetNpc (TD_Paladin1); M_Di ("arma del paladin", self.aivar[AIV_TD_Arma]); Snd_Play (ConcatStrings ("MIDE texto ", TD_TextoMejora ("El arma", self.aivar[AIV_TD_Arma], TD_NivelHerreria, "la herreria", TD_MejoraArma))); Snd_Play (ConcatStrings ("MIDE texto ", TD_TextoMejora ("La armadura", self.aivar[AIV_TD_Armadura], TD_NivelHerreria, "la herreria", TD_MejoraArmadura))); TD_MejorarTropa (1, self.aivar[AIV_TD_Arma], TD_NivelHerreria); TD_MejorarTropa (2, self.aivar[AIV_TD_Armadura], TD_NivelHerreria); TD_MejorarTropa (3, self.aivar[AIV_TD_Tecnica], TD_NivelGremio);')
en(66,'n = Hlp_GetNpc (TD_Paladin1); M_Di ("arma del paladin", n.aivar[AIV_TD_Arma]); M_Di ("armadura del paladin", n.aivar[AIV_TD_Armadura]); M_Di ("tecnica del paladin", n.aivar[AIV_TD_Tecnica]); M_Bolsa ("final"); Snd_Play ("AUTO FIN prueba");')
cod+='};\n'
r('func int ZS_TD_Chaman_Loop ()\n{\n',cod+'func int ZS_TD_Chaman_Loop ()\n{\n')
r('	TD_TickControl ();\n','	TD_TickControl ();\n	M_Tick ();\n')
r('	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n','	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n	TD_Dificultad = "Normal"; TD_PctVida = 100; TD_PctFuerza = 100; TD_PctOro = 100; TD_Pausa = 90; TD_Faccion = 1; Wld_InsertNpc (TD_Guardian, "TD_GUARDIAN");\n')
q=p.with_name('x.tmp'); q.write_bytes(t.replace('\n','\r\n').encode('ascii')); os.replace(q,p); print('prueba puesta')
