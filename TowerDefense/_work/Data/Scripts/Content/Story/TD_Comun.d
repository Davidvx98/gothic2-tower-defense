// ============================================================
//  TOWER DEFENSE: constantes, estado y utilidades de todos los demas archivos
//  Archivo sin tildes a proposito: el juego lee Windows-1252, no UTF-8.
// ============================================================

// ---------- Variables propias de cada NPC (el juego usa hasta la 88) ----------
const int AIV_TD_Clase			= 89;	// 0: ninguna; el gancho de B_SelectSpell.d mira esta
const int AIV_TD_Arma			= 90;	// niveles 1 a 3
const int AIV_TD_Armadura		= 91;
const int AIV_TD_Tecnica		= 92;
const int AIV_TD_Carga			= 93;	// para espaciar hechizos y habilidades
const int AIV_TD_Oro			= 94;	// lo que paga un orco al morir; a 0 cuando ya ha pagado
const int AIV_TD_Aux1			= 95;	// libres para lo que necesite cada clase
const int AIV_TD_Aux2			= 96;

// ---------- Clases de tropa ----------
const int TD_CLASE_PALADIN		= 1;
const int TD_CLASE_MERCENARIO	= 2;
const int TD_CLASE_PIRATA		= 3;
const int TD_CLASE_TEMPLARIO	= 4;	// Hermandad del campamento del pantano
const int TD_CLASE_FUEGO		= 5;	// de esta en adelante, magos
const int TD_CLASE_AGUA			= 6;
const int TD_CLASE_HIELO		= 7;
const int TD_CLASE_NIGROMANTE	= 8;

// ---------- Clases de orco ----------
const int TD_ORCO_BRUJO			= 19;	// el chaman corriente: vale lo que un guerrero
const int TD_ORCO_GUERRERO		= 20;	// de aqui en adelante, especiales y jefes
const int TD_ORCO_BERSERKER		= 21;
const int TD_ORCO_ACORAZADO		= 22;
const int TD_ORCO_CHAMAN		= 23;	// fuego
const int TD_ORCO_HIELO			= 24;
const int TD_ORCO_CAUDILLO		= 25;

// ---------- Equilibrio ----------
const int TD_ORO_BASE			= 100;	// al anunciarse cada oleada recibes esto...
const int TD_ORO_POR_OLEADA		= 20;	// ...mas esto por el numero de oleada; el resto se gana matando
const int TD_OLEADAS			= 8;

const int TD_PRECIO_LUCHADOR	= 75;	// clase cuerpo a cuerpo, todo a nivel 1
const int TD_PRECIO_MAGO		= 100;	// cualquier mago, a nivel 1
const int TD_PRECIO_NIVEL_2		= 40;	// subir arma, armadura o tecnica de 1 a 2
const int TD_PRECIO_NIVEL_3		= 80;	// y de 2 a 3
const int TD_PCT_FACCION		= 80;	// por ciento que cuesta todo lo de la faccion principal
const int TD_RECARGO_HECHO		= 120;	// por ciento: comprarlo ya mejorado cuesta mas que mejorarlo poco a poco

const int TD_PRECIO_ARQUERO		= 50;
const int TD_VIDA_LUCHADOR		= 800;	const int TD_FUERZA_LUCHADOR = 150;
const int TD_PRECIO_HUARGO		= 60;	const int TD_VIDA_HUARGO		= 500;	const int TD_FUERZA_HUARGO	 = 230;
const int TD_PRECIO_GOLEM		= 250;	const int TD_VIDA_GOLEM			= 3000;	const int TD_FUERZA_GOLEM	 = 300;
const int TD_ALCANCE			= 1000;	// en cm; vision de arqueros y magos
const int TD_DIST_CONTRATO		= 500;	// en cm; se queda con la base o la esquina mas cercana

const int TD_VIDA_PALADIN		= 5000;
const int TD_FUERZA_PALADIN		= 200;	// el hacha del frenetico pide 170
const int TD_VISTA_PALADIN		= 2500;	// en cm; dispara la ballesta hasta que los tiene a 9 m, y entonces saca el hacha
const int TD_ZONA_PALADIN		= 350;	// en cm; a esta distancia empieza todo combate cuerpo a cuerpo
const int TD_CUERPO_A_CUERPO	= 250;	// en cm; lo que alcanza un golpe sin dar un paso
const int TD_MARGEN			= 150;	// lo que puede salirse del alcance un rival sin que acabe la pelea
const int TD_PUESTO			= 200;	// lo que puede apartarse un aliado de donde lo dejo el motor
const int TD_PUESTO_TORRE		= 180;	// en su base se queda a menos de esto del punto; al pie, a mas

// Mejoras generales. El precio (menos curar) sube con cada compra.
const int TD_PRECIO_PUNTERIA	= 100;	const int TD_PROTECCION_ORCO	= 40;	const int TD_MENOS_PROTECCION = 10;
const int TD_PRECIO_ALCANCE		= 75;	const int TD_MAS_ALCANCE		= 150;
const int TD_PRECIO_REFUERZO	= 200;	const int TD_MAS_VIDA_PALADIN	= 1000;	const int TD_MAS_FUERZA		= 20;
// Curar al lider es caro: cuanto mas de una vez, mas barato sale cada punto. Precios de Normal (ver TD_PrecioCura).
const int TD_CURA_1				= 100;	const int TD_PRECIO_CURA_1		= 200;
const int TD_CURA_2				= 250;	const int TD_PRECIO_CURA_2		= 350;
const int TD_CURA_3				= 500;	const int TD_PRECIO_CURA_3		= 500;
const int TD_PRECIO_CURA_TOTAL	= 1000;	// una sola vez por partida
const int TD_PRECIO_CURAR_TROPA	= 30;	const int TD_MAS_VIDA_TROPA		= 200;

