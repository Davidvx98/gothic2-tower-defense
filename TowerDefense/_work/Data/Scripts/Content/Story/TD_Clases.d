// ============================================================
//  TOWER DEFENSE: las tropas: que es cada clase, como viste y como pega
//  Archivo sin tildes a proposito: el juego lee Windows-1252, no UTF-8.
// ============================================================

func void TD_Humano (var C_Npc slf, var int vida, var int fuerza, var int destreza, var int pericia)
{
	if (!Npc_IsPlayer (slf))
	{
		slf.voice						= 4;
		slf.npctype						= NPCTYPE_FRIEND;
	};
	slf.attribute[ATR_STRENGTH]			= fuerza;
	slf.attribute[ATR_DEXTERITY]		= destreza;
	slf.attribute[ATR_MANA_MAX]			= 1000;
	slf.attribute[ATR_MANA]				= 1000;
	slf.attribute[ATR_HITPOINTS_MAX]	= vida;
	slf.attribute[ATR_HITPOINTS]		= vida;
	B_GiveNpcTalents (slf);
	slf.HitChance[NPC_TALENT_1H]		= 0;	// B_SetFightSkills suma a lo que haya
	slf.HitChance[NPC_TALENT_2H]		= 0;
	slf.HitChance[NPC_TALENT_BOW]		= 0;
	slf.HitChance[NPC_TALENT_CROSSBOW]	= 0;
	B_SetFightSkills (slf, pericia);
};

// ============================================================
//  LAS OCHO CLASES: tres niveles de arma, de armadura y de tecnica.
// ============================================================
// A igual nivel, todas las clases protegen y pegan lo mismo: el aspecto lo pone el objeto original y los numeros,
// esta tabla. Se compensa con la proteccion y la fuerza propias. Los hechizos, en TD_PoderHechizo.
const int TD_DEFENSA_1	= 70;	const int TD_DEFENSA_2	= 110;	const int TD_DEFENSA_3	= 150;	// contra filo y flechas; fuego y magia, un tercio
const int TD_DANO_1		= 230;	const int TD_DANO_2		= 290;	const int TD_DANO_3		= 350;	// arma + fuerza; el orco protege 150
const int TD_PERICIA_1	= 50;	const int TD_PERICIA_2	= 70;	const int TD_PERICIA_3	= 90;	// golpes de cada cien que entran del todo
const int TD_VIDA_MAGO			= 500;	// los guerreros, TD_VIDA_LUCHADOR
const int TD_MAS_VIDA_ARMADURA	= 300;	// por nivel

// Los magos no llevan arma: su nivel de arma es el poder de sus hechizos.
func int TD_ArmaduraDe (var int clase, var int nivel)
{
	if (clase == TD_CLASE_PALADIN)		{	return TD_PorNivel (nivel, ITAR_MIL_M, ITAR_PAL_M, ITAR_PAL_H);						};
	if (clase == TD_CLASE_MERCENARIO)	{	return TD_PorNivel (nivel, ITAR_SLD_M, ITAR_DJG_M, ITAR_DJG_H);						};
	if (clase == TD_CLASE_PIRATA)		{	return TD_PorNivel (nivel, ITAR_PIR_L_Addon, ITAR_PIR_M_Addon, ITAR_PIR_H_Addon);	};
	if (clase == TD_CLASE_TEMPLARIO)	{	return TD_PorNivel (nivel, ITAR_LESTER, ITAR_DJG_Crawler, ITAR_CorAngar);			};
	if (clase == TD_CLASE_FUEGO)		{	return TD_PorNivel (nivel, ITAR_NOV_L, ITAR_KDF_L, ITAR_KDF_H);						};
	if (clase == TD_CLASE_AGUA)			{	return TD_PorNivel (nivel, ITAR_RANGER_Addon, ITAR_KDW_L_Addon, ITAR_KDW_H);		};
	if (clase == TD_CLASE_HIELO)		{	return TD_PorNivel (nivel, ITAR_KDW_L_Addon, ITAR_KDW_H, ITAR_Raven_Addon);	};
	return TD_PorNivel (nivel, ITAR_RANGER_Addon, ITAR_Dementor, ITAR_XARDAS);
};

