// ============================================================
//  TOWER DEFENSE: los orcos y la composicion de las oleadas
//  Archivo sin tildes a proposito: el juego lee Windows-1252, no UTF-8.
// ============================================================

const int TD_MAX_VIVOS			= 6;	// orcos a la vez en el mapa, contando todo
const int TD_ESPECIAL_VALE		= 4;	// un especial cuenta por estos guerreros: en vida, en oro y en tiempo hasta el siguiente
const int TD_JEFE_VALE			= 2;	// y los jefes de la 3 y de la 5, por estos especiales
const int TD_ENTRE_ENEMIGOS		= 2;	// segundos entre un guerrero y el siguiente; menos no: el motor no aguanta varios apareciendo a la vez
const int TD_ANTES_DEL_JEFE		= 15;	// segundos entre el penultimo y el jefe de la oleada: que llegue el ultimo
const int TD_VIDA_ORCO			= 100;
const int TD_VIDA_POR_OLEADA	= 170;
const int TD_VIDA_FINAL			= 25;	// por el cuadrado de la oleada: apenas se nota al principio, y al final compensa el oro del botin
const int TD_FUERZA_ORCO		= 110;	// minimo 105: menos no puede con el hacha en Facil
const int TD_FUERZA_POR_OLEADA	= 15;
const int TD_FUERZA_ESPECIAL	= 60;	// de mas; en la oleada 1 debe sumar 135 o mas, por la espada orca
const int TD_ORO_ORCO			= 8;
const int TD_ORO_ORCO_OLEADA	= 2;
const int TD_CORAZA				= 30;	// proteccion de mas del acorazado, y lo que le falta contra la magia
const int TD_FUERZA_JEFE_MENOR	= 10;	// de mas, sobre la de un especial, para los jefes de la 3 y de la 5
const int TD_PCT_JEFE_OLEADA	= 115;	// vida del ultimo de cada oleada, por ciento, si no es uno de los tres jefes...
const int TD_MAS_JEFE_OLEADA	= 20;	// ...y su fuerza de mas
const int TD_PCT_JEFE_MENOR	= 50;	// por ciento de la vida que les tocaria a los jefes de la 3 y de la 5: su duelo es sin torres
const int TD_VIDA_CAUDILLO		= 21000;
const int TD_FUERZA_CAUDILLO	= 340;
const int TD_ORO_CAUDILLO		= 200;

// ============================================================
//  ORCOS
// ============================================================

// Al recibir un golpe por el camino, tambien de las torres, que no lo paran.
func void TD_GolpeOrco ()
{
	TD_Enfurecer ();
	TD_FaseJefe ();
	TD_MostrarVida ();
	TD_VerEnemigo ();
};

func int TD_NoNegativo (var int n)
{
	if (n < 0)
	{
		return 0;	// para el motor, proteccion negativa es ser inmune
	};
	return n;
};

// 'fisica' y 'magica': proteccion de mas, o de menos, respecto a la normal.
func void TD_HacerOrco (var C_Npc slf, var int clase, var int vida, var int fuerza, var int oro, var int fisica, var int magica)
{
	var int proteccion;
	proteccion	= TD_PROTECCION_ORCO - (TD_MENOS_PROTECCION * TD_MejorasPunteria);
	vida		= (vida * TD_PctVida) / 100;
	oro			= (oro * TD_PctOro) / 100;
	slf.start_aistate					= ZS_TD_Orco;
	slf.attribute[ATR_HITPOINTS_MAX]	= vida;
	slf.attribute[ATR_HITPOINTS]		= vida;
	slf.attribute[ATR_STRENGTH]			= (fuerza * TD_PctFuerza) / 100;
	slf.name							= TD_NombreConVida (slf, TD_NombreOrco (clase));
	slf.aivar[AIV_TD_Clase]				= clase;
	if (clase > TD_ORCO_GUERRERO)
	{
		TD_Especiales			= TD_Especiales + 1;
		slf.aivar[AIV_TD_Arma]	= TD_Especiales;
	};
	slf.aivar[AIV_TD_Oro]				= oro;	// siempre mas de 0: al cobrarlo se descuenta de los vivos
	slf.protection[PROT_EDGE]			= 150 + fisica;
	slf.protection[PROT_BLUNT]			= 150 + fisica;
	slf.protection[PROT_POINT]			= TD_NoNegativo (proteccion + fisica);
	slf.protection[PROT_MAGIC]			= TD_NoNegativo (proteccion + magica);
};

