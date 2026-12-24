////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////
///
///		Script functions for HOTKEYS (called by the engine)
///
////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////


////////////////////////////////////////////////////////////////////////////////
//
//	GAME_SCREEN_MAP
//

func int B_GetBestPlayerMap()
{
	if		(CurrentLevel == NEWWORLD_ZEN)
	{
		if		(Npc_HasItems(hero, ItWr_Map_NewWorld) >= 1)
		{
			return ItWr_Map_NewWorld;
		}
		else if (Npc_HasItems(hero, ItWr_Map_Shrine_MIS) >= 1)
		{
			return ItWr_Map_Shrine_MIS;
		}
		else if	(Npc_HasItems(hero, ItWr_Map_Caves_MIS) >= 1)
		{
			return ItWr_Map_Caves_MIS;
		}
		else if (Npc_HasItems(hero, ItWr_Map_NewWorld_Ornaments_Addon) >= 1)
		{
			return ItWr_Map_NewWorld_Ornaments_Addon;
		}
		else if (Npc_HasItems(hero, ItWr_Map_NewWorld_Dexter) >= 1)
		{
			return ItWr_Map_NewWorld_Dexter;
		}
		else if (Npc_HasItems(hero, ItWr_ShatteredGolem_MIS) >= 1)
		{
			return ItWr_ShatteredGolem_MIS;
		}
		else if (Npc_HasItems(hero, ItWr_Map_Orcelite_MIS) >= 1)
		{
			return ItWr_Map_Orcelite_MIS;
		}
		else if	(Npc_HasItems(hero, ItWr_Map_NewWorld_City) >= 1)
		{
			return ItWr_Map_NewWorld_City;
		};
	}
	else if (CurrentLevel == OLDWORLD_ZEN)
	{
		if		(Npc_HasItems(hero, ItWr_Map_OldWorld) >= 1)
		{
			return ItWr_Map_OldWorld;
		}
		else if	(Npc_HasItems(hero, ItWr_Map_OldWorld_Oremines_MIS) >= 1)
		{
			return ItWr_Map_OldWorld_Oremines_MIS;
		};
	}
	else if (CurrentLevel == DRAGONISLAND_ZEN)
	{
		// none
	}
	else if (CurrentLevel == ADDONWORLD_ZEN)
	{
		if		(Npc_HasItems(hero, ItWr_Map_AddonWorld) >= 1)
		{
			return ItWr_Map_AddonWorld;
		}
		else if (Npc_HasItems(hero, ItWr_Addon_TreasureMap) >= 1)
		{
			return ItWr_Addon_TreasureMap;
		};
	};
	
	return 0;
};

func int B_GetAnyPlayerMap()
{
	if		(Npc_HasItems(hero, ItWr_Map_NewWorld) >= 1)
	{
		return ItWr_Map_NewWorld;
	}
	else if (Npc_HasItems(hero, ItWr_Map_Shrine_MIS) >= 1)
	{
		return ItWr_Map_Shrine_MIS;
	}
	else if	(Npc_HasItems(hero, ItWr_Map_Caves_MIS) >= 1)
	{
		return ItWr_Map_Caves_MIS;
	}
	else if (Npc_HasItems(hero, ItWr_Map_NewWorld_Ornaments_Addon) >= 1)
	{
		return ItWr_Map_NewWorld_Ornaments_Addon;
	}
	else if (Npc_HasItems(hero, ItWr_Map_NewWorld_Dexter) >= 1)
	{
		return ItWr_Map_NewWorld_Dexter;
	}
	else if (Npc_HasItems(hero, ItWr_ShatteredGolem_MIS) >= 1)
	{
		return ItWr_ShatteredGolem_MIS;
	}
	else if (Npc_HasItems(hero, ItWr_Map_Orcelite_MIS) >= 1)
	{
		return ItWr_Map_Orcelite_MIS;
	}
	else if	(Npc_HasItems(hero, ItWr_Map_NewWorld_City) >= 1)
	{
		return ItWr_Map_NewWorld_City;
	}
	else if	(Npc_HasItems(hero, ItWr_Map_OldWorld) >= 1)
	{
		return ItWr_Map_OldWorld;
	}
	else if	(Npc_HasItems(hero, ItWr_Map_OldWorld_Oremines_MIS) >= 1)
	{
		return ItWr_Map_OldWorld_Oremines_MIS;
	}
	else if	(Npc_HasItems(hero, ItWr_Map_AddonWorld) >= 1)
	{
		return ItWr_Map_AddonWorld;
	}
	else if (Npc_HasItems(hero, ItWr_Addon_TreasureMap) >= 1)
	{
		return ItWr_Addon_TreasureMap;
	};

	return 0;
};

// TOWER DEFENSE: PLAYER_HOTKEY_SCREEN_MAP esta en TD_Control.d; aqui no hay mapas


////////////////////////////////////////////////////////////////////////////////
//
//	GAME_LAME_POTION / GAME_LAME_HEAL
//

func void B_LameSchlork ()
{
	Snd_Play ("DRINKBOTTLE");
};

