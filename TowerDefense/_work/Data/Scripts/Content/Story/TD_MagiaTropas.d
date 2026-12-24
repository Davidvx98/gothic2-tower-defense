// ============================================================
//  TOWER DEFENSE: hechizos y habilidades de las tropas (se compila antes que B_SelectSpell.d)
//  Archivo sin tildes a proposito: el juego lee Windows-1252, no UTF-8.
// ============================================================
//  El motor se para si hay mas de 2048 poligonos transparentes en un cuadro, asi que nada de tormentas, piroquinesis,
//  geiser, olas de hielo ni robar energia: gastan entre 400 y 4000.

// Dano total de cada impacto de un mago, por su nivel de poder: el hechizo del juego y lo que falte hasta esto.
const int TD_HECHIZO_1	= 125;	const int TD_HECHIZO_2	= 165;	const int TD_HECHIZO_3	= 215;
const int TD_CADA_ESPECIAL		= 5;	// menos el nivel de tecnica: cada cuantos impactos o golpes hay uno especial
const int TD_GOLPE_ESPECIAL		= 40;	// por nivel de tecnica: lo que suma el de un guerrero
const int TD_QUEMADURA			= 50;	// por nivel de tecnica: fuego y agua
const int TD_ROBO_ENERGIA		= 50;	// por nivel de tecnica
const int TD_ENTRE_ZONAS		= 25;	// segundos entre dos hechizos de zona, contando a todos los magos
const int TD_DURA_ZONA			= 8;	// segundos de inmunidad desde que se lanza
const int TD_CADA_SEGUNDO		= 3;	// hechizos normales entre dos del segundo, que hace la mitad mas de dano
const int TD_ENTRE_SEGUNDOS		= 3;	// segundos entre dos de esos, contando a todos los magos
const int TD_VECINO				= 600;	// en cm; hasta donde salta un efecto especial
const int TD_CURA_TROPA			= 150;	// por nivel de tecnica
const int TD_FURIA				= 40;	// fuerza de mas, por nivel de tecnica
const int TD_VIDA_ESQUELETO		= 500;	const int TD_FUERZA_ESQUELETO	= 170;
const int TD_PARALIZADO			= 4;	// segundos; los orcos especiales, la mitad
const int TD_SIN_PARALIZAR		= 12;	// lo que tarda un orco en poder ser paralizado otra vez

func int TD_PorNivel (var int nivel, var int uno, var int dos, var int tres)
{
	if (nivel <= 1)	{	return uno;	};
	if (nivel == 2)	{	return dos;	};
	return tres;
};

func string TD_NombreClase (var int clase)
{
	if (clase == TD_CLASE_PALADIN)		{	return "Paladin";			};
	if (clase == TD_CLASE_MERCENARIO)	{	return "Mercenario";		};
	if (clase == TD_CLASE_PIRATA)		{	return "Pirata";			};
	if (clase == TD_CLASE_TEMPLARIO)	{	return "Templario";			};
	if (clase == TD_CLASE_FUEGO)		{	return "Mago de fuego";		};
	if (clase == TD_CLASE_AGUA)			{	return "Mago de agua";		};
	if (clase == TD_CLASE_HIELO)		{	return "Mago de hielo";		};
	return "Nigromante";
};

// "Mago de fuego 2-1-3": niveles de arma, armadura y tecnica.
func string TD_NombreNiveles (var C_Npc slf)
{
	var string t;	t = ConcatStrings (TD_NombreClase (slf.aivar[AIV_TD_Clase]), " ");
	t = ConcatStrings (t, IntToString (slf.aivar[AIV_TD_Arma]));		t = ConcatStrings (t, "-");
	t = ConcatStrings (t, IntToString (slf.aivar[AIV_TD_Armadura]));	t = ConcatStrings (t, "-");
	return ConcatStrings (t, IntToString (slf.aivar[AIV_TD_Tecnica]));
};

// ============================================================
//  HECHIZOS DE ZONA: el motor hiere con ellos a todo el que pilla, sin preguntar a C_CanNpcCollideWithSpell. Mientras
//  dura uno de los nuestros, los nuestros son inmunes a la magia (para el motor, proteccion -1).
// ============================================================
// Los relojes son contadores del motor (Npc_SetRefuseTalk) de personajes que no los usan para nada: el del chaman
// invocador, lo que queda de inmunidad; el del maestro de obras, lo que falta para el siguiente hechizo de zona.

