// ============================================================
//  TOWER DEFENSE: maestro de obras, dificultad y reloj de la partida
//  Archivo sin tildes a proposito: el juego lee Windows-1252, no UTF-8.
// ============================================================
//  El orden de todos los archivos esta en Gothic.src: el motor exige declarar antes de llamar.

// ============================================================
//  MAESTRO DE OBRAS: vende tropas y mejoras generales
// ============================================================
instance TD_Maestro (Npc_Default)
{
	name			= "Maestro de obras";
	guild			= GIL_NONE;
	voice			= 4;
	flags			= NPC_FLAG_IMMORTAL;
	npctype			= NPCTYPE_MAIN;
	start_aistate	= ZS_TD_Maestro;

	B_SetNpcVisual (self, MALE, "Hum_Head_Bald", Face_N_Tough_Okyl, BodyTex_N, ITAR_SMITH);
	CreateInvItems (self, TD_ContratoArquero, 99);
	CreateInvItems (self, TD_ContratoBallestero, 99);
	CreateInvItems (self, TD_ContratoHuargo, 99);
	CreateInvItems (self, TD_ContratoGolem, 99);
};

func void ZS_TD_Maestro ()
{
	Npc_PercEnable (self, PERC_ASSESSTALK, B_AssessTalk);
};

func int ZS_TD_Maestro_Loop ()
{
	TD_AlPuesto ();
	if (TD_Faccion == 0)
	{
		// Abre el dialogo por su cuenta: lo primero de la partida es elegir la dificultad y la faccion.
		AI_Wait (self, 1);
		self.aivar[AIV_NpcStartedTalk] = TRUE;	// sin esto el heroe saluda antes en voz alta
		Npc_SendSinglePerc (hero, self, PERC_ASSESSTALK);
	};
	return LOOP_CONTINUE;
};

func void ZS_TD_Maestro_End ()
{
};

instance DIA_TD_Dificultad (C_Info)
{
	npc			= TD_Maestro;
	nr			= 1;
	condition	= DIA_TD_Dificultad_Falta;
	information	= DIA_TD_Dificultad_Info;
	permanent	= TRUE;
	important	= TRUE;
};

instance DIA_TD_Salir (C_Info)
{
	npc			= TD_Maestro;
	nr			= 999;
	condition	= DIA_TD_Siempre;
	information	= DIA_TD_Salir_Info;
	permanent	= TRUE;
	description	= DIALOG_ENDE;
};

instance DIA_TD_Tropas (C_Info)
{
	npc			= TD_Maestro;
	nr			= 1;
	condition	= DIA_TD_Siempre;
	information	= DIA_TD_Tropas_Info;
	permanent	= TRUE;
	trade		= TRUE;		// abre la ventana de comercio del juego
	description	= "Arqueros, ballesteros, huargos y golems.";
};

instance DIA_TD_Empezar (C_Info)
{
	npc			= TD_Maestro;
	nr			= 0;		// lo primero de la lista: con cuenta atras o sin ella, se empieza cuando se quiera
	condition	= DIA_TD_Empezar_Si;
	information	= DIA_TD_Empezar_Info;
	permanent	= TRUE;
	description	= "Que venga la siguiente oleada.";
};

func int DIA_TD_Siempre ()
{
	return TRUE;
};

func int DIA_TD_Dificultad_Falta ()
{
	return TD_Faccion == 0;
};

func void DIA_TD_Dificultad_Info ()
{
	Info_ClearChoices (DIA_TD_Dificultad);	// la ultima en anadirse sale arriba
	Info_AddChoice (DIA_TD_Dificultad, "Gothic: 30 s, un especial mas por oleada y orcos mucho mas duros", DIA_TD_Gothic);
	Info_AddChoice (DIA_TD_Dificultad, "Dificil: 60 s, orcos mas duros y algo menos de oro", DIA_TD_Dificil);
	Info_AddChoice (DIA_TD_Dificultad, "Normal: 90 s para prepararte entre oleadas", DIA_TD_Normal);
	Info_AddChoice (DIA_TD_Dificultad, "Facil: sin prisa (tu llamas a cada oleada), orcos debiles y mas oro", DIA_TD_Facil);
};

func void TD_ElegirDificultad (var string nombre, var int pctVida, var int pctFuerza, var int pctOro, var int extra, var int pausa)
{
	TD_Dificultad	= nombre;
	TD_PctVida		= pctVida;
	TD_PctFuerza	= pctFuerza;
	TD_PctOro		= pctOro;
	TD_OrcosExtra	= extra;
	TD_Pausa		= pausa;
	TD_AbrirFacciones ();		// el segundo paso, en TD_Lider.d; con el arranca la partida
};

