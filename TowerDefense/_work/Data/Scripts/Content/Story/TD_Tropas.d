// ============================================================
//  TOWER DEFENSE: contratos y mejora de cada tropa
//  Archivo sin tildes a proposito: el juego lee Windows-1252, no UTF-8.
// ============================================================

// ============================================================
//  CONTRATOS: se compran al maestro y se usan en el sitio elegido.
// ============================================================
prototype TD_Contrato (C_Item)
{
	mainflag	= ITEM_KAT_NONE;
	flags		= ITEM_MULTI;
	visual		= "ItWr_Map_01.3DS";
	scemeName	= "MAPSEALED";
	material	= MAT_LEATHER;
	TEXT[1]		= "Usalo en una esquina del camino.";
	TEXT[5]		= NAME_Value;
};

// Une los dos mapas: el espectro salta con ella de la base al campo de batalla y al reves.
instance TD_RunaViaje (TD_Contrato)
{
	name		= "Runa de viaje";
	description	= name;
	visual		= "ItRu_TeleportSeaport.3DS";
	material	= MAT_STONE;
	TEXT[1]		= "De la base al campo de batalla, y de vuelta.";
	TEXT[5]		= "";
	on_state[0]	= TD_UsarRuna;
};

// En esto se convierten las armas de los nuestros al recogerlas (TD_Achatarrar): el espectro no puede usarlas.
instance TD_Chatarra (C_Item)
{
	name		= "Arma de un caido";
	mainflag	= ITEM_KAT_NONE;
	flags		= ITEM_MULTI;
	visual		= "ItMw_010_1h_misc_sword_01.3DS";
	material	= MAT_METAL;
	description	= name;
	TEXT[1]		= "El herrero la cambia por oro.";
	TEXT[5]		= NAME_Value;
	value		= TD_PRECIO_CHATARRA;		COUNT[5] = value;
};

instance TD_ContratoArquero (TD_Contrato)
{
	name		= "Contrato de arquero";
	description	= name;
	TEXT[1]		= "Usalo junto a una base de torre.";
	TEXT[2]		= "Sobre otro arquero, le sube el nivel (maximo 3).";
	value		= TD_PRECIO_ARQUERO;		COUNT[5] = value;
	on_state[0]	= TD_UsarArquero;
};

const int TD_PRECIO_BALLESTERO	= 80;
instance TD_ContratoBallestero (TD_Contrato)
{
	name		= "Contrato de ballestero";
	description	= name;
	TEXT[1]		= "Usalo junto a una base de torre.";
	TEXT[2]		= "Sobre otro ballestero, le sube el nivel (maximo 3).";
	value		= TD_PRECIO_BALLESTERO;		COUNT[5] = value;
	on_state[0]	= TD_UsarBallestero;
};

// Las llevan los minijefes en el cuerpo. Seguidas y en este orden (TD_CargarMejoras, TD_MejorarTropa).
prototype TD_Mejora (C_Item)
{
	mainflag	= ITEM_KAT_NONE;
	flags		= ITEM_MULTI;
	material	= MAT_LEATHER;
	TEXT[1]		= "Habla con una tropa y elige Mejorar: sale gratis.";
};
instance TD_MejoraArma (TD_Mejora)
{
	name		= "Mejora de arma";
	description	= name;
	visual		= "ItMiSwordblade.3DS";
	scemeName	= "MAPSEALED";
	TEXT[2]		= "O usala junto a un arquero o un ballestero.";
	on_state[0]	= TD_UsarMejoraArma;
};
instance TD_MejoraArmadura (TD_Mejora)	{	name = "Mejora de armadura";	description = name;	visual = "ItAt_CrawlerPlate.3DS";	};
instance TD_MejoraTecnica (TD_Mejora)	{	name = "Mejora de tecnica";		description = name;	visual = "ItWr_Book_02_05.3DS";	};

// Lo que cuesta ya hecho: la base y todas sus mejoras, con recargo.
func int TD_PrecioBase (var int clase)
{
	if (clase >= TD_CLASE_FUEGO)
	{
		return TD_PRECIO_MAGO;
	};
	return TD_PRECIO_LUCHADOR;
};

// A los de la faccion principal se les paga menos.
func int TD_ConFaccion (var int clase, var int precio)
{
	if (clase == TD_Faccion)
	{
		return (precio * TD_PCT_FACCION) / 100;
	};
	return precio;
};

func int TD_PrecioContrato (var int clase, var int nivel)
{
	if (nivel == 1)
	{
		return TD_ConFaccion (clase, TD_PrecioBase (clase));
	};
	var int mejoras;	mejoras = TD_PRECIO_NIVEL_2;
	if (nivel == 3)
	{
		mejoras = mejoras + TD_PRECIO_NIVEL_3;
	};
	return TD_ConFaccion (clase, ((TD_PrecioBase (clase) + (3 * mejoras)) * TD_RECARGO_HECHO) / 100);
};

