// ============================================================
//  TOWER DEFENSE: hechizos y habilidades de los orcos (se compila antes que B_SelectSpell.d)
//  Archivo sin tildes a proposito: el juego lee Windows-1252, no UTF-8.
// ============================================================

// Siguen a las de TD_Comun.d. Del Caudillo en adelante, jefes de oleada: el de la 8, el de la 3 y el de la 5.
const int TD_ORCO_GRAN_CHAMAN	= 26;
const int TD_ORCO_GENERAL		= 27;

const int TD_VISTA_CHAMAN		= 900;	// en cm; menos que TD_ALCANCE: las torres alcanzan a quien se para a disparar
const int TD_PACIENCIA			= 12;	// segundos que dispara de lejos, le de o no, antes de acercarse
const int TD_CADA_RAYO			= 3;	// segundos de pelea entre los hechizos fuertes de un mago, que hacen de dano su fuerza
const int TD_CADA_HABILIDAD		= 9;	// segundos de pelea entre curas o congelaciones
const int TD_CADA_GRITO			= 5;	// lo mismo entre gritos o golpes de tierra: son unos 10 de verdad, porque
									// mientras un orco da un golpe no se le cuenta el tiempo
const int TD_CURA				= 8;	// por ciento de la vida maxima del chaman, a quien cure
const int TD_HELADO				= 3;	// segundos que dura una congelacion
const int TD_FUERZA_GRITO		= 20;	// la que gana, en cada grito del general, el mismo y el orco mas cercano
const int TD_DANO_TEMBLOR		= 200;	// no hay armadura que lo pare
const int TD_RADIO_TEMBLOR		= 500;	// en cm
const int TD_FURIA_ORCO			= 40;	// por ciento de fuerza que da la furia

// Los jefes de oleada piden refuerzos dos veces, como los guardaespaldas del lider: por ciento de vida, y cuantos vienen.
// Pocos: salen a su lado, y si eso es encima del lider, las torres ya han caido.
const int TD_REFUERZO_PCT_1		= 60;	const int TD_REFUERZO_1		= 2;
const int TD_REFUERZO_PCT_2		= 30;	const int TD_REFUERZO_2		= 3;
const int TD_SEG_ESCUDO			= 6;	// lo que dura el del Gran chaman en cada llamada
const int TD_MAS_CORAZA			= 40;	// lo que gana el General contra armas y flechas en cada una

// Aivars de un orco: AIV_TD_Carga, segundos de pelea desde su ultima habilidad; AIV_TD_Aux1, para
// contarlos; AIV_TD_Aux2, segundos que lleva un mago disparando de lejos o, en los demas, TRUE
// cuando ya han entrado en furia; AIV_TD_Arma, su numero si es especial (0: guerrero o chaman
// corriente); AIV_TD_Tecnica, las veces que un jefe ha pedido refuerzos; AIV_TD_Armadura, cuando se le acaba el escudo.

// ---------- Para la barra del mini-jefe ----------
var int		TD_JefeVida;
var int		TD_JefeVidaMax;		// 0: no hay
var string	TD_JefeNombre;
var int		TD_JefeNumero;		// el AIV_TD_Arma de quien sale en la barra
var int		TD_Especiales;		// cuantos se han creado, para numerarlos

var int		TD_MusicaOrca;		// tema del jefe que hay en el campo: 2, Gran chaman; 3, General; 4, Caudillo; 0, ninguno

func string TD_NombreOrco (var int clase)
{
	if (clase == TD_ORCO_BERSERKER)	{	return "Berserker orco";	};
	if (clase == TD_ORCO_ACORAZADO)	{	return "Orco acorazado";	};
	if (clase == TD_ORCO_CHAMAN)	{	return "Chaman de fuego";	};
	if (clase == TD_ORCO_HIELO)		{	return "Chaman de hielo";	};
	if (clase == TD_ORCO_CAUDILLO)	{	return "Caudillo orco";		};
	if (clase == TD_ORCO_GRAN_CHAMAN)	{	return "Gran chaman";	};
	if (clase == TD_ORCO_GENERAL)	{	return "General orco";		};
	if (clase == TD_ORCO_BRUJO)		{	return "Chaman orco";		};
	return "Guerrero orco";
};

