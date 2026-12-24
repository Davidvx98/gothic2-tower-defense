// ============================================================
//  COMBATE: la IA original (ZS_Attack y ZS_MM_Attack), pero solo contra gremios
//  enemigos y sin perseguir a nadie. No se usan las percepciones originales
//  (robo, arma en mano, ruido de pelea...): son las que enfadan a los NPC con
//  el jugador y los sacan de estos estados.
// ============================================================
// Los orcos magos se ponen el suyo en TD_TickOrco.
func void TD_FijarAlcance ()
{
	self.senses			= SENSE_HEAR | SENSE_SEE | SENSE_SMELL;		// con olfato no hay punto ciego a la espalda
	self.senses_range	= TD_ZONA_PALADIN;
	if (TD_EsDeTorre ())
	{
		self.senses_range = TD_ALCANCE + (TD_MAS_ALCANCE * TD_MejorasAlcance);
	}
	else if (Hlp_GetInstanceID (self) == Hlp_GetInstanceID (TD_Guardian))
	{
		self.senses_range = TD_VISTA_PALADIN;
	};
	self.aivar[AIV_FightDistCancel] = self.senses_range + TD_MARGEN;	// sin margen, sacaria y guardaria el arma sin parar
};

func int TD_EnPuesto ()
{
	return Npc_GetDistToWP (self, self.wp) <= self.aivar[AIV_MaxDistToWp];
};

const int TD_LLEGADA	= 400;	// en cm; si ya hay alguien en el punto, se queda al lado
const int TD_VIAJE		= 40;	// segundos para llegar corriendo desde su edificio

// Recien creado, y con AIV_MaxDistToWp a 0 hasta que llega a su puesto.
func void TD_Llegar ()
{
	if (Npc_GetDistToWP (self, self.wp) <= TD_LLEGADA) && (TD_EsDeTorre () == FALSE)
	{
		self.aivar[AIV_MaxDistToWp] = Npc_GetDistToWP (self, self.wp) + TD_PUESTO;
		return;
	};
	if (Npc_GetDistToWP (self, self.wp) <= TD_PUESTO_TORRE)
	{
		self.aivar[AIV_MaxDistToWp] = TD_PUESTO_TORRE;
		return;
	};

	var string destino;	destino = self.wp;
	if (TD_EsDeTorre ())
	{
		// A lo alto de las torres no llega la red de puntos: corre hasta el que tiene mas cerca el
		// jugador, que acaba de contratarlo al pie de la suya, y desde alli sube de un salto.
		destino = self.slot;
		if (Hlp_StrCmp (destino, ""))
		{
			destino = Npc_GetNearestWP (hero);
			if (Hlp_StrCmp (destino, self.wp))
			{
				destino = Npc_GetNextWP (hero);
			};
			self.slot = destino;
		};
	};

	// Si ya esta alli, si la orden anterior no ha durado nada (no hay ruta) o si tarda demasiado, salta.
	if (Npc_GetDistToWP (self, destino) <= TD_LLEGADA) || (self.aivar[AIV_StateTime] == Npc_GetStateTime (self)) || (Npc_GetStateTime (self) > TD_VIAJE)
	{
		AI_Teleport (self, self.wp);
		return;
	};
	self.aivar[AIV_StateTime] = Npc_GetStateTime (self);
	AI_SetWalkmode (self, NPC_RUN);
	AI_GotoWP (self, destino);
};

// Aliados, maestro y chaman.
func void TD_AlPuesto ()
{
	if (self.aivar[AIV_MaxDistToWp] == 0)
	{
		TD_Llegar ();
	}
	else if (TD_EnPuesto ())
	{
		Npc_SetStateTime (self, 0);
	}
	else if (Npc_GetStateTime (self) < 3)
	{
		AI_SetWalkmode (self, NPC_RUN);
		AI_GotoWP (self, self.wp);
	}
	else
	{
		// No llega andando: a las torres y al paladin no les llega ningun tramo de la red de puntos.
		AI_Teleport (self, self.wp);
	};
};

func void TD_Pelear ()
{
	Npc_ClearAIQueue (self);
	B_ClearPerceptions (self);
	Npc_SetTarget (self, other);

	if (self.guild < GIL_SEPERATOR_HUM)
	{
		self.aivar[AIV_ATTACKREASON] = AR_GuildEnemy;	// a matar: sin esto los magos solo aturden
		AI_StartState (self, ZS_TD_PeleaHumano, 0, "");
	}
	else
	{
		self.aivar[AIV_MM_PRIORITY] = PRIO_ATTACK;		// primero pelear, luego comer
		AI_StartState (self, ZS_TD_PeleaBestia, 0, "");
	};
};