// De tropa: todos iguales salvo la clase y el nivel. Seguidos y en este orden, porque
// TD_Contratar suma al primero (los niveles de una clase van juntos).
instance TD_ContratoPaladin1 (TD_Contrato)	{	name = "Contrato: paladin recluta";	description = name;	value = TD_PrecioContrato (TD_CLASE_PALADIN, 1);	COUNT[5] = value;	on_state[0] = TD_UsarPaladin1;	};
instance TD_ContratoPaladin2 (TD_Contrato)	{	name = "Contrato: paladin veterano";	description = name;	value = TD_PrecioContrato (TD_CLASE_PALADIN, 2);	COUNT[5] = value;	on_state[0] = TD_UsarPaladin2;	};
instance TD_ContratoPaladin3 (TD_Contrato)	{	name = "Contrato: paladin elite";	description = name;	value = TD_PrecioContrato (TD_CLASE_PALADIN, 3);	COUNT[5] = value;	on_state[0] = TD_UsarPaladin3;	};
instance TD_ContratoMercenario1 (TD_Contrato)	{	name = "Contrato: mercenario recluta";	description = name;	value = TD_PrecioContrato (TD_CLASE_MERCENARIO, 1);	COUNT[5] = value;	on_state[0] = TD_UsarMercenario1;	};
instance TD_ContratoMercenario2 (TD_Contrato)	{	name = "Contrato: mercenario veterano";	description = name;	value = TD_PrecioContrato (TD_CLASE_MERCENARIO, 2);	COUNT[5] = value;	on_state[0] = TD_UsarMercenario2;	};
instance TD_ContratoMercenario3 (TD_Contrato)	{	name = "Contrato: mercenario elite";	description = name;	value = TD_PrecioContrato (TD_CLASE_MERCENARIO, 3);	COUNT[5] = value;	on_state[0] = TD_UsarMercenario3;	};
instance TD_ContratoPirata1 (TD_Contrato)	{	name = "Contrato: pirata recluta";	description = name;	value = TD_PrecioContrato (TD_CLASE_PIRATA, 1);	COUNT[5] = value;	on_state[0] = TD_UsarPirata1;	};
instance TD_ContratoPirata2 (TD_Contrato)	{	name = "Contrato: pirata veterano";	description = name;	value = TD_PrecioContrato (TD_CLASE_PIRATA, 2);	COUNT[5] = value;	on_state[0] = TD_UsarPirata2;	};
instance TD_ContratoPirata3 (TD_Contrato)	{	name = "Contrato: pirata elite";	description = name;	value = TD_PrecioContrato (TD_CLASE_PIRATA, 3);	COUNT[5] = value;	on_state[0] = TD_UsarPirata3;	};
instance TD_ContratoTemplario1 (TD_Contrato)	{	name = "Contrato: templario recluta";	description = name;	value = TD_PrecioContrato (TD_CLASE_TEMPLARIO, 1);	COUNT[5] = value;	on_state[0] = TD_UsarTemplario1;	};
instance TD_ContratoTemplario2 (TD_Contrato)	{	name = "Contrato: templario veterano";	description = name;	value = TD_PrecioContrato (TD_CLASE_TEMPLARIO, 2);	COUNT[5] = value;	on_state[0] = TD_UsarTemplario2;	};
instance TD_ContratoTemplario3 (TD_Contrato)	{	name = "Contrato: templario elite";	description = name;	value = TD_PrecioContrato (TD_CLASE_TEMPLARIO, 3);	COUNT[5] = value;	on_state[0] = TD_UsarTemplario3;	};
instance TD_ContratoFuego1 (TD_Contrato)	{	name = "Contrato: mago de fuego recluta";	description = name;	value = TD_PrecioContrato (TD_CLASE_FUEGO, 1);	COUNT[5] = value;	on_state[0] = TD_UsarFuego1;	TEXT[1] = "Usalo junto a una base de torre.";	};
instance TD_ContratoFuego2 (TD_Contrato)	{	name = "Contrato: mago de fuego veterano";	description = name;	value = TD_PrecioContrato (TD_CLASE_FUEGO, 2);	COUNT[5] = value;	on_state[0] = TD_UsarFuego2;	TEXT[1] = "Usalo junto a una base de torre.";	};
instance TD_ContratoFuego3 (TD_Contrato)	{	name = "Contrato: mago de fuego elite";	description = name;	value = TD_PrecioContrato (TD_CLASE_FUEGO, 3);	COUNT[5] = value;	on_state[0] = TD_UsarFuego3;	TEXT[1] = "Usalo junto a una base de torre.";	};
instance TD_ContratoAgua1 (TD_Contrato)	{	name = "Contrato: mago de agua recluta";	description = name;	value = TD_PrecioContrato (TD_CLASE_AGUA, 1);	COUNT[5] = value;	on_state[0] = TD_UsarAgua1;	TEXT[1] = "Usalo junto a una base de torre.";	};
instance TD_ContratoAgua2 (TD_Contrato)	{	name = "Contrato: mago de agua veterano";	description = name;	value = TD_PrecioContrato (TD_CLASE_AGUA, 2);	COUNT[5] = value;	on_state[0] = TD_UsarAgua2;	TEXT[1] = "Usalo junto a una base de torre.";	};
instance TD_ContratoAgua3 (TD_Contrato)	{	name = "Contrato: mago de agua elite";	description = name;	value = TD_PrecioContrato (TD_CLASE_AGUA, 3);	COUNT[5] = value;	on_state[0] = TD_UsarAgua3;	TEXT[1] = "Usalo junto a una base de torre.";	};
instance TD_ContratoHielo1 (TD_Contrato)	{	name = "Contrato: mago de hielo recluta";	description = name;	value = TD_PrecioContrato (TD_CLASE_HIELO, 1);	COUNT[5] = value;	on_state[0] = TD_UsarHielo1;	TEXT[1] = "Usalo junto a una base de torre.";	};
instance TD_ContratoHielo2 (TD_Contrato)	{	name = "Contrato: mago de hielo veterano";	description = name;	value = TD_PrecioContrato (TD_CLASE_HIELO, 2);	COUNT[5] = value;	on_state[0] = TD_UsarHielo2;	TEXT[1] = "Usalo junto a una base de torre.";	};
instance TD_ContratoHielo3 (TD_Contrato)	{	name = "Contrato: mago de hielo elite";	description = name;	value = TD_PrecioContrato (TD_CLASE_HIELO, 3);	COUNT[5] = value;	on_state[0] = TD_UsarHielo3;	TEXT[1] = "Usalo junto a una base de torre.";	};
instance TD_ContratoNigromante1 (TD_Contrato)	{	name = "Contrato: nigromante recluta";	description = name;	value = TD_PrecioContrato (TD_CLASE_NIGROMANTE, 1);	COUNT[5] = value;	on_state[0] = TD_UsarNigromante1;	TEXT[1] = "Usalo junto a una base de torre.";	};
instance TD_ContratoNigromante2 (TD_Contrato)	{	name = "Contrato: nigromante veterano";	description = name;	value = TD_PrecioContrato (TD_CLASE_NIGROMANTE, 2);	COUNT[5] = value;	on_state[0] = TD_UsarNigromante2;	TEXT[1] = "Usalo junto a una base de torre.";	};
instance TD_ContratoNigromante3 (TD_Contrato)	{	name = "Contrato: nigromante elite";	description = name;	value = TD_PrecioContrato (TD_CLASE_NIGROMANTE, 3);	COUNT[5] = value;	on_state[0] = TD_UsarNigromante3;	TEXT[1] = "Usalo junto a una base de torre.";	};