// Los tiradores de las torres: cada disparo hace el dano del arma mas la destreza (125, 190 y 320 el arquero; 180, 250 y
// 400 el ballestero). A nivel 3, el mejor arco y la mejor ballesta del juego, que piden 160 de destreza y 150 de fuerza.
func void TD_ArmarTirador (var C_Npc slf, var int esBallestero, var int nivel)
{
	var int arma;
	if (esBallestero)
	{
		arma = TD_PorNivel (nivel, ItRw_Crossbow_M_01, ItRw_Crossbow_M_02, ItRw_Crossbow_H_02);
		slf.attribute[ATR_DEXTERITY]	= TD_PorNivel (nivel, 90, 130, 220);
	}
	else
	{
		arma = TD_PorNivel (nivel, ItRw_Bow_M_01, ItRw_Bow_M_03, ItRw_Bow_H_04);
		slf.attribute[ATR_DEXTERITY]	= TD_PorNivel (nivel, 60, 95, 160);
	};
	slf.attribute[ATR_STRENGTH]		= TD_PorNivel (nivel, 60, 100, 160);
	slf.aivar[AIV_TD_Arma]			= arma;		// en ellos, el arma que les toca (TD_RevisarTirador)
	if (nivel == 1)
	{
		EquipItem (slf, arma);		// recien creado
		return;
	};
	CreateInvItems (slf, arma, 1);
	Npc_ClearAIQueue (slf);
	AI_RemoveWeapon (slf);		// y al volver a su puesto se pone la nueva
};

// EquipItem solo sirve dentro de la instancia: a quien ya esta en el mundo le apunta el objeto como puesto, pero
// ni se le ve ni, si es una runa, entra en las teclas (y al quitarsela el juego se cierra). A esos se les da
// el objeto y se lo ponen ellos.
func int TD_YaEsta (var C_Npc slf)
{
	return Npc_IsPlayer (slf) || (slf.aivar[AIV_TD_Clase] > 0);
};

// Deja la proteccion en la de la tabla, contando con lo que suma la armadura al ponersela.
func void TD_PonerArmadura (var C_Npc slf, var int ropa, var int nivel)
{
	var int total;	total = TD_PorNivel (nivel, TD_DEFENSA_1, TD_DEFENSA_2, TD_DEFENSA_3);
	CreateInvItems (slf, ropa, 1);
	var int hay;	hay = Npc_GetInvItem (slf, ropa);
	slf.protection[PROT_EDGE]	= total - item.protection[PROT_EDGE];
	slf.protection[PROT_BLUNT]	= total - item.protection[PROT_BLUNT];
	slf.protection[PROT_POINT]	= total - item.protection[PROT_POINT];
	slf.protection[PROT_FIRE]	= (total / 3) - item.protection[PROT_FIRE];
	slf.protection[PROT_MAGIC]	= (total / 3) - item.protection[PROT_MAGIC];
	AI_EquipArmor (slf, item);
};

func int TD_DanoArma (var C_Npc slf, var int arma)
{
	CreateInvItems (slf, arma, 1);
	var int hay;	hay = Npc_GetInvItem (slf, arma);	// sin recogerlo, su resultado se cuela en la cuenta del que llama
	var int dano;	dano = item.damageTotal;
	Npc_RemoveInvItems (slf, arma, 1);
	return dano;
};

func void TD_PonerArma (var C_Npc slf, var int arma)
{
	if (TD_YaEsta (slf))
	{
		CreateInvItems (slf, arma, 1);
		AI_EquipBestMeleeWeapon (slf);
	}
	else
	{
		EquipItem (slf, arma);
	};
};

// Lo que sabe lanzar cada uno son las runas que lleva: TD_HechizoTropa elige entre ellas.
func void TD_DarRuna (var C_Npc slf, var int runa)
{
	if (Npc_HasItems (slf, runa) == 0)
	{
		CreateInvItems (slf, runa, 1);
		if (Npc_IsPlayer (slf))
		{
			var int hay;	hay = Npc_GetInvItem (slf, runa);
			AI_ReadySpell (slf, item.spell, 0);		// lo que la pone en las teclas
		};
	};
};