// En cada vuelta de cada uno de los nuestros; al jugador que controla a una tropa se la hace TD_Control.d.
func void TD_ProtegerDeZona (var C_Npc npc)
{
	var C_Npc reloj;	reloj = Hlp_GetNpc (TD_Chaman);
	var int zona;		zona = Npc_RefuseTalk (reloj);
	if (zona) && (npc.protection[PROT_MAGIC] != -1)
	{
		npc.aivar[AIV_TD_Oro]		= npc.protection[PROT_MAGIC];
		npc.protection[PROT_MAGIC]	= -1;
	}
	else if (zona == FALSE) && (npc.protection[PROT_MAGIC] == -1)
	{
		npc.protection[PROT_MAGIC]	= npc.aivar[AIV_TD_Oro];
	};
};

// ============================================================
//  QUE LANZA CADA UNO
// ============================================================
// Lo prepara si lleva su runa: las runas son lo que cada tropa sabe hacer (TD_DarRunas).
func int TD_Lanzar (var C_Npc slf, var int runa, var int hechizo, var int mana)
{
	if (Npc_HasItems (slf, runa) == 0)
	{
		return FALSE;
	};
	B_ReadySpell (slf, hechizo, mana);
	return TRUE;
};

// Solo magia: ningun mago lleva arma, y las runas de los normales las tienen todos.
func int TD_LanzarNormal (var C_Npc slf, var int clase)
{
	if (clase == TD_CLASE_FUEGO)	{	return TD_Lanzar (slf, ItRu_InstantFireball, SPL_InstantFireball, SPL_Cost_InstantFireball);	};
	if (clase == TD_CLASE_AGUA)		{	return TD_Lanzar (slf, ItRu_Waterfist, SPL_Waterfist, SPL_Cost_Waterfist);						};
	if (clase == TD_CLASE_HIELO)	{	return TD_Lanzar (slf, ItRu_Icebolt, SPL_Icebolt, SPL_Cost_Icebolt);							};
	return TD_Lanzar (slf, ItRu_Deathbolt, SPL_Deathbolt, SPL_Cost_Deathbolt);
};

// El segundo hechizo, desde el nivel 2 de tecnica.
func int TD_LanzarSegundo (var C_Npc slf, var int clase)
{
	if (clase == TD_CLASE_FUEGO)	{	return TD_Lanzar (slf, ItRu_ChargeFireball, SPL_ChargeFireball, STEP_ChargeFireball);			};
	if (clase == TD_CLASE_AGUA)		{	return TD_Lanzar (slf, ItRu_LightningFlash, SPL_LightningFlash, SPL_Cost_LightningFlash);		};
	if (clase == TD_CLASE_HIELO)	{	return TD_Lanzar (slf, ItRu_Icelance, SPL_Icelance, SPL_Cost_Icelance);							};
	return TD_Lanzar (slf, ItRu_BeliarsRage, SPL_Energyball, SPL_Cost_Energyball);
};

const int TD_TURNO_ZONA		= 10;	// valores de AIV_TD_Aux1 de un mago: ha cogido el turno...
const int TD_LANZA_ZONA		= 11;	// ...y ya puede lanzarlo

func int TD_LanzarZona (var C_Npc slf)
{
	if (TD_Lanzar (slf, ItRu_Firerain, SPL_Firerain, SPL_Cost_Firerain))
	{
		return TRUE;
	};
	return TD_Lanzar (slf, ItRu_MassDeath, SPL_MassDeath, SPL_Cost_MassDeath);
};

