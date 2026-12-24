// TOWER DEFENSE: el final. Pantalla de VICTORIA o de DERROTA y, si se gana, los creditos subiendo sobre el barco del
// final del juego y con su musica. Despues, o si se pulsa la tecla de accion, se vuelve al menu principal.
// Lo pinta el motor como un "documento" (los libros y mapas) a toda pantalla; donde va cada linea se cambia en su memoria.
const int TD_DIR_DOCUMENTOS		= 11191244;	// 0xAAC3CC: quien lleva los documentos; +4, la lista; +8, la vista en la que salen
const int TD_DIR_TECLADO		= 11232352;	// 0xAB6460: la cadena de los que reciben las teclas
const int TD_DIR_RELOJ			= 10073072;	// 0x99B3F0: milisegundos de juego
const int TD_SEG_MIRAR			= 3;		// desde el ultimo golpe hasta la pantalla
const int TD_SEG_PANTALLA		= 9;
const int TD_MS_CREDITOS		= 46000;	// lo que tardan en subir; la musica dura 49 s
const string FONT_TD_Titulo		= "FONT_TD_TITULO.TGA";
const string FONT_TD_Oro		= "FONT_OLD_10_WHITE_HI.TGA";

var int TD_Ganada;
var int TD_FinPaso;			// 0 todavia no, 1 la pantalla, 2 los creditos
var int TD_Doc;
var int TD_Pagina;			// direccion de la pagina: +64 ancho, +68 alto, +172 lineas, +180 cuantas, +208 por donde va, +216 cuanto baja
var int TD_Desde;
var int TD_AnchoLinea;

func void TD_Acabar (var int ganada)
{
	TD_Terminado	= TRUE;
	TD_Ganada		= ganada;
	TD_FinPaso		= 0;
	TD_Espera		= TD_SEG_MIRAR;
};

// El documento abierto, o 0. El motor no hace la lista hasta el primero, y solo tiene uno a la vez.
func int TD_Documento ()
{
	var int d;	d = TD_Leer (TD_DIR_DOCUMENTOS + 4);
	if (d != 0)	{	d = TD_Leer (d + 8);	};
	if (d != 0)	{	d = TD_Leer (d + 4);	};
	return d;
};

// El motor solo los cierra con una tecla. Sin esto, el ultimo se quedaria encima del menu y con el teclado.
func void TD_SoltarTeclado (var int eslabon)
{
	var int otro;	otro = TD_Leer (eslabon + 4);
	if (otro == 0)
	{
		return;
	};
	if (TD_Leer (otro) == TD_DIR_DOCUMENTOS)
	{
		TD_Escribir (eslabon + 4, TD_Leer (otro + 4));
		return;
	};
	TD_SoltarTeclado (otro);
};

func void TD_CerrarDocumento ()
{
	if (TD_Documento () != 0)
	{
		TD_Escribir (TD_Leer (TD_DIR_DOCUMENTOS + 8) + 88, 0);
		TD_Escribir (TD_Leer (TD_DIR_DOCUMENTOS + 4) + 8, 0);
		TD_SoltarTeclado (TD_DIR_TECLADO);
	};
};

// Una imagen a toda pantalla, con una pagina en blanco encima. Si ya hay una abierta la cambia: otra nueva saldria debajo.
func void TD_Fondo (var string imagen)
{
	if (TD_Documento () == 0)
	{
		TD_Doc = Doc_Create ();
		Doc_SetPages	(TD_Doc, 1);
		Doc_SetPage		(TD_Doc, 0, "", TRUE);
		Doc_Show		(TD_Doc);
	};
	Doc_SetPage (TD_Doc, -1, imagen, TRUE);
	TD_Pagina = TD_Leer (TD_Leer (TD_Documento () + 88) + 4);
	TD_Escribir (TD_Pagina + 180, 0);
	TD_Escribir (TD_Pagina + 208, 0);
};

func void TD_Linea (var string letra, var string texto)
{
	Doc_SetFont		(TD_Doc, 0, letra);
	Doc_PrintLine	(TD_Doc, 0, texto);
};

func void TD_Apartado (var string que, var string quien)
{
	TD_Linea (FONT_ScreenSmall, "");
	TD_Linea (FONT_ScreenSmall, "");
	TD_Linea (FONT_TD_Oro, que);
	TD_Linea (FONT_Screen, quien);
};

// El motor solo escribe pegado a la izquierda: se mide cada linea, letra a letra, y se corre a su sitio.
func void TD_Medir (var int letra, var int cuantas, var int anchos)
{
	if (cuantas <= 0)
	{
		return;
	};
	TD_AnchoLinea = TD_AnchoLinea + 1 + (TD_Leer (anchos + (TD_Leer (letra) & 255)) & 255);
	TD_Medir (letra + 1, cuantas - 1, anchos);
};