func void TD_DarRunas (var C_Npc slf, var int clase, var int arma, var int tecnica)
{
	if (clase == TD_CLASE_PALADIN)
	{
		TD_DarRuna (slf, TD_PorNivel (tecnica, ItRu_PalLightHeal, ItRu_PalMediumHeal, ItRu_PalFullHeal));
	}
	else if (clase == TD_CLASE_FUEGO)
	{
		TD_DarRuna (slf, ItRu_InstantFireball);
		if (tecnica >= 2)	{	TD_DarRuna (slf, ItRu_ChargeFireball);	};
		if (tecnica >= 3)	{	TD_DarRuna (slf, ItRu_Firerain);		};
	}
	else if (clase == TD_CLASE_AGUA)
	{
		TD_DarRuna (slf, ItRu_Waterfist);
		if (tecnica >= 2)	{	TD_DarRuna (slf, ItRu_LightningFlash);	};
	}
	else if (clase == TD_CLASE_HIELO)
	{
		TD_DarRuna (slf, ItRu_Icebolt);
		if (tecnica >= 2)	{	TD_DarRuna (slf, ItRu_Icelance);		};
	}
	else if (clase == TD_CLASE_NIGROMANTE)
	{
		TD_DarRuna (slf, ItRu_Deathbolt);
		if (tecnica >= 2)	{	TD_DarRuna (slf, ItRu_BeliarsRage);		};
		if (tecnica >= 3)	{	TD_DarRuna (slf, ItRu_MassDeath);		};
	};

	if (clase >= TD_CLASE_FUEGO) && (clase != TD_CLASE_NIGROMANTE)
	{
		TD_DarRuna (slf, TD_PorNivel (tecnica, ItRu_LightHeal, ItRu_MediumHeal, ItRu_FullHeal));
	};
};

func void TD_Aspecto (var C_Npc slf, var int clase, var int armadura)
{
	var int ropa;	ropa = TD_ArmaduraDe (clase, armadura);
	if		(clase == TD_CLASE_PALADIN)		{	B_SetNpcVisual (slf, MALE, "Hum_Head_Fighter", Face_N_Normal05, BodyTex_N, ropa);			}
	else if	(clase == TD_CLASE_MERCENARIO)	{	B_SetNpcVisual (slf, MALE, "Hum_Head_Bald", Face_B_Normal01, BodyTex_B, ropa);				}
	else if	(clase == TD_CLASE_PIRATA)		{	B_SetNpcVisual (slf, MALE, "Hum_Head_Pony", Face_L_Tough_Santino, BodyTex_L, ropa);			}
	else if	(clase == TD_CLASE_TEMPLARIO)	{	B_SetNpcVisual (slf, MALE, "Hum_Head_Bald", Face_B_CorAngar, BodyTex_B, ropa);				}
	else if	(clase == TD_CLASE_FUEGO)		{	B_SetNpcVisual (slf, MALE, "Hum_Head_Bald", Face_N_ImportantGrey, BodyTex_N, ropa);			}
	else if	(clase == TD_CLASE_AGUA)		{	B_SetNpcVisual (slf, MALE, "Hum_Head_Bald", Face_B_Saturas, BodyTex_B, ropa);				}
	else if	(clase == TD_CLASE_HIELO)		{	B_SetNpcVisual (slf, MALE, "Hum_Head_Psionic", Face_P_OldMan_Gravo, BodyTex_P, ropa);		}
	else									{	B_SetNpcVisual (slf, MALE, "Hum_Head_Psionic", Face_N_MadPsi, BodyTex_N, ropa);				};

	ropa = TD_PorNivel (armadura, TD_DEFENSA_1, TD_DEFENSA_2, TD_DEFENSA_3);
	slf.protection[PROT_EDGE]	= ropa;
	slf.protection[PROT_BLUNT]	= ropa;
	slf.protection[PROT_POINT]	= ropa;
	slf.protection[PROT_FIRE]	= ropa / 3;
	slf.protection[PROT_MAGIC]	= ropa / 3;

	if (clase < TD_CLASE_FUEGO)
	{
		Mdl_ApplyOverlayMds (slf, "Humans_Militia.mds");
	}
	else
	{
		Mdl_ApplyOverlayMds (slf, "Humans_Mage.mds");
	};
};