func void DIA_TD_Facil ()	{	TD_ElegirDificultad ("Facil", 75, 90, 130, 0, 0);		};
func void DIA_TD_Normal ()	{	TD_ElegirDificultad ("Normal", 100, 100, 100, 0, 90);	};
func void DIA_TD_Dificil ()	{	TD_ElegirDificultad ("Dificil", 110, 106, 95, 0, 60);	};
func void DIA_TD_Gothic ()	{	TD_ElegirDificultad ("Gothic", 138, 120, 95, 1, 30);	};

func void DIA_TD_Salir_Info ()
{
	AI_StopProcessInfos (self);
};

func void DIA_TD_Tropas_Info ()
{
};

func int DIA_TD_Empezar_Si ()
{
	return TD_Preparando;
};

func void DIA_TD_Empezar_Info ()
{
	AI_StopProcessInfos (self);
	TD_Preparando	= FALSE;
	TD_Espera		= 0;
};

// ============================================================
//  CHAMAN: invoca las oleadas; su bucle es el reloj de la partida
// ============================================================
instance TD_Chaman (Mst_Default_OrcWarrior)
{
	name			= "Chaman invocador";
	guild			= GIL_FRIENDLY_ORC;		// si no, las torres le disparan sin parar: es inmortal
	flags			= NPC_FLAG_IMMORTAL;
	senses_range	= 10000;	// cubre el mapa entero
	start_aistate	= ZS_TD_Chaman;

	B_SetVisuals_OrcShaman ();
};

// Una vez por segundo. Arriba en el centro (lineas 1 a 4) pinta el juego la barra de a quien enfocas.
func void TD_Marcador ()
{
	var C_Npc lider;	lider = Hlp_GetNpc (TD_Guardian);
	if (Hlp_IsValidNpc (lider))
	{
		TD_PintarBarra (lider.name, lider.attribute[ATR_HITPOINTS], lider.attribute[ATR_HITPOINTS_MAX], 5, FALSE);
	};
	TD_PintarBarra (TD_JefeNombre, TD_JefeVida, TD_JefeVidaMax, 9, TRUE);

	var string texto;
	texto = ConcatStrings ("Oleada ", IntToString (TD_Oleada));
	texto = ConcatStrings (texto, " de ");
	texto = ConcatStrings (texto, IntToString (TD_OLEADAS));
	texto = ConcatStrings (texto, " - ");
	texto = ConcatStrings (texto, TD_Dificultad);
	TD_Pintar (texto, 1, 1);
	texto = ConcatStrings ("Orcos: ", IntToString (TD_Vivos + TD_PorSalir + TD_Refuerzos));
	TD_Pintar (texto, 1, 4);
	texto = ConcatStrings ("Oro: ", IntToString (Npc_HasItems (hero, ItMi_Gold)));
	TD_Pintar (texto, 1, 7);

	if (TD_Preparando)
	{
		if (TD_Pausa > 0)
		{
			texto = ConcatStrings ("La oleada empieza en ", IntToString (TD_Espera));
			texto = ConcatStrings (texto, " s");
			TD_Pintar (texto, -1, 14);
		};
		TD_Pintar ("Cuando estes listo, dile al maestro que venga la oleada", -1, 17);
	};

	// Justo encima de la barra de vida del juego, abajo a la izquierda.
	texto = "Espiritu: inmortal";
	if (TD_Controlando)
	{
		texto = TD_Fraccion ("Vida  ", TD_ControlVida, TD_ControlVidaMax);
		texto = ConcatStrings (texto, "     ");
		texto = ConcatStrings (texto, "Mana  ");
		texto = TD_Fraccion (texto, hero.attribute[ATR_MANA], hero.attribute[ATR_MANA_MAX]);
	};
	TD_Pintar (texto, 1, 93);
};

// Direcciones de Gothic2.exe 2.6, y numeros en coma flotante.
const int TD_DIR_SALE		= 9153744;		// 0x8BACD0: a cuantos cm aparecen los personajes; detras, a cuantos se duermen
const int TD_DIR_DUERME		= 9153748;
const int TD_DIR_CIELO		= 10071180;		// 0x99AC8C: el cielo que se esta pintando
const int TD_CIELO_LLUEVE	= 1704;			// 0x6A8: en que momento del dia empieza a llover, y detras, en cual acaba
const int TD_4500			= 1166843904;
const int TD_12000			= 1178304512;
const int TD_12500			= 1178816512;
const int TD_LLUEVE_DESDE	= -1003552768;	// -700.0
const int TD_LLUEVE_HASTA	= 1175539712;	// 9300.0
const int TD_2				= 1073741824;
const int TD_3				= 1077936128;

