// ============================================================
//  TOWER DEFENSE: el lider que hay que proteger y la eleccion de faccion
//  Archivo sin tildes a proposito: el juego lee Windows-1252, no UTF-8.
// ============================================================
//  Todos tienen la misma vida, la misma armadura y el mismo dano por segundo; cambian el aspecto, lo que
//  hacen de lejos, la habilidad de su clase (TD_TickTropa) y lo que guardan para el final.

const int TD_TIRO_LIDER			= 350;	// dano de la ballesta o del arco mas destreza
const int TD_ARMADURA_LIDER		= 170;	// contra armas y flechas
const int TD_ARMADURA_MAGIA		= 100;	// contra fuego y magia
const int TD_DANO_BOMBA			= 800;	// la ultima de Greg
const int TD_VIDA_DEMONIO		= 2000;	const int TD_FUERZA_DEMONIO	= 250;

var string	TD_NombreLider;		// el juego no guarda los textos: al cargar lo repone TD_CargarLider
var int		TD_LiderUnaMano;	// lo que ha elegido el jugador para un lider guerrero
var int		TD_LiderArco;
var int		TD_LiderApurado;	// TRUE cuando ya ha gastado su ultimo recurso

// En un constructor la armadura solo se puede poner aqui, con el cuerpo.
func void TD_CaraLider (var C_Npc lider, var int ropa, var string nombre, var int voz, var string cabeza, var int cara, var int piel)
{
	TD_NombreLider	= nombre;
	lider.name		= nombre;
	lider.voice		= voz;
	B_SetNpcVisual (lider, MALE, cabeza, cara, piel, ropa);
};

// Cabeza, piel, gordura y voz de cada personaje original.
func void TD_AspectoLider (var C_Npc lider, var int ropa)
{
	if		(TD_Faccion == TD_CLASE_PALADIN)	{	TD_CaraLider (lider, ropa, "Lord Hagen", 4, "Hum_Head_Fighter", Face_N_Tough_Okyl, BodyTex_N);	Mdl_SetModelFatness (lider, 1.5);	}
	else if	(TD_Faccion == TD_CLASE_MERCENARIO)	{	TD_CaraLider (lider, ropa, "Lee", 4, "Hum_Head_Pony", Face_N_Lee, BodyTex_N);																}
	else if	(TD_Faccion == TD_CLASE_PIRATA)		{	TD_CaraLider (lider, ropa, "Greg", 1, "Hum_Head_Thief", Face_P_Greg, BodyTex_P);					Mdl_SetModelFatness (lider, 1);		}
	else if	(TD_Faccion == TD_CLASE_TEMPLARIO)	{	TD_CaraLider (lider, ropa, "Cor Angar", 4, "Hum_Head_Bald", Face_B_CorAngar, BodyTex_B);													}
	else if	(TD_Faccion == TD_CLASE_FUEGO)		{	TD_CaraLider (lider, ropa, "Pyrokar", 11, "Hum_Head_Bald", Face_N_ImportantOld, BodyTex_N);		Mdl_SetModelFatness (lider, 1);		}
	else if	(TD_Faccion == TD_CLASE_AGUA)		{	TD_CaraLider (lider, ropa, "Saturas", 14, "Hum_Head_Bald", Face_B_Saturas, BodyTex_B);													}
	else if	(TD_Faccion == TD_CLASE_HIELO)		{	TD_CaraLider (lider, ropa, "Vatras", 5, "Hum_Head_Psionic", Face_B_Saturas, BodyTex_B);													}	// el unico mago con nombre que lleva hechizos de hielo
	else										{	TD_CaraLider (lider, ropa, "Xardas", 14, "Hum_Head_Psionic", Face_N_Xardas, BodyTex_N);													};
};

func void TD_Proteger (var C_Npc npc, var int armas, var int magia)
{
	npc.protection[PROT_EDGE]	= armas;
	npc.protection[PROT_BLUNT]	= armas;
	npc.protection[PROT_POINT]	= armas;
	npc.protection[PROT_FIRE]	= magia;
	npc.protection[PROT_MAGIC]	= magia;
};