// ---------- Botin ----------
const int TD_SEG_CADAVER		= 3;	// lo que tarda en desaparecer el cuerpo de un guerrero orco (TD_QuitarCuerpos),
const int TD_SEG_CAIDO			= 5;	// el de uno de los nuestros (TD_QuitarCaidos)
const int TD_SEG_TORRE			= 2;	// y el de los de las torres, que caen a la vez y se quitan de uno en uno
const int TD_MEJORAS_MAX		= 3;	// un minijefe (especial o jefe) lleva de 1 a estas en el cuerpo...
const int TD_PLUS_MEJORA		= 50;	// ...y paga de mas 200, 150 o 100: cuantas menos lleva, mas oro
const int TD_PLUS_JEFE			= 250;
const int TD_PRECIO_HACHA		= 15;	// lo que da el herrero por el arma de un guerrero orco,
const int TD_PRECIO_ARMA_BUENA	= 40;	// de un berserker, un acorazado o el Caudillo,
const int TD_PRECIO_ARMA_JEFE	= 60;	// del General,
const int TD_PRECIO_CHATARRA	= 10;	// y de los nuestros

// ---------- Estado (se guarda con la partida) ----------
var int		TD_Terminado;
var int		TD_Oleada;
var int		TD_PorSalir;	// orcos de la oleada que aun no han aparecido
var int		TD_Vivos;		// los que han aparecido y no han muerto
var int		TD_Jefe;		// instancia del jefe de la oleada, el ultimo que sale; 0, si aun no ha salido
var int		TD_Duelo;		// TRUE desde que ha llegado hasta el lider
var int		TD_Refuerzos;	// los que ha llamado un jefe y aun no han aparecido
var int		TD_Espera;		// segundos hasta que salga el siguiente, o hasta que empiece la oleada
var int		TD_Preparando;	// TRUE entre oleada y oleada
var int		TD_MejorasPunteria;
var int		TD_MejorasAlcance;
var int		TD_MejorasRefuerzo;
var int		TD_Controlando;	// TRUE mientras el jugador lleva a uno de sus luchadores
var int		TD_NivelHerreria;	// 0 a 2: arma y armadura se mejoran hasta el nivel 1 + este
var int		TD_NivelGremio;		// 0 a 2: lo mismo con la tecnica
var int		TD_NivelMina;		// 0 a 3
var int		TD_CuraGastada;	// TRUE si ya se ha usado la cura total

var int		TD_Faccion;		// faccion principal (TD_CLASE_x): la del lider; 0 hasta que se elige

// Segun la dificultad elegida; TD_PctVida vale 0 hasta que el jugador elige.
var string	TD_Dificultad;
var int		TD_PctVida;
var int		TD_PctFuerza;	// con menos de 90 algun orco no podria con su hacha
var int		TD_PctOro;
var int		TD_OrcosExtra;	// por oleada
var int		TD_Pausa;		// segundos entre oleadas; 0: sin limite, la llama el jugador

// Hay funciones del motor que devuelven algo: sin recogerlo se queda en la pila, y en "si (F () == FALSE)" se compara eso en
// vez de lo que devuelve F. Se recoge aqui y en TD_Pagar, que son las que se usan asi.
func void TD_Aviso (var string texto)
{
	var int sobra;	sobra = PrintScreen (texto, -1, 20, FONT_Screen, 3);
};

func int TD_Pagar (var int precio)
{
	if (Npc_HasItems (hero, ItMi_Gold) < precio)
	{
		TD_Aviso ("No tienes suficiente oro");
		return FALSE;
	};

	var int quitado;	quitado = Npc_RemoveInvItems (hero, ItMi_Gold, precio);
	return TRUE;
};

func string TD_ConPrecio (var string texto, var int precio)
{
	var string t;
	t = ConcatStrings (texto, " (");
	t = ConcatStrings (t, IntToString (precio));
	t = ConcatStrings (t, " de oro)");
	return t;
};

func int TD_EsDeTorre ()
{
	return (self.guild == GIL_MIL) || (self.guild == GIL_KDF);
};

func void TD_CargarMejoras (var int cuantas)
{
	if (cuantas > 0)
	{
		CreateInvItems (self, TD_MejoraArma + Hlp_Random (3), 1);		// las tres van seguidas en TD_Tropas.d
		TD_CargarMejoras (cuantas - 1);
	};
};

// Llamada desde ZS_Dead.d, que tambien se ejecuta al cargar partida.
func void TD_AlMorir ()
{
	self.aivar[AIV_DeathInvGiven] = TRUE;		// sin la morralla del juego (dientes, antorchas...)
	if (self.guild == GIL_ORC) && (self.aivar[AIV_TD_Oro] > 0)
	{
		if (TD_Faccion == TD_CLASE_MERCENARIO)
		{
			self.aivar[AIV_TD_Oro] = (self.aivar[AIV_TD_Oro] * 115) / 100;		// su ventaja: ver TD_Ventajas.d
		};
		if (self.aivar[AIV_TD_Clase] > TD_ORCO_GUERRERO)
		{
			var int mejoras;	mejoras = 1 + Hlp_Random (TD_MEJORAS_MAX);
			TD_CargarMejoras (mejoras);
			self.aivar[AIV_TD_Oro] = self.aivar[AIV_TD_Oro] + TD_PLUS_JEFE - (TD_PLUS_MEJORA * mejoras);
			TD_Aviso ("Lleva mejoras: registra su cuerpo");
		};
		CreateInvItems (hero, ItMi_Gold, self.aivar[AIV_TD_Oro]);
		self.aivar[AIV_TD_Oro] = 0;
		TD_Vivos = TD_Vivos - 1;
	};
};