func int TD_VidaOrco ()
{
	return TD_VIDA_ORCO + (TD_VIDA_POR_OLEADA * TD_Oleada) + (TD_VIDA_FINAL * TD_Oleada * TD_Oleada);
};

func void TD_HacerEspecial (var C_Npc slf, var int clase, var int fisica, var int magica)
{
	var int vale;	vale = TD_ESPECIAL_VALE;
	var int fuerza;	fuerza = TD_FUERZA_ORCO + (TD_FUERZA_POR_OLEADA * TD_Oleada) + TD_FUERZA_ESPECIAL;
	var int vida;	vida = TD_VidaOrco () * vale;
	if (clase > TD_ORCO_CAUDILLO)
	{
		vida	= (vida * TD_JEFE_VALE * TD_PCT_JEFE_MENOR) / 100;
		vale	= vale * TD_JEFE_VALE;
		fuerza	= fuerza + TD_FUERZA_JEFE_MENOR;
	};
	TD_HacerOrco (slf, clase, vida, fuerza,
		(TD_ORO_ORCO + (TD_ORO_ORCO_OLEADA * TD_Oleada)) * vale, fisica, magica);
};

// Guerreros y chamanes corrientes: uno propio para cada uno que pueda haber a la vez, contando los cuerpos por quitar,
// porque Wld_RemoveNpc quita al primero que encuentra de esa instancia, y podria ser uno vivo. Seguidos y en este orden:
// TD_SacarOrco y TD_QuitarCuerpos suman al primero.
const int TD_GUERREROS			= 10;
const int TD_BRUJOS				= 6;
var int	TD_Ranuras;		// un bit por cada uno: 1, esta en el mapa

func void TD_HacerGuerrero ()
{
	TD_HacerOrco (self, TD_ORCO_GUERRERO, TD_VidaOrco (), TD_FUERZA_ORCO + (TD_FUERZA_POR_OLEADA * TD_Oleada),
		TD_ORO_ORCO + (TD_ORO_ORCO_OLEADA * TD_Oleada), 0, 0);
	B_SetVisuals_OrcWarrior ();
	EquipItem (self, ItMw_2H_OrcAxe_03);
};

// Dispara desde lejos, y aguanta menos.
func void TD_HacerBrujo ()
{
	TD_HacerOrco (self, TD_ORCO_BRUJO, (TD_VidaOrco () * 3) / 4, TD_FUERZA_ORCO + (TD_FUERZA_POR_OLEADA * TD_Oleada),
		TD_ORO_ORCO + (TD_ORO_ORCO_OLEADA * TD_Oleada), 0, 0);
	B_SetVisuals_OrcShaman ();
};

instance TD_Orco1 (Mst_Default_OrcWarrior)	{	TD_HacerGuerrero ();	};
instance TD_Orco2 (Mst_Default_OrcWarrior)	{	TD_HacerGuerrero ();	};
instance TD_Orco3 (Mst_Default_OrcWarrior)	{	TD_HacerGuerrero ();	};
instance TD_Orco4 (Mst_Default_OrcWarrior)	{	TD_HacerGuerrero ();	};
instance TD_Orco5 (Mst_Default_OrcWarrior)	{	TD_HacerGuerrero ();	};
instance TD_Orco6 (Mst_Default_OrcWarrior)	{	TD_HacerGuerrero ();	};
instance TD_Orco7 (Mst_Default_OrcWarrior)	{	TD_HacerGuerrero ();	};
instance TD_Orco8 (Mst_Default_OrcWarrior)	{	TD_HacerGuerrero ();	};
instance TD_Orco9 (Mst_Default_OrcWarrior)	{	TD_HacerGuerrero ();	};
instance TD_Orco10 (Mst_Default_OrcWarrior)	{	TD_HacerGuerrero ();	};
instance TD_Brujo1 (Mst_Default_OrcShaman)	{	TD_HacerBrujo ();		};
instance TD_Brujo2 (Mst_Default_OrcShaman)	{	TD_HacerBrujo ();		};
instance TD_Brujo3 (Mst_Default_OrcShaman)	{	TD_HacerBrujo ();		};
instance TD_Brujo4 (Mst_Default_OrcShaman)	{	TD_HacerBrujo ();		};
instance TD_Brujo5 (Mst_Default_OrcShaman)	{	TD_HacerBrujo ();		};
instance TD_Brujo6 (Mst_Default_OrcShaman)	{	TD_HacerBrujo ();		};