instance TD_ContratoHuargo (TD_Contrato)
{
	name		= "Collar de huargo";
	description	= name;
	value		= TD_PRECIO_HUARGO;			COUNT[5] = value;
	on_state[0]	= TD_UsarHuargo;
};

instance TD_ContratoGolem (TD_Contrato)
{
	name		= "Corazon de golem";
	description	= name;
	value		= TD_PRECIO_GOLEM;			COUNT[5] = value;
	on_state[0]	= TD_UsarGolem;
};

var string	TD_Hueco;		// punto del mapa junto al jugador
var int		TD_SuArquero;	// los de la torre de TD_Hueco
var int		TD_SuMago;
var int		TD_SuBallestero;

// Usar un contrato lo gasta: si no se ha podido colocar, se devuelve.
func void TD_Rechazar (var int contrato, var string motivo)
{
	CreateInvItems (hero, contrato, 1);
	TD_Aviso (motivo);
};

var int		TD_DistHueco;	// lo que hay hasta el: se queda el mas cercano

func void TD_Buscar (var string wp)
{
	if (Npc_GetDistToWP (hero, wp) < TD_DistHueco)
	{
		TD_Hueco		= wp;
		TD_DistHueco	= Npc_GetDistToWP (hero, wp);
	};
};

func void TD_BuscarTorre (var string wp, var int arquero, var int ballestero, var int mago)
{
	if (Npc_GetDistToWP (hero, wp) < TD_DistHueco)
	{
		TD_Hueco		= wp;
		TD_DistHueco	= Npc_GetDistToWP (hero, wp);
		TD_SuArquero	= arquero;
		TD_SuBallestero	= ballestero;
		TD_SuMago		= mago;
	};
};

func int TD_Existe (var int tropa)
{
	var C_Npc npc;	npc = Hlp_GetNpc (tropa);
	return Hlp_IsValidNpc (npc);
};

func void TD_BuscarTorres ()
{
	// Una linea por cada T del mapa (mapa.py lo comprueba).
	TD_Hueco		= "";
	TD_DistHueco	= TD_DIST_CONTRATO;
	TD_BuscarTorre ("TD_TORRE_01", TD_Arquero1, TD_Ballestero1, TD_Mago1);
	TD_BuscarTorre ("TD_TORRE_02", TD_Arquero2, TD_Ballestero2, TD_Mago2);
	TD_BuscarTorre ("TD_TORRE_03", TD_Arquero3, TD_Ballestero3, TD_Mago3);
	TD_BuscarTorre ("TD_TORRE_04", TD_Arquero4, TD_Ballestero4, TD_Mago4);
	TD_BuscarTorre ("TD_TORRE_05", TD_Arquero5, TD_Ballestero5, TD_Mago5);
	TD_BuscarTorre ("TD_TORRE_06", TD_Arquero6, TD_Ballestero6, TD_Mago6);
	TD_BuscarTorre ("TD_TORRE_07", TD_Arquero7, TD_Ballestero7, TD_Mago7);
	TD_BuscarTorre ("TD_TORRE_08", TD_Arquero8, TD_Ballestero8, TD_Mago8);
	TD_BuscarTorre ("TD_TORRE_09", TD_Arquero9, TD_Ballestero9, TD_Mago9);
	TD_BuscarTorre ("TD_TORRE_10", TD_Arquero10, TD_Ballestero10, TD_Mago10);
	TD_BuscarTorre ("TD_TORRE_11", TD_Arquero11, TD_Ballestero11, TD_Mago11);
	TD_BuscarTorre ("TD_TORRE_12", TD_Arquero12, TD_Ballestero12, TD_Mago12);
};

