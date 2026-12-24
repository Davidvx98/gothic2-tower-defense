// ============================================================
//  TOWER DEFENSE: textos y barras en pantalla
//  Archivo sin tildes a proposito: el juego lee Windows-1252, no UTF-8.
// ============================================================

// Se compila justo despues de TD_Comun.d.

// El juego pinta el nombre de quien enfocas: asi se le ve la vida, "Berserker orco  840/1200".
func string TD_NombreConVida (var C_Npc npc, var string nombre)
{
	nombre = ConcatStrings (nombre, "  ");
	nombre = ConcatStrings (nombre, IntToString (npc.attribute[ATR_HITPOINTS]));
	nombre = ConcatStrings (nombre, "/");
	return ConcatStrings (nombre, IntToString (npc.attribute[ATR_HITPOINTS_MAX]));
};

// Todo se repinta una vez por segundo y dura justo eso: con 0 no se ve y con mas se pisa con lo nuevo.

func void TD_Pintar (var string texto, var int x, var int y)
{
	PrintScreen (texto, x, y, FONT_ScreenSmall, 1);
};

// ---------- Barras: una "letra" (letra.py) cuyos caracteres miden 1, 2, 4, 8 y 16 segmentos ----------
const int TD_BARRA				= 31;	// segmentos que tiene entera

var string	TD_Texto;
func void TD_Trozo (var int segmentos, var int bit, var string letra)
{
	if (segmentos & bit)
	{
		TD_Texto = ConcatStrings (TD_Texto, letra);
	};
};

func void TD_LlenoVerde (var int n)
{
	TD_Trozo (n, 16, "E");	TD_Trozo (n, 8, "D");	TD_Trozo (n, 4, "C");	TD_Trozo (n, 2, "B");	TD_Trozo (n, 1, "A");
};

func void TD_LlenoRojo (var int n)
{
	TD_Trozo (n, 16, "K");	TD_Trozo (n, 8, "J");	TD_Trozo (n, 4, "I");	TD_Trozo (n, 2, "H");	TD_Trozo (n, 1, "G");
};

func void TD_Vacio (var int n)
{
	TD_Trozo (n, 16, "Q");	TD_Trozo (n, 8, "P");	TD_Trozo (n, 4, "O");	TD_Trozo (n, 2, "N");	TD_Trozo (n, 1, "M");
};

func string TD_Fraccion (var string texto, var int a, var int b)
{
	texto = ConcatStrings (texto, IntToString (a));		// de una en una: anidadas se pisan entre ellas
	texto = ConcatStrings (texto, " / ");
	texto = ConcatStrings (texto, IntToString (b));
	return texto;
};

// Barra centrada en la linea 'y' (por ciento de la pantalla) con el nombre y la vida encima.
func void TD_PintarBarra (var string nombre, var int vida, var int vidaMax, var int y, var int enemigo)
{
	if (vida < 0) || (vidaMax <= 0)
	{
		return;
	};
	var int n;	n = (vida * TD_BARRA) / vidaMax;
	if (n > TD_BARRA)				{	n = TD_BARRA;	};
	if (n == 0) && (vida > 0)		{	n = 1;			};	// mientras viva, que se vea algo

	nombre = ConcatStrings (nombre, "   ");
	nombre = TD_Fraccion (nombre, vida, vidaMax);
	TD_Pintar (nombre, -1, y);		// el motor pone encima lo que se pinta antes

	TD_Texto = "";
	if (enemigo)	{	TD_LlenoRojo (n);	}
	else			{	TD_LlenoVerde (n);	};
	TD_Vacio (TD_BARRA - n);
	PrintScreen (TD_Texto, -1, y, "FONT_TD_BARRA.TGA", 1);
};