func int TD_RanuraLibre (var int n, var int hasta)
{
	if (n >= hasta)							{	return -1;	};
	if ((TD_Ranuras & (1 << n)) == 0)		{	return n;	};
	return TD_RanuraLibre (n + 1, hasta);
};

// FALSE si no queda ninguno libre: se vuelve a intentar al segundo siguiente.
func int TD_SacarOrco (var int brujo, var string donde)
{
	var int n;	n = TD_RanuraLibre (brujo * TD_GUERREROS, TD_GUERREROS + (brujo * TD_BRUJOS));
	if (n < 0)
	{
		return FALSE;
	};
	TD_Ranuras = TD_Ranuras | (1 << n);
	Wld_InsertNpc (TD_Orco1 + n, donde);
	return TRUE;
};

// Los cuerpos de los corrientes, a los TD_SEG_CADAVER segundos. Los de los minijefes se quedan, que llevan mejoras.
func void TD_QuitarCuerpos (var int n)
{
	if (n >= TD_GUERREROS + TD_BRUJOS)
	{
		return;
	};
	if (TD_Ranuras & (1 << n))
	{
		var C_Npc orco;	orco = Hlp_GetNpc (TD_Orco1 + n);
		if (Hlp_IsValidNpc (orco))
		{
			if (Npc_IsDead (orco)) && (orco.aivar[AIV_TD_Oro] == 0) && (TD_Latido - orco.aivar[AIV_TD_Aux1] >= TD_SEG_CADAVER)	// a 0 cuando ha pasado por ZS_Dead
			{
				Wld_RemoveNpc (TD_Orco1 + n);
				TD_Ranuras = TD_Ranuras - (1 << n);
			};
		};
	};
	TD_QuitarCuerpos (n + 1);
};

instance TD_OrcoBerserker (Mst_Default_OrcElite)
{
	TD_HacerEspecial (self, TD_ORCO_BERSERKER, 0, 0);
	B_SetVisuals_OrcWarrior ();
	Mdl_SetModelScale (self, 1.2, 1.2, 1.2);
	EquipItem (self, ItMw_2H_OrcAxe_04);
};

instance TD_OrcoAcorazado (Mst_Default_OrcElite)
{
	TD_HacerEspecial (self, TD_ORCO_ACORAZADO, TD_CORAZA, -TD_CORAZA);
	B_SetVisuals_OrcElite ();
	Mdl_SetModelScale (self, 1.3, 1.15, 1.3);
	EquipItem (self, ItMw_2H_OrcSword_02);
};

instance TD_OrcoChaman (Mst_Default_OrcShaman)
{
	TD_HacerEspecial (self, TD_ORCO_CHAMAN, 0, 0);
	B_SetVisuals_OrcShaman ();
	Mdl_SetModelScale (self, 1.1, 1.1, 1.1);
};

instance TD_OrcoHielo (Mst_Default_OrcShaman)
{
	TD_HacerEspecial (self, TD_ORCO_HIELO, 0, 0);
	B_SetVisuals_UndeadOrcWarrior ();
	Mdl_SetModelScale (self, 1.1, 1.1, 1.1);
};

instance TD_OrcoGranChaman (Mst_Default_OrcShaman)
{
	TD_HacerEspecial (self, TD_ORCO_GRAN_CHAMAN, 0, 0);
	B_SetVisuals_OrcShaman ();
	Mdl_SetModelScale (self, 1.35, 1.35, 1.35);
};

instance TD_OrcoGeneral (Mst_Default_OrcElite)
{
	TD_HacerEspecial (self, TD_ORCO_GENERAL, 0, 0);
	Mdl_SetVisual (self, "Orc.mds");
	Mdl_SetVisualBody (self, "Orc_BodyElite", DEFAULT, DEFAULT, "Orc_HeadShaman", DEFAULT, DEFAULT, -1);
	Mdl_SetModelScale (self, 1.25, 1.25, 1.25);
	EquipItem (self, ItMw_Schlachtaxt);		// la del coronel orco del juego
};

instance TD_OrcoCaudillo (Mst_Default_OrcElite)
{
	level			= 60;
	TD_HacerOrco (self, TD_ORCO_CAUDILLO, TD_VIDA_CAUDILLO, TD_FUERZA_CAUDILLO, TD_ORO_CAUDILLO, 0, 0);
	B_SetVisuals_OrcElite ();
	Mdl_SetModelScale (self, 1.4, 1.4, 1.4);
	EquipItem (self, ItMw_2H_OrcSword_02);
};