func int TD_ArmaLider ()
{
	if (TD_LiderUnaMano)
	{
		if (TD_Faccion == TD_CLASE_PALADIN)		{	return ItMw_1H_Blessed_03;		};
		if (TD_Faccion == TD_CLASE_MERCENARIO)	{	return ItMw_Orkschlaechter;		};
		if (TD_Faccion == TD_CLASE_PIRATA)		{	return ItMw_Addon_Betty;		};
		if (TD_Faccion == TD_CLASE_TEMPLARIO)	{	return ItMw_1H_Special_04;		};
	};
	if (TD_Faccion == TD_CLASE_PALADIN)			{	return ItMw_2H_Blessed_03;		};
	if (TD_Faccion == TD_CLASE_MERCENARIO)		{	return ItMw_Drachenschneide;	};
	if (TD_Faccion == TD_CLASE_PIRATA)			{	return ItMw_Krummschwert;		};
	return ItMw_2H_Special_04;		// Hermandad; los magos no llevan arma
};

// Las armas son las del juego: a una mano se pega mas veces y a dos mas fuerte, y cada clase tiene su golpe especial. Con
// esto, medido peleando con un orco, todos hacen mas o menos lo mismo, unos 150 de dano por segundo. Es el dano del arma mas
// la fuerza, y esta no puede bajar de la que pide el arma, o pelean a punetazos: la de Lee a dos manos pide 160.
func int TD_GolpeLider ()
{
	if (TD_LiderUnaMano)
	{
		if (TD_Faccion == TD_CLASE_PALADIN)		{	return 355;	};
		if (TD_Faccion == TD_CLASE_MERCENARIO)	{	return 300;	};
		if (TD_Faccion == TD_CLASE_PIRATA)		{	return 420;	};
		return 360;
	};
	if (TD_Faccion == TD_CLASE_PALADIN)			{	return 420;	};
	if (TD_Faccion == TD_CLASE_MERCENARIO)		{	return 350;	};
	if (TD_Faccion == TD_CLASE_PIRATA)			{	return 500;	};
	return 390;
};

// Y lo que hace cada impacto de un mago, que lanza mas despacio: va en su destreza (TD_PoderHechizo). Siempre menos de 1000,
// o tambien sumarian los hechizos de zona (TD_DanoPropio).
func int TD_HechizoLider ()
{
	if (TD_Faccion == TD_CLASE_FUEGO)			{	return 980;	};
	if (TD_Faccion == TD_CLASE_AGUA)			{	return 935;	};
	if (TD_Faccion == TD_CLASE_HIELO)			{	return 950;	};
	return 805;
};

func int TD_TiroLider ()
{
	if (TD_LiderArco)	{	return ItRw_Bow_H_04;	};
	return ItRw_Crossbow_H_02;
};

func int TD_ArmaduraLider ()
{
	if (TD_Faccion == TD_CLASE_PALADIN)			{	return ITAR_PAL_H;			};
	if (TD_Faccion == TD_CLASE_MERCENARIO)		{	return ITAR_SLD_H;			};
	if (TD_Faccion == TD_CLASE_PIRATA)			{	return ITAR_PIR_H_Addon;	};
	if (TD_Faccion == TD_CLASE_TEMPLARIO)		{	return ITAR_CorAngar;		};
	if (TD_Faccion == TD_CLASE_FUEGO)			{	return ITAR_KDF_H;			};
	if (TD_Faccion == TD_CLASE_NIGROMANTE)		{	return ITAR_XARDAS;			};
	return ITAR_KDW_H;
};

func void TD_VestirLider (var C_Npc lider)
{
	TD_Humano (lider, TD_VIDA_PALADIN, 60, 60, 100);
	TD_AspectoLider (lider, TD_ArmaduraLider ());
	lider.aivar[AIV_TD_Clase]		= TD_Faccion;
	lider.aivar[AIV_TD_Arma]		= 3;
	lider.aivar[AIV_TD_Armadura]	= 3;
	lider.aivar[AIV_TD_Tecnica]		= 3;
	if (TD_Faccion >= TD_CLASE_FUEGO)
	{
		Mdl_ApplyOverlayMds (lider, "Humans_Mage.mds");
		TD_DarRunas (lider, TD_Faccion, 3, 3);
		lider.attribute[ATR_DEXTERITY] = TD_HechizoLider ();
		lider.bodyStateInterruptableOverride = TRUE;		// como los buscadores: un golpe no le corta el hechizo
	}
	else
	{
		// La IA original dispara hasta que los tiene a 9 m y entonces saca el arma.
		Mdl_ApplyOverlayMds (lider, "Humans_Militia.mds");
		lider.attribute[ATR_STRENGTH]	= TD_GolpeLider () - TD_DanoArma (lider, TD_ArmaLider ());
		lider.attribute[ATR_DEXTERITY]	= TD_TIRO_LIDER - TD_DanoArma (lider, TD_TiroLider ());
		EquipItem (lider, TD_ArmaLider ());
		EquipItem (lider, TD_TiroLider ());
	};

	TD_Proteger (lider, TD_ARMADURA_LIDER, TD_ARMADURA_MAGIA);		// despues de la armadura, para que protejan todas igual
};