// Deja a 'slf' (una tropa, o el jugador que la controla) como esa clase con esos niveles.
// Al que ya la tenia no le cura: solo se llena la vida de los nuevos.
func void TD_VestirTropa (var C_Npc slf, var int clase, var int arma, var int armadura, var int tecnica)
{
	var int nueva;		nueva	= slf.aivar[AIV_TD_Clase] == 0;
	var int vida;		vida	= slf.attribute[ATR_HITPOINTS];

	// Lo anterior, fuera antes de tocar los atributos: algunas armas dan pericia mientras se llevan.
	if (nueva == FALSE)
	{
		if (clase < TD_CLASE_FUEGO)	{	Npc_RemoveInvItems (slf, TD_ArmaDe (clase, slf.aivar[AIV_TD_Arma]), 1);	};
		Npc_RemoveInvItems (slf, TD_ArmaduraDe (clase, slf.aivar[AIV_TD_Armadura]), 1);
	};

	var int vidaMax;	vidaMax	= TD_VIDA_LUCHADOR;
	if (clase >= TD_CLASE_FUEGO)
	{
		vidaMax	= TD_VIDA_MAGO;
	};
	vidaMax = vidaMax + (TD_MAS_VIDA_ARMADURA * (armadura - 1)) + (TD_MAS_VIDA_TROPA * TD_MejorasRefuerzo);

	// La fuerza completa el dano del arma hasta el de la tabla.
	var int fuerza;		fuerza = 60;
	if (clase < TD_CLASE_FUEGO)
	{
		fuerza = TD_PorNivel (arma, TD_DANO_1, TD_DANO_2, TD_DANO_3) - TD_DanoArma (slf, TD_ArmaDe (clase, arma)) + (TD_MAS_FUERZA * TD_MejorasRefuerzo);
	};
	TD_Humano (slf, vidaMax, fuerza, 60, TD_PorNivel (tecnica, TD_PERICIA_1, TD_PERICIA_2, TD_PERICIA_3));
	slf.attribute[ATR_MANA_MAX]	= 50 + (50 * tecnica);	// el ritmo del jugador; los NPC no gastan
	slf.attribute[ATR_MANA]		= 50 + (50 * tecnica);

	if (nueva == FALSE)
	{
		slf.attribute[ATR_HITPOINTS] = vida;
	};
	if (TD_YaEsta (slf))
	{
		TD_PonerArmadura (slf, TD_ArmaduraDe (clase, armadura), armadura);	// el jugador sigue siendo el heroe sin nombre
	}
	else
	{
		TD_Aspecto (slf, clase, armadura);
	};
	if (clase < TD_CLASE_FUEGO)
	{
		TD_PonerArma (slf, TD_ArmaDe (clase, arma));
	};
	TD_DarRunas (slf, clase, arma, tecnica);

	slf.aivar[AIV_TD_Clase]		= clase;
	slf.aivar[AIV_TD_Arma]		= arma;
	slf.aivar[AIV_TD_Armadura]	= armadura;
	slf.aivar[AIV_TD_Tecnica]	= tecnica;
	slf.aivar[AIV_TD_Aux1]		= 0;	// fuerza prestada por la furia
	slf.aivar[AIV_TD_Aux2]		= 0;	// que se vuelva a escribir su nombre
};

func void TD_HacerTropa (var int clase, var int gremio)
{
	self.name			= TD_NombreClase (clase);
	self.guild			= gremio;
	self.level			= 20;
	self.start_aistate	= ZS_TD_Aliado;
	if (TD_EsRelevo)	{	self.start_aistate	= ZS_TD_Relevo;	};
	TD_VestirTropa (self, clase, TD_ArmaNueva, TD_ArmaduraNueva, TD_TecnicaNueva);
};

// ---------- Tropas de torre ----------
// Un arquero y un mago propios por torre: el motor no deja que el jugador busque NPC cercanos
// (Npc_PerceiveAll y Wld_DetectNpc no hacen nada con el), pero si preguntar por uno concreto.
func void TD_HacerArquero ()
{
	self.name			= "Arquero";
	self.guild			= GIL_MIL;
	self.level			= 1;
	self.start_aistate	= ZS_TD_Aliado;
	if (TD_EsRelevo)	{	self.start_aistate	= ZS_TD_Relevo;	};
	TD_Humano (self, 500, 60, 60, 80);

	B_SetNpcVisual (self, MALE, "Hum_Head_Fighter", Face_N_Normal03, BodyTex_N, ITAR_MIL_L);
	TD_ArmarTirador (self, FALSE, 1);
};
instance TD_Arquero1 (Npc_Default)	{	TD_HacerArquero ();	};
instance TD_Arquero2 (Npc_Default)	{	TD_HacerArquero ();	};
instance TD_Arquero3 (Npc_Default)	{	TD_HacerArquero ();	};
instance TD_Arquero4 (Npc_Default)	{	TD_HacerArquero ();	};
instance TD_Arquero5 (Npc_Default)	{	TD_HacerArquero ();	};
instance TD_Arquero6 (Npc_Default)	{	TD_HacerArquero ();	};
instance TD_Arquero7 (Npc_Default)	{	TD_HacerArquero ();	};
instance TD_Arquero8 (Npc_Default)	{	TD_HacerArquero ();	};
instance TD_Arquero9 (Npc_Default)	{	TD_HacerArquero ();	};
instance TD_Arquero10 (Npc_Default)	{	TD_HacerArquero ();	};
instance TD_Arquero11 (Npc_Default)	{	TD_HacerArquero ();	};
instance TD_Arquero12 (Npc_Default)	{	TD_HacerArquero ();	};