// TRUE si toca hechizo de zona. Tras coger el turno lanza antes otro normal, para que a todos les de tiempo a protegerse.
func int TD_TocaZona (var C_Npc slf, var int lanzados)
{
	var C_Npc proteccion;	proteccion	= Hlp_GetNpc (TD_Chaman);
	var C_Npc siguiente;	siguiente	= Hlp_GetNpc (TD_Maestro);
	if (slf.aivar[AIV_TD_Aux1] < TD_TURNO_ZONA)
	{
		if ((Npc_HasItems (slf, ItRu_Firerain) == 0) && (Npc_HasItems (slf, ItRu_MassDeath) == 0)) || (Npc_RefuseTalk (siguiente))
		{
			return FALSE;
		};
		Npc_SetRefuseTalk (siguiente, TD_ENTRE_ZONAS);
		slf.aivar[AIV_TD_Aux1] = TD_TURNO_ZONA;
		lanzados = 0;
	};
	if (slf.aivar[AIV_TD_Aux1] == TD_LANZA_ZONA) && (Npc_RefuseTalk (proteccion) == FALSE)
	{
		slf.aivar[AIV_TD_Aux1] = TD_TURNO_ZONA;		// la pelea se corto a medias y la proteccion ha caducado
		lanzados = 0;
	};
	Npc_SetRefuseTalk (proteccion, TD_DURA_ZONA);
	if (lanzados > 0)
	{
		if (slf.aivar[AIV_TD_Aux1] == TD_LANZA_ZONA)
		{
			slf.aivar[AIV_TD_Aux1] = 0;
			return FALSE;
		};
		slf.aivar[AIV_TD_Aux1] = TD_LANZA_ZONA;
	};
	return slf.aivar[AIV_TD_Aux1] == TD_LANZA_ZONA;
};

// La llama B_SelectSpell: TRUE si ha preparado un hechizo, FALSE para que use el arma (los guerreros, siempre).
func int TD_HechizoTropa (var C_Npc slf, var C_Npc oth)
{
	var int clase;	clase = slf.aivar[AIV_TD_Clase];
	if (clase < TD_CLASE_FUEGO)
	{
		return FALSE;
	};
	var int lanzados;	lanzados = slf.aivar[AIV_SelectSpell];	// el juego suma uno por cada hechizo lanzado
	slf.aivar[AIV_SelectSpell] = 0;

	if (TD_TocaZona (slf, lanzados))
	{
		return TD_LanzarZona (slf);
	};
	if (slf.aivar[AIV_TD_Aux1] >= TD_TURNO_ZONA)
	{
		return TD_LanzarNormal (slf, clase);
	};
	// Si no, AIV_TD_Aux1 cuenta los normales hasta TD_CADA_SEGUNDO; con uno mas, le toca el segundo hechizo. Como son
	// los que mas transparentes gastan (hasta 700), van de uno en uno entre todos: el reloj es el del jugador.
	if (slf.aivar[AIV_TD_Aux1] > TD_CADA_SEGUNDO)
	{
		if (lanzados == 0)
		{
			return TD_LanzarSegundo (slf, clase);
		};
		slf.aivar[AIV_TD_Aux1] = 0;
	}
	else if (slf.aivar[AIV_TD_Aux1] < TD_CADA_SEGUNDO)
	{
		slf.aivar[AIV_TD_Aux1] = slf.aivar[AIV_TD_Aux1] + (lanzados > 0);
	}
	else if (slf.aivar[AIV_TD_Tecnica] >= 2) && (Npc_RefuseTalk (hero) == FALSE)
	{
		Npc_SetRefuseTalk (hero, TD_ENTRE_SEGUNDOS);
		slf.aivar[AIV_TD_Aux1] = TD_CADA_SEGUNDO + 1;
		return TD_LanzarSegundo (slf, clase);
	};
	return TD_LanzarNormal (slf, clase);
};

// ============================================================
//  PARALIZADO, por hielo o por magia del Durmiente: el estado original dura 19 s, y la percepcion que lo activa
//  esta apagada en los orcos.
// ============================================================
func void ZS_TD_Paralizado ()
{
	AI_PlayAniBS (self, "T_STAND_2_FREEZE_VICTIM", BS_UNCONSCIOUS);
};

func int ZS_TD_Paralizado_Loop ()
{
	if (Npc_GetStateTime (self) >= TD_PARALIZADO) || ((self.aivar[AIV_TD_Clase] > TD_ORCO_GUERRERO) && (Npc_GetStateTime (self) >= TD_PARALIZADO / 2))
	{
		AI_StandUp (self);
		return LOOP_END;
	};
	return LOOP_CONTINUE;
};

func void ZS_TD_Paralizado_End ()
{
};

func void TD_Paralizar (var C_Npc orco)
{
	if (Npc_IsDead (orco)) || (Npc_RefuseTalk (orco))
	{
		return;
	};
	Npc_SetRefuseTalk (orco, TD_SIN_PARALIZAR);
	Npc_ClearAIQueue (orco);
	B_ClearPerceptions (orco);
	AI_StartState (orco, ZS_TD_Paralizado, 0, "");
};