// La primera sin usar desde esa; -1 si no quedan.
func int TD_TropaLibre (var int primera, var int cuantas)
{
	if (cuantas <= 0)					{	return -1;			};
	if (TD_Existe (primera) == FALSE)	{	return primera;		};
	return TD_TropaLibre (primera + 1, cuantas - 1);
};

func void TD_PonerEnCamino (var int primera, var int contrato, var string edificio)
{
	// Una linea por cada esquina del camino (mapa.py lo comprueba).
	TD_Hueco		= "";
	TD_DistHueco	= TD_DIST_CONTRATO;
	TD_Buscar ("TD_CAMINO_01");
	TD_Buscar ("TD_CAMINO_02");
	TD_Buscar ("TD_CAMINO_03");
	TD_Buscar ("TD_CAMINO_04");
	TD_Buscar ("TD_CAMINO_05");
	TD_Buscar ("TD_CAMINO_06");
	TD_Buscar ("TD_CAMINO_07");
	TD_Buscar ("TD_CAMINO_08");
	TD_Buscar ("TD_CAMINO_09");
	TD_Buscar ("TD_CAMINO_10");
	TD_Buscar ("TD_CAMINO_11");
	TD_Buscar ("TD_CAMINO_12");
	TD_Buscar ("TD_CAMINO_13");

	if (Hlp_StrCmp (TD_Hueco, ""))
	{
		TD_Rechazar (contrato, "Acercate a una esquina del camino");
		return;
	};

	var int tropa;	tropa = TD_TropaLibre (primera, TD_POR_TIPO);
	if (tropa < 0)
	{
		TD_Rechazar (contrato, "No caben mas de esos");
		return;
	};
	TD_Enviar (tropa, edificio, TD_Hueco);
	TD_Aviso ("Un aliado mas en el camino");
};

// FALSE si ya no puede subir mas.
func int TD_SubirTirador (var int tirador, var int esBallestero)
{
	var C_Npc npc;	npc = Hlp_GetNpc (tirador);
	if (npc.level >= 3)
	{
		return FALSE;
	};
	npc.level	= npc.level + 1;
	npc.name	= ConcatStrings (npc.name, "+");
	TD_ArmarTirador (npc, esBallestero, npc.level);
	TD_Aviso ("Torre mejorada");
	return TRUE;
};

func void TD_UsarMejoraArma ()
{
	TD_BuscarTorres ();
	if (Hlp_StrCmp (TD_Hueco, "") == FALSE)
	{
		if (TD_Existe (TD_SuArquero))
		{
			if (TD_SubirTirador (TD_SuArquero, FALSE))	{	return;	};
		};
		if (TD_Existe (TD_SuBallestero))
		{
			if (TD_SubirTirador (TD_SuBallestero, TRUE))	{	return;	};
		};
	};
	TD_Rechazar (TD_MejoraArma, "Aqui no hay a quien mejorar");
};

// Arquero o ballestero: uno por base; otro contrato igual le sube el nivel.
func void TD_UsarTirador (var int esBallestero, var int contrato)
{
	TD_BuscarTorres ();
	if (Hlp_StrCmp (TD_Hueco, ""))
	{
		TD_Rechazar (contrato, "Acercate a una base de torre");
		return;
	};
	var int suyo;	suyo	= TD_SuArquero;
	var int otro;	otro	= TD_SuBallestero;
	if (esBallestero)
	{
		suyo	= TD_SuBallestero;
		otro	= TD_SuArquero;
	};

	if (TD_Existe (TD_SuMago)) || (TD_Existe (otro))
	{
		TD_Rechazar (contrato, "Esa base ya esta ocupada");
	}
	else if (TD_Existe (suyo))
	{
		if (TD_SubirTirador (suyo, esBallestero))	{	return;	};
		TD_Rechazar (contrato, "Ya tiene el nivel maximo");
	}
	else
	{
		TD_Enviar (suyo, "TD_CUARTEL", TD_Hueco);
		TD_Aviso ("Va hacia la torre");
	};
};

// La muralla esta justo a medio camino entre el lider y TD_PLAZA (mapa.py): del que quede mas cerca, sale.
func void TD_UsarRuna ()
{
	CreateInvItems (hero, TD_RunaViaje, 1);		// usarla la gasta, como a los contratos
	if (TD_Controlando)
	{
		TD_Aviso ("Suelta antes al que llevas (M)");
		return;
	};
	Snd_Play ("MFX_TELEPORT_CAST");
	if (Npc_GetDistToWP (hero, "TD_PLAZA") < Npc_GetDistToWP (hero, "TD_GUARDIAN"))
	{
		AI_Teleport (hero, "TD_CAMPO");
	}
	else
	{
		AI_Teleport (hero, "TD_PLAZA");
	};
};

