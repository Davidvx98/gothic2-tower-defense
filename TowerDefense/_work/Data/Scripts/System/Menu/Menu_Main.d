// *********************************************************************
// main menu (startup)
// *********************************************************************

INSTANCE MENU_MAIN(C_MENU_DEF) 
{
	backpic			= MENU_BACK_PIC;
	musictheme		= "SYS_Menu";
	
	items[0]		= "MENUITEM_MAIN_HEADLINE";
	items[1]		= "MENUITEM_MAIN_HEADLINE2";
	items[2]		= "MENUITEM_MAIN_NEWGAME";
	items[3]		= "MENUITEM_MAIN_PARTIDAS";
	items[4]		= "MENUITEM_MAIN_OPTIONS";
	items[5]		= "MENUITEM_MAIN_EXIT";
	items[6]		= "MENUITEM_MAIN_TITULO";
	
	defaultOutGame	= 2;	// empezar partida
	defaultInGame	= 3;	// guardar / cargar
	
	flags = flags | MENU_SHOW_INFO;
};
	
	
const int MENU_MAIN_DY = 750;
const int MENU_MAIN_Y = 3700;

//
// NEW GAME
//

instance MENUITEM_MAIN_NEWGAME(C_MENU_ITEM_DEF) 
{
	backpic		= MENU_ITEM_BACK_PIC;
	text[0]		= "Empezar partida";
	text[1]		= "Elige la dificultad al entrar";  // Kommentar
	
	// Positionen  und Dimensionen	
	posx		= 0;		posy		= MENU_MAIN_Y + MENU_MAIN_DY*0;
	dimx		= 8100;		dimy		=  750;
	// Aktionen
	onSelAction[0]	= SEL_ACTION_CLOSE;
	onSelAction_S[0]= "NEW_GAME";
	// Weitere Eigenschaften
	flags			= flags | IT_TXT_CENTER;
};


//
// GUARDAR Y CARGAR: una sola entrada, con su propio menu. Con la partida en marcha, ESC sigue jugando.
//
INSTANCE MENUITEM_MAIN_PARTIDAS(C_MENU_ITEM_DEF)
{
	backpic		= MENU_ITEM_BACK_PIC;
	text[0]		= "Guardar / Cargar";
	text[1]		= "Guardar la partida actual o continuar otra";
	
	posx		= 0;		posy		= MENU_MAIN_Y + MENU_MAIN_DY*1;
	dimx		= 8100;		dimy		= 750;
	onSelAction[0]	= SEL_ACTION_STARTMENU;
	onSelAction_S[0]= "MENU_TD_PARTIDAS";
	flags			= flags | IT_TXT_CENTER;
};

INSTANCE MENU_TD_PARTIDAS(C_MENU_DEF)
{
	backpic		= MENU_BACK_PIC;
	items[0]	= "MENUITEM_PARTIDAS_TITULO";
	items[1]	= "MENUITEM_MAIN_SAVEGAME_SAVE";
	items[2]	= "MENUITEM_MAIN_SAVEGAME_LOAD";
	items[3]	= "MENUITEM_PARTIDAS_ATRAS";
	defaultOutGame	= 2;
	defaultInGame	= 1;
	flags = flags | MENU_SHOW_INFO;
};

INSTANCE MENUITEM_PARTIDAS_TITULO(C_MENU_ITEM_DEF)
{
	text[0]		= "Guardar / Cargar";
	type		= MENU_ITEM_TEXT;
	posx		= 0;		posy		= MENU_TITLE_Y;
	dimx		= 8192;
	flags		= flags & ~IT_SELECTABLE;
	flags		= flags | IT_TXT_CENTER;
};

INSTANCE MENUITEM_MAIN_SAVEGAME_LOAD(C_MENU_ITEM_DEF)
{
	backpic		= MENU_ITEM_BACK_PIC;
	text[0]		= "Cargar partida";
	text[1]		= "Continuar una partida guardada";
	
	posx		= 0;		posy		= MENU_MAIN_Y + MENU_MAIN_DY*1;
	dimx		= 8192;		dimy		= 750;
	onSelAction_S[0]= "MENU_SAVEGAME_LOAD";
	onSelAction[0]	= SEL_ACTION_STARTMENU;
	flags			= flags | IT_TXT_CENTER;
};

