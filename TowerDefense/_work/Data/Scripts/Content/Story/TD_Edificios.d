// ============================================================
//  TOWER DEFENSE: herreria, gremio de magos y mina
//  Archivo sin tildes a proposito: el juego lee Windows-1252, no UTF-8.
// ============================================================
//  El maestro los construye por niveles. Con el primero llega quien lleva el edificio.

const int TD_PRECIO_TALLER		= 150;	const int TD_SUBE_TALLER	= 100;	// herreria y gremio: 150 y 250
const int TD_PRECIO_MINA		= 120;	const int TD_SUBE_MINA		= 40;	// 120, 160 y 200
const int TD_ORO_MINA			= 40;	// por nivel y oleada: tarda de 3 a 5 oleadas en pagarse
const int TD_TALLER_MAX			= 2;
const int TD_MINA_MAX			= 3;

// Oro que da la mina al anunciarse cada oleada.
func int TD_OroMina ()
{
	return TD_ORO_MINA * TD_NivelMina;
};

// ---------- La cueva, el cuartel, el corral y la casa de los magos: el jugador no puede entrar a mirar ----------
func void TD_Cerrar (var string dentro, var string boca, var int distancia)
{
	if (Npc_GetDistToWP (hero, dentro) < distancia)
	{
		AI_Teleport (hero, boca);
	};
};

// Cada segundo, desde el reloj de la partida. En las cuevas el punto de dentro esta mas al fondo.
func void TD_CerrarPaso ()
{
	TD_Cerrar ("TD_INICIO", "TD_CUEVA_BOCA", 400);
	TD_Cerrar ("TD_CORRAL", "TD_CORRAL_BOCA", 400);
	TD_Cerrar ("TD_CUARTEL", "TD_CUARTEL_BOCA", 200);
	TD_Cerrar ("TD_CASA_MAGOS", "TD_CASA_MAGOS_BOCA", 200);
};

// ---------- Herrero, mago investigador y minero: clavados en su sitio, trabajan hasta que les hablas ----------
func string TD_Mueble ()
{
	if (Hlp_GetInstanceID (self) == Hlp_GetInstanceID (TD_Herrero))
	{
		return "BSANVIL";
	};
	if (Hlp_GetInstanceID (self) == Hlp_GetInstanceID (TD_Investigador))
	{
		return "BOOK";
	};
	return "ORE";
};

func void ZS_TD_Oficio ()
{
	Npc_PercEnable (self, PERC_ASSESSTALK, B_AssessTalk);
};

func int ZS_TD_Oficio_Loop ()
{
	TD_AlPuesto ();
	if (!C_BodyStateContains (self, BS_MOBINTERACT_INTERRUPT)) && (Wld_IsMobAvailable (self, TD_Mueble ()))
	{
		AI_UseMob (self, TD_Mueble (), 1);
	};
	return LOOP_CONTINUE;
};

func void ZS_TD_Oficio_End ()
{
	AI_UseMob (self, TD_Mueble (), -1);
};

instance TD_Herrero (Npc_Default)
{
	name			= "Herrero";
	guild			= GIL_NONE;
	voice			= 12;
	flags			= NPC_FLAG_IMMORTAL;
	npctype			= NPCTYPE_MAIN;
	start_aistate	= ZS_TD_Oficio;

	B_SetNpcVisual (self, MALE, "Hum_Head_FatBald", Face_N_Normal02, BodyTex_N, ITAR_SMITH);
	Mdl_SetModelFatness (self, 1);
};

instance TD_Investigador (Npc_Default)
{
	name			= "Mago investigador";
	guild			= GIL_NONE;
	voice			= 14;
	flags			= NPC_FLAG_IMMORTAL;
	npctype			= NPCTYPE_MAIN;
	start_aistate	= ZS_TD_Oficio;

	B_SetNpcVisual (self, MALE, "Hum_Head_Psionic", Face_P_NormalBald, BodyTex_P, ITAR_KDW_H);
};

instance TD_Minero (Npc_Default)
{
	name			= "Minero";
	guild			= GIL_NONE;
	voice			= 1;
	flags			= NPC_FLAG_IMMORTAL;
	npctype			= NPCTYPE_MAIN;
	start_aistate	= ZS_TD_Oficio;

	B_SetNpcVisual (self, MALE, "Hum_Head_Thief", Face_N_Normal01, BodyTex_N, ITAR_Prisoner);
	EquipItem (self, ItMw_2H_Axe_L_01);		// con las manos vacias, picaria el aire
};

// ---------- El maestro construye ----------
func string TD_Obra (var string texto, var int nivel, var int precio)
{
	return TD_ConPrecio (ConcatStrings (texto, IntToString (nivel)), precio);
};