// Un aliado al que los golpes, o sus propios saltos, han sacado de su sitio solo pelea con
// quien le corta la vuelta.
func int TD_PuedePelear ()
{
	if (self.guild == GIL_ORC) || (TD_EnPuesto ())
	{
		return TRUE;
	};
	return (Npc_GetDistToNpc (self, other) <= TD_CUERPO_A_CUERPO) && (Npc_GetDistToWP (other, self.wp) < Npc_GetDistToWP (self, self.wp));
};

// Al ver a alguien y al recibir un golpe. El fuego amigo, tambien el del jugador, se ignora: el
// jugador solo es enemigo de los orcos mientras lleva a un luchador (TD_Control.d le cambia el gremio).
func void TD_VerEnemigo ()
{
	if (Wld_GetGuildAttitude (self.guild, other.guild) == ATT_HOSTILE) && (TD_PuedePelear ())
	{
		TD_Pelear ();
	};
};

// Un orco golpeado: las habilidades de nuestros guerreros van en sus golpes.
func void TD_OrcoGolpeado ()
{
	TD_Golpeado ();
	TD_VerEnemigo ();
};

// Deja en 'other' al rival; FALSE si ya no esta al alcance.
func int TD_HayRival ()
{
	Npc_GetTarget (self);
	if (Hlp_IsValidNpc (other))
	{
		if (Wld_GetGuildAttitude (self.guild, other.guild) != ATT_HOSTILE)
		{
			return FALSE;	// el jugador ha soltado al luchador
		};
	};

	// Un aliado no va a por nadie: si su rival no se le acerca, pega al orco que tenga mas cerca.
	if (self.guild != GIL_ORC) && (TD_EsDeTorre () == FALSE) && (Npc_GetDistToNpc (self, other) > TD_CUERPO_A_CUERPO)
	{
		Npc_PerceiveAll (self);
		if (Wld_DetectNpc (self, -1, ZS_TD_PeleaBestia, GIL_ORC))
		{
			Npc_SetTarget (self, other);
		};
	};
	return (Npc_GetDistToNpc (self, other) <= self.aivar[AIV_FightDistCancel]) && (TD_PuedePelear ());
};

func void ZS_TD_PeleaHumano ()
{
	ZS_Attack ();
	B_ClearPerceptions (self);
	Npc_PercEnable (self, PERC_ASSESSTALK, TD_HablarPeleando);
	TD_FijarAlcance ();		// ZS_Attack pone sus propios sentidos
};

func int ZS_TD_PeleaHumano_Loop ()
{
	TD_TickTropa ();
	if (TD_HayRival ())
	{
		return ZS_Attack_Loop ();
	};
	return LOOP_END;
};

// Sin el final original: curarse o saquear activa las percepciones originales.
func void ZS_TD_PeleaHumano_End ()
{
	AI_RemoveWeapon (self);
};

func void ZS_TD_PeleaBestia ()
{
	ZS_MM_Attack ();
	B_ClearPerceptions (self);
	if (self.guild == GIL_ORC)
	{
		Npc_PercEnable (self, PERC_ASSESSDAMAGE, TD_Golpeado);
	};
};

func int ZS_TD_PeleaBestia_Loop ()
{
	if (self.guild == GIL_ORC)
	{
		TD_TickOrco ();
	}
	else
	{
		TD_TickTropa ();
	};
	if (TD_HayRival ())
	{
		return ZS_MM_Attack_Loop ();
	};
	return LOOP_END;
};

func void ZS_TD_PeleaBestia_End ()
{
	if (self.guild == GIL_ORC)
	{
		AI_RemoveWeapon (self);
	};
};

// ============================================================
//  ALIADOS: clavados en su puesto, atacan a los orcos que se ponen a su alcance.
// ============================================================
func void ZS_TD_Aliado ()
{
	B_ClearPerceptions (self);		// las que deje el estado original de inconsciente
	self.fight_tactic					= FAI_NAILED;	// gira y pega, pero no da un paso
	self.aivar[AIV_OriginalFightTactic]	= FAI_NAILED;
	Npc_SetPercTime (self, 1);
	Npc_PercEnable (self, PERC_ASSESSENEMY, TD_VerEnemigo);
	Npc_PercEnable (self, PERC_ASSESSDAMAGE, TD_VerEnemigo);
	Npc_PercEnable (self, PERC_ASSESSTALK, TD_HablarTropa);
	self.aivar[AIV_StateTime] = -1;		// para TD_Llegar
};

// Un tirador recien mejorado se cambia de arma cuando descansa: en plena pelea la orden se perderia.
func void TD_RevisarTirador ()
{
	if (self.guild != GIL_MIL) || (Npc_HasEquippedRangedWeapon (self) == FALSE)
	{
		return;
	};
	var C_Item arma;	arma = Npc_GetEquippedRangedWeapon (self);
	if (Hlp_GetInstanceID (arma) != self.aivar[AIV_TD_Arma]) && (Npc_HasItems (self, self.aivar[AIV_TD_Arma]) > 0)
	{
		AI_EquipBestRangedWeapon (self);
	};
};