// ============================================================
//  EN SU PUESTO Y PELEANDO: una vez por vuelta del bucle, con el aliado en 'self'.
// ============================================================
// Npc_SetRefuseTalk es un contador del motor, en segundos y propio de cada NPC: aqui separa una habilidad de la siguiente.
func void TD_TickTropa ()
{
	var int clase;		clase	= self.aivar[AIV_TD_Clase];
	var int tecnica;	tecnica	= self.aivar[AIV_TD_Tecnica];
	TD_VentajaTropa ();		// la de la faccion principal (TD_Ventajas.d)

	// Entre oleadas, los nuestros se reponen; el lider no.
	if (TD_Preparando) && (self.attribute[ATR_HITPOINTS] > 0) && (Hlp_GetInstanceID (self) != Hlp_GetInstanceID (TD_Guardian))
	{
		self.attribute[ATR_HITPOINTS] = self.attribute[ATR_HITPOINTS_MAX];
	};
	TD_ProtegerDeZona (self);
	if (clase == 0)
	{
		return;		// arqueros y criaturas
	};

	// El lider (TD_Lider.d) hace lo mismo que su clase, pero tiene su nombre.
	if (Hlp_GetInstanceID (self) != Hlp_GetInstanceID (TD_Guardian))
	&& ((self.aivar[AIV_TD_Aux2] != self.attribute[ATR_HITPOINTS]) || (Hlp_StrCmp (self.name, TD_NombreClase (clase))))
	{
		self.aivar[AIV_TD_Aux2] = self.attribute[ATR_HITPOINTS];
		self.name = TD_NombreConVida (self, TD_NombreNiveles (self));
	};
	self.attribute[ATR_MANA] = self.attribute[ATR_MANA_MAX];

	if (Npc_RefuseTalk (self))
	{
		return;
	};

	if (clase == TD_CLASE_MERCENARIO) && (self.aivar[AIV_TD_Aux1] > 0)
	{
		self.attribute[ATR_STRENGTH] = self.attribute[ATR_STRENGTH] - self.aivar[AIV_TD_Aux1];
		self.aivar[AIV_TD_Aux1] = 0;
		Npc_SetRefuseTalk (self, 12);
		return;
	};

	if ((clase == TD_CLASE_PALADIN) || ((clase >= TD_CLASE_FUEGO) && (clase != TD_CLASE_NIGROMANTE)))
	&& (self.attribute[ATR_HITPOINTS] < self.attribute[ATR_HITPOINTS_MAX] / 2) && (self.attribute[ATR_HITPOINTS] > 0)
	{
		Npc_ChangeAttribute (self, ATR_HITPOINTS, TD_CURA_TROPA * tecnica);
		Wld_PlayEffect ("spellFX_PalHeal_ORIGIN", self, self, 0, 0, 0, FALSE);
		Npc_SetRefuseTalk (self, 20);
		return;
	};

	if (!Npc_IsInState (self, ZS_TD_PeleaHumano))
	{
		return;
	};
	if (clase == TD_CLASE_MERCENARIO)
	{
		self.aivar[AIV_TD_Aux1] = TD_FURIA * tecnica;
		self.attribute[ATR_STRENGTH] = self.attribute[ATR_STRENGTH] + self.aivar[AIV_TD_Aux1];
		Wld_PlayEffect ("spellFX_INCOVATION_RED", self, self, 0, 0, 0, FALSE);
		Npc_SetRefuseTalk (self, 8);
	}
	else if (clase == TD_CLASE_NIGROMANTE) && (tecnica >= 2)
	{
		// Uno por nigromante, a los pies del orco al que ataca. Los guardaespaldas no llegan a esta tecnica.
		Npc_SetRefuseTalk (self, 30);
		Npc_GetTarget (self);
		if (Hlp_IsValidNpc (other))
		{
			// TD_Mago1 a secas: Hlp_GetInstanceID (TD_Mago1) da 0 si ese mago no esta en el mapa.
			var int suyo;	suyo = Hlp_GetInstanceID (self) - TD_Mago1;
			if (suyo < 0) || (suyo > 11)
			{
				suyo = 14;		// Xardas
			};
			var int hay;	hay = TD_LevantarEsqueleto (suyo, Npc_GetNearestWP (other));
		};
	};
};

