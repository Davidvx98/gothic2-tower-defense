// ============================================================
//  TOWER DEFENSE: la ventaja de cada faccion principal y el grito de guerra (los usa TD_Lider.d)
//  Archivo sin tildes a proposito: el juego lee Windows-1252, no UTF-8.
// ============================================================
//  Se compila antes que TD_MagiaTropas.d, que es quien llama a casi todo.
//  La de los mercenarios, 15 % mas de oro por orco muerto, esta en TD_AlMorir (TD_Comun.d).

const int TD_VENTAJA_CURA_PCT	= 15;	const int TD_VENTAJA_CURA	= 120;	// Paladines: golpes de cada cien que curan, y cuanto
const int TD_VENTAJA_BRUTAL_PCT	= 5;	const int TD_VENTAJA_BRUTAL	= 500;	// Piratas: golpes de cada cien, y el dano de otros dos
const int TD_VENTAJA_VUELVE_PCT	= 25;	// Hermandad: caidos que no esperan al final de la oleada
const int TD_VENTAJA_FUEGO		= 15;	// Magos de fuego: por ciento de dano de mas de los magos de torre
const int TD_VENTAJA_AGUA		= 10;	// Magos de agua: vida por segundo
const int TD_VENTAJA_HIELO		= 6;	const int TD_VENTAJA_CERCA	= 800;	// Magos de hielo: cada cuantos segundos, y a que distancia del lider en cm

const int AIV_TD_Latido			= 97;	// ultimo segundo en el que esta tropa ha recibido lo suyo

var int	TD_Latido;		// sube uno por segundo (TD_TickLider)
var int	TD_GritoQueda;		// segundos que le quedan al grito de guerra

// Una vez por vuelta del bucle de cada aliado, en 'self'; solo hace algo una vez por segundo.
func void TD_VentajaTropa ()
{
	if (self.aivar[AIV_TD_Latido] == TD_Latido) || (Npc_IsDead (self)) || (Hlp_GetInstanceID (self) == Hlp_GetInstanceID (TD_Guardian))
	{
		return;
	};
	self.aivar[AIV_TD_Latido] = TD_Latido;

	self.flags = 0;
	if (TD_GritoQueda > 0)
	{
		self.flags = NPC_FLAG_IMMORTAL;
	};

	if (TD_Faccion == TD_CLASE_AGUA)
	{
		Npc_ChangeAttribute (self, ATR_HITPOINTS, TD_VENTAJA_AGUA);
	};
};

// Golpe de uno de los nuestros, en 'other', al orco 'self' (lo llama TD_Golpeado).
func void TD_VentajaGolpe ()
{
	if (TD_Faccion == TD_CLASE_PALADIN) && (Hlp_Random (100) < TD_VENTAJA_CURA_PCT)
	{
		Npc_ChangeAttribute (other, ATR_HITPOINTS, TD_VENTAJA_CURA);
	};
	// A los jefes, no.
	if (TD_Faccion == TD_CLASE_PIRATA) && (Hlp_Random (100) < TD_VENTAJA_BRUTAL_PCT) && (self.aivar[AIV_TD_Clase] < TD_ORCO_CAUDILLO)
	{
		Wld_PlayEffect ("spellFX_InstantFireball_COLLIDE", self, self, 0, 0, 0, FALSE);
		B_MagicHurtNpc (other, self, TD_VENTAJA_BRUTAL);
	};
};

// Dano del hechizo de 'quien', con la ventaja del fuego si es una torre.
func int TD_VentajaHechizo (var C_Npc quien, var int dano)
{
	if (TD_Faccion == TD_CLASE_FUEGO) && (quien.guild == GIL_KDF)
	{
		return (dano * (100 + TD_VENTAJA_FUEGO)) / 100;
	};
	return dano;
};

// TRUE si el que acaba de caer vuelve ya, sin esperar al final de la oleada.
func int TD_VentajaVuelve ()
{
	return (TD_Faccion == TD_CLASE_TEMPLARIO) && (Hlp_Random (100) < TD_VENTAJA_VUELVE_PCT);
};

func int TD_Vive (var int instancia)
{
	var C_Npc npc;	npc = Hlp_GetNpc (instancia);
	if (Hlp_IsValidNpc (npc))
	{
		return Npc_IsDead (npc) == FALSE;
	};
	return FALSE;
};

// ---------- Los que no vuelven al caer: esqueletos y guardaespaldas ----------
const int TD_ESQUELETOS			= 15;	// uno por torre, dos para esta ventaja y el de Xardas; detras van los 15 guardaespaldas
var int	TD_Sueltos;				// un bit por cada uno que esta en el mapa, vivo o por enterrar (TD_QuitarSueltos)

// FALSE si el suyo aun esta en el mapa.
func int TD_LevantarEsqueleto (var int n, var string donde)
{
	if (TD_Sueltos & (1 << n))
	{
		return FALSE;
	};
	TD_Sueltos = TD_Sueltos | (1 << n);
	var C_Npc yo;	yo = Hlp_GetNpc (self);		// Daedalus no deja escribir yo = self, pero esto vale lo mismo
	Wld_InsertNpc (TD_Esqueleto1 + n, donde);
	self = Hlp_GetNpc (yo);						// insertar deja al nuevo en 'self'
	return TRUE;
};

// Con el caido en 'self'. Los esqueletos duran hasta que acaba la oleada (TD_TickLider).
func void TD_VentajaCaida ()
{
	if (TD_Faccion != TD_CLASE_NIGROMANTE) || (TD_Preparando)
	{
		return;
	};
	if (TD_LevantarEsqueleto (12, self.wp) == FALSE)
	{
		var int hay;	hay = TD_LevantarEsqueleto (13, self.wp);
	};
};