// ---------- Guardian: si cae, se acaba la partida ----------
instance TD_Guardian (Npc_Default)
{
	guild			= GIL_PAL;
	level			= 50;
	start_aistate	= ZS_TD_Aliado;

	// Al cargar partida el motor pasa por aqui antes de recuperar TD_Faccion, que aun vale 0. Despues
	// repone vida, equipo y demas, pero no el nombre, la voz ni la cabeza: ver TD_CargarLider.
	if (TD_Faccion > 0)	{	TD_VestirLider (self);	}
	else				{	TD_AspectoLider (self, NO_ARMOR);	};
};

// Desde INIT_TOWERDEFENSE, que corre al empezar (aun no hay lider) y despues de cargar.
func void TD_CargarLider ()
{
	var C_Npc lider;	lider = Hlp_GetNpc (TD_Guardian);
	if (Hlp_IsValidNpc (lider))
	{
		TD_AspectoLider (lider, NO_ARMOR);		// la suya ya la lleva puesta: otra se le quedaria en la bolsa
	};
};

// La mejora general de vida y fuerza. La destreza es lo que hacen sus disparos o sus hechizos.
func void TD_ReforzarLider ()
{
	var C_Npc lider;	lider = Hlp_GetNpc (TD_Guardian);
	lider.attribute[ATR_HITPOINTS_MAX]	= lider.attribute[ATR_HITPOINTS_MAX] + TD_MAS_VIDA_PALADIN;
	lider.attribute[ATR_HITPOINTS]		= lider.attribute[ATR_HITPOINTS] + TD_MAS_VIDA_PALADIN;
	lider.attribute[ATR_STRENGTH]		= lider.attribute[ATR_STRENGTH] + TD_MAS_FUERZA;
	lider.attribute[ATR_DEXTERITY]		= lider.attribute[ATR_DEXTERITY] + TD_MAS_FUERZA;
};

// ---------- Lo que hace cada uno, una sola vez, al bajar de un cuarto de su vida ----------
instance TD_Demonio (Mst_Default_Demon)
{
	name							= "Demonio de Xardas";
	guild							= GIL_SUMMONED_DEMON;
	attribute[ATR_HITPOINTS_MAX]	= TD_VIDA_DEMONIO;
	attribute[ATR_HITPOINTS]		= TD_VIDA_DEMONIO;
	attribute[ATR_STRENGTH]			= TD_FUERZA_DEMONIO;
	start_aistate					= ZS_TD_Aliado;

	B_SetVisuals_Demon ();
	Npc_SetToFistMode (self);
};

func void TD_Deshacer (var int esqueleto)
{
	if (TD_Vive (esqueleto))
	{
		var C_Npc npc;	npc = Hlp_GetNpc (esqueleto);
		npc.flags = 0;
		Npc_ChangeAttribute (npc, ATR_HITPOINTS, -npc.attribute[ATR_HITPOINTS_MAX]);
	};
};

func void TD_Bomba (var C_Npc lider)
{
	Npc_GetTarget (lider);
	if (Hlp_IsValidNpc (other))
	{
		Wld_PlayEffect ("spellFX_ChargeFireball_COLLIDE", other, other, 0, 0, 0, FALSE);
		B_MagicHurtNpc (lider, other, TD_DANO_BOMBA);
	};
};