// ============================================================
//  SALIR DEL EDIFICIO, al contratarla o al volver de la muerte
// ============================================================
// Lo que se va a crear; lo lee TD_HacerTropa.
var int	TD_ClaseNueva;
var int	TD_ArmaNueva;
var int	TD_ArmaduraNueva;
var int	TD_TecnicaNueva;

// Aparece en su edificio y corre hasta su puesto (TD_AlPuesto la lleva a su 'wp').
func void TD_Enviar (var int tropa, var string edificio, var string puesto)
{
	Wld_InsertNpc (tropa, edificio);
	self.wp = puesto;		// insertar deja al nuevo en 'self'
};

// Los caidos vuelven al acabar la oleada, gratis, con sus niveles y a su puesto. El relevo se crea al quitar el cuerpo
// (TD_Reponer) y espera en el limbo, bajo el mapa: en su edificio lo ven los chamanes, y se paran a dispararle.
func void ZS_TD_Relevo ()
{
};

func int ZS_TD_Relevo_Loop ()
{
	TD_ProtegerDeZona (self);
	if (TD_Preparando)
	{
		self.start_aistate = ZS_TD_Aliado;		// AI_Teleport borra el estado, y el motor pone este
		if		(TD_EsDeTorre ())				{	AI_Teleport (self, self.wp);		}
		else if	(self.guild == GIL_PAL)			{	AI_Teleport (self, "TD_CUARTEL");	}
		else									{	AI_Teleport (self, "TD_CORRAL");	};
	};
	return LOOP_CONTINUE;
};

func void ZS_TD_Relevo_End ()
{
};

var int	TD_EsRelevo;	// TRUE mientras se crea uno: sus instancias empiezan en ZS_TD_Relevo

// El arma que tenia en la mano la suelta el motor al morir; la que llevaba colgada se deja aqui en el camino.
func void TD_SoltarArma (var int arma)
{
	if (Npc_HasItems (self, arma) > 0)
	{
		Npc_RemoveInvItems (self, arma, Npc_HasItems (self, arma));
		Wld_InsertItem (arma, Npc_GetNearestWP (self));
	};
};

// El arco o la ballesta que tenia en la mano, que el motor suelta al morir: fuera del suelo. Las torres estan a mas de 5 m
// unas de otras, asi que el que haya a menos de 3 es el suyo.
func void TD_QuitarTiro (var C_Npc npc)
{
	Npc_PerceiveAll (npc);
	if (Wld_DetectItem (npc, ITEM_KAT_FF))
	{
		if (Npc_GetDistToItem (npc, item) < 300)
		{
			var int hecho;	hecho = Wld_RemoveItem (item);
		};
	};
};

// A los de las torres no se les coge nada.
func void TD_VaciarCaido (var int hueco)
{
	if (Npc_GetInvItemBySlot (self, INV_WEAPON, hueco) == 0)
	{
		return;
	};
	if (item.mainflag == ITEM_KAT_ARMOR)
	{
		hueco = hueco + 1;		// la que lleva puesta, que se le ve
	}
	else
	{
		Npc_RemoveInvItems (self, Hlp_GetInstanceID (item), Npc_HasItems (self, Hlp_GetInstanceID (item)));
	};
	TD_VaciarCaido (hueco);
};

var int	TD_HayCaidos;	// TRUE si queda algun cuerpo de los nuestros (TD_QuitarCaidos)

func int TD_ArmaDe (var int clase, var int nivel)
{
	if (clase == TD_CLASE_PALADIN)		{	return TD_PorNivel (nivel, ItMw_1h_Mil_Sword, ItMw_2h_Pal_Sword, ItMw_2H_Blessed_03);				};
	if (clase == TD_CLASE_MERCENARIO)	{	return TD_PorNivel (nivel, ItMw_2h_Sld_Sword, ItMw_Streitaxt2, ItMw_Drachenschneide);				};
	if (clase == TD_CLASE_PIRATA)		{	return TD_PorNivel (nivel, ItMW_Addon_Hacker_1h_02, ItMW_Addon_Hacker_1h_01, ItMw_ElBastardo);	};
	return TD_PorNivel (nivel, ItMw_2H_Sword_M_01, ItMw_Zweihaender3, ItMw_Zweihaender4);		// templario
};