instance MENUITEM_MAIN_SAVEGAME_SAVE(C_MENU_ITEM_DEF) 
{
	backpic		= MENU_ITEM_BACK_PIC;
	text[0]		= "Guardar partida";
	text[1]		= "Guardar la partida actual";
	
	posx		= 0;		posy		= MENU_MAIN_Y;
	dimx		= 8192;		dimy		= 750;
	onSelAction_S[0]= "MENU_SAVEGAME_SAVE";
	onSelAction[0]	= SEL_ACTION_STARTMENU;
	flags			= flags | IT_TXT_CENTER | IT_ONLY_IN_GAME;
};

INSTANCE MENUITEM_PARTIDAS_ATRAS(C_MENU_ITEM_DEF)
{
	backpic		= MENU_ITEM_BACK_PIC;
	text[0]		= "Atrás";
	posx		= 1000;		posy		= MENU_BACK_Y;
	dimx		= 6192;		dimy		= 600;
	onSelAction[0]	= SEL_ACTION_BACK;
	flags			= flags | IT_TXT_CENTER;
};


//
// OPTIONS, INTRO & CREDITS
//

instance MENUITEM_MAIN_OPTIONS(C_MENU_ITEM_DEF) 
{
	backpic		= MENU_ITEM_BACK_PIC;
	text[0]		= "Configuración";
	text[1]		= "Opciones de gráficos, sonido y juego";  // Kommentar
	
	// Positionen  und Dimensionen	
	posx		= 0;		posy		= MENU_MAIN_Y + MENU_MAIN_DY*2;
	dimx		= 8100;		dimy		=  750;
	// Aktionen
	onSelAction[0]	= SEL_ACTION_STARTMENU;
	onSelAction_S[0]= "MENU_OPTIONS";
	// Weitere Eigenschaften
	flags			= flags | IT_TXT_CENTER;
};


// SALIR: este menu es tambien el de pausa
INSTANCE MENUITEM_MAIN_EXIT(C_MENU_ITEM_DEF) 
{
	backpic		= MENU_ITEM_BACK_PIC;
	text[0]		= "Salir del juego";
	text[1]		= "Salir del mundo de Gothic II";  // Kommentar
	
	// Positionen  und Dimensionen
	posx		= 0;		posy		= MENU_MAIN_Y + MENU_MAIN_DY*3;	
	dimx		= 8100;		dimy		=  750;
	// Aktionen
	onSelAction[0]	= SEL_ACTION_STARTMENU;
	onSelAction_S[0]= "MENU_LEAVE_GAME";
	// Weitere Eigenschaften
	flags			= flags | IT_TXT_CENTER;
};


//
// Statische Items
//

INSTANCE MENUITEM_MAIN_HEADLINE2(C_MENU_ITEM_DEF) 
{
	backPic		= "menu_gothic.tga";
	// Positionen  und Dimensionen	
	posx		=  250;		posy		=  500;	
	dimx		= 7900;		dimy		= 2300;	
	// Weitere Eigenschaften
	alphaMode 		= "BLEND";	
	alpha			= 255;		
	flags			= flags | IT_TXT_CENTER;
	flags			= flags & ~IT_SELECTABLE;
};

INSTANCE MENUITEM_MAIN_HEADLINE(C_MENU_ITEM_DEF) 
{
	backPic		= "menu_gothicshadow.tga";
	// Positionen  und Dimensionen	
	posx		=  250;		posy		=  500;
	dimx		= 7900;		dimy		= 2300;				
	// Weitere Eigenschaften
	alphaMode		= "BLEND";	
	alpha			= 220;			
	flags			= flags | IT_TXT_CENTER;
	flags			= flags & ~IT_SELECTABLE;
};


INSTANCE MENUITEM_MAIN_TITULO(C_MENU_ITEM_DEF)
{
	text[0]		= "Tower Defense";
	posx		= 0;		posy		= 2650;
	dimx		= 8100;		dimy		= 600;
	fontName	= "font_old_20_white_hi.tga";
	flags		= flags | IT_TXT_CENTER;
	flags		= flags & ~IT_SELECTABLE;
};