func void TD_UsarArquero ()		{	TD_UsarTirador (FALSE, TD_ContratoArquero);		};
func void TD_UsarBallestero ()	{	TD_UsarTirador (TRUE, TD_ContratoBallestero);	};

// Los guerreros, al camino; los magos, a las torres.
func void TD_UsarContrato (var int clase, var int nivel, var int contrato)
{
	TD_ClaseNueva		= clase;
	TD_ArmaNueva		= nivel;
	TD_ArmaduraNueva	= nivel;
	TD_TecnicaNueva		= nivel;
	if (clase < TD_CLASE_FUEGO)
	{
		TD_PonerEnCamino (TD_Paladin1 + ((clase - 1) * TD_POR_TIPO), contrato, "TD_CUARTEL");
		return;
	};

	TD_BuscarTorres ();
	if (Hlp_StrCmp (TD_Hueco, ""))
	{
		TD_Rechazar (contrato, "Los magos van en las torres");
	}
	else if (TD_Existe (TD_SuMago)) || (TD_Existe (TD_SuArquero)) || (TD_Existe (TD_SuBallestero))
	{
		TD_Rechazar (contrato, "Esa base ya esta ocupada");
	}
	else
	{
		TD_Enviar (TD_SuMago, "TD_CASA_MAGOS", TD_Hueco);
		TD_Aviso ("Va hacia la torre");
	};
};

func void TD_UsarPaladin1 ()	{	TD_UsarContrato (TD_CLASE_PALADIN, 1, TD_ContratoPaladin1);	};
func void TD_UsarPaladin2 ()	{	TD_UsarContrato (TD_CLASE_PALADIN, 2, TD_ContratoPaladin2);	};
func void TD_UsarPaladin3 ()	{	TD_UsarContrato (TD_CLASE_PALADIN, 3, TD_ContratoPaladin3);	};
func void TD_UsarMercenario1 ()	{	TD_UsarContrato (TD_CLASE_MERCENARIO, 1, TD_ContratoMercenario1);	};
func void TD_UsarMercenario2 ()	{	TD_UsarContrato (TD_CLASE_MERCENARIO, 2, TD_ContratoMercenario2);	};
func void TD_UsarMercenario3 ()	{	TD_UsarContrato (TD_CLASE_MERCENARIO, 3, TD_ContratoMercenario3);	};
func void TD_UsarPirata1 ()	{	TD_UsarContrato (TD_CLASE_PIRATA, 1, TD_ContratoPirata1);	};
func void TD_UsarPirata2 ()	{	TD_UsarContrato (TD_CLASE_PIRATA, 2, TD_ContratoPirata2);	};
func void TD_UsarPirata3 ()	{	TD_UsarContrato (TD_CLASE_PIRATA, 3, TD_ContratoPirata3);	};
func void TD_UsarTemplario1 ()	{	TD_UsarContrato (TD_CLASE_TEMPLARIO, 1, TD_ContratoTemplario1);	};
func void TD_UsarTemplario2 ()	{	TD_UsarContrato (TD_CLASE_TEMPLARIO, 2, TD_ContratoTemplario2);	};
func void TD_UsarTemplario3 ()	{	TD_UsarContrato (TD_CLASE_TEMPLARIO, 3, TD_ContratoTemplario3);	};
func void TD_UsarFuego1 ()	{	TD_UsarContrato (TD_CLASE_FUEGO, 1, TD_ContratoFuego1);	};
func void TD_UsarFuego2 ()	{	TD_UsarContrato (TD_CLASE_FUEGO, 2, TD_ContratoFuego2);	};
func void TD_UsarFuego3 ()	{	TD_UsarContrato (TD_CLASE_FUEGO, 3, TD_ContratoFuego3);	};
func void TD_UsarAgua1 ()	{	TD_UsarContrato (TD_CLASE_AGUA, 1, TD_ContratoAgua1);	};
func void TD_UsarAgua2 ()	{	TD_UsarContrato (TD_CLASE_AGUA, 2, TD_ContratoAgua2);	};
func void TD_UsarAgua3 ()	{	TD_UsarContrato (TD_CLASE_AGUA, 3, TD_ContratoAgua3);	};
func void TD_UsarHielo1 ()	{	TD_UsarContrato (TD_CLASE_HIELO, 1, TD_ContratoHielo1);	};
func void TD_UsarHielo2 ()	{	TD_UsarContrato (TD_CLASE_HIELO, 2, TD_ContratoHielo2);	};
func void TD_UsarHielo3 ()	{	TD_UsarContrato (TD_CLASE_HIELO, 3, TD_ContratoHielo3);	};
func void TD_UsarNigromante1 ()	{	TD_UsarContrato (TD_CLASE_NIGROMANTE, 1, TD_ContratoNigromante1);	};
func void TD_UsarNigromante2 ()	{	TD_UsarContrato (TD_CLASE_NIGROMANTE, 2, TD_ContratoNigromante2);	};
func void TD_UsarNigromante3 ()	{	TD_UsarContrato (TD_CLASE_NIGROMANTE, 3, TD_ContratoNigromante3);	};

func void TD_UsarHuargo ()
{
	TD_PonerEnCamino (TD_Huargo1, TD_ContratoHuargo, "TD_CORRAL");
};