// Al final de ZS_Dead. Del cuerpo se encarga el reloj (TD_QuitarCuerpos y TD_QuitarCaidos): el motor duerme a los muertos en
// un segundo, y ni su bucle ni su cola siguen.
func void TD_Enterrar ()
{
	if (self.guild == GIL_ORC)
	{
		TD_SoltarArma (ItMw_2H_OrcAxe_03);
		TD_SoltarArma (ItMw_2H_OrcAxe_04);
		TD_SoltarArma (ItMw_2H_OrcSword_02);
		TD_SoltarArma (ItMw_Schlachtaxt);
		self.aivar[AIV_TD_Aux1] = TD_Latido;		// cuando ha muerto
		return;
	};
	self.aivar[AIV_TD_Latido]	= TD_Latido;
	TD_HayCaidos				= TRUE;
	if (TD_EsDeTorre ())
	{
		TD_QuitarTiro (self);
		TD_VaciarCaido (0);
	}
	else if (self.aivar[AIV_TD_Clase] > 0) && (self.aivar[AIV_TD_Clase] < TD_CLASE_FUEGO)
	{
		if (self.aivar[AIV_TD_Carga] == -1)		// guardaespaldas: pega como uno de nivel 1, con el arma de uno de 3
		{
			TD_SoltarArma (TD_ArmaDe (self.aivar[AIV_TD_Clase], 3));
			return;
		};
		TD_SoltarArma (TD_ArmaDe (self.aivar[AIV_TD_Clase], self.aivar[AIV_TD_Arma]));
	};
	if (self.aivar[AIV_TD_Carga] != -1) && ((self.guild == GIL_PAL) || (self.guild == GIL_SUMMONED_WOLF) || (self.guild == GIL_SUMMONED_GOLEM))
	{
		TD_VentajaCaida ();
	};
};

// ============================================================
//  IMPACTOS: los hechizos del juego hacen un dano fijo; aqui se igualan todas las clases con una sola tabla.
// ============================================================
// Lo que ya hace el hechizo por si mismo.
func int TD_DanoPropio (var int hechizo)
{
	if (hechizo == SPL_InstantFireball)	{	return 75;	};
	if (hechizo == SPL_ChargeFireball)	{	return 75;	};
	if (hechizo == SPL_Waterfist)		{	return 125;	};
	if (hechizo == SPL_LightningFlash)	{	return 150;	};
	if (hechizo == SPL_Icebolt)			{	return 50;	};
	if (hechizo == SPL_Icelance)		{	return 100;	};
	if (hechizo == SPL_Deathbolt)		{	return 125;	};
	if (hechizo == SPL_Energyball)		{	return 200;	};
	return 1000;	// los demas no se tocan
};

func int TD_EsSegundo (var int hechizo)
{
	return (hechizo == SPL_ChargeFireball) || (hechizo == SPL_LightningFlash) || (hechizo == SPL_Icelance) || (hechizo == SPL_Energyball);
};

func int TD_PoderHechizo (var C_Npc mago, var int hechizo)
{
	if (Hlp_GetInstanceID (mago) == Hlp_GetInstanceID (TD_Guardian))
	{
		return mago.attribute[ATR_DEXTERITY];		// el suyo lo pone TD_Lider.d
	};
	var int poder;	poder = TD_PorNivel (mago.aivar[AIV_TD_Arma], TD_HECHIZO_1, TD_HECHIZO_2, TD_HECHIZO_3);
	if (TD_EsSegundo (hechizo))
	{
		poder = (poder * 3) / 2;
	};
	return TD_VentajaHechizo (mago, poder);
};

// Los que llevan llama (VOB_MAGICBURN) avisan dos veces de cada impacto.
func int TD_Avisos (var int hechizo)
{
	if (hechizo == SPL_InstantFireball) || (hechizo == SPL_ChargeFireball) || (hechizo == SPL_Deathbolt)
	{
		return 2;
	};
	return 1;
};