// La ultima opcion que se anade es la primera de la lista.
func void DIA_TD_Construir_Info ()
{
	Info_ClearChoices (DIA_TD_Construir);
	Info_AddChoice (DIA_TD_Construir, DIALOG_BACK, DIA_TD_Construir_Atras);
	if (TD_NivelMina < TD_MINA_MAX)
	{
		Info_AddChoice (DIA_TD_Construir, TD_Obra ("Mina: mas oro en cada oleada, nivel ", TD_NivelMina + 1, TD_PRECIO_MINA + TD_SUBE_MINA * TD_NivelMina), DIA_TD_Construir_Mina);
	};
	if (TD_NivelGremio < TD_TALLER_MAX)
	{
		Info_AddChoice (DIA_TD_Construir, TD_Obra ("Gremio de magos: tecnica hasta nivel ", TD_NivelGremio + 2, TD_PRECIO_TALLER + TD_SUBE_TALLER * TD_NivelGremio), DIA_TD_Construir_Gremio);
	};
	if (TD_NivelHerreria < TD_TALLER_MAX)
	{
		Info_AddChoice (DIA_TD_Construir, TD_Obra ("Herreria: arma y armadura hasta nivel ", TD_NivelHerreria + 2, TD_PRECIO_TALLER + TD_SUBE_TALLER * TD_NivelHerreria), DIA_TD_Construir_Herreria);
	};
};

func void DIA_TD_Construir_Atras ()
{
	Info_ClearChoices (DIA_TD_Construir);
};

func void DIA_TD_Construir_Herreria ()
{
	if (TD_Pagar (TD_PRECIO_TALLER + TD_SUBE_TALLER * TD_NivelHerreria))
	{
		TD_NivelHerreria = TD_NivelHerreria + 1;
		if (TD_NivelHerreria == 1)
		{
			Wld_InsertNpc (TD_Herrero, "TD_HERRERO");
		};
		TD_Aviso ("Tus tropas ya pueden llevar mejores armas");
	};
	DIA_TD_Construir_Info ();
};

func void DIA_TD_Construir_Gremio ()
{
	if (TD_Pagar (TD_PRECIO_TALLER + TD_SUBE_TALLER * TD_NivelGremio))
	{
		TD_NivelGremio = TD_NivelGremio + 1;
		if (TD_NivelGremio == 1)
		{
			Wld_InsertNpc (TD_Investigador, "TD_INVESTIGADOR");
		};
		TD_Aviso ("Tus tropas ya pueden aprender mas");
	};
	DIA_TD_Construir_Info ();
};

func void DIA_TD_Construir_Mina ()
{
	if (TD_Pagar (TD_PRECIO_MINA + TD_SUBE_MINA * TD_NivelMina))
	{
		TD_NivelMina = TD_NivelMina + 1;
		if (TD_NivelMina == 1)
		{
			Wld_InsertNpc (TD_Minero, "TD_MINERO");
		};
		TD_Aviso ("La mina da mas oro desde la proxima oleada");
	};
	DIA_TD_Construir_Info ();
};

func int DIA_TD_Construir_Falta ()
{
	return (TD_NivelHerreria < TD_TALLER_MAX) || (TD_NivelGremio < TD_TALLER_MAX) || (TD_NivelMina < TD_MINA_MAX);
};

instance DIA_TD_Construir (C_Info)
{
	npc			= TD_Maestro;
	nr			= 2;
	condition	= DIA_TD_Construir_Falta;
	information	= DIA_TD_Construir_Info;
	permanent	= TRUE;
	description	= "Quiero construir.";
};

// ---------- Curar al lider: el maestro y el herrero, con las mismas opciones ----------
instance DIA_TD_Curar (C_Info)
{
	npc			= TD_Maestro;
	nr			= 4;
	condition	= DIA_TD_Curar_Falta;
	information	= DIA_TD_Curar_Info;
	permanent	= TRUE;
	description	= "Curar al lider";
};

instance DIA_TD_CurarHerrero (C_Info)
{
	npc			= TD_Herrero;
	nr			= 2;
	condition	= DIA_TD_Curar_Falta;
	information	= DIA_TD_CurarHerrero_Info;
	permanent	= TRUE;
	description	= "Curar al lider";
};

func int DIA_TD_Curar_Falta ()
{
	var C_Npc lider;	lider = Hlp_GetNpc (TD_Guardian);
	if (Hlp_IsValidNpc (lider) == FALSE)
	{
		return FALSE;
	};
	return lider.attribute[ATR_HITPOINTS] < lider.attribute[ATR_HITPOINTS_MAX];
};

// Facil, a tres cuartos; Dificil, un cuarto mas; Gothic, la mitad mas.
func int TD_PrecioCura (var int precio)
{
	if (TD_PctVida < 100)	{	return (precio * 3) / 4;	};
	if (TD_PctVida == 100)	{	return precio;				};
	if (TD_PctVida < 130)	{	return (precio * 5) / 4;	};
	return (precio * 3) / 2;
};