// ---------- Musica ----------
// En las oleadas atardece: para el motor ya es "de noche", calla la musica del mapa (System/Music/TD_Musica.d) y
// suenan nuestros temas. Un sonido no se puede cortar, asi que van en partes de 10 s y el cambio espera a la siguiente.
const int TD_SEG_PARTE			= 10;
var int		TD_Tema;		// 0 calma, 1 oleada, 2 chaman, 3 general, 4 Caudillo
var int		TD_Parte;		// 1 a 8
var int		TD_QuedaParte;	// segundos

// La hora se escribe en el reloj del motor (0xAB0884, la partida, +0x114): 250000.0 por hora, en coma flotante. Wld_SetTime
// ademas reinicia la IA de todos los NPC, y el que estaba hablando con el jugador se iba con el dialogo a medias: el motor
// dejaba la camara clavada y no volvia a abrir ninguno.
const int TD_DIR_PARTIDA	= 11208836;
const int TD_RELOJ			= 276;
const int TD_LAS_10			= 1243125376;
const int TD_LAS_18_35		= 1250805651;
const int TD_LAS_19_15		= 1251138984;

func void TD_PonerHora (var int hora)
{
	if (TD_Leer (TD_DIR_SALE) != TD_12000)
	{
		return;		// no es el Gothic2.exe de siempre
	};
	TD_Escribir (TD_Leer (TD_Leer (TD_DIR_PARTIDA) + TD_RELOJ), hora);
};

func void TD_Musica ()
{
	var int tema;	tema = 0;
	if (TD_Preparando == FALSE) && (TD_Terminado == FALSE)
	{
		tema = 1;
		if (TD_MusicaOrca > 0)
		{
			tema = TD_MusicaOrca;
		};
	};

	if (tema != TD_Tema)
	{
		if (tema == 0)
		{
			TD_PonerHora (TD_LAS_10);
		}
		else if (TD_Tema == 0)
		{
			if (TD_Oleada == 3) || (TD_Oleada == 5) || (TD_Oleada == TD_OLEADAS)	{	TD_PonerHora (TD_LAS_19_15);	}	// las de jefe, mas oscuras
			else																	{	TD_PonerHora (TD_LAS_18_35);	};
		};
		if (tema > 1)
		{
			Snd_Play ("TD_Tambores");
		};
		TD_Tema		= tema;
		TD_Parte	= 0;
	};

	TD_QuedaParte = TD_QuedaParte - 1;
	if (TD_QuedaParte > 0) || (tema == 0)
	{
		return;
	};
	TD_QuedaParte	= TD_SEG_PARTE;
	TD_Parte		= TD_Parte + 1;
	if (TD_Parte > 8)	{	TD_Parte = 1;	};

	var string parte;	parte = "TD_Oleada_";
	if (tema == 2)		{	parte = "TD_Chaman_";	};
	if (tema == 3)		{	parte = "TD_General_";	};
	if (tema == 4)		{	parte = "TD_Caudillo_";	};
	parte = ConcatStrings (parte, IntToString (TD_Parte));
	Snd_Play (parte);
};

// Red de seguridad: sin ella, un orco enganchado en algun sitio deja la oleada sin terminar. Con el chaman en 'self',
// vigila al orco que tiene mas cerca; los demas llegan a serlo cuando ese muere o se aleja.
const int TD_SEG_ATASCO			= 20;	// quieto y sin perder vida: al siguiente punto del camino
const int TD_SEG_PERDIDO		= 60;	// sin rastro de ninguno: se dan por muertos
var int		TD_AtascoSeg;
var int		TD_AtascoVida;
var int		TD_AtascoLejos;