func void TD_UsarGolem ()
{
	TD_PonerEnCamino (TD_Golem1, TD_ContratoGolem, "TD_CORRAL");
};

// ============================================================
//  CONTRATAR: faccion y nivel; se paga aqui y da el contrato.
// ============================================================
instance DIA_TD_Contratar (C_Info)
{
	npc			= TD_Maestro;
	nr			= 1;
	condition	= DIA_TD_Siempre;
	information	= DIA_TD_Contratar_Info;
	permanent	= TRUE;
	description	= "Contratar luchadores y magos.";
};

var int	TD_ClaseElegida;

func void DIA_TD_Contratar_Atras ()
{
	Info_ClearChoices (DIA_TD_Contratar);
};

func string TD_TextoClase (var int clase, var string que)
{
	que = ConcatStrings (TD_NombreClase (clase), que);
	if (clase == TD_Faccion)
	{
		return ConcatStrings (que, " (tu faccion)");
	};
	return que;
};

// La ultima opcion que se anade es la primera de la lista.
func void DIA_TD_Contratar_Info ()
{
	Info_ClearChoices (DIA_TD_Contratar);
	Info_AddChoice (DIA_TD_Contratar, DIALOG_BACK, DIA_TD_Contratar_Atras);
	Info_AddChoice (DIA_TD_Contratar, "Magos (torre)", TD_ContratarMagos);
	Info_AddChoice (DIA_TD_Contratar, "Luchadores (camino)", TD_ContratarLuchadores);
};

func void TD_ContratarLuchadores ()
{
	Info_ClearChoices (DIA_TD_Contratar);
	Info_AddChoice (DIA_TD_Contratar, DIALOG_BACK, DIA_TD_Contratar_Info);
	Info_AddChoice (DIA_TD_Contratar, TD_TextoClase (TD_CLASE_TEMPLARIO, ": paraliza"), TD_ElegirTemplario);
	Info_AddChoice (DIA_TD_Contratar, TD_TextoClase (TD_CLASE_PIRATA, ": tajos a dos a la vez"), TD_ElegirPirata);
	Info_AddChoice (DIA_TD_Contratar, TD_TextoClase (TD_CLASE_MERCENARIO, ": fuerza y furia"), TD_ElegirMercenario);
	Info_AddChoice (DIA_TD_Contratar, TD_TextoClase (TD_CLASE_PALADIN, ": aguanta y se cura"), TD_ElegirPaladin);
};

func void TD_ContratarMagos ()
{
	Info_ClearChoices (DIA_TD_Contratar);
	Info_AddChoice (DIA_TD_Contratar, DIALOG_BACK, DIA_TD_Contratar_Info);
	Info_AddChoice (DIA_TD_Contratar, TD_TextoClase (TD_CLASE_NIGROMANTE, ": muerte y un esqueleto"), TD_ElegirNigromante);
	Info_AddChoice (DIA_TD_Contratar, TD_TextoClase (TD_CLASE_HIELO, ": congela"), TD_ElegirHielo);
	Info_AddChoice (DIA_TD_Contratar, TD_TextoClase (TD_CLASE_AGUA, ": rayos que saltan"), TD_ElegirAgua);
	Info_AddChoice (DIA_TD_Contratar, TD_TextoClase (TD_CLASE_FUEGO, ": quema y lluvia de fuego"), TD_ElegirFuego);
};

func void TD_ElegirClase (var int clase)
{
	TD_ClaseElegida = clase;
	Info_ClearChoices (DIA_TD_Contratar);
	Info_AddChoice (DIA_TD_Contratar, DIALOG_BACK, DIA_TD_Contratar_Info);
	Info_AddChoice (DIA_TD_Contratar, TD_ConPrecio ("Elite", TD_PrecioContrato (clase, 3)), TD_ContratarElite);
	Info_AddChoice (DIA_TD_Contratar, TD_ConPrecio ("Veterano", TD_PrecioContrato (clase, 2)), TD_ContratarVeterano);
	Info_AddChoice (DIA_TD_Contratar, TD_ConPrecio ("Recluta", TD_PrecioContrato (clase, 1)), TD_ContratarRecluta);
};

func void TD_ElegirPaladin ()		{	TD_ElegirClase (TD_CLASE_PALADIN);		};
func void TD_ElegirMercenario ()	{	TD_ElegirClase (TD_CLASE_MERCENARIO);	};
func void TD_ElegirPirata ()		{	TD_ElegirClase (TD_CLASE_PIRATA);		};
func void TD_ElegirTemplario ()		{	TD_ElegirClase (TD_CLASE_TEMPLARIO);	};
func void TD_ElegirFuego ()			{	TD_ElegirClase (TD_CLASE_FUEGO);		};
func void TD_ElegirAgua ()			{	TD_ElegirClase (TD_CLASE_AGUA);			};
func void TD_ElegirHielo ()			{	TD_ElegirClase (TD_CLASE_HIELO);		};
func void TD_ElegirNigromante ()	{	TD_ElegirClase (TD_CLASE_NIGROMANTE);	};