func string TD_TextoCura (var int vida, var int precio)
{
	return TD_ConPrecio (ConcatStrings (IntToString (vida), " de vida"), TD_PrecioCura (precio));
};

var int	TD_DiaCurar;	// con quien se habla

// La ultima opcion que se anade es la primera de la lista.
func void TD_OpcionesCurar ()
{
	Info_ClearChoices (TD_DiaCurar);
	Info_AddChoice (TD_DiaCurar, DIALOG_BACK, DIA_TD_Curar_Atras);
	if (DIA_TD_Curar_Falta () == FALSE)
	{
		return;
	};
	if (TD_CuraGastada == FALSE)
	{
		var string texto;	texto = ConcatStrings ("Cura del todo a ", TD_NombreLider);
		texto = ConcatStrings (texto, ", una sola vez");
		Info_AddChoice (TD_DiaCurar, TD_ConPrecio (texto, TD_PrecioCura (TD_PRECIO_CURA_TOTAL)), DIA_TD_Curar_Total);
	};
	Info_AddChoice (TD_DiaCurar, TD_TextoCura (TD_CURA_3, TD_PRECIO_CURA_3), DIA_TD_Curar_3);
	Info_AddChoice (TD_DiaCurar, TD_TextoCura (TD_CURA_2, TD_PRECIO_CURA_2), DIA_TD_Curar_2);
	Info_AddChoice (TD_DiaCurar, TD_TextoCura (TD_CURA_1, TD_PRECIO_CURA_1), DIA_TD_Curar_1);
};

func void DIA_TD_Curar_Info ()			{	TD_DiaCurar = DIA_TD_Curar;			TD_OpcionesCurar ();	};
func void DIA_TD_CurarHerrero_Info ()	{	TD_DiaCurar = DIA_TD_CurarHerrero;	TD_OpcionesCurar ();	};
func void DIA_TD_Curar_Atras ()			{	Info_ClearChoices (TD_DiaCurar);							};

// FALSE si no hay oro.
func int TD_CurarLider (var int vida, var int precio)
{
	if (TD_Pagar (TD_PrecioCura (precio)))
	{
		var C_Npc lider;	lider = Hlp_GetNpc (TD_Guardian);
		Npc_ChangeAttribute (lider, ATR_HITPOINTS, vida);
		return TRUE;
	};
	return FALSE;
};

func void TD_CuraParcial (var int vida, var int precio)
{
	if (TD_CurarLider (vida, precio))
	{
		var string texto;	texto = ConcatStrings (TD_NombreLider, ": +");
		TD_Aviso (ConcatStrings (texto, IntToString (vida)));
	};
	TD_OpcionesCurar ();
};

func void DIA_TD_Curar_1 ()		{	TD_CuraParcial (TD_CURA_1, TD_PRECIO_CURA_1);	};
func void DIA_TD_Curar_2 ()		{	TD_CuraParcial (TD_CURA_2, TD_PRECIO_CURA_2);	};
func void DIA_TD_Curar_3 ()		{	TD_CuraParcial (TD_CURA_3, TD_PRECIO_CURA_3);	};

func void DIA_TD_Curar_Total ()
{
	if (TD_CurarLider (100000, TD_PRECIO_CURA_TOTAL))		// el motor no pasa de la vida maxima
	{
		TD_CuraGastada = TRUE;
		TD_Aviso (ConcatStrings (TD_NombreLider, " esta como nuevo"));
	};
	TD_OpcionesCurar ();
};

// ---------- Mejoras para todos. El precio sube con cada compra: lo escribe la condicion ----------
instance DIA_TD_Refuerzo (C_Info)
{
	npc			= TD_Herrero;
	nr			= 1;
	condition	= DIA_TD_Refuerzo_Precio;
	information	= DIA_TD_Refuerzo_Info;
	permanent	= TRUE;
	description	= "Mas vida y fuerza";
};

func int DIA_TD_Refuerzo_Precio ()
{
	DIA_TD_Refuerzo.description = TD_ConPrecio ("Mas vida y fuerza: lider y tropas nuevas", TD_PRECIO_REFUERZO * (TD_MejorasRefuerzo + 1));
	return TRUE;
};

func void DIA_TD_Refuerzo_Info ()
{
	if (TD_Pagar (TD_PRECIO_REFUERZO * (TD_MejorasRefuerzo + 1)))
	{
		TD_MejorasRefuerzo = TD_MejorasRefuerzo + 1;
		TD_ReforzarLider ();
		TD_Aviso (ConcatStrings (TD_NombreLider, " es mas fuerte"));
	};
};