// El ballestero pega mas que el arquero y cuesta mas.
func void TD_HacerBallestero ()
{
	self.name			= "Ballestero";
	self.guild			= GIL_MIL;
	self.level			= 1;
	self.start_aistate	= ZS_TD_Aliado;
	if (TD_EsRelevo)	{	self.start_aistate	= ZS_TD_Relevo;	};
	TD_Humano (self, 500, 60, 60, 80);

	B_SetNpcVisual (self, MALE, "Hum_Head_Fighter", Face_N_Normal05, BodyTex_N, ITAR_MIL_M);
	TD_ArmarTirador (self, TRUE, 1);
};
instance TD_Ballestero1 (Npc_Default)	{	TD_HacerBallestero ();	};
instance TD_Ballestero2 (Npc_Default)	{	TD_HacerBallestero ();	};
instance TD_Ballestero3 (Npc_Default)	{	TD_HacerBallestero ();	};
instance TD_Ballestero4 (Npc_Default)	{	TD_HacerBallestero ();	};
instance TD_Ballestero5 (Npc_Default)	{	TD_HacerBallestero ();	};
instance TD_Ballestero6 (Npc_Default)	{	TD_HacerBallestero ();	};
instance TD_Ballestero7 (Npc_Default)	{	TD_HacerBallestero ();	};
instance TD_Ballestero8 (Npc_Default)	{	TD_HacerBallestero ();	};
instance TD_Ballestero9 (Npc_Default)	{	TD_HacerBallestero ();	};
instance TD_Ballestero10 (Npc_Default)	{	TD_HacerBallestero ();	};
instance TD_Ballestero11 (Npc_Default)	{	TD_HacerBallestero ();	};
instance TD_Ballestero12 (Npc_Default)	{	TD_HacerBallestero ();	};

instance TD_Mago1 (Npc_Default)	{	TD_HacerTropa (TD_ClaseNueva, GIL_KDF);	};
instance TD_Mago2 (Npc_Default)	{	TD_HacerTropa (TD_ClaseNueva, GIL_KDF);	};
instance TD_Mago3 (Npc_Default)	{	TD_HacerTropa (TD_ClaseNueva, GIL_KDF);	};
instance TD_Mago4 (Npc_Default)	{	TD_HacerTropa (TD_ClaseNueva, GIL_KDF);	};
instance TD_Mago5 (Npc_Default)	{	TD_HacerTropa (TD_ClaseNueva, GIL_KDF);	};
instance TD_Mago6 (Npc_Default)	{	TD_HacerTropa (TD_ClaseNueva, GIL_KDF);	};
instance TD_Mago7 (Npc_Default)	{	TD_HacerTropa (TD_ClaseNueva, GIL_KDF);	};
instance TD_Mago8 (Npc_Default)	{	TD_HacerTropa (TD_ClaseNueva, GIL_KDF);	};
instance TD_Mago9 (Npc_Default)	{	TD_HacerTropa (TD_ClaseNueva, GIL_KDF);	};
instance TD_Mago10 (Npc_Default)	{	TD_HacerTropa (TD_ClaseNueva, GIL_KDF);	};
instance TD_Mago11 (Npc_Default)	{	TD_HacerTropa (TD_ClaseNueva, GIL_KDF);	};
instance TD_Mago12 (Npc_Default)	{	TD_HacerTropa (TD_ClaseNueva, GIL_KDF);	};