func int ZS_TD_Aliado_Loop ()
{
	TD_FijarAlcance ();				// por si se ha comprado alcance
	TD_TickTropa ();
	TD_RevisarTirador ();
	TD_AlPuesto ();
	return LOOP_CONTINUE;
};

func void ZS_TD_Aliado_End ()
{
};

// Avanza hacia el paladin y se para a pelear con la tropa que se encuentra o que le golpea.
// Al terminar una pelea el motor vuelve a este estado, asi que retoma siempre el camino.
func void ZS_TD_Orco ()
{
	TD_FijarAlcance ();
	Npc_SetPercTime (self, 0.5);
	Npc_PercEnable (self, PERC_ASSESSPLAYER, TD_VerEnemigo);
	Npc_PercEnable (self, PERC_ASSESSENEMY, TD_VerEnemigo);
	Npc_PercEnable (self, PERC_ASSESSDAMAGE, TD_OrcoGolpeado);
	AI_SetWalkmode (self, NPC_RUN);
	if (self.aivar[AIV_TD_Clase] == TD_ORCO_ACORAZADO)
	{
		AI_SetWalkmode (self, NPC_WALK);
	};
	self.aivar[AIV_StateTime] = -1;
};

func int ZS_TD_Orco_Loop ()
{
	TD_TickOrco ();
	if (self.aivar[AIV_StateTime] == Npc_GetStateTime (self))
	{
		// La orden anterior no ha durado nada: no hay ruta. Pasa junto al punto suelto de una
		// torre y ya cerca de la meta, porque el motor sale siempre del punto mas proximo.
		other = Hlp_GetNpc (TD_Guardian);
		AI_GotoNpc (self, other);
	}
	else
	{
		AI_GotoWP (self, "TD_NUCLEO");
	};
	self.aivar[AIV_StateTime] = Npc_GetStateTime (self);
	return LOOP_CONTINUE;
};

func void ZS_TD_Orco_End ()
{
};

// ---------- Quien es amigo de quien ----------
func void TD_Amigos (var int a, var int b)
{
	Wld_SetGuildAttitude (a, ATT_FRIENDLY, b);
	Wld_SetGuildAttitude (b, ATT_FRIENDLY, a);
};

// Un gremio de los nuestros: amigo de todos los demas, y con los orcos lo que se diga.
func void TD_Bando (var int gremio, var int conOrcos)
{
	TD_Amigos (gremio, GIL_NONE);			// jugador y maestro de obras
	TD_Amigos (gremio, GIL_PAL);
	TD_Amigos (gremio, GIL_MIL);
	TD_Amigos (gremio, GIL_KDF);
	TD_Amigos (gremio, GIL_SUMMONED_WOLF);
	TD_Amigos (gremio, GIL_SUMMONED_GOLEM);
	TD_Amigos (gremio, GIL_SUMMONED_GOBBO_SKELETON);
	TD_Amigos (gremio, GIL_SUMMONED_SKELETON);
	TD_Amigos (gremio, GIL_SUMMONEDZOMBIE);
	TD_Amigos (gremio, GIL_SUMMONED_DEMON);
	TD_Amigos (gremio, GIL_SUMMONEDGUARDIAN);
	TD_Amigos (gremio, GIL_FRIENDLY_ORC);	// chaman
	Wld_SetGuildAttitude (gremio, conOrcos, GIL_ORC);
	Wld_SetGuildAttitude (GIL_ORC, conOrcos, gremio);
};

func void TD_Alianzas ()
{
	TD_Bando (GIL_NONE, ATT_FRIENDLY);
	TD_Bando (GIL_FRIENDLY_ORC, ATT_FRIENDLY);
	TD_Bando (GIL_PAL, ATT_HOSTILE);
	TD_Bando (GIL_MIL, ATT_HOSTILE);
	TD_Bando (GIL_KDF, ATT_HOSTILE);
	TD_Bando (GIL_SUMMONED_WOLF, ATT_HOSTILE);
	TD_Bando (GIL_SUMMONED_GOLEM, ATT_HOSTILE);
	TD_Bando (GIL_SUMMONED_GOBBO_SKELETON, ATT_HOSTILE);
	TD_Bando (GIL_SUMMONED_SKELETON, ATT_HOSTILE);
	TD_Bando (GIL_SUMMONEDZOMBIE, ATT_HOSTILE);
	TD_Bando (GIL_SUMMONED_DEMON, ATT_HOSTILE);
	TD_Bando (GIL_SUMMONEDGUARDIAN, ATT_HOSTILE);

	// Los orcos no van a por las torres: no pueden subir y se quedarian atascados debajo.
	Wld_SetGuildAttitude (GIL_ORC, ATT_FRIENDLY, GIL_MIL);
	Wld_SetGuildAttitude (GIL_ORC, ATT_FRIENDLY, GIL_KDF);
};