func void TD_Contratar (var int nivel)
{
	if (TD_Pagar (TD_PrecioContrato (TD_ClaseElegida, nivel)))
	{
		CreateInvItems (hero, TD_ContratoPaladin1 + (3 * (TD_ClaseElegida - 1)) + nivel - 1, 1);
		TD_Aviso ("Usa el contrato donde lo quieras");
	};
	TD_ElegirClase (TD_ClaseElegida);
};

func void TD_ContratarRecluta ()	{	TD_Contratar (1);	};
func void TD_ContratarVeterano ()	{	TD_Contratar (2);	};
func void TD_ContratarElite ()		{	TD_Contratar (3);	};

// ============================================================
//  HABLAR CON UNA TROPA: controlarla, mejorarla o curarla.
//  Las mismas opciones sirven para todas: antes de abrir el dialogo se ponen a nombre de la que habla.
// ============================================================
func int TD_Subible (var int nivel, var int edificio)
{
	return (nivel < 3) && (nivel <= edificio);
};

func int TD_PrecioNivel (var int clase, var int nivel)
{
	if (nivel == 1)
	{
		return TD_ConFaccion (clase, TD_PRECIO_NIVEL_2);
	};
	return TD_ConFaccion (clase, TD_PRECIO_NIVEL_3);
};

// Texto de la opcion: su precio, o lo que falta.
func string TD_TextoMejora (var string que, var int nivel, var int edificio, var string casa, var int mejora)
{
	if (nivel >= 3)
	{
		return ConcatStrings (que, " (ya al maximo)");
	};
	if (nivel > edificio) && (Npc_HasItems (hero, mejora) == 0)
	{
		que = ConcatStrings (que, " (hace falta ");
		que = ConcatStrings (que, casa);
		que = ConcatStrings (que, " nivel ");
		que = ConcatStrings (que, IntToString (nivel));
		return ConcatStrings (que, ")");
	};
	que = ConcatStrings (que, " a nivel ");
	que = ConcatStrings (que, IntToString (nivel + 1));
	if (Npc_HasItems (hero, mejora) > 0)
	{
		return ConcatStrings (que, " (gratis, con tu mejora)");
	};
	return TD_ConPrecio (que, TD_PrecioNivel (self.aivar[AIV_TD_Clase], nivel));
};

func void DIA_TD_Mejorar_Info ()
{
	Info_ClearChoices (DIA_TD_Mejorar);
	Info_AddChoice (DIA_TD_Mejorar, DIALOG_BACK, DIA_TD_Mejorar_Atras);
	Info_AddChoice (DIA_TD_Mejorar, TD_TextoMejora ("La tecnica", self.aivar[AIV_TD_Tecnica], TD_NivelGremio, "el gremio", TD_MejoraTecnica), DIA_TD_Mejorar_Tecnica);
	Info_AddChoice (DIA_TD_Mejorar, TD_TextoMejora ("La armadura", self.aivar[AIV_TD_Armadura], TD_NivelHerreria, "la herreria", TD_MejoraArmadura), DIA_TD_Mejorar_Armadura);
	var string arma;	arma = "El arma";
	if (self.aivar[AIV_TD_Clase] >= TD_CLASE_FUEGO)
	{
		arma = "El poder";		// no llevan arma: es lo que hacen sus hechizos
	};
	Info_AddChoice (DIA_TD_Mejorar, TD_TextoMejora (arma, self.aivar[AIV_TD_Arma], TD_NivelHerreria, "la herreria", TD_MejoraArma), DIA_TD_Mejorar_Arma);
};

func void DIA_TD_Mejorar_Atras ()
{
	Info_ClearChoices (DIA_TD_Mejorar);
};

// Sube 'cual' (1 arma, 2 armadura, 3 tecnica) de la tropa con la que se habla.
func void TD_MejorarTropa (var int cual, var int nivel, var int edificio)
{
	var int hecho;	hecho = FALSE;
	if (nivel < 3) && (Npc_HasItems (hero, TD_MejoraArma + cual - 1) > 0)
	{
		Npc_RemoveInvItems (hero, TD_MejoraArma + cual - 1, 1);		// la del botin, que no pide edificio
		hecho = TRUE;
	}
	else if (!TD_Subible (nivel, edificio))
	{
		TD_Aviso ("Todavia no se puede");
	}
	else
	{
		hecho = TD_Pagar (TD_PrecioNivel (self.aivar[AIV_TD_Clase], nivel));
	};
	if (hecho)
	{
		TD_VestirTropa (self, self.aivar[AIV_TD_Clase], self.aivar[AIV_TD_Arma] + (cual == 1), self.aivar[AIV_TD_Armadura] + (cual == 2), self.aivar[AIV_TD_Tecnica] + (cual == 3));
	};
	DIA_TD_Mejorar_Info ();
};

func void DIA_TD_Mejorar_Arma ()		{	TD_MejorarTropa (1, self.aivar[AIV_TD_Arma], TD_NivelHerreria);			};
func void DIA_TD_Mejorar_Armadura ()	{	TD_MejorarTropa (2, self.aivar[AIV_TD_Armadura], TD_NivelHerreria);		};
func void DIA_TD_Mejorar_Tecnica ()		{	TD_MejorarTropa (3, self.aivar[AIV_TD_Tecnica], TD_NivelGremio);		};