// De camino. Wld_RemoveNpc quita al primero que encuentra de esa instancia, vivo o muerto: por eso cada una tiene la suya, y
// no caben mas de TD_POR_TIPO de cada tipo. Seguidas y en el orden de TD_CLASE_*, con las criaturas detras (TD_TropaLibre).
const int TD_POR_TIPO			= 8;
instance TD_Paladin1 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_PALADIN, GIL_PAL);	};
instance TD_Paladin2 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_PALADIN, GIL_PAL);	};
instance TD_Paladin3 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_PALADIN, GIL_PAL);	};
instance TD_Paladin4 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_PALADIN, GIL_PAL);	};
instance TD_Paladin5 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_PALADIN, GIL_PAL);	};
instance TD_Paladin6 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_PALADIN, GIL_PAL);	};
instance TD_Paladin7 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_PALADIN, GIL_PAL);	};
instance TD_Paladin8 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_PALADIN, GIL_PAL);	};
instance TD_Mercenario1 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_MERCENARIO, GIL_PAL);	};
instance TD_Mercenario2 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_MERCENARIO, GIL_PAL);	};
instance TD_Mercenario3 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_MERCENARIO, GIL_PAL);	};
instance TD_Mercenario4 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_MERCENARIO, GIL_PAL);	};
instance TD_Mercenario5 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_MERCENARIO, GIL_PAL);	};
instance TD_Mercenario6 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_MERCENARIO, GIL_PAL);	};
instance TD_Mercenario7 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_MERCENARIO, GIL_PAL);	};
instance TD_Mercenario8 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_MERCENARIO, GIL_PAL);	};
instance TD_Pirata1 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_PIRATA, GIL_PAL);	};
instance TD_Pirata2 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_PIRATA, GIL_PAL);	};
instance TD_Pirata3 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_PIRATA, GIL_PAL);	};
instance TD_Pirata4 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_PIRATA, GIL_PAL);	};
instance TD_Pirata5 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_PIRATA, GIL_PAL);	};
instance TD_Pirata6 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_PIRATA, GIL_PAL);	};
instance TD_Pirata7 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_PIRATA, GIL_PAL);	};
instance TD_Pirata8 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_PIRATA, GIL_PAL);	};
instance TD_Templario1 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_TEMPLARIO, GIL_PAL);	};
instance TD_Templario2 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_TEMPLARIO, GIL_PAL);	};
instance TD_Templario3 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_TEMPLARIO, GIL_PAL);	};
instance TD_Templario4 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_TEMPLARIO, GIL_PAL);	};
instance TD_Templario5 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_TEMPLARIO, GIL_PAL);	};
instance TD_Templario6 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_TEMPLARIO, GIL_PAL);	};
instance TD_Templario7 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_TEMPLARIO, GIL_PAL);	};
instance TD_Templario8 (Npc_Default)	{	TD_HacerTropa (TD_CLASE_TEMPLARIO, GIL_PAL);	};
// Los gremios, los de las criaturas invocadas; quien es amigo de quien, en TD_Alianzas.
func void TD_HacerHuargo ()
{
	self.name							= "Huargo aliado";
	self.guild							= GIL_SUMMONED_WOLF;
	self.attribute[ATR_HITPOINTS_MAX]	= TD_VIDA_HUARGO + (TD_MAS_VIDA_TROPA * TD_MejorasRefuerzo);
	self.attribute[ATR_HITPOINTS]		= TD_VIDA_HUARGO + (TD_MAS_VIDA_TROPA * TD_MejorasRefuerzo);
	self.attribute[ATR_STRENGTH]		= TD_FUERZA_HUARGO + (TD_MAS_FUERZA * TD_MejorasRefuerzo);
	self.start_aistate					= ZS_TD_Aliado;
	if (TD_EsRelevo)					{	self.start_aistate = ZS_TD_Relevo;	};
	B_SetVisuals_Warg ();
	Npc_SetToFistMode (self);
};

func void TD_HacerGolem ()
{
	self.name							= "Golem aliado";
	self.guild							= GIL_SUMMONED_GOLEM;
	self.attribute[ATR_HITPOINTS_MAX]	= TD_VIDA_GOLEM + (TD_MAS_VIDA_TROPA * TD_MejorasRefuerzo);
	self.attribute[ATR_HITPOINTS]		= TD_VIDA_GOLEM + (TD_MAS_VIDA_TROPA * TD_MejorasRefuerzo);
	self.attribute[ATR_STRENGTH]		= TD_FUERZA_GOLEM + (TD_MAS_FUERZA * TD_MejorasRefuerzo);
	self.start_aistate					= ZS_TD_Aliado;
	if (TD_EsRelevo)					{	self.start_aistate = ZS_TD_Relevo;	};
	B_SetVisuals_StoneGolem ();
	Npc_SetToFistMode (self);
};