func void TD_UltimoRecurso (var C_Npc lider)
{
	var string grito;
	TD_LiderApurado = TRUE;
	Npc_ChangeAttribute (lider, ATR_HITPOINTS, lider.attribute[ATR_HITPOINTS_MAX] / 4);

	if (TD_Faccion == TD_CLASE_PALADIN)
	{
		grito = ": Innos, protegeme!";
		Npc_ChangeAttribute (lider, ATR_HITPOINTS, lider.attribute[ATR_HITPOINTS_MAX] / 4);
		Wld_PlayEffect ("spellFX_PalHeal_ORIGIN", lider, lider, 0, 0, 0, FALSE);
	}
	else if (TD_Faccion == TD_CLASE_MERCENARIO)
	{
		grito = ": ahora vais a ver como pelea un general!";
		lider.attribute[ATR_STRENGTH] = lider.attribute[ATR_STRENGTH] + 150;
		Wld_PlayEffect ("spellFX_INCOVATION_RED", lider, lider, 0, 0, 0, FALSE);
	}
	else if (TD_Faccion == TD_CLASE_PIRATA)
	{
		grito = ": toda la polvora, muchachos!";
		TD_Bomba (lider);
	}
	else if (TD_Faccion == TD_CLASE_TEMPLARIO)
	{
		grito = ": el trance endurece mi piel!";
		TD_Proteger (lider, TD_ARMADURA_LIDER + 60, TD_ARMADURA_MAGIA);
		Wld_PlayEffect ("spellFX_INCOVATION_GREEN", lider, lider, 0, 0, 0, FALSE);
	}
	else if (TD_Faccion == TD_CLASE_NIGROMANTE)
	{
		grito = ": ven a mi, siervo de Beliar!";
		Wld_InsertNpc (TD_Demonio, lider.wp);
		Wld_PlayEffect ("spellFX_INCOVATION_RED", lider, lider, 0, 0, 0, FALSE);
	}
	else
	{
		// Los demas magos: hechizos mas fuertes hasta el final.
		grito = ": sentid todo mi poder!";
		lider.attribute[ATR_DEXTERITY] = lider.attribute[ATR_DEXTERITY] + 100;
		Wld_PlayEffect ("spellFX_INCOVATION_BLUE", lider, lider, 0, 0, 0, FALSE);
	};
	TD_Aviso (ConcatStrings (TD_NombreLider, grito));
};

// ============================================================
//  GUARDAESPALDAS: salen cuando el lider esta en apuros. Patrullan a su espalda y solo pelean con
//  los orcos que ya estan encima de el. Quien cae no vuelve: no tienen puesto (TD_QuitarSueltos).
// ============================================================
const int TD_GUARDIA_VIDA_1		= 3000;	// vida del lider a la que sale el primer grupo...
const int TD_GUARDIA_VIDA_2		= 1000;	// ...y el segundo
const int TD_GUARDIA_GRUPO		= 5;	// dos guerreros, dos magos y un tirador
const int TD_GUARDIA_GRUPOS_2	= 2;	// grupos que salen la segunda vez
const int TD_GUARDIA_PERICIA		= 35;	// golpes y tiros de cada cien que entran del todo: hacen un 40 % del dano de una tropa de nivel 3
const int TD_PERIMETRO			= 600;	// en cm, alrededor del lider

const int AIV_TD_Ronda			= 98;	// punto al que va un guardaespaldas

var int	TD_GuardiaAvisos;		// umbrales que ya han saltado
var int	TD_GuardiaPorSalir;
var int	TD_GuardiaSacados;		// los que ya han salido: 15 en toda la partida, los que hay en TD_Guardia1 a 15

const int TD_GUARDIA_TIRADOR	= 0;	// y 1 y 2, guerreros
const int TD_GUARDIA_MAGO_2		= 3;
const int TD_GUARDIA_MAGO_1		= 4;

func int TD_GuardiaPapel ()
{
	return (Hlp_GetInstanceID (self) - TD_Guardia1) % TD_GUARDIA_GRUPO;
};

func int TD_GuardiaEsGuerrero ()
{
	return (TD_GuardiaPapel () > TD_GUARDIA_TIRADOR) && (TD_GuardiaPapel () < TD_GUARDIA_MAGO_2);
};

// Los magos no tienen guerreros propios: a los de fuego los guardan paladines, a los de agua mercenarios,
// a Vatras la guarnicion de Khorinis y a Xardas los que sirvieron al Durmiente.
func int TD_GuardiaClase ()
{
	var int papel;	papel = TD_GuardiaPapel ();
	if (papel >= TD_GUARDIA_MAGO_2)
	{
		if (TD_Faccion != TD_CLASE_PALADIN) && (TD_Faccion != TD_CLASE_MERCENARIO)
		{
			return TD_CLASE_NIGROMANTE;
		};
		if (papel == TD_GUARDIA_MAGO_1)	{	return TD_CLASE_FUEGO;	};
		return TD_CLASE_AGUA;
	};
	if (TD_Faccion < TD_CLASE_FUEGO)			{	return TD_Faccion;				};
	if (TD_Faccion == TD_CLASE_AGUA)			{	return TD_CLASE_MERCENARIO;		};
	if (TD_Faccion == TD_CLASE_NIGROMANTE)		{	return TD_CLASE_TEMPLARIO;		};
	return TD_CLASE_PALADIN;
};

// El segundo mago de los que no llevan fuego y agua es un mago oscuro: la tunica de buscador es la de nivel 2.
func int TD_GuardiaArmadura ()
{
	if (TD_GuardiaPapel () == TD_GUARDIA_MAGO_2) && (TD_GuardiaClase () == TD_CLASE_NIGROMANTE)
	{
		return 2;
	};
	return 3;
};