// Al pelear y al recibir un golpe: la vida en su nombre y en la barra. La barra es del primer especial
// que pelea y la conserva hasta morir, para que no salte de uno a otro; un jefe se la quita a cualquiera.
func void TD_MostrarVida ()
{
	self.name = TD_NombreConVida (self, TD_NombreOrco (self.aivar[AIV_TD_Clase]));
	if (self.aivar[AIV_TD_Arma] == 0)
	{
		return;
	};
	if (TD_JefeVidaMax == 0) || (self.aivar[AIV_TD_Clase] >= TD_ORCO_CAUDILLO)
	{
		TD_JefeNumero = self.aivar[AIV_TD_Arma];
	};
	if (TD_JefeNumero == self.aivar[AIV_TD_Arma])
	{
		TD_JefeVida		= self.attribute[ATR_HITPOINTS];
		TD_JefeVidaMax	= self.attribute[ATR_HITPOINTS_MAX];
		TD_JefeNombre	= TD_NombreOrco (self.aivar[AIV_TD_Clase]);
	};
};

// Desde ZS_Dead.d, que tambien se ejecuta al cargar partida, con el muerto en 'self'.
func void TD_SoltarBarra ()
{
	if (self.guild != GIL_ORC) || (self.aivar[AIV_TD_Oro] == 0)
	{
		return;
	};
	if (self.aivar[AIV_TD_Arma] > 0) && (self.aivar[AIV_TD_Arma] == TD_JefeNumero)
	{
		TD_JefeVidaMax = 0;
	};
	if (self.aivar[AIV_TD_Clase] >= TD_ORCO_CAUDILLO)
	{
		TD_MusicaOrca = 0;
	};
};

func int TD_EsChaman (var C_Npc slf)
{
	return (slf.aivar[AIV_TD_Clase] == TD_ORCO_CHAMAN) || (slf.aivar[AIV_TD_Clase] == TD_ORCO_GRAN_CHAMAN);
};

func int TD_EsMagoOrco (var C_Npc slf)
{
	return (TD_EsChaman (slf)) || (slf.aivar[AIV_TD_Clase] == TD_ORCO_HIELO) || (slf.aivar[AIV_TD_Clase] == TD_ORCO_BRUJO);
};

// La llama B_SelectSpell: TRUE si ha preparado un hechizo, FALSE para que use el arma.
func int TD_HechizoOrco (var C_Npc slf, var C_Npc oth)
{
	if (TD_EsChaman (slf)) || (slf.aivar[AIV_TD_Clase] == TD_ORCO_BRUJO)
	{
		if (Npc_HasItems (slf, ItRu_InstantFireball) == 0)	{	CreateInvItems (slf, ItRu_InstantFireball, 1);	};
		B_ReadySpell (slf, SPL_InstantFireball, SPL_Cost_InstantFireball);
		return TRUE;
	};
	if (slf.aivar[AIV_TD_Clase] == TD_ORCO_HIELO)
	{
		if (Npc_HasItems (slf, ItRu_Icebolt) == 0)	{	CreateInvItems (slf, ItRu_Icebolt, 1);	};
		B_ReadySpell (slf, SPL_IceBolt, SPL_Cost_IceBolt);
		return TRUE;
	};
	return FALSE;
};

// ============================================================
//  HABILIDADES PROPIAS, con efectos del juego
// ============================================================

// Berserker y Caudillo, una sola vez, por debajo de media vida: mas fuerza y golpes mas seguidos.
func void TD_Enfurecer ()
{
	if ((self.aivar[AIV_TD_Clase] != TD_ORCO_BERSERKER) && (self.aivar[AIV_TD_Clase] != TD_ORCO_CAUDILLO))
	|| (self.aivar[AIV_TD_Aux2])
	|| (self.attribute[ATR_HITPOINTS] * 2 > self.attribute[ATR_HITPOINTS_MAX])
	{
		return;
	};
	self.aivar[AIV_TD_Aux2]		= TRUE;
	self.attribute[ATR_STRENGTH]	= (self.attribute[ATR_STRENGTH] * (100 + TD_FURIA_ORCO)) / 100;
	self.fight_tactic			= FAI_DEMON;	// encadena los golpes; FAI_ORC espera la mitad de las veces
	Wld_PlayEffect ("spellFX_INCOVATION_RED", self, self, 0, 0, 0, FALSE);
	Wld_PlayEffect ("VOB_MAGICBURN", self, self, 0, 0, 0, FALSE);
	Snd_Play3d (self, "ORC_Angry");
	TD_Aviso (ConcatStrings (TD_NombreOrco (self.aivar[AIV_TD_Clase]), ": entra en furia"));
};