// ============================================================
//  OLEADAS: valen 4 + 2 x numero de guerreros, y cada TD_ESPECIAL_VALE de ellos vienen fundidos en un
//  especial. Primero salen los guerreros sueltos y el ultimo es siempre el jefe de la oleada: uno de los tres
//  jefes, o un especial mas fuerte que los demas. Cuando llega hasta el lider, caen las torres (TD_TickDuelo).
//    1: 2 guerreros y 1 especial  5: 2 guerreros, 1 especial y el General
//    2: 4 guerreros y 1 especial  6: 4 especiales
//    3: 2 guerreros y Gran chaman 7: 2 guerreros y 4 especiales
//    4: 3 especiales              8: 3 especiales y el Caudillo
//  Desde la 2, uno de cada tres guerreros es un chaman corriente. Aparte van los refuerzos de los jefes (TD_FaseJefe).
// ============================================================
func int TD_HayJefe ()
{
	return (TD_Oleada == 3) || (TD_Oleada == 5) || (TD_Oleada == TD_OLEADAS);
};

func int TD_NumEspeciales ()
{
	var int n;
	if (TD_Oleada == TD_OLEADAS)
	{
		return 3;
	};
	n = (TD_Oleada + 2) / 2;
	if (n >= TD_Oleada) && (TD_Oleada > 1)
	{
		n = TD_Oleada - 1;
	};
	return n - (TD_JEFE_VALE * TD_HayJefe ());
};

// La oleada TD_Oleada va a empezar: cuantos van a salir.
func void TD_PrepararOrcos ()
{
	TD_PorSalir = TD_NumEspeciales () + TD_OrcosExtra + TD_HayJefe ();
	if (TD_Oleada < TD_OLEADAS)
	{
		TD_PorSalir = TD_PorSalir + 4 + (2 * TD_Oleada) - (TD_ESPECIAL_VALE * (TD_NumEspeciales () + (TD_JEFE_VALE * TD_HayJefe ())));
	};
};

func void TD_InvocarOrco ()
{
	TD_Espera = 1;
	if (TD_Vivos >= TD_MAX_VIVOS)
	{
		return;		// el reloj vuelve a llamar dentro de un segundo
	};

	var int turno;	turno = TD_PorSalir - TD_HayJefe ();	// cuenta atras: 1, el ultimo especial; 0, el jefe
	TD_Espera	= TD_ENTRE_ENEMIGOS * TD_ESPECIAL_VALE;
	if (turno == 0)
	{
		if		(TD_Oleada == 3)	{	Wld_InsertNpc (TD_OrcoGranChaman, "TD_INICIO");	TD_MusicaOrca = 2;	}
		else if	(TD_Oleada == 5)	{	Wld_InsertNpc (TD_OrcoGeneral, "TD_INICIO");	TD_MusicaOrca = 3;	}
		else						{	Wld_InsertNpc (TD_OrcoCaudillo, "TD_INICIO");	TD_MusicaOrca = 4;	};
	}
	else if (turno > TD_NumEspeciales () + TD_OrcosExtra)
	{
		TD_Espera	= 1;
		if (TD_SacarOrco ((TD_Oleada > 1) && (turno % 3 == 0), "TD_INICIO") == FALSE)
		{
			return;
		};
		TD_Espera	= TD_ENTRE_ENEMIGOS;
	}
	else
	{
		// Se turnan, y cada oleada empieza por otro.
		turno = (turno + TD_Oleada + 1) % 4;		// el de la primera, un berserker
		if		(turno == 3)	{	Wld_InsertNpc (TD_OrcoBerserker, "TD_INICIO");	}
		else if	(turno == 2)	{	Wld_InsertNpc (TD_OrcoHielo, "TD_INICIO");		}
		else if	(turno == 1)	{	Wld_InsertNpc (TD_OrcoAcorazado, "TD_INICIO");	}
		else					{	Wld_InsertNpc (TD_OrcoChaman, "TD_INICIO");		};
	};
	TD_Vivos	= TD_Vivos + 1;
	TD_PorSalir	= TD_PorSalir - 1;
	if (TD_PorSalir == 1)
	{
		TD_Espera = TD_ANTES_DEL_JEFE;
	};
	if (TD_PorSalir == 0)
	{
		TD_Jefe = Hlp_GetInstanceID (self);		// insertar deja al nuevo en 'self'
		if (TD_HayJefe () == FALSE)
		{
			self.attribute[ATR_HITPOINTS_MAX]	= (self.attribute[ATR_HITPOINTS_MAX] * TD_PCT_JEFE_OLEADA) / 100;
			self.attribute[ATR_HITPOINTS]		= self.attribute[ATR_HITPOINTS_MAX];
			self.attribute[ATR_STRENGTH]		= self.attribute[ATR_STRENGTH] + TD_MAS_JEFE_OLEADA;
			self.name							= TD_NombreConVida (self, TD_NombreOrco (self.aivar[AIV_TD_Clase]));
		};
	};
};