func void TD_Desatascar ()
{
	if (TD_Vivos <= 0)
	{
		TD_AtascoSeg = 0;
		return;
	};
	TD_AtascoSeg = TD_AtascoSeg + 1;

	Npc_PerceiveAll (self);
	var int hay;	hay = Wld_DetectNpc (self, -1, ZS_TD_Orco, GIL_ORC);
	if (hay == FALSE)
	{
		hay = Wld_DetectNpc (self, -1, ZS_TD_PeleaBestia, GIL_ORC);
	};
	if (hay == FALSE)
	{
		if (TD_AtascoSeg >= TD_SEG_PERDIDO) && (TD_PorSalir <= 0) && (TD_Refuerzos <= 0)
		{
			TD_Vivos = 0;
		};
		return;
	};

	var int movido;	movido = Npc_GetDistToWP (other, "TD_NUCLEO") - TD_AtascoLejos;
	if (movido > 50) || (movido < -50) || (other.attribute[ATR_HITPOINTS] != TD_AtascoVida)
	{
		TD_AtascoSeg	= 0;
		TD_AtascoLejos	= Npc_GetDistToWP (other, "TD_NUCLEO");
		TD_AtascoVida	= other.attribute[ATR_HITPOINTS];
	}
	else if (TD_AtascoSeg >= TD_SEG_ATASCO)
	{
		TD_AtascoSeg	= 0;
		Npc_ClearAIQueue (other);
		AI_Teleport (other, Npc_GetNextWP (other));
	};
};

func void TD_PrepararOleada ()
{
	TD_Oleada	= TD_Oleada + 1;
	TD_Preparando	= TRUE;
	TD_Espera	= TD_Pausa;
	TD_Jefe		= 0;
	TD_Duelo	= FALSE;
	TD_PrepararOrcos ();
	CreateInvItems (hero, ItMi_Gold, ((TD_ORO_BASE + (TD_ORO_POR_OLEADA * TD_Oleada)) * TD_PctOro) / 100 + TD_OroMina ());
	TD_Aviso ("Llega una oleada: compra al maestro de obras");
};

// El motor duerme a los personajes que estan a mas de 50 m del jugador, y desde la base los orcos quedan a 90: se pararian.
func void TD_AmpliarMundo ()
{
	if (TD_Leer (TD_DIR_SALE) == TD_4500)		// si no, no es el Gothic2.exe de siempre, o alguien lo ha cambiado ya
	{
		TD_Escribir (TD_DIR_SALE, TD_12000);
		TD_Escribir (TD_DIR_DUERME, TD_12500);
	};
};

// Llueve en las oleadas, si el jugador no lo quita en los ajustes (el motor solo mira esas horas con GAME.skyEffects a 1).
// El motor calcula cuanto llueve por la parte que ha pasado de ese rato: con uno tan largo, siempre lo mismo, un 35 %.
// Con mas, la version clasica pierde muchos fps: hace cada gota con el procesador.
func void TD_Lluvia ()
{
	if (TD_Leer (TD_DIR_SALE) != TD_12000)
	{
		return;
	};
	var int cielo;	cielo = TD_Leer (TD_DIR_CIELO);
	if (cielo == 0)
	{
		return;
	};
	cielo = cielo + TD_CIELO_LLUEVE;
	if (TD_Preparando) || (TD_Terminado) || (TD_Faccion == 0)
	{
		TD_Escribir (cielo, TD_2);				// el dia va de 0 a 1: nunca
		TD_Escribir (cielo + 4, TD_3);
	}
	else
	{
		TD_Escribir (cielo, TD_LLUEVE_DESDE);
		TD_Escribir (cielo + 4, TD_LLUEVE_HASTA);
	};
};

// ---------- Fotogramas por segundo, debajo del oro. Los enciende "Mostrar FPS" en los ajustes: GAME.tdFps en Gothic.ini ----------
// Las opciones del motor: una lista de secciones, y en cada una, otra de opciones, con su nombre y su valor.
const int TD_DIR_OPCIONES	= 9230728;		// 0x8CD988
const int TD_GAME			= 1162690887;	// "GAME", cuatro letras en un numero
const int TD_TDFP			= 1883661428;	// "tdFp"

var int	TD_OpcionFps;		// donde esta esa opcion; 0, si aun no se sabe. No vale de una partida guardada a otra (INIT_TOWERDEFENSE)
var int	TD_Cuadros;

func int TD_BuscarNombre (var int lista, var int cuantos, var int nombre, var int texto)
{
	if (cuantos <= 0)
	{
		return 0;
	};
	if (TD_Leer (TD_Leer (TD_Leer (lista) + nombre)) == texto)
	{
		return TD_Leer (lista);
	};
	return TD_BuscarNombre (lista + 4, cuantos - 1, nombre, texto);
};