func void TD_Colocar (var int lineas, var int cuantas)
{
	if (cuantas <= 0)
	{
		return;
	};
	var int linea;	linea = TD_Leer (lineas);
	TD_AnchoLinea = 0;
	TD_Medir (TD_Leer (linea + 28), TD_Leer (linea + 32), TD_Leer (linea + 44) + 28);
	if (TD_FinPaso == 1)
	{
		TD_Escribir (linea + 8, (TD_Leer (TD_Pagina + 64) - TD_AnchoLinea) / 2);				// centrada
	}
	else
	{
		TD_Escribir (linea + 8, (TD_Leer (TD_Pagina + 64) * 95) / 100 - TD_AnchoLinea);		// a la derecha, como en el juego
	};
	TD_Colocar (lineas + 4, cuantas - 1);
};

func void TD_PantallaFinal ()
{
	if (TD_Ganada)
	{
		Snd_Play ("TD_Victoria");
		TD_Fondo ("TD_VICTORIA.TGA");
		TD_Linea (FONT_TD_Titulo, "VICTORIA");
		TD_Linea (FONT_Screen, "TU LIDER HA SOBREVIVIDO");
	}
	else
	{
		Snd_Play ("TD_Tambores");
		TD_Fondo ("TD_DERROTA.TGA");
		TD_Linea (FONT_TD_Titulo, "DERROTA");
		TD_Linea (FONT_Screen, "TU LIDER HA CAIDO");
	};
	TD_Colocar (TD_Leer (TD_Pagina + 172), TD_Leer (TD_Pagina + 180));
	TD_Escribir (TD_Pagina + 216, TD_Leer (TD_Pagina + 68) / 8);
};

func void TD_SubirCreditos ()
{
	if (TD_Documento () == 0)
	{
		return;
	};
	var int alto;	alto = TD_Leer (TD_Pagina + 68);
	var int ms;		ms = TD_Leer (TD_DIR_RELOJ) - TD_Desde;
	TD_Escribir (TD_Pagina + 216, alto - (ms * (alto + TD_Leer (TD_Pagina + 208))) / TD_MS_CREDITOS);
};

func void TD_Creditos ()
{
	Snd_Play ("TD_Creditos");
	TD_Fondo ("TD_CREDITOS.TGA");
	TD_Linea (FONT_TD_Titulo, "TOWER DEFENSE");
	TD_Apartado ("Creador del mod", "David Poza Salgado");
	TD_Apartado ("Coautores", "Claude");
	TD_Linea (FONT_Screen, "Codex");
	TD_Apartado ("Idea, reglas y direccion", "David Poza Salgado");
	TD_Apartado ("Pruebas de juego", "David Poza Salgado");
	TD_Linea (FONT_Screen, "Claude");
	TD_Apartado ("Programacion", "Claude");
	TD_Apartado ("Mapa, luces y decorado", "Claude");
	TD_Apartado ("Tropas, orcos y equilibrio", "Claude");
	TD_Apartado ("Menus, letra e interfaz", "Claude");
	TD_Apartado ("Traducciones", "Claude");
	TD_Apartado ("Musica de las oleadas", "Codex");
	TD_Linea (FONT_Screen, "Claude");
	TD_Apartado ("Imagenes de menu, carga y final", "Codex");
	TD_Apartado ("Texturas ampliadas", "Claude, Real-ESRGAN");
	TD_Apartado ("Juego original, motor, modelos y sonidos", "Piranha Bytes");
	TD_Apartado ("Barco y musica de estos creditos", "Piranha Bytes");
	TD_Apartado ("Letras", "Lato, Noto Sans SC");
	TD_Linea (FONT_ScreenSmall, "");
	TD_Linea (FONT_ScreenSmall, "");
	TD_Linea (FONT_ScreenSmall, "");
	TD_Linea (FONT_Screen, "Gracias por jugar");
	TD_Colocar (TD_Leer (TD_Pagina + 172), TD_Leer (TD_Pagina + 180));
	TD_Desde = TD_Leer (TD_DIR_RELOJ);
	TD_SubirCreditos ();
};

// Una vez por segundo desde que acaba la partida.
func void TD_TickFinal ()
{
	if (InfoManager_HasFinished () == FALSE)
	{
		return;		// el motor no abre documentos con un dialogo abierto, y sin documento TD_Fondo cierra el juego
	};
	TD_Espera = TD_Espera - 1;
	if (TD_Espera > 0) && ((TD_FinPaso == 0) || (TD_Documento () != 0))		// si no hay documento, lo ha cerrado el jugador
	{
		return;
	};
	TD_FinPaso = TD_FinPaso + 1;
	if (TD_FinPaso == 1)
	{
		TD_Espera = TD_SEG_PANTALLA;
		TD_PantallaFinal ();
	}
	else if (TD_FinPaso == 2) && (TD_Ganada)
	{
		TD_Espera = TD_MS_CREDITOS / 1000 + 3;
		TD_Creditos ();
	}
	else
	{
		TD_CerrarDocumento ();
		ExitSession ();		// vuelve al menu principal
	};
};