func void TD_HacerGuardia ()
{
	self.guild			= GIL_PAL;
	self.level			= 20;
	self.start_aistate	= ZS_TD_Guardia;
	self.voice			= 4;
	self.name			= "";		// al cargar partida se queda asi, y TD_TickGuardia repone la cara
	if (TD_Faccion == 0)
	{
		B_SetNpcVisual (self, MALE, "Hum_Head_Fighter", Face_N_Normal05, BodyTex_N, NO_ARMOR);
		return;
	};

	var int clase;	clase = TD_GuardiaClase ();
	TD_VestirTropa (self, clase, 3, TD_GuardiaArmadura (), 3);
	TD_Proteger (self, TD_DEFENSA_3, TD_DEFENSA_3 / 3);
	self.attribute[ATR_HITPOINTS_MAX]	= self.attribute[ATR_HITPOINTS_MAX] + (TD_MAS_VIDA_ARMADURA * (3 - TD_GuardiaArmadura ()));
	self.attribute[ATR_HITPOINTS]		= self.attribute[ATR_HITPOINTS_MAX];
	// Visten y aguantan como los mejores, pero pegan bastante menos: quien defiende es el jugador. Los magos, con el
	// hechizo mas flojo y barato de su clase: seis lanzando los buenos no caben en pantalla (tope del motor).
	self.aivar[AIV_TD_Arma]					= 1;
	self.aivar[AIV_TD_Tecnica]				= 1;
	self.HitChance[NPC_TALENT_1H]			= TD_GUARDIA_PERICIA;
	self.HitChance[NPC_TALENT_2H]			= TD_GUARDIA_PERICIA;
	self.HitChance[NPC_TALENT_BOW]			= TD_GUARDIA_PERICIA;
	self.HitChance[NPC_TALENT_CROSSBOW]		= TD_GUARDIA_PERICIA;
	Npc_RemoveInvItems (self, ItRu_Firerain, 1);
	Npc_RemoveInvItems (self, ItRu_MassDeath, 1);
	if (TD_GuardiaPapel () == TD_GUARDIA_TIRADOR)
	{
		Npc_RemoveInvItems (self, TD_ArmaDe (clase, 3), 1);
		self.attribute[ATR_DEXTERITY] = TD_DANO_3 - TD_DanoArma (self, TD_TiroLider ());
		EquipItem (self, TD_TiroLider ());
	};
	self.name = "Guardaespaldas";
};

// Cada uno su instancia, por lo mismo que las tropas (TD_Clases.d). De cada cinco: un tirador, dos magos y dos guerreros.
instance TD_Guardia1 (Npc_Default)	{	TD_HacerGuardia ();	};
instance TD_Guardia2 (Npc_Default)	{	TD_HacerGuardia ();	};
instance TD_Guardia3 (Npc_Default)	{	TD_HacerGuardia ();	};
instance TD_Guardia4 (Npc_Default)	{	TD_HacerGuardia ();	};
instance TD_Guardia5 (Npc_Default)	{	TD_HacerGuardia ();	};
instance TD_Guardia6 (Npc_Default)	{	TD_HacerGuardia ();	};
instance TD_Guardia7 (Npc_Default)	{	TD_HacerGuardia ();	};
instance TD_Guardia8 (Npc_Default)	{	TD_HacerGuardia ();	};
instance TD_Guardia9 (Npc_Default)	{	TD_HacerGuardia ();	};
instance TD_Guardia10 (Npc_Default)	{	TD_HacerGuardia ();	};
instance TD_Guardia11 (Npc_Default)	{	TD_HacerGuardia ();	};
instance TD_Guardia12 (Npc_Default)	{	TD_HacerGuardia ();	};
instance TD_Guardia13 (Npc_Default)	{	TD_HacerGuardia ();	};
instance TD_Guardia14 (Npc_Default)	{	TD_HacerGuardia ();	};
instance TD_Guardia15 (Npc_Default)	{	TD_HacerGuardia ();	};


func void TD_TickGuardia ()
{
	if (Hlp_StrCmp (self.name, ""))
	{
		TD_Aspecto (self, TD_GuardiaClase (), TD_GuardiaArmadura ());
		TD_Proteger (self, TD_DEFENSA_3, TD_DEFENSA_3 / 3);		// el mago oscuro, como los demas
		self.aivar[AIV_TD_Aux2] = 0;
	};
	var int vida;	vida = self.aivar[AIV_TD_Aux2];
	TD_TickTropa ();
	if (self.aivar[AIV_TD_Aux2] != vida)
	{
		self.name = TD_NombreConVida (self, "Guardaespaldas");
	};
	self.aivar[AIV_TD_Carga] = -1;		// ni golpes especiales ni, al morir, relevo (TD_Enterrar)
};

