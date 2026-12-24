// ============================================================
//  TOWER DEFENSE: llevar tu a uno de los luchadores del camino
//  Archivo sin tildes a proposito: el juego lee Windows-1252, no UTF-8.
// ============================================================
//  El jugador ocupa el sitio del luchador: se viste como el y pelea con los controles de siempre.
//  Mientras, el luchador espera en el limbo, bajo el mapa, y es su bucle el que vigila al jugador.

// Si el jugador muere se acaba la partida, y un golpe puede quitar cientos de puntos: para el motor
// tiene siempre TD_VIDA_MOTOR, lo que le quitan se resta de la vida de verdad, y la maxima se ajusta
// para que la barra roja diga la proporcion buena.
const int TD_VIDA_MOTOR	= 10000;
const int TD_MANA_POR_S	= 10;	// el jugador si gasta mana; los NPC no

var int	TD_ControlVida;		// la de verdad; a 0, el luchador muere
var int	TD_ControlVidaMax;
var int	TD_Vistiendo;		// TRUE mientras el jugador se pone lo del luchador
var int	TD_Soltando;		// TRUE desde que se suelta hasta que se lo ha quitado
var int	TD_PideSoltar;		// TRUE si ha pulsado la tecla

func void TD_PonerVida ()
{
	hero.attribute[ATR_HITPOINTS]		= TD_VIDA_MOTOR;
	hero.attribute[ATR_HITPOINTS_MAX]	= (TD_VIDA_MOTOR * TD_ControlVidaMax) / TD_ControlVida;
};

func void TD_Desvestirse ()
{
	Npc_ClearAIQueue (hero);
	AI_StandUp (hero);
	AI_RemoveWeapon (hero);
	AI_UnequipWeapons (hero);
	AI_UnequipArmor (hero);
};

func void TD_SoltarControl ()
{
	// Mientras se viste no: quitarle una runa que aun no ha llegado a las teclas cierra el juego.
	if (TD_Controlando == FALSE) || (TD_Vistiendo) || (TD_Soltando)
	{
		return;
	};
	TD_Soltando	= TRUE;
	hero.guild	= GIL_NONE;		// los orcos dejan de verlo ya
	hero.flags	= NPC_FLAG_IMMORTAL;
	TD_Desvestirse ();
};

// La tecla del mapa (M), que el motor atiende con el jugador parado aunque tenga el arma en la mano.
// Esta funcion estaba en B_OnHotkey.d; devolver 0 es no abrir ningun mapa. Solo lo apunta, porque el
// motor vacia la cola del jugador nada mas volver de aqui.
func int PLAYER_HOTKEY_SCREEN_MAP ()
{
	TD_PideSoltar = TRUE;
	return 0;
};

// Quita al jugador lo prestado y le deja el oro, los contratos y las mejoras. El motor numera los objetos seguidos, sin separarlos por categorias.
func void TD_Vaciar (var int hueco)
{
	if (Npc_GetInvItemBySlot (hero, INV_WEAPON, hueco) == 0)
	{
		return;
	};
	if (item.mainflag & (ITEM_KAT_NF | ITEM_KAT_FF | ITEM_KAT_MUN | ITEM_KAT_ARMOR | ITEM_KAT_RUNE | ITEM_KAT_MAGIC))
	{
		Npc_RemoveInvItems (hero, Hlp_GetInstanceID (item), Npc_HasItems (hero, Hlp_GetInstanceID (item)));
	}
	else
	{
		hueco = hueco + 1;
	};
	TD_Vaciar (hueco);
};

// Las armas recogidas a los orcos: mientras lleva a un luchador no las tiene encima, o el juego le pondria la mejor.
var int	TD_Hachas;	var int	TD_HachasBuenas;	var int	TD_Espadas;	var int	TD_HachasJefe;

func int TD_Guardar (var int arma)
{
	var int cuantas;	cuantas = Npc_HasItems (hero, arma);
	if (cuantas > 0)	{	Npc_RemoveInvItems (hero, arma, cuantas);	};
	return cuantas;
};

func void TD_GuardarArmas ()
{
	TD_Hachas		= TD_Hachas + TD_Guardar (ItMw_2H_OrcAxe_03);
	TD_HachasBuenas	= TD_HachasBuenas + TD_Guardar (ItMw_2H_OrcAxe_04);
	TD_Espadas		= TD_Espadas + TD_Guardar (ItMw_2H_OrcSword_02);
	TD_HachasJefe	= TD_HachasJefe + TD_Guardar (ItMw_Schlachtaxt);
};

