"""python -I banco.py <copia> [faccion 1-8: empieza directo]: banco de pruebas. Prepara la copia para obedecer numeros sin cerrar el juego (orden "banco N" de rapido.py).

1 oro   2 torres y luchadores   3 que empiece la oleada   4 mata a los orcos   5 mata a los luchadores   6 el jefe, junto al lider
7 dice donde esta el jugador y como va todo   8 herreria, gremio y mina   9 al jefe le quedan 300   10+n la proxima oleada es la n   28 ganar   29 perder   30+n a un sitio
Dialogos y control: 60, 61 y 62 hablar con el paladin, el mercenario o el pirata   63 con el maestro   64 como pulsar M   65 quita 300 de vida al jugador
66 acaba la oleada   67 tomar el control del paladin. Nada de esto debe dejar la camara clavada: 60 y 3; 60 y 66; 60 y 29; 67 y 64 seguidos"""
import os, pathlib, sys
S = pathlib.Path(sys.argv[1]) / "_work/Data/Scripts/Content/Story"
SITIOS = "TD_PLAZA TD_CAMPO TD_CUEVA_BOCA TD_TORRE_09 TD_TORRE_07 TD_GUARDIA_03 TD_NUCLEO TD_HERRERO TD_INVESTIGADOR TD_MINERO TD_CAMINO_12 TD_CAMINO_11 TD_TORRE_04 TD_CAMINO_07".split()
f = S / "TowerDefense.d"; t = f.read_bytes().decode("ascii").replace("\r\n", "\n")
niv = "TD_ClaseNueva = %d; TD_ArmaNueva = %d; TD_ArmaduraNueva = %d; TD_TecnicaNueva = %d; "
puestos = "".join(f'		TD_Enviar (TD_Arquero{i}, "TD_TORRE_{i:02d}", "TD_TORRE_{i:02d}");\n' for i in (7, 9)) + "".join(f'		TD_Enviar (TD_Ballestero{i}, "TD_TORRE_{i:02d}", "TD_TORRE_{i:02d}");\n' for i in (10, 11))
puestos += "".join("		" + niv % (c, 3, 3, 3) + f'TD_Enviar (TD_Mago{i}, "TD_TORRE_{i:02d}", "TD_TORRE_{i:02d}");\n' for c, i in ((5, 4), (8, 6)))
puestos += "".join("		" + niv % (c, n, n, n) + f'TD_Enviar ({x}, "TD_CAMINO_{w:02d}", "TD_CAMINO_{w:02d}");\n' for x, c, n, w in (("TD_Paladin1", 1, 1, 12), ("TD_Mercenario1", 2, 2, 11), ("TD_Pirata1", 3, 3, 13)))
cod = """
func void TD_BancoMata (var int primera, var int cuantos)
{
	if (cuantos <= 0) { return; };
	if (TD_Existe (primera))
	{
		var C_Npc npc; npc = Hlp_GetNpc (primera);
		if (Npc_IsDead (npc) == FALSE) { npc.flags = 0; Npc_ChangeAttribute (npc, ATR_HITPOINTS, -npc.attribute[ATR_HITPOINTS_MAX]); };
	};
	TD_BancoMata (primera + 1, cuantos - 1);
};
func string TD_BancoY (var string s, var string que, var int n) { s = ConcatStrings (s, que); return ConcatStrings (s, IntToString (n)); };
func void TD_BancoDi (var string s, var int y) { Snd_Play (ConcatStrings ("BANCO ", s)); PrintScreen (s, -1, y, FONT_ScreenSmall, 6); };
func void TD_Banco ()
{
	var int n; n = TD_Leer (11258112);
	if (n == 0) { return; };
	TD_Escribir (11258112, 0);
	var C_Npc yo; yo = Hlp_GetNpc (self); var C_Npc jefe;
	if (n == 1) { CreateInvItems (hero, ItMi_Gold, 1000); };
	if (n == 2)
	{
""" + puestos + """	};
	if (n == 3) { TD_Preparando = FALSE; TD_Espera = 0; };
	if (n == 4) { TD_BancoMata (TD_Orco1, 16); TD_BancoMata (TD_OrcoBerserker, 1); TD_BancoMata (TD_OrcoAcorazado, 1); TD_BancoMata (TD_OrcoChaman, 1); TD_BancoMata (TD_OrcoHielo, 1); TD_BancoMata (TD_OrcoGranChaman, 1); TD_BancoMata (TD_OrcoGeneral, 1); };
	if (n == 5) { TD_BancoMata (TD_Paladin1, 32); };
	if (n == 28) { TD_Acabar (TRUE); };
	if (n == 29) { TD_Acabar (FALSE); };
	if ((n == 6) || (n == 9)) && (TD_Jefe > 0) { if (TD_Vive (TD_Jefe)) { jefe = Hlp_GetNpc (TD_Jefe); if (n == 6) { Npc_ClearAIQueue (jefe); AI_Teleport (jefe, "TD_NUCLEO"); } else { jefe.attribute[ATR_HITPOINTS] = 300; }; }; };
	if (n == 7)
	{
		var string s; s = ConcatStrings ("junto a ", Npc_GetNearestWP (hero)); s = TD_BancoY (s, " runas ", Npc_HasItems (hero, TD_RunaViaje)); s = TD_BancoY (s, " ola ", TD_Oleada); s = TD_BancoY (s, " vivos ", TD_Vivos); s = TD_BancoY (s, " por salir ", TD_PorSalir);
		TD_BancoDi (s, 60); s = "";
		s = TD_BancoY (s, "duelo ", TD_Duelo); s = TD_BancoY (s, " chatarra ", Npc_HasItems (hero, TD_Chatarra)); s = TD_BancoY (s, " hay caidos ", TD_HayCaidos); s = TD_BancoY (s, " sueltos ", TD_Sueltos); s = TD_BancoY (s, " alcance ", TD_Leer (TD_DIR_SALE));
		TD_BancoDi (s, 64); s = "existe/vive: ";
		s = TD_BancoY (s, " arq7 ", TD_Existe (TD_Arquero7)); s = TD_BancoY (s, "/", TD_Vive (TD_Arquero7)); s = TD_BancoY (s, " bal10 ", TD_Existe (TD_Ballestero10)); s = TD_BancoY (s, "/", TD_Vive (TD_Ballestero10)); s = TD_BancoY (s, " mago4 ", TD_Existe (TD_Mago4)); s = TD_BancoY (s, "/", TD_Vive (TD_Mago4));
		s = TD_BancoY (s, " pal1 ", TD_Existe (TD_Paladin1)); s = TD_BancoY (s, "/", TD_Vive (TD_Paladin1)); s = TD_BancoY (s, " pir1 ", TD_Existe (TD_Pirata1)); s = TD_BancoY (s, "/", TD_Vive (TD_Pirata1));
		TD_BancoDi (s, 68);
	};
	if (n >= 60) && (n <= 62)		// hablar: 60 paladin1, 61 mercenario1, 62 pirata1
	{
		var int quien; quien = TD_Paladin1; if (n == 61) { quien = TD_Mercenario1; }; if (n == 62) { quien = TD_Pirata1; };
		var C_Npc tr; tr = Hlp_GetNpc (quien); tr.aivar[AIV_NpcStartedTalk] = TRUE; Npc_SendSinglePerc (hero, tr, PERC_ASSESSTALK);
	};
	if (n == 63) { var C_Npc ma; ma = Hlp_GetNpc (TD_Maestro); ma.aivar[AIV_NpcStartedTalk] = TRUE; Npc_SendSinglePerc (hero, ma, PERC_ASSESSTALK); };
	if (n == 64) { TD_PideSoltar = TRUE; };
	if (n == 65) { Npc_ChangeAttribute (hero, ATR_HITPOINTS, -300); };
	if (n == 66) { TD_PorSalir = 0; TD_Refuerzos = 0; TD_BancoMata (TD_Orco1, 16); TD_Vivos = 0; };
	if (n == 67) { jefe = Hlp_GetNpc (TD_Paladin1); TD_TomarControl (jefe); };
	if (n == 8) { DIA_TD_Construir_Herreria (); DIA_TD_Construir_Gremio (); DIA_TD_Construir_Mina (); };
	if (n > 10) && (n < 20) { TD_Oleada = n - 11; TD_PorSalir = 0; TD_Refuerzos = 0; TD_BancoMata (TD_Orco1, 16); TD_Vivos = 0; TD_Preparando = FALSE; };
""" + "".join(f'	if (n == {30 + i}) {{ AI_Teleport (hero, "{w}"); }};\n' for i, w in enumerate(SITIOS)) + """	self = Hlp_GetNpc (yo);
};

"""
def r(a, b):
    global t
    assert t.count(a) == 1, a
    t = t.replace(a, b)
r("func void ZS_TD_Chaman ()\n", cod + "func void ZS_TD_Chaman ()\n")
r("	TD_TickControl ();\n", "	TD_Banco ();\n	TD_TickControl ();\n")
if len(sys.argv) > 2:       # sin menu ni dialogo: abrir con -nomenu
    r('	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n', '	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");\n	TD_Dificultad = "Normal"; TD_PctVida = 100; TD_PctFuerza = 100; TD_PctOro = 100; TD_Pausa = 90; TD_Faccion = %d; CreateInvItems (hero, TD_RunaViaje, 1); Wld_InsertNpc (TD_Guardian, "TD_GUARDIAN");\n' % int(sys.argv[2]))
w = f.with_name("x.tmp"); w.write_bytes(t.replace("\n", "\r\n").encode("ascii")); os.replace(w, f)
print("; ".join(f"{30 + i} {w}" for i, w in enumerate(SITIOS)))