instance TD_Huargo1 (Mst_Default_Warg)	{	TD_HacerHuargo ();	};
instance TD_Huargo2 (Mst_Default_Warg)	{	TD_HacerHuargo ();	};
instance TD_Huargo3 (Mst_Default_Warg)	{	TD_HacerHuargo ();	};
instance TD_Huargo4 (Mst_Default_Warg)	{	TD_HacerHuargo ();	};
instance TD_Huargo5 (Mst_Default_Warg)	{	TD_HacerHuargo ();	};
instance TD_Huargo6 (Mst_Default_Warg)	{	TD_HacerHuargo ();	};
instance TD_Huargo7 (Mst_Default_Warg)	{	TD_HacerHuargo ();	};
instance TD_Huargo8 (Mst_Default_Warg)	{	TD_HacerHuargo ();	};
instance TD_Golem1 (Mst_Default_StoneGolem)	{	TD_HacerGolem ();	};
instance TD_Golem2 (Mst_Default_StoneGolem)	{	TD_HacerGolem ();	};
instance TD_Golem3 (Mst_Default_StoneGolem)	{	TD_HacerGolem ();	};
instance TD_Golem4 (Mst_Default_StoneGolem)	{	TD_HacerGolem ();	};
instance TD_Golem5 (Mst_Default_StoneGolem)	{	TD_HacerGolem ();	};
instance TD_Golem6 (Mst_Default_StoneGolem)	{	TD_HacerGolem ();	};
instance TD_Golem7 (Mst_Default_StoneGolem)	{	TD_HacerGolem ();	};
instance TD_Golem8 (Mst_Default_StoneGolem)	{	TD_HacerGolem ();	};

// El que invoca el nigromante: uno por torre, en el orden de TD_MagoN.
func void TD_HacerEsqueleto ()
{
	self.name							= "Esqueleto aliado";
	self.guild							= GIL_SUMMONED_SKELETON;
	self.attribute[ATR_HITPOINTS_MAX]	= TD_VIDA_ESQUELETO;
	self.attribute[ATR_HITPOINTS]		= TD_VIDA_ESQUELETO;
	self.attribute[ATR_STRENGTH]		= TD_FUERZA_ESQUELETO;
	self.start_aistate					= ZS_TD_Aliado;
	B_SetVisuals_Skeleton ();
	EquipItem (self, ItMw_2H_Sword_M_01);
};
instance TD_Esqueleto1 (Mst_Default_Skeleton)	{	TD_HacerEsqueleto ();	};
instance TD_Esqueleto2 (Mst_Default_Skeleton)	{	TD_HacerEsqueleto ();	};
instance TD_Esqueleto3 (Mst_Default_Skeleton)	{	TD_HacerEsqueleto ();	};
instance TD_Esqueleto4 (Mst_Default_Skeleton)	{	TD_HacerEsqueleto ();	};
instance TD_Esqueleto5 (Mst_Default_Skeleton)	{	TD_HacerEsqueleto ();	};
instance TD_Esqueleto6 (Mst_Default_Skeleton)	{	TD_HacerEsqueleto ();	};
instance TD_Esqueleto7 (Mst_Default_Skeleton)	{	TD_HacerEsqueleto ();	};
instance TD_Esqueleto8 (Mst_Default_Skeleton)	{	TD_HacerEsqueleto ();	};
instance TD_Esqueleto9 (Mst_Default_Skeleton)	{	TD_HacerEsqueleto ();	};
instance TD_Esqueleto10 (Mst_Default_Skeleton)	{	TD_HacerEsqueleto ();	};
instance TD_Esqueleto11 (Mst_Default_Skeleton)	{	TD_HacerEsqueleto ();	};
instance TD_Esqueleto12 (Mst_Default_Skeleton)	{	TD_HacerEsqueleto ();	};
// Dos para los que se levantan cuando cae una tropa de la faccion de Xardas (TD_VentajaCaida), y el del propio Xardas.
instance TD_Esqueleto13 (Mst_Default_Skeleton)	{	TD_HacerEsqueleto ();	};
instance TD_Esqueleto14 (Mst_Default_Skeleton)	{	TD_HacerEsqueleto ();	};
instance TD_Esqueleto15 (Mst_Default_Skeleton)	{	TD_HacerEsqueleto ();	};