func int TD_EnPerimetro (var C_Npc orco)
{
	var C_Npc lider;	lider = Hlp_GetNpc (TD_Guardian);
	return (orco.guild == GIL_ORC) && (Npc_IsDead (orco) == FALSE) && (Npc_GetDistToNpc (lider, orco) <= TD_PERIMETRO);
};

func void TD_GuardiaVer ()
{
	if (TD_EnPerimetro (other))
	{
		Npc_ClearAIQueue (self);
		B_ClearPerceptions (self);
		Npc_SetTarget (self, other);
		self.aivar[AIV_ATTACKREASON] = AR_GuildEnemy;
		AI_StartState (self, ZS_TD_PeleaGuardia, 0, "");
	};
};

func void TD_GuardiaVista ()
{
	self.senses						= SENSE_HEAR | SENSE_SEE | SENSE_SMELL;
	self.senses_range				= TD_PERIMETRO * 3;		// desde cualquier punto de su ronda
	self.aivar[AIV_FightDistCancel]	= TD_PERIMETRO * 3;
	self.aivar[AIV_MaxDistToWp]		= 0;
};

func void ZS_TD_Guardia ()
{
	B_ClearPerceptions (self);
	TD_GuardiaVista ();
	self.fight_tactic = FAI_NAILED;		// los magos y el tirador, desde donde esten
	if (TD_GuardiaEsGuerrero ())
	{
		self.fight_tactic = FAI_HUMAN_MASTER;
	};
	self.aivar[AIV_OriginalFightTactic] = self.fight_tactic;
	Npc_SetPercTime (self, 1);
	Npc_PercEnable (self, PERC_ASSESSENEMY, TD_GuardiaVer);
	Npc_PercEnable (self, PERC_ASSESSDAMAGE, TD_GuardiaVer);
	self.aivar[AIV_TD_Ronda] = 0;
	AI_SetWalkmode (self, NPC_WALK);
};

func string TD_PuntoGuardia (var int punto)
{
	return ConcatStrings ("TD_GUARDIA_0", IntToString (punto));
};

// La cola solo se vacia al acabar cada paseo; mientras, quien vigila es la percepcion (TD_GuardiaVer).
func int ZS_TD_Guardia_Loop ()
{
	TD_TickGuardia ();
	if (self.aivar[AIV_TD_Ronda] > 0) && (Npc_GetDistToWP (self, TD_PuntoGuardia (self.aivar[AIV_TD_Ronda])) > TD_LLEGADA)
	{
		// No ha podido ir: el punto de la red mas cercano era el de una torre, que no lleva a ninguna parte.
		AI_Teleport (self, TD_PuntoGuardia (self.aivar[AIV_TD_Ronda]));
	};
	// Los que disparan, a los lados: en los dos puntos de en medio el lider les tapa a los orcos.
	var int punto;	punto = Hlp_Random (4) + 1;
	if (TD_GuardiaEsGuerrero () == FALSE) && ((punto == 2) || (punto == 3))
	{
		punto = (punto * 3) - 5;	// 1 o 4
	};
	self.aivar[AIV_TD_Ronda] = punto;
	AI_GotoWP (self, TD_PuntoGuardia (punto));
	AI_AlignToWP (self);
	var float espera;	espera = IntToFloat (3 + Hlp_Random (6));
	AI_Wait (self, espera);
	return LOOP_CONTINUE;
};

func void ZS_TD_Guardia_End ()
{
};

func void ZS_TD_PeleaGuardia ()
{
	ZS_Attack ();
	B_ClearPerceptions (self);
	TD_GuardiaVista ();
};

func int ZS_TD_PeleaGuardia_Loop ()
{
	TD_TickGuardia ();
	Npc_GetTarget (self);
	if (Hlp_IsValidNpc (other))
	{
		if (TD_EnPerimetro (other))
		{
			return ZS_Attack_Loop ();
		};
	};
	// ponytail: solo mira al orco que pelea mas cerca del guardia; si ese esta fuera, vuelve a la ronda y lo ve la percepcion.
	Npc_PerceiveAll (self);
	if (Wld_DetectNpc (self, -1, ZS_TD_PeleaBestia, GIL_ORC))
	{
		if (TD_EnPerimetro (other))
		{
			Npc_SetTarget (self, other);
			return LOOP_CONTINUE;
		};
	};
	return LOOP_END;
};