func int TD_VerFps ()
{
	if (TD_Leer (TD_DIR_SALE) != TD_12000)		// no es el Gothic2.exe de siempre
	{
		return FALSE;
	};
	if (TD_OpcionFps == 0) && ((TD_Latido % 3) == 0)		// el menu la crea la primera vez que se abre
	{
		var int todas;		todas	= TD_Leer (TD_DIR_OPCIONES);
		var int seccion;	seccion	= TD_BuscarNombre (TD_Leer (todas + 8), TD_Leer (todas + 16), 8, TD_GAME);
		if (seccion != 0)
		{
			TD_OpcionFps = TD_BuscarNombre (TD_Leer (seccion + 20), TD_Leer (seccion + 28), 24, TD_TDFP);
		};
	};
	if (TD_OpcionFps == 0)
	{
		return FALSE;
	};
	return (TD_Leer (TD_Leer (TD_OpcionFps + 44)) & 255) == 49;		// su primera letra es un "1"
};

func void ZS_TD_Chaman ()
{
	// Nada que preparar: la primera oleada la anuncia el reloj cuando ya se ha elegido faccion.
};

var int TD_Segundo;
func int ZS_TD_Chaman_Loop ()
{
	// Este bucle corre en cada cuadro; el reloj avanza una vez por segundo.
	TD_Cuadros = TD_Cuadros + 1;
	if (TD_FinPaso == 2)
	{
		TD_SubirCreditos ();
	};
	if (Npc_GetStateTime (self) == TD_Segundo)
	{
		return LOOP_CONTINUE;
	};
	TD_Segundo = Npc_GetStateTime (self);	// sin ponerlo a 0: el retraso de cada cuadro se sumaria y se oiria en la musica

	TD_Lluvia ();
	if (TD_Terminado)
	{
		TD_TickFinal ();
		return LOOP_CONTINUE;
	};
	if (TD_Faccion == 0)
	{
		return LOOP_CONTINUE;
	};
	TD_TickControl ();
	TD_CerrarPaso ();
	TD_QuitarCuerpos (0);
	TD_QuitarCaidos ();
	TD_TickDuelo ();
	TD_TickLider ();
	TD_Musica ();
	TD_Marcador ();
	if (TD_VerFps ())
	{
		TD_Pintar (ConcatStrings ("FPS: ", IntToString (TD_Cuadros)), 1, 10);
	};
	TD_Cuadros = 0;

	var C_Npc lider;	lider = Hlp_GetNpc (TD_Guardian);
	if (C_NpcIsDown (lider))
	{
		TD_Acabar (FALSE);
		return LOOP_CONTINUE;
	};

	TD_Espera = TD_Espera - 1;
	if (TD_Espera > 0) || (TD_Preparando && (TD_Pausa == 0))
	{
		return LOOP_CONTINUE;
	};
	TD_Preparando = FALSE;
	TD_Desatascar ();

	if (TD_PorSalir > 0)
	{
		TD_InvocarOrco ();
	}
	else if (TD_Refuerzos > 0)
	{
		TD_InvocarRefuerzo ();
	}
	else if (TD_Vivos <= 0)
	{
		if (TD_Oleada >= TD_OLEADAS)
		{
			TD_Acabar (TRUE);
		}
		else
		{
			TD_PrepararOleada ();
		};
	};

	return LOOP_CONTINUE;
};

func void ZS_TD_Chaman_End ()
{
};

// ---------- Arranque: el motor busca estas funciones por el nombre del .zen ----------
func void STARTUP_TOWERDEFENSE ()
{
	Wld_SetTime (10, 0);
	Wld_InsertNpc (TD_Maestro, "TD_MAESTRO");
	Wld_InsertNpc (TD_Chaman, "TD_CHAMAN");
};

// El juego guarda los numeros pero no los textos: tras cargar hay que volver a escribirlo.
func void TD_NombrarDificultad ()
{
	if (TD_PctVida == 75)	{	TD_Dificultad = "Facil";	};
	if (TD_PctVida == 100)	{	TD_Dificultad = "Normal";	};
	if (TD_PctVida == 110)	{	TD_Dificultad = "Dificil";	};
	if (TD_PctVida == 138)	{	TD_Dificultad = "Gothic";	};
};

func void INIT_TOWERDEFENSE ()
{
	TD_AmpliarMundo ();
	TD_OpcionFps = 0;
	B_InitMonsterAttitudes ();
	B_InitGuildAttitudes ();
	B_InitNpcGlobals ();
	TD_Alianzas ();
	TD_CargarLider ();
	TD_CargarTropas ();
	TD_NombrarDificultad ();
};