func int DIA_TD_Controlar_Si ()
{
	return (self.guild == GIL_PAL) && (TD_Controlando == FALSE);	// los de torre no
};

func void DIA_TD_Controlar_Info ()
{
	TD_TomarControl (self);		// cierra el dialogo ella sola
};

func int DIA_TD_CurarTropa_Si ()
{
	return self.attribute[ATR_HITPOINTS] < self.attribute[ATR_HITPOINTS_MAX];
};

func void DIA_TD_CurarTropa_Info ()
{
	if (TD_Pagar (TD_PRECIO_CURAR_TROPA))
	{
		self.attribute[ATR_HITPOINTS] = self.attribute[ATR_HITPOINTS_MAX];
	};
};

instance DIA_TD_Controlar (C_Info)
{
	nr			= 1;
	condition	= DIA_TD_Controlar_Si;
	information	= DIA_TD_Controlar_Info;
	permanent	= TRUE;
	description	= "Tomar el control";
};

instance DIA_TD_Mejorar (C_Info)
{
	nr			= 2;
	condition	= DIA_TD_Siempre;
	information	= DIA_TD_Mejorar_Info;
	permanent	= TRUE;
	description	= "Mejorar...";
};

instance DIA_TD_CurarTropa (C_Info)
{
	nr			= 3;
	condition	= DIA_TD_CurarTropa_Si;
	information	= DIA_TD_CurarTropa_Info;
	permanent	= TRUE;
	description	= TD_ConPrecio ("Curar", TD_PRECIO_CURAR_TROPA);
};

instance DIA_TD_AdiosTropa (C_Info)
{
	nr			= 999;
	condition	= DIA_TD_Siempre;
	information	= DIA_TD_Salir_Info;
	permanent	= TRUE;
	description	= DIALOG_ENDE;
};

// Al hablarle en su puesto (la activa ZS_TD_Aliado; peleando se toma el control sin dialogo).
func void TD_HablarTropa ()
{
	if (self.aivar[AIV_TD_Clase] == 0) || (Hlp_GetInstanceID (self) == Hlp_GetInstanceID (TD_Guardian))
	{
		return;		// arqueros, criaturas y el lider no tienen nada que decir
	};
	DIA_TD_Controlar.npc	= Hlp_GetInstanceID (self);
	DIA_TD_Mejorar.npc		= Hlp_GetInstanceID (self);
	DIA_TD_CurarTropa.npc	= Hlp_GetInstanceID (self);
	DIA_TD_AdiosTropa.npc	= Hlp_GetInstanceID (self);
	self.flags = NPC_FLAG_IMMORTAL;		// si muere hablando, el dialogo no se cierra nunca; TD_VentajaTropa se lo quita al volver a su puesto
	B_AssessTalk ();
};

// ============================================================
//  AL CARGAR PARTIDA el motor crea a cada uno con las variables a 0, y no guarda los nombres. Las tropas de camino se
//  arreglan solas (su clase es fija), pero las de torre no sabian de que clase eran. La llama INIT_TOWERDEFENSE.
// ============================================================
func void TD_CargarTirador (var int tirador, var string nombre)
{
	var C_Npc npc;	npc = Hlp_GetNpc (tirador);
	if (Hlp_IsValidNpc (npc))
	{
		if (npc.level >= 2)	{	nombre = ConcatStrings (nombre, "+");	};
		if (npc.level >= 3)	{	nombre = ConcatStrings (nombre, "+");	};
		npc.name = nombre;
	};
};

func void TD_CargarTorre (var int arquero, var int ballestero, var int mago)
{
	TD_CargarTirador (arquero, "Arquero");
	TD_CargarTirador (ballestero, "Ballestero");
	var C_Npc npc;	npc = Hlp_GetNpc (mago);
	if (Hlp_IsValidNpc (npc))
	{
		TD_Aspecto (npc, npc.aivar[AIV_TD_Clase], npc.aivar[AIV_TD_Armadura]);
		npc.aivar[AIV_TD_Aux2] = 0;		// TD_TickTropa le vuelve a poner el nombre
	};
};

func void TD_CargarTropas ()
{
	TD_CargarTorre (TD_Arquero1, TD_Ballestero1, TD_Mago1);
	TD_CargarTorre (TD_Arquero2, TD_Ballestero2, TD_Mago2);
	TD_CargarTorre (TD_Arquero3, TD_Ballestero3, TD_Mago3);
	TD_CargarTorre (TD_Arquero4, TD_Ballestero4, TD_Mago4);
	TD_CargarTorre (TD_Arquero5, TD_Ballestero5, TD_Mago5);
	TD_CargarTorre (TD_Arquero6, TD_Ballestero6, TD_Mago6);
	TD_CargarTorre (TD_Arquero7, TD_Ballestero7, TD_Mago7);
	TD_CargarTorre (TD_Arquero8, TD_Ballestero8, TD_Mago8);
	TD_CargarTorre (TD_Arquero9, TD_Ballestero9, TD_Mago9);
	TD_CargarTorre (TD_Arquero10, TD_Ballestero10, TD_Mago10);
	TD_CargarTorre (TD_Arquero11, TD_Ballestero11, TD_Mago11);
	TD_CargarTorre (TD_Arquero12, TD_Ballestero12, TD_Mago12);
};