func void TD_DevolverArmas ()
{
	if (TD_Hachas > 0)			{	CreateInvItems (hero, ItMw_2H_OrcAxe_03, TD_Hachas);			};
	if (TD_HachasBuenas > 0)	{	CreateInvItems (hero, ItMw_2H_OrcAxe_04, TD_HachasBuenas);		};
	if (TD_Espadas > 0)			{	CreateInvItems (hero, ItMw_2H_OrcSword_02, TD_Espadas);			};
	if (TD_HachasJefe > 0)		{	CreateInvItems (hero, ItMw_Schlachtaxt, TD_HachasJefe);			};
	TD_Hachas = 0;	TD_HachasBuenas = 0;	TD_Espadas = 0;	TD_HachasJefe = 0;
};

func int TD_EsArmaOrca (var int arma)
{
	return (arma == ItMw_2H_OrcAxe_03) || (arma == ItMw_2H_OrcAxe_04) || (arma == ItMw_2H_OrcSword_02) || (arma == ItMw_Schlachtaxt);
};

// Las armas recogidas a los nuestros, a chatarra. Cada segundo, mientras es un espectro.
func void TD_Achatarrar (var int hueco)
{
	if (Npc_GetInvItemBySlot (hero, INV_WEAPON, hueco) == 0)
	{
		return;
	};
	var int arma;	arma = Hlp_GetInstanceID (item);
	if (item.mainflag & (ITEM_KAT_NF | ITEM_KAT_FF)) && (TD_EsArmaOrca (arma) == FALSE)
	{
		var int cuantas;	cuantas = TD_Guardar (arma);
		CreateInvItems (hero, TD_Chatarra, cuantas);
	}
	else
	{
		hueco = hueco + 1;
	};
	TD_Achatarrar (hueco);
};

// El jugador queda como lo crea PC_Hero.d.
func void TD_VolverEspiritu ()
{
	TD_GuardarArmas ();
	TD_Vaciar (0);
	TD_DevolverArmas ();
	hero.aivar[AIV_TD_Clase]			= 0;
	hero.aivar[AIV_TD_Oro]				= 0;	// lo que le guarda TD_ProtegerDeZona
	hero.attribute[ATR_STRENGTH]		= 10;
	hero.attribute[ATR_DEXTERITY]		= 10;
	hero.attribute[ATR_MANA_MAX]		= 10;
	hero.attribute[ATR_MANA]			= 10;
	hero.attribute[ATR_HITPOINTS_MAX]	= 40;
	hero.attribute[ATR_HITPOINTS]		= 40;
	hero.protection[PROT_BLUNT]			= 0;
	hero.protection[PROT_EDGE]			= 0;
	hero.protection[PROT_POINT]			= 0;
	hero.protection[PROT_FIRE]			= 0;
	hero.protection[PROT_MAGIC]			= 0;
	TD_Controlando	= FALSE;
	TD_Soltando		= FALSE;
};

// ---------- El tramo: con una tropa, el jugador no sale del trozo de camino de su puesto ----------
// Como si hubiera muros, pero sin colision, que tambien pararia a los orcos. Se le devuelve con
// AI_GotoWP, que echa a andar por el punto mas cercano: hay que darle la vuelta antes de que ese sea
// de otro tramo (el camino hace eses, y los hay a 8 m), o iria rodeando.
const int TD_TRAMO			= 3;	// puntos del camino, uno cada 4 m, a cada lado de su esquina
const int TD_ANCHO_TRAMO	= 330;	// en cm; lo que puede alejarse del punto mas cercano de su tramo...
const int TD_OTRO_TRAMO		= 50;	// ...y lo que le tiene que sacar al mas cercano de los demas
const int TD_MURO			= 350;	// en cm; si aun asi se aleja esto mas, se le lleva adentro de golpe
const int TD_CADA_VUELTAS	= 3;	// cuadros entre dos miradas
const int TD_NO_HAY_PUNTO	= 100000;	// mayor que cualquier distancia: el motor no conoce ese punto

var int		TD_TramoPunto;		// el lugar que ocupa en el camino la esquina de su puesto
var int		TD_Vueltas;
var int		TD_Volviendo;		// miradas desde que choco con el limite; 0: esta dentro; -1: recien tomado
var int		TD_CercaDist;		// lo que hay del jugador al punto de su tramo que tiene mas cerca,
var int		TD_OtroDist;		// al mas cercano de los demas,
var string	TD_Dentro;			// y el siguiente al suyo, hacia el puesto
var int		TD_FaltaDentro;

func string TD_Punto (var string nombre, var int n)
{
	if (n < 10)
	{
		nombre = ConcatStrings (nombre, "0");
	};
	return ConcatStrings (nombre, IntToString (n));
};