func void PLAYER_HOTKEY_LAME_POTION()
{
	if (Npc_IsInState (hero,ZS_Dead) == FALSE)
	{	
		if (Npc_HasItems (hero,ItPo_Mana_03))
		&& (((hero.attribute[ATR_MANA_MAX])-(hero.attribute[ATR_MANA])) >= Mana_Elixier)
		{
			Npc_ChangeAttribute	(hero,	ATR_MANA,	Mana_Elixier);
			Npc_RemoveInvItem (hero,ItPo_Mana_03);
			B_LameSchlork ();
		}
		else if (Npc_HasItems (hero,ItPo_Mana_02))
		&& (((hero.attribute[ATR_MANA_MAX])-(hero.attribute[ATR_MANA])) >= MANA_Extrakt)
		{
			Npc_ChangeAttribute	(hero,	ATR_MANA,	MANA_Extrakt);
			Npc_RemoveInvItem (hero,ItPo_Mana_02);
			B_LameSchlork ();
		}
		else if (Npc_HasItems (hero,ItPo_Mana_01))
		&& (((hero.attribute[ATR_MANA_MAX])-(hero.attribute[ATR_MANA])) >= MANA_Essenz)
		{
			Npc_ChangeAttribute	(hero,	ATR_MANA,	MANA_Essenz);
			Npc_RemoveInvItem (hero,ItPo_Mana_01);
			B_LameSchlork ();
		}
		else if ((hero.attribute[ATR_MANA_MAX])!=(hero.attribute[ATR_MANA]))
		{
				if (Npc_HasItems (hero,ItPo_Mana_01))
				{
					Npc_ChangeAttribute	(hero,	ATR_MANA,	Mana_Essenz);
					Npc_RemoveInvItem (hero,ItPo_Mana_01);
					B_LameSchlork ();
				}
				else if (Npc_HasItems (hero,ItPo_Mana_02))
				{
					Npc_ChangeAttribute	(hero,	ATR_MANA,	MANA_Extrakt);
					Npc_RemoveInvItem (hero,ItPo_Mana_02);
					B_LameSchlork ();
				}
				else if (Npc_HasItems (hero,ItPo_Mana_03))
				{
					Npc_ChangeAttribute	(hero,	ATR_MANA,	MANA_Elixier);
					Npc_RemoveInvItem (hero,ItPo_Mana_03);
					B_LameSchlork ();
				}
				else
				{
					Print ("¡No hay ninguna poción de maná disponible!");
				};
		 }
		 else
		 {
				Print ("¡Ya se ha llegado al máximo de maná!");
		 };
	};
};

func void PLAYER_HOTKEY_LAME_HEAL ()
{

if (Npc_IsInState (hero,ZS_Dead)==FALSE)
	{	
		if (Npc_HasItems (hero,ItPo_HEALTH_03))
		&& (((hero.attribute[ATR_HITPOINTS_MAX])-(hero.attribute[ATR_HITPOINTS])) >= HP_Elixier)
		{
			Npc_ChangeAttribute	(hero,	ATR_HITPOINTS,	HP_Elixier);
			Npc_RemoveInvItem (hero,ItPo_HEALTH_03);
			B_LameSchlork ();
		}
		else if (Npc_HasItems (hero,ItPo_HEALTH_02))
		&& (((hero.attribute[ATR_HITPOINTS_MAX])-(hero.attribute[ATR_HITPOINTS])) >= HP_Extrakt)
		{
			Npc_ChangeAttribute	(hero,	ATR_HITPOINTS,	HP_Extrakt);
			Npc_RemoveInvItem (hero,ItPo_HEALTH_02);
			B_LameSchlork ();
		}
		else if (Npc_HasItems (hero,ItPo_HEALTH_01))
		&& (((hero.attribute[ATR_HITPOINTS_MAX])-(hero.attribute[ATR_HITPOINTS])) >= HP_Essenz)
		{
			Npc_ChangeAttribute	(hero,	ATR_HITPOINTS,	HP_Essenz);
			Npc_RemoveInvItem (hero,ItPo_HEALTH_01);
			B_LameSchlork ();
		}
		else if ((hero.attribute[ATR_HITPOINTS_MAX])!=(hero.attribute[ATR_HITPOINTS]))
		{
				if (Npc_HasItems (hero,ItPo_HEALTH_01))
				{
					Npc_ChangeAttribute	(hero,	ATR_HITPOINTS,	HP_Essenz);
					Npc_RemoveInvItem (hero,ItPo_HEALTH_01);
					B_LameSchlork ();
				}
				else if (Npc_HasItems (hero,ItPo_HEALTH_02))
				{
					Npc_ChangeAttribute	(hero,	ATR_HITPOINTS,	HP_Extrakt);
					Npc_RemoveInvItem (hero,ItPo_HEALTH_02);
					B_LameSchlork ();
				}
				else if (Npc_HasItems (hero,ItPo_HEALTH_03))
				{
					Npc_ChangeAttribute	(hero,	ATR_HITPOINTS,	HP_Elixier);
					Npc_RemoveInvItem (hero,ItPo_HEALTH_03);
					B_LameSchlork ();
				}
				else
				{
					Print ("¡No hay pociones de curación disponibles!");
				};
		 }
		 else
		 {
				Print ("¡Fuerza vital máxima alcanzada!");
		 };
	};
};