// Uno de los que ha llamado el jefe de la oleada: a su lado, o en la cueva si ya ha caido.
func void TD_InvocarRefuerzo ()
{
	TD_Espera = 1;
	if (TD_Vivos >= TD_MAX_VIVOS)
	{
		return;
	};
	var C_Npc jefe;		jefe = Hlp_GetNpc (TD_OrcoCaudillo);
	if (TD_Oleada == 3)	{	jefe = Hlp_GetNpc (TD_OrcoGranChaman);	};
	if (TD_Oleada == 5)	{	jefe = Hlp_GetNpc (TD_OrcoGeneral);		};
	var string donde;	donde = "TD_INICIO";
	if (Hlp_IsValidNpc (jefe))
	{
		if (Npc_IsDead (jefe) == FALSE)	{	donde = Npc_GetNearestWP (jefe);	};
	};
	if (TD_SacarOrco (TD_Refuerzos % 3 == 0, donde) == FALSE)
	{
		return;
	};
	TD_Espera		= TD_ENTRE_ENEMIGOS;
	TD_Vivos		= TD_Vivos + 1;
	TD_Refuerzos	= TD_Refuerzos - 1;
};

// ============================================================
//  LOS CUERPOS DE LOS NUESTROS: se quitan a los pocos segundos, y entonces sale su relevo (ZS_TD_Relevo). De uno en uno por
//  segundo, que el motor no aguanta que nazcan varios a la vez.
// ============================================================
var int	TD_QuedanCaidos;

func int TD_HayCuerpo (var int instancia, var int segundos)
{
	if (TD_Existe (instancia) == FALSE)
	{
		return FALSE;
	};
	var C_Npc npc;	npc = Hlp_GetNpc (instancia);
	if (Npc_IsDead (npc) == FALSE)
	{
		return FALSE;
	};
	TD_QuedanCaidos = TRUE;
	return TD_Latido - npc.aivar[AIV_TD_Latido] >= segundos;
};

// TRUE si ha cambiado un cuerpo por su relevo, que queda en 'self'.
func int TD_Reponer (var int instancia, var string edificio, var int segundos)
{
	if (TD_HayCuerpo (instancia, segundos) == FALSE)
	{
		return FALSE;
	};
	var C_Npc npc;		npc		= Hlp_GetNpc (instancia);
	var int nivel;		nivel	= npc.level;
	var string puesto;	puesto	= npc.wp;
	TD_ClaseNueva		= npc.aivar[AIV_TD_Clase];
	TD_ArmaNueva		= npc.aivar[AIV_TD_Arma];
	TD_ArmaduraNueva	= npc.aivar[AIV_TD_Armadura];
	TD_TecnicaNueva		= npc.aivar[AIV_TD_Tecnica];
	if (npc.guild == GIL_MIL)
	{
		TD_QuitarTiro (npc);
	};
	Wld_RemoveNpc (instancia);

	TD_EsRelevo = TRUE;
	if (segundos == TD_SEG_CAIDO)
	{
		TD_EsRelevo = TD_VentajaVuelve () == FALSE;		// alguno de la Hermandad no espera: sale ya, con media vida
	};
	if (TD_EsRelevo)
	{
		edificio = "TD_LIMBO";
	};
	TD_Enviar (instancia, edificio, puesto);
	if (TD_EsRelevo == FALSE)
	{
		self.attribute[ATR_HITPOINTS] = self.attribute[ATR_HITPOINTS_MAX] / 2;
	};
	TD_EsRelevo = FALSE;
	if (self.guild == GIL_MIL) && (nivel > 1)
	{
		self.level = nivel;
		if (Hlp_StrCmp (self.name, "Ballestero"))
		{
			TD_ArmarTirador (self, TRUE, nivel);
			TD_CargarTirador (instancia, "Ballestero");
		}
		else
		{
			TD_ArmarTirador (self, FALSE, nivel);
			TD_CargarTirador (instancia, "Arquero");
		};
	};
	return TRUE;
};