// Los puntos del camino se llaman TD_PASO_ y su lugar, salvo las esquinas, TD_CAMINO_ y su numero
// (mapa.py): donde falta un TD_PASO_ hay una esquina.
func void TD_BuscarTramo (var string puesto, var int lugar, var int esquina)
{
	var string punto;	punto = TD_Punto ("TD_PASO_", lugar);
	if (Npc_GetDistToWP (hero, punto) > TD_NO_HAY_PUNTO)
	{
		esquina	= esquina + 1;
		punto	= TD_Punto ("TD_CAMINO_", esquina);
		if (Hlp_StrCmp (punto, puesto))
		{
			TD_TramoPunto = lugar;
			return;
		};
	};
	if (lugar < 99)
	{
		TD_BuscarTramo (puesto, lugar + 1, esquina);
	};
};

// Recorre el camino entero. 'anterior' es el punto de la vuelta de antes.
func void TD_MirarCamino (var string anterior, var int lugar, var int esquina)
{
	var string punto;	punto = TD_Punto ("TD_PASO_", lugar);
	var int dist;		dist = Npc_GetDistToWP (hero, punto);
	if (dist > TD_NO_HAY_PUNTO)
	{
		esquina	= esquina + 1;
		punto	= TD_Punto ("TD_CAMINO_", esquina);
		dist	= Npc_GetDistToWP (hero, punto);
		if (dist > TD_NO_HAY_PUNTO)
		{
			return;		// se acabo el camino
		};
	};

	if (TD_FaltaDentro)
	{
		TD_Dentro		= punto;
		TD_FaltaDentro	= FALSE;
	};
	if (lugar < TD_TramoPunto - TD_TRAMO) || (lugar > TD_TramoPunto + TD_TRAMO)
	{
		if (dist < TD_OtroDist)
		{
			TD_OtroDist = dist;
		};
	}
	else if (dist < TD_CercaDist)
	{
		TD_CercaDist	= dist;
		TD_FaltaDentro	= lugar < TD_TramoPunto;
		TD_Dentro		= anterior;
		if (lugar == TD_TramoPunto)
		{
			TD_Dentro = punto;
		};
	};
	TD_MirarCamino (punto, lugar + 1, esquina);
};

// La llama en cada cuadro el luchador que espera en el limbo.
func void TD_VigilarTramo ()
{
	TD_Vueltas = TD_Vueltas + 1;
	if (TD_Vueltas < TD_CADA_VUELTAS) || (TD_TramoPunto == 0) || (TD_Vistiendo)
	{
		return;
	};
	TD_Vueltas = 0;

	TD_CercaDist	= TD_NO_HAY_PUNTO;
	TD_OtroDist		= TD_NO_HAY_PUNTO;
	TD_FaltaDentro	= FALSE;
	TD_MirarCamino ("", 1, 0);

	if (TD_CercaDist <= TD_ANCHO_TRAMO) && (TD_CercaDist + TD_OTRO_TRAMO <= TD_OtroDist)
	{
		TD_Volviendo = 0;
		return;
	};

	TD_Volviendo = TD_Volviendo + 1;
	if (TD_Volviendo == 0)
	{
		AI_Teleport (hero, TD_Dentro);		// lo ha tomado desde fuera del camino
		TD_Volviendo = 1;
	}
	else if (TD_CercaDist > TD_ANCHO_TRAMO + TD_MURO)
	{
		Npc_ClearAIQueue (hero);
		AI_Teleport (hero, TD_Dentro);
	}
	else if (TD_Volviendo == 1)
	{
		TD_Aviso ("Hasta aqui llega su tramo");
		Npc_ClearAIQueue (hero);
		AI_GotoWP (hero, TD_Dentro);
	}
	else if (TD_Volviendo > 20)
	{
		TD_Volviendo = 0;		// algo le ha cortado la vuelta: otro empujon
	};
};

// ---------- El luchador mientras lo lleva el jugador ----------
// AI_Teleport borra el estado y la cola del NPC, y el motor lo pone en su start_aistate: por eso los
// cambios de estado se hacen por ahi.
func void ZS_TD_Fuera ()
{
	self.flags = NPC_FLAG_IMMORTAL;		// los hechizos de zona llegan hasta el limbo: si muere, nadie quita la vida al jugador ni atiende la M
};