func void TD_CurarOrco (var C_Npc orco)
{
	Npc_ChangeAttribute (orco, ATR_HITPOINTS, (self.attribute[ATR_HITPOINTS_MAX] * TD_CURA) / 100);
	Wld_PlayEffect ("spellFX_Heal_ORIGIN", orco, orco, 0, 0, 0, FALSE);
};

// El orco vivo mas cercano; lo deja en 'other'.
func int TD_HayOrco ()
{
	Npc_PerceiveAll (self);
	if (Wld_DetectNpc (self, -1, ZS_TD_PeleaBestia, GIL_ORC)) || (Wld_DetectNpc (self, -1, ZS_TD_Orco, GIL_ORC))
	{
		return TRUE;
	};
	return FALSE;
};

func void TD_CurarCercano ()
{
	if (TD_HayOrco ())
	{
		if (other.attribute[ATR_HITPOINTS] < other.attribute[ATR_HITPOINTS_MAX]) && (Npc_IsDead (other) == FALSE)
		{
			TD_CurarOrco (other);
			return;
		};
	};
	TD_CurarOrco (self);
};

func void TD_Grito ()
{
	AI_PlayAni (self, "T_WARN");
	Snd_Play3d (self, "ORC_Angry");
	Wld_PlayEffect ("spellFX_INCOVATION_RED", self, self, 0, 0, 0, FALSE);
	self.attribute[ATR_STRENGTH] = self.attribute[ATR_STRENGTH] + TD_FUERZA_GRITO;
	if (TD_HayOrco ())
	{
		other.attribute[ATR_STRENGTH] = other.attribute[ATR_STRENGTH] + TD_FUERZA_GRITO;
	};
};

// Al jugador no, que perderia el mando; ni al que habla con el, que dejaria el dialogo a medias; ni al lider, ni a las
// criaturas, que no tienen la animacion.
func void TD_Helar (var C_Npc npc)
{
	if (Npc_IsPlayer (npc)) || (npc.aivar[AIV_INVINCIBLE]) || (npc.guild > GIL_SEPERATOR_HUM) || (Hlp_GetInstanceID (npc) == Hlp_GetInstanceID (TD_Guardian)) || (C_NpcIsDown (npc))
	{
		return;
	};
	Npc_ClearAIQueue (npc);
	B_ClearPerceptions (npc);
	AI_StartState (npc, ZS_TD_Helado, 0, "");
};

// Golpea al mas cercano de los que queden en GIL_PAL y lo deja en 'other'.
func int TD_Sacudir ()
{
	if (Wld_DetectNpc (self, -1, NOFUNC, GIL_PAL))
	{
		if (Npc_GetDistToNpc (self, other) <= TD_RADIO_TEMBLOR) && (C_NpcIsDown (other) == FALSE)
		{
			B_MagicHurtNpc (self, other, TD_DANO_TEMBLOR);
			Wld_PlayEffect ("spellFX_Windfist_COLLIDEDYNFX", other, other, 0, 0, 0, FALSE);
			return TRUE;
		};
	};
	return FALSE;
};