func void TD_EfectoEspecial (var C_Npc npc, var C_Npc orco)
{
	var int clase;		clase	= npc.aivar[AIV_TD_Clase];
	var int tecnica;	tecnica	= npc.aivar[AIV_TD_Tecnica];
	if (clase == TD_CLASE_PALADIN) || (clase == TD_CLASE_PIRATA)
	{
		B_MagicHurtNpc (npc, orco, TD_GOLPE_ESPECIAL * tecnica);
	}
	else if (clase == TD_CLASE_MERCENARIO)
	{
		B_MagicHurtNpc (npc, orco, 2 * TD_GOLPE_ESPECIAL * tecnica);
	}
	else if (clase == TD_CLASE_TEMPLARIO) || (clase == TD_CLASE_HIELO)
	{
		TD_Paralizar (orco);
	}
	else if (clase == TD_CLASE_FUEGO)
	{
		B_MagicHurtNpc (npc, orco, TD_QUEMADURA * tecnica);
	}
	else if (clase == TD_CLASE_AGUA)
	{
		Wld_PlayEffect ("spellFX_Zap_COLLIDE", orco, orco, 0, 0, 0, FALSE);
		B_MagicHurtNpc (npc, orco, TD_QUEMADURA * tecnica);
	}
	else
	{
		B_MagicHurtNpc (npc, orco, TD_ROBO_ENERGIA * tecnica);
		Npc_ChangeAttribute (npc, ATR_HITPOINTS, TD_ROBO_ENERGIA * tecnica);
	};
};

// El molinete del pirata y el rayo del mago de agua alcanzan siempre al orco de al lado; los efectos de los demas, con la
// tecnica al maximo.
func void TD_Especial (var C_Npc npc, var C_Npc orco)
{
	TD_EfectoEspecial (npc, orco);
	if (npc.aivar[AIV_TD_Clase] == TD_CLASE_PIRATA) || (npc.aivar[AIV_TD_Clase] == TD_CLASE_AGUA) || (npc.aivar[AIV_TD_Tecnica] >= 3)
	{
		Npc_PerceiveAll (orco);
		if (Wld_DetectNpc (orco, -1, NOFUNC, GIL_ORC))
		{
			if (!Npc_IsDead (other)) && (Npc_GetDistToNpc (orco, other) <= TD_VECINO)
			{
				TD_EfectoEspecial (npc, other);
			};
		};
	};
};

// Cuenta un golpe o un impacto de 'other' sobre el orco 'self', y cada pocos hace el especial de su clase.
func void TD_ContarGolpe (var int avisos)
{
	other.aivar[AIV_TD_Carga] = other.aivar[AIV_TD_Carga] + 1;
	if (other.aivar[AIV_TD_Carga] < (TD_CADA_ESPECIAL - other.aivar[AIV_TD_Tecnica]) * avisos)
	{
		return;
	};
	other.aivar[AIV_TD_Carga] = 0;
	var C_Npc npc;		npc		= Hlp_GetNpc (other);
	var C_Npc orco;		orco	= Hlp_GetNpc (self);
	TD_Especial (npc, orco);
	self	= Hlp_GetNpc (orco);
	other	= Hlp_GetNpc (npc);
};

// Percepcion de un orco al recibir un golpe, con quien se lo da en 'other': habilidades de los guerreros. Vale igual para
// el jugador que controla a uno.
func void TD_Golpeado ()
{
	if (Hlp_IsValidNpc (other)) && (self.guild == GIL_ORC) && (!Npc_IsDead (self))
	{
		if (other.aivar[AIV_TD_Clase] > 0) && (other.aivar[AIV_TD_Clase] < TD_CLASE_FUEGO) && (Npc_GetDistToNpc (self, other) <= TD_ZONA_PALADIN)
		{
			TD_VentajaGolpe ();
			TD_ContarGolpe (1);
		};
	};
};

// La llama C_CanNpcCollideWithSpell con quien recibe el hechizo en 'self' y quien lo lanza en 'other'.
// Devuelve lo que tiene que hacer el motor (COLL_*), o -1 para que lo decida el juego original.
func int TD_ChoqueHechizo (var int hechizo)
{
	if (Wld_GetGuildAttitude (other.guild, self.guild) == ATT_FRIENDLY)
	{
		return 0;		// COLL_DONOTHING: sin fuego amigo
	};
	if (self.guild != GIL_ORC) || (other.aivar[AIV_TD_Clase] < TD_CLASE_FUEGO) || (other.guild == GIL_ORC) || (Npc_IsDead (self))
	{
		return -1;
	};

	var int avisos;	avisos = TD_Avisos (hechizo);
	var int dano;	dano = (TD_PoderHechizo (other, hechizo) - TD_DanoPropio (hechizo)) / avisos;
	if (dano > 0)
	{
		B_MagicHurtNpc (other, self, dano);
	};
	TD_ContarGolpe (avisos);
	return 2;			// COLL_APPLYDAMAGE: el dano y nada mas; las llamas que deja en el cuerpo gastan 100 poligonos cada una
};