func int ZS_TD_Fuera_Loop ()
{
	if (TD_Soltando == FALSE)
	{
		TD_ControlVida = TD_ControlVida + hero.attribute[ATR_HITPOINTS] - TD_VIDA_MOTOR;
		if (TD_ControlVida > TD_ControlVidaMax)
		{
			TD_ControlVida = TD_ControlVidaMax;
		};
		if (TD_ControlVida <= 0) && (TD_Vistiendo)
		{
			TD_ControlVida = 1;
		};
		if (TD_ControlVida <= 0)
		{
			TD_ControlVida = 0;
			TD_Aviso ("Tu luchador ha caido");
			TD_SoltarControl ();
			Npc_SetStateTime (self, 0);
			return LOOP_CONTINUE;
		};
		TD_PonerVida ();
		TD_VigilarTramo ();
		if (TD_Vistiendo) && (Npc_GetStateTime (self) >= 1)
		{
			TD_Vistiendo = FALSE;
			AI_RemoveWeapon (hero);		// para poner las runas en las teclas ha tenido que sacarlas
		};
		if ((TD_Terminado) || (TD_PideSoltar)) && (TD_Vistiendo == FALSE)		// antes, el reloj volveria a 0 y no acabaria nunca de vestirse
		{
			TD_SoltarControl ();
			Npc_SetStateTime (self, 0);
		};
		return LOOP_CONTINUE;
	};

	if (Npc_IsInFightMode (hero, FMODE_NONE)) && (Npc_HasEquippedArmor (hero) == FALSE)
	{
		TD_VolverEspiritu ();
		self.start_aistate = ZS_TD_Vuelta;
		if (TD_ControlVida > 0)
		{
			AI_Teleport (self, self.wp);
		}
		else
		{
			AI_Teleport (self, Npc_GetNearestWP (hero));	// su cuerpo queda donde ha caido
		};
	}
	else if (Npc_GetStateTime (self) >= 2)
	{
		TD_Desvestirse ();		// algo le ha vaciado la cola a medias
		Npc_SetStateTime (self, 0);
	};
	return LOOP_CONTINUE;
};

func void ZS_TD_Fuera_End ()
{
};

func void ZS_TD_Vuelta ()
{
	self.flags = 0;
	self.start_aistate = ZS_TD_Aliado;
	Npc_ChangeAttribute (self, ATR_HITPOINTS, TD_ControlVida - self.attribute[ATR_HITPOINTS]);	// si se le acabo, muere
};

// ---------- Tomar el control ----------
func int TD_EsControlable (var C_Npc tropa)
{
	// Solo los luchadores del camino: ni lider, ni guardaespaldas, ni torres, ni criaturas.
	var int quien;	quien = Hlp_GetInstanceID (tropa) - TD_Paladin1;
	return (quien >= 0) && (quien < 4 * TD_POR_TIPO);
};

func void TD_TomarControl (var C_Npc tropa)
{
	if (TD_Controlando)
	{
		TD_Aviso ("Suelta antes al que llevas (M)");
		return;
	};
	if (TD_Terminado) || (TD_EsControlable (tropa) == FALSE)
	{
		return;
	};
	TD_Controlando	= TRUE;
	TD_PideSoltar	= FALSE;
	TD_Vistiendo	= TRUE;
	TD_Soltando		= FALSE;
	hero.guild		= tropa.guild;
	hero.flags		= 0;
	TD_GuardarArmas ();
	TD_VestirTropa (hero, tropa.aivar[AIV_TD_Clase], tropa.aivar[AIV_TD_Arma], tropa.aivar[AIV_TD_Armadura], tropa.aivar[AIV_TD_Tecnica]);
	TD_ControlVidaMax	= tropa.attribute[ATR_HITPOINTS_MAX];
	TD_ControlVida		= tropa.attribute[ATR_HITPOINTS];
	TD_PonerVida ();
	TD_TramoPunto		= 0;
	TD_Volviendo		= -1;
	TD_BuscarTramo (tropa.wp, 1, 0);

	if (Npc_IsInState (tropa, ZS_Talk))
	{
		tropa.aivar[AIV_INVINCIBLE]	= FALSE;
		hero.aivar[AIV_INVINCIBLE]	= FALSE;
		AI_StopProcessInfos (tropa);
	}
	else
	{
		Npc_ClearAIQueue (tropa);
	};
	B_ClearPerceptions (tropa);
	tropa.flags = NPC_FLAG_IMMORTAL;
	tropa.start_aistate = ZS_TD_Fuera;
	AI_Teleport (tropa, "TD_LIMBO");
	TD_Aviso (ConcatStrings ("Ahora llevas a: ", tropa.name));
};

// Percepcion de una tropa que esta peleando: hablarle es tomar el control, sin dialogo.
func void TD_HablarPeleando ()
{
	TD_TomarControl (self);
};

// Cada segundo, desde el reloj de la partida.
func void TD_TickControl ()
{
	if (TD_Controlando == FALSE)
	{
		// No puede morir, y su gremio es amigo de todos. Sin NPC_FLAG_GHOST: un cuerpo translucido
		// gasta poligonos de los que el motor solo admite 2048 por cuadro.
		hero.flags = NPC_FLAG_IMMORTAL;
		TD_Achatarrar (0);
		return;
	};
	if (TD_Soltando)
	{
		return;
	};
	TD_ProtegerDeZona (hero);
	Npc_ChangeAttribute (hero, ATR_MANA, TD_MANA_POR_S);
	PrintScreen ("M, parado: volver a ser un espectro", -1, 95, FONT_ScreenSmall, 1);
};