// Hasta tres victimas. El motor solo sabe dar el mas cercano de un gremio: a quien ya ha recibido se
// le saca un momento del suyo.
func void TD_Temblor ()
{
	var C_Npc a;
	var C_Npc b;
	AI_PlayAni (self, "T_WARN");
	Wld_PlayEffect ("FX_EarthQuake", self, self, 0, 0, 0, FALSE);
	Wld_PlayEffect ("spellFX_Fear_GROUND", self, self, 0, 0, 0, FALSE);
	Npc_PerceiveAll (self);
	if (TD_Sacudir ())
	{
		a = Hlp_GetNpc (other);
		Npc_SetTrueGuild (a, GIL_NONE);
		if (TD_Sacudir ())
		{
			b = Hlp_GetNpc (other);
			Npc_SetTrueGuild (b, GIL_NONE);
			TD_Sacudir ();
			Npc_SetTrueGuild (b, GIL_PAL);
		};
		Npc_SetTrueGuild (a, GIL_PAL);
	};
};

// Un jefe que baja de TD_REFUERZO_PCT_*: llama a los suyos, que van saliendo a su lado (TD_InvocarRefuerzo), y hace lo suyo.
func void TD_FaseJefe ()
{
	if (self.flags == NPC_FLAG_IMMORTAL) && (self.aivar[AIV_TD_Clase] == TD_ORCO_GRAN_CHAMAN) && (TD_Latido >= self.aivar[AIV_TD_Armadura])
	{
		self.flags = 0;
	};
	if (self.aivar[AIV_TD_Clase] < TD_ORCO_CAUDILLO) || (self.aivar[AIV_TD_Tecnica] >= 2) || (self.attribute[ATR_HITPOINTS] <= 0)
	{
		return;
	};
	var int pct;		pct		= TD_REFUERZO_PCT_1;
	var int cuantos;	cuantos	= TD_REFUERZO_1;
	if (self.aivar[AIV_TD_Tecnica] == 1)
	{
		pct		= TD_REFUERZO_PCT_2;
		cuantos	= TD_REFUERZO_2;
	};
	if (self.attribute[ATR_HITPOINTS] > (self.attribute[ATR_HITPOINTS_MAX] / 100) * pct)
	{
		return;
	};
	self.aivar[AIV_TD_Tecnica]	= self.aivar[AIV_TD_Tecnica] + 1;
	TD_Refuerzos				= TD_Refuerzos + cuantos;
	Snd_Play3d (self, "ORC_Angry");
	TD_Aviso (ConcatStrings (TD_NombreOrco (self.aivar[AIV_TD_Clase]), ": llama refuerzos"));

	if (self.aivar[AIV_TD_Clase] == TD_ORCO_GRAN_CHAMAN)
	{
		self.flags					= NPC_FLAG_IMMORTAL;
		self.aivar[AIV_TD_Armadura]	= TD_Latido + TD_SEG_ESCUDO;
		Wld_PlayEffect ("spellFX_INCOVATION_BLUE", self, self, 0, 0, 0, FALSE);
	}
	else if (self.aivar[AIV_TD_Clase] == TD_ORCO_GENERAL)
	{
		self.protection[PROT_EDGE]	= self.protection[PROT_EDGE] + TD_MAS_CORAZA;
		self.protection[PROT_BLUNT]	= self.protection[PROT_BLUNT] + TD_MAS_CORAZA;
		self.protection[PROT_POINT]	= self.protection[PROT_POINT] + TD_MAS_CORAZA;
		Wld_PlayEffect ("spellFX_INCOVATION_RED", self, self, 0, 0, 0, FALSE);
	}
	else
	{
		TD_Temblor ();
	};
};