// ---------- Las armas recogidas a los orcos, por oro. Solo sale si lleva alguna ----------
instance DIA_TD_Armas (C_Info)
{
	npc			= TD_Herrero;
	nr			= 3;
	condition	= DIA_TD_Armas_Precio;
	information	= DIA_TD_Armas_Info;
	permanent	= TRUE;
	description	= "Cambiar armas recogidas por oro";
};

func int TD_OroArmas ()
{
	return (Npc_HasItems (hero, ItMw_2H_OrcAxe_03) * TD_PRECIO_HACHA)
		+ ((Npc_HasItems (hero, ItMw_2H_OrcAxe_04) + Npc_HasItems (hero, ItMw_2H_OrcSword_02)) * TD_PRECIO_ARMA_BUENA)
		+ (Npc_HasItems (hero, ItMw_Schlachtaxt) * TD_PRECIO_ARMA_JEFE)
		+ (Npc_HasItems (hero, TD_Chatarra) * TD_PRECIO_CHATARRA);
};

func int DIA_TD_Armas_Precio ()
{
	DIA_TD_Armas.description = TD_ConPrecio ("Cambiar armas recogidas por oro", TD_OroArmas ());
	return TD_OroArmas () > 0;
};

func void DIA_TD_Armas_Info ()
{
	CreateInvItems (hero, ItMi_Gold, TD_OroArmas ());
	TD_GuardarArmas ();
	var int hay;	hay = TD_Guardar (TD_Chatarra);
	TD_Hachas = 0;	TD_HachasBuenas = 0;	TD_Espadas = 0;	TD_HachasJefe = 0;		// se las queda el
	TD_Aviso ("Trato hecho");
};

instance DIA_TD_Punteria (C_Info)
{
	npc			= TD_Investigador;
	nr			= 1;
	condition	= DIA_TD_Punteria_Precio;
	information	= DIA_TD_Punteria_Info;
	permanent	= TRUE;
	description	= "Mas dano";
};

func int DIA_TD_Punteria_Precio ()
{
	DIA_TD_Punteria.description = TD_ConPrecio ("Mas dano: arqueros y magos", TD_PRECIO_PUNTERIA * (TD_MejorasPunteria + 1));
	return TD_MENOS_PROTECCION * (TD_MejorasPunteria + 1) <= TD_PROTECCION_ORCO;
};

func void DIA_TD_Punteria_Info ()
{
	if (TD_Pagar (TD_PRECIO_PUNTERIA * (TD_MejorasPunteria + 1)))
	{
		TD_MejorasPunteria = TD_MejorasPunteria + 1;
		TD_Aviso ("Los proximos orcos sufriran mas dano");
	};
};

instance DIA_TD_Alcance (C_Info)
{
	npc			= TD_Investigador;
	nr			= 2;
	condition	= DIA_TD_Alcance_Precio;
	information	= DIA_TD_Alcance_Info;
	permanent	= TRUE;
	description	= "Mas alcance";
};

func int DIA_TD_Alcance_Precio ()
{
	DIA_TD_Alcance.description = TD_ConPrecio ("Mas alcance: arqueros y magos", TD_PRECIO_ALCANCE * (TD_MejorasAlcance + 1));
	return TRUE;
};

func void DIA_TD_Alcance_Info ()
{
	if (TD_Pagar (TD_PRECIO_ALCANCE * (TD_MejorasAlcance + 1)))
	{
		TD_MejorasAlcance = TD_MejorasAlcance + 1;
		TD_Aviso ("Las torres llegan mas lejos");
	};
};

// ---------- Lo que rinde la mina, y despedirse ----------
instance DIA_TD_Rinde (C_Info)
{
	npc			= TD_Minero;
	nr			= 1;
	condition	= DIA_TD_Rinde_Precio;
	information	= DIA_TD_Rinde_Info;
	permanent	= TRUE;
	description	= "Oro por oleada";
};

func int DIA_TD_Rinde_Precio ()
{
	DIA_TD_Rinde.description = ConcatStrings ("Oro que saca la mina en cada oleada: ", IntToString (TD_OroMina ()));
	return TRUE;
};

func void DIA_TD_Rinde_Info ()
{
};

prototype TD_Despedida (C_Info)
{
	nr			= 999;
	condition	= DIA_TD_Siempre;
	information	= DIA_TD_Salir_Info;
	permanent	= TRUE;
	description	= DIALOG_ENDE;
};

instance DIA_TD_SalirHerrero (TD_Despedida)		{	npc = TD_Herrero;		};
instance DIA_TD_SalirInvestigador (TD_Despedida)	{	npc = TD_Investigador;	};
instance DIA_TD_SalirMinero (TD_Despedida)		{	npc = TD_Minero;		};