func void ZS_TD_PeleaGuardia_End ()
{
	AI_RemoveWeapon (self);
};

// Uno por segundo: el motor no aguanta que nazcan varios a la vez.
func void TD_SacarGuardia ()
{
	TD_GuardiaPorSalir	= TD_GuardiaPorSalir - 1;
	TD_Sueltos			= TD_Sueltos | (1 << (TD_ESQUELETOS + TD_GuardiaSacados));
	Wld_InsertNpc (TD_Guardia1 + TD_GuardiaSacados, "TD_GUARDIA_01");
	TD_GuardiaSacados	= TD_GuardiaSacados + 1;
	self.wp = "";		// insertar deja al nuevo en 'self'; sin puesto no vuelve al morir
};

func void TD_TickGuardias (var C_Npc lider)
{
	if (TD_GuardiaAvisos == 0) && (lider.attribute[ATR_HITPOINTS] < TD_GUARDIA_VIDA_1)
	{
		TD_GuardiaAvisos	= 1;
		TD_GuardiaPorSalir	= TD_GuardiaPorSalir + TD_GUARDIA_GRUPO;
		TD_Aviso (ConcatStrings (TD_NombreLider, " llama a sus guardaespaldas"));
	};
	if (TD_GuardiaAvisos == 1) && (lider.attribute[ATR_HITPOINTS] < TD_GUARDIA_VIDA_2)
	{
		TD_GuardiaAvisos	= 2;
		TD_GuardiaPorSalir	= TD_GuardiaPorSalir + (TD_GUARDIA_GRUPO * TD_GUARDIA_GRUPOS_2);
		TD_Aviso (ConcatStrings ("Todos con ", TD_NombreLider));
	};
	if (TD_GuardiaPorSalir > 0)
	{
		TD_SacarGuardia ();
	};
};

func void TD_AvisoGrito ()
{
	var string texto;	texto = "Se acabo el grito de guerra";
	if (TD_GritoQueda > 0)
	{
		texto = ConcatStrings ("Tropas inmortales: ", IntToString (TD_GritoQueda));
	};
	PrintScreen (texto, -1, 25, FONT_Screen, 1);
};

// Cada segundo, desde el reloj de la partida.
func void TD_TickLider ()
{
	TD_Latido = TD_Latido + 1;
	if (TD_GritoQueda > 0)
	{
		TD_GritoQueda = TD_GritoQueda - 1;
		TD_AvisoGrito ();
	};
	var C_Npc lider;	lider = Hlp_GetNpc (TD_Guardian);
	if (C_NpcIsDown (lider))
	{
		return;
	};
	if (TD_LiderApurado == FALSE) && (lider.attribute[ATR_HITPOINTS] < lider.attribute[ATR_HITPOINTS_MAX] / 4)
	{
		TD_UltimoRecurso (lider);
	};
	if (TD_Preparando)
	{
		TD_Deshacer (TD_Esqueleto13);
		TD_Deshacer (TD_Esqueleto14);
	};
	if (TD_Faccion == TD_CLASE_HIELO) && ((TD_Latido % TD_VENTAJA_HIELO) == 0)
	{
		// El frio de Vatras: el orco mas cercano, quieto unos segundos.
		Npc_PerceiveAll (lider);
		if (Wld_DetectNpc (lider, -1, ZS_TD_PeleaBestia, GIL_ORC))
		{
			if (Npc_GetDistToNpc (lider, other) <= TD_VENTAJA_CERCA)
			{
				TD_Paralizar (other);
			};
		};
	};
	TD_TickGuardias (lider);		// lo ultimo: cambia 'self'
};

// ---------- Grito de guerra: se compra al maestro, una vez por oleada ----------
const int TD_PRECIO_GRITO	= 150;
const int TD_SEG_GRITO		= 10;
var int	TD_GritoOleada;		// la ultima en la que se ha usado

instance DIA_TD_Grito (C_Info)
{
	npc			= TD_Maestro;
	nr			= 5;
	condition	= DIA_TD_Grito_Si;
	information	= DIA_TD_Grito_Info;
	permanent	= TRUE;
	description	= TD_ConPrecio ("Grito de guerra: 10 s de tropas inmortales, una vez por oleada", TD_PRECIO_GRITO);
};

func int DIA_TD_Grito_Si ()
{
	return (TD_Preparando == FALSE) && (TD_Oleada > TD_GritoOleada);
};

func void DIA_TD_Grito_Info ()
{
	if (TD_Pagar (TD_PRECIO_GRITO))
	{
		TD_GritoOleada	= TD_Oleada;
		TD_GritoQueda		= TD_SEG_GRITO;
	};
	AI_StopProcessInfos (self);
};