// ============================================================
//  Una vez por vuelta del bucle, andando y peleando, con el orco en 'self'. Andando, el bucle solo da
//  una vuelta por tramo: la orden de ir al paladin dura hasta que algo la corta.
// ============================================================
func void TD_TickOrco ()
{
	TD_Enfurecer ();
	TD_FaseJefe ();

	if (Npc_IsInState (self, ZS_TD_PeleaBestia) == FALSE)
	{
		if (TD_EsMagoOrco (self))
		{
			self.senses_range = TD_VISTA_CHAMAN;
			if (self.aivar[AIV_TD_Aux2] >= TD_PACIENCIA)
			{
				self.senses_range = TD_CUERPO_A_CUERPO;
			};
			self.aivar[AIV_FightDistCancel]	= self.senses_range + TD_MARGEN;
		}
		else if (self.aivar[AIV_TD_Arma] > 0)
		{
			// Son grandes y sus saltos largos: que vuelvan a por su rival en vez de pasar de largo.
			self.aivar[AIV_FightDistCancel]	= TD_VISTA_CHAMAN;
		};
		Npc_PercEnable (self, PERC_ASSESSDAMAGE, TD_GolpeOrco);
		return;
	};

	TD_MostrarVida ();

	// La pelea original pone a cero el tiempo del estado cada vez que llega a 1: se cuentan esos unos.
	if (Npc_GetStateTime (self) == self.aivar[AIV_TD_Aux1])
	{
		return;
	};
	self.aivar[AIV_TD_Aux1] = Npc_GetStateTime (self);
	Npc_GetTarget (self);
	if (self.aivar[AIV_TD_Aux1] == 0) || (Hlp_IsValidNpc (other) == FALSE)
	{
		return;
	};
	self.aivar[AIV_TD_Carga] = self.aivar[AIV_TD_Carga] + 1;

	if (TD_EsMagoOrco (self))
	{
		// Al acabarsele la paciencia sigue andando hasta tener a alguien donde los luchadores, que no
		// se mueven de su puesto, puedan pegarle: nunca se queda lejos para siempre.
		self.aivar[AIV_TD_Aux2] = self.aivar[AIV_TD_Aux2] + 1;
		if (Npc_GetDistToNpc (self, other) <= TD_CUERPO_A_CUERPO + TD_MARGEN)
		{
			self.aivar[AIV_TD_Aux2] = 0;
		}
		else if (self.aivar[AIV_TD_Aux2] >= TD_PACIENCIA)
		{
			self.aivar[AIV_FightDistCancel] = 0;		// TD_HayRival da por acabada la pelea
			return;
		};

		if (self.aivar[AIV_TD_Carga] % TD_CADA_RAYO == 0) && (self.aivar[AIV_TD_Arma] > 0) && (C_NpcIsDown (other) == FALSE)
		{
			if (TD_EsChaman (self))
			{
				Wld_PlayEffect ("spellFX_Deathbolt", self, other, 2, self.attribute[ATR_STRENGTH], DAM_MAGIC, TRUE);
			}
			else
			{
				Wld_PlayEffect ("spellFX_Icebolt", self, other, 2, self.attribute[ATR_STRENGTH], DAM_MAGIC, TRUE);
			};
		};
	};

	var int cada;	cada = TD_CADA_GRITO;
	if (TD_EsMagoOrco (self))
	{
		cada = TD_CADA_HABILIDAD;
	};
	if (self.aivar[AIV_TD_Carga] >= cada)
	{
		self.aivar[AIV_TD_Carga] = 0;
		if (self.aivar[AIV_TD_Clase] == TD_ORCO_GRAN_CHAMAN) && (Hlp_Random (2) == 0)
		{
			TD_Temblor ();
		}
		else if (TD_EsChaman (self))
		{
			TD_CurarCercano ();
		}
		else if (self.aivar[AIV_TD_Clase] == TD_ORCO_HIELO)
		{
			TD_Helar (other);
		}
		else if (self.aivar[AIV_TD_Clase] == TD_ORCO_CAUDILLO)
		{
			TD_Temblor ();
		}
		else if (self.aivar[AIV_TD_Clase] == TD_ORCO_GENERAL)
		{
			TD_Grito ();
		};
	};
};

// Congelado por un chaman de hielo. La congelacion original dura 19 s y activa percepciones que
// sacan a los nuestros de su puesto; al acabar esta, el motor lo devuelve al suyo.
func void ZS_TD_Helado ()
{
	AI_PlayAni (self, "T_STAND_2_FREEZE_VICTIM");
	Wld_PlayEffect ("spellFX_IceCube_COLLIDE", self, self, 0, 0, 0, FALSE);
};

func int ZS_TD_Helado_Loop ()
{
	if (Npc_GetStateTime (self) >= TD_HELADO)
	{
		Npc_ClearAIQueue (self);
		AI_StandUp (self);
		return LOOP_END;
	};
	return LOOP_CONTINUE;
};

func void ZS_TD_Helado_End ()
{
};