func int TD_ReponerUno (var int primera, var int cuantos, var string edificio, var int segundos)
{
	if (cuantos <= 0)									{	return FALSE;	};
	if (TD_Reponer (primera, edificio, segundos))		{	return TRUE;	};
	return TD_ReponerUno (primera + 1, cuantos - 1, edificio, segundos);
};

// Esqueletos y guardaespaldas: no vuelven.
func void TD_QuitarSueltos (var int n)
{
	if (n >= TD_ESQUELETOS + TD_GuardiaSacados)
	{
		return;
	};
	if (TD_Sueltos & (1 << n))
	{
		var int quien;	quien = TD_Esqueleto1 + n;
		if (n >= TD_ESQUELETOS)
		{
			quien = TD_Guardia1 + n - TD_ESQUELETOS;
		};
		if (TD_HayCuerpo (quien, TD_SEG_CAIDO))
		{
			Wld_RemoveNpc (quien);
			TD_Sueltos = TD_Sueltos - (1 << n);
		};
	};
	TD_QuitarSueltos (n + 1);
};

// Cada segundo, desde el reloj de la partida.
func void TD_QuitarCaidos ()
{
	if (TD_HayCaidos == FALSE)
	{
		return;
	};
	TD_QuedanCaidos = FALSE;
	TD_QuitarSueltos (0);
	var C_Npc yo;	yo = Hlp_GetNpc (self);
	if (TD_ReponerUno (TD_Paladin1, 4 * TD_POR_TIPO, "TD_CUARTEL", TD_SEG_CAIDO))
	|| (TD_ReponerUno (TD_Huargo1, 2 * TD_POR_TIPO, "TD_CORRAL", TD_SEG_CAIDO))
	|| (TD_ReponerUno (TD_Arquero1, 12, "TD_CUARTEL", TD_SEG_TORRE))
	|| (TD_ReponerUno (TD_Ballestero1, 12, "TD_CUARTEL", TD_SEG_TORRE))
	|| (TD_ReponerUno (TD_Mago1, 12, "TD_CASA_MAGOS", TD_SEG_TORRE))
	{
		self = Hlp_GetNpc (yo);
	};
	TD_HayCaidos = TD_QuedanCaidos;
};

// ============================================================
//  EL DUELO: cuando el jefe de la oleada llega hasta el lider y pelea con el, mueren todos los de las torres. Vuelven, como
//  los demas caidos, al acabar la oleada. No sueltan nada (TD_Enterrar).
// ============================================================
func void TD_MatarTorres (var int primera, var int cuantas)
{
	if (cuantas <= 0)
	{
		return;
	};
	if (TD_Existe (primera))
	{
		var C_Npc npc;	npc = Hlp_GetNpc (primera);
		// ponytail: el mago que este hablando con el jugador se libra; matarlo dejaria el dialogo a medias
		if (Npc_IsDead (npc) == FALSE) && (npc.aivar[AIV_INVINCIBLE] == FALSE)
		{
			npc.flags = 0;		// el grito de guerra no los salva
			Npc_ChangeAttribute (npc, ATR_HITPOINTS, -npc.attribute[ATR_HITPOINTS_MAX]);
		};
	};
	TD_MatarTorres (primera + 1, cuantas - 1);
};

func void TD_TickDuelo ()
{
	if (TD_Duelo) || (TD_Jefe == 0) || (TD_Terminado)
	{
		return;
	};
	if (TD_Vive (TD_Jefe) == FALSE)
	{
		return;
	};
	var C_Npc jefe;		jefe	= Hlp_GetNpc (TD_Jefe);
	var C_Npc lider;	lider	= Hlp_GetNpc (TD_Guardian);
	if (Npc_GetDistToNpc (jefe, lider) > TD_PERIMETRO) || (Npc_IsInState (jefe, ZS_TD_PeleaBestia) == FALSE)
	{
		return;
	};
	var int hay;		hay		= Npc_GetTarget (jefe);
	if (Hlp_IsValidNpc (other) == FALSE)
	{
		return;
	};
	if (Hlp_GetInstanceID (other) != Hlp_GetInstanceID (lider))
	{
		return;		// aun le queda alguien por delante
	};
	TD_Duelo = TRUE;
	TD_Aviso ("Duelo de jefes: caen las torres");
	Snd_Play ("ORC_Angry");
	Wld_PlayEffect ("FX_EarthQuake", jefe, jefe, 0, 0, 0, FALSE);
	TD_MatarTorres (TD_Arquero1, 12);
	TD_MatarTorres (TD_Ballestero1, 12);
	TD_MatarTorres (TD_Mago1, 12);
};