// ============================================================
//  ELECCION: segundo paso del dialogo que abre la partida, despues de la dificultad.
//  Hasta que se elige, TD_Faccion vale 0, no hay lider y el reloj no anda.
// ============================================================
var int TD_FaccionPensada;	// mientras queden preguntas

func void TD_ElegirLider ()
{
	TD_Faccion = TD_FaccionPensada;
	Info_ClearChoices (DIA_TD_Dificultad);
	AI_StopProcessInfos (self);
	CreateInvItems (hero, TD_RunaViaje, 1);
	Wld_InsertNpc (TD_Guardian, "TD_GUARDIAN");		// lo ultimo: cambia 'self'
};

func void TD_LiderConBallesta ()	{	TD_LiderArco = FALSE;	TD_ElegirLider ();	};
func void TD_LiderConArco ()		{	TD_LiderArco = TRUE;	TD_ElegirLider ();	};

func void TD_PreguntarTiro (var int unaMano)
{
	TD_LiderUnaMano = unaMano;
	Info_ClearChoices (DIA_TD_Dificultad);
	Info_AddChoice (DIA_TD_Dificultad, "Arco", TD_LiderConArco);
	Info_AddChoice (DIA_TD_Dificultad, "Ballesta", TD_LiderConBallesta);
};
func void TD_LiderDosManos ()	{	TD_PreguntarTiro (FALSE);	};
func void TD_LiderUna ()		{	TD_PreguntarTiro (TRUE);	};

func void TD_ElegirFaccion (var int faccion)
{
	TD_FaccionPensada = faccion;
	if (faccion >= TD_CLASE_FUEGO)
	{
		TD_ElegirLider ();
		return;
	};
	Info_ClearChoices (DIA_TD_Dificultad);
	Info_AddChoice (DIA_TD_Dificultad, "Tu lider pelea con espada a dos manos", TD_LiderDosManos);
	Info_AddChoice (DIA_TD_Dificultad, "Tu lider pelea con espada a una mano", TD_LiderUna);
};

func void TD_LiderPaladin ()	{	TD_ElegirFaccion (TD_CLASE_PALADIN);		};
func void TD_LiderMercenario ()	{	TD_ElegirFaccion (TD_CLASE_MERCENARIO);	};
func void TD_LiderPirata ()		{	TD_ElegirFaccion (TD_CLASE_PIRATA);		};
func void TD_LiderTemplario ()	{	TD_ElegirFaccion (TD_CLASE_TEMPLARIO);	};
func void TD_LiderFuego ()		{	TD_ElegirFaccion (TD_CLASE_FUEGO);		};
func void TD_LiderAgua ()		{	TD_ElegirFaccion (TD_CLASE_AGUA);			};
func void TD_LiderHielo ()		{	TD_ElegirFaccion (TD_CLASE_HIELO);		};
func void TD_LiderNigromante ()	{	TD_ElegirFaccion (TD_CLASE_NIGROMANTE);	};

func void TD_AbrirFacciones ()
{
	Info_ClearChoices (DIA_TD_Dificultad);	// la ultima en anadirse sale arriba
	Info_AddChoice (DIA_TD_Dificultad, "Nigromantes (Xardas): de tus caidos se levantan esqueletos", TD_LiderNigromante);
	Info_AddChoice (DIA_TD_Dificultad, "Magos de hielo (Vatras): congela a los orcos que se le acercan", TD_LiderHielo);
	Info_AddChoice (DIA_TD_Dificultad, "Magos de agua (Saturas): tus tropas se curan poco a poco", TD_LiderAgua);
	Info_AddChoice (DIA_TD_Dificultad, "Magos de fuego (Pyrokar): tus torres de mago hacen mas dano", TD_LiderFuego);
	Info_AddChoice (DIA_TD_Dificultad, "Hermandad del pantano (Cor Angar): 1 de cada 4 caidos vuelve al momento", TD_LiderTemplario);
	Info_AddChoice (DIA_TD_Dificultad, "Piratas (Greg): tus luchadores dan a veces un golpe brutal", TD_LiderPirata);
	Info_AddChoice (DIA_TD_Dificultad, "Mercenarios (Lee): mas oro por cada orco muerto", TD_LiderMercenario);
	Info_AddChoice (DIA_TD_Dificultad, "Paladines (Lord Hagen): tus luchadores se curan mientras pelean", TD_LiderPaladin);
	PrintScreen ("Elige una de las 8 facciones: baja para verlas todas", -1, 26, FONT_ScreenSmall, 8);
};
