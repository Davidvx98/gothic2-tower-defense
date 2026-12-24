// TOWER DEFENSE: Lo que los scripts no pueden pedirle al motor: leer y escribir en su memoria
// parchear.py completa estas dos funciones en el .DAT: TD_Cursor cae sobre la variable en la que el interprete guarda la
// direccion del objeto que usa, y a TD_Destino le quita el paso de fijarla. Asi TD_Destino es lo que haya en 'donde'.
class C_TD_Memoria
{
	var int valor;
};
var C_TD_Memoria TD_Cursor;
var C_TD_Memoria TD_Destino;

func int TD_Leer (var int donde)
{
	TD_Cursor.valor = donde;
	return TD_Destino.valor;
};

func void TD_Escribir (var int donde, var int valor)
{
	TD_Cursor.valor		= donde;
	TD_Destino.valor	= valor;
};
