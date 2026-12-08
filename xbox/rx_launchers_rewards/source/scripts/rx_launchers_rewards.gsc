// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of custom_killstreaks_rewards/launchers_weapons_rewards.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_launchers_rewards of the mod rx_launchers_rewards.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - Uses replacefunc, which CodXe has from IW5 v1.0.0 on, through the wrapper at the end of the file.
// - Deliberate Xbox adaptation: the rewards start when the spawn loadout holds a launcher (primary or secondary, attachment suffixes allowed), not only when the weapon in hand at spawn is one; on MW3 a launcher is always the secondary. The launcher found is the reward at 35 kills, as the spawn weapon was in the original.
// - Stock names gsc-tool does not know, written as their numbers: _hasPerk = _id_27AF, isKillstreakWeapon = _id_2829, killShouldAddToKillstreak = _id_2CCE, streakName = _id_28FB.

#include maps\mp\_utility;

KILLSTREAK_GIMME_SLOT = 0;
KILLSTREAK_SLOT_1 = 1;
KILLSTREAK_SLOT_2 = 2;
KILLSTREAK_SLOT_3 = 3;
KILLSTREAK_ALL_PERKS_SLOT = 4;
KILLSTREAK_STACKING_START_SLOT = 5;

Main()
{
	replacefunc(maps\mp\_utility::_id_2CCE, ::WhitelistKillstreaksInKillsCount);
}

Init()
{
	kills_limit = 120; // Override score limit
	time_limit = 10; // Override time limit

	level.killstreakSpawnShield = 0; // Disable anti killstreak protection on player spawn

	SetLimits(kills_limit, time_limit); // This is optional
		
	level thread OnPlayerConnect();
}

OnPlayerConnect()
{
    for(;;)
    {
        level waittill("connected", player);
        player thread OnPlayerSpawned();
    }
}

OnPlayerSpawned()
{
	self endon("disconnect");
     for(;;)
     {
		self waittill("spawned_player");

		if (isDefined(self.pers["isBot"]))
		{
			if (self.pers["isBot"])
			{
				return;
			}
		}
		
		self thread WeaponReward();
	}
}

WeaponReward()
{
	self endon ("disconnect");
	level endon("game_ended");

	// port: the original took the weapon in hand at spawn. On the Xbox a launcher is
	// always the secondary weapon, so no class spawns holding one; the port looks for a
	// launcher anywhere in the spawn loadout instead, and gives that one back at 35 kills.
	spawn_weapon = self FindLoadoutLauncher();

	if (IsDefined(spawn_weapon))
	{
		while(true)
		{
			weapon_rewards = [[5, "m320_mp"], [10, "rpg_mp"], [15, "ac130_40mm_mp"], [25, "ac130_105mm_mp"], [35, spawn_weapon]]; // [kills_required, weapon_reward]
			CheckWeaponReward(weapon_rewards);
			wait 0.01;
		}
	}
}

CheckWeaponReward(weapon_rewards)
{
	current_kill_streak = self.pers["cur_kill_streak"];

	// Whenever a player got all the rewards we force current_kill_streak to still be synchronized with weapon_rewards kills requirements.
	// If our last weapon_rewards kill requirement is 35 and current_kill_streak is 36 then current_kill_streak will be changed to 1 (so at 40 kills we'll get the reward for 5 kills again and so on)
	last_reward_kills = weapon_rewards[weapon_rewards.size-1][0];
	if (current_kill_streak > last_reward_kills)
	{
		current_kill_streak = current_kill_streak - (last_reward_kills * floor(current_kill_streak / last_reward_kills)) + 1;
	}

	for (i = 0; i < weapon_rewards.size; i++)
	{
		next_reward = weapon_rewards[i][1];
		if (current_kill_streak >= weapon_rewards[i][0] && current_kill_streak < weapon_rewards[i+1][0] && self GetCurrentWeapon() != next_reward)
		{
			ReplaceWeapon(next_reward);
			break;
		}
	}
}

ReplaceWeapon(new_weapon)
{
	self TakeAllWeapons();
	self GiveWeapon(new_weapon);
	self GiveWeapon("semtex_mp"); // Found in dsr files
	self GiveWeapon("flare_mp"); // Tactical insertion - found in common_mp.ff
	self SetSpawnWeapon(new_weapon); // This gives the weapon without playing the animation
}

// port: the first weapon of the loadout (primary or secondary) that is a launcher, or
// undefined. The weapon name may carry attachment or camo suffixes ("iw5_smaw_mp_...").
FindLoadoutLauncher()
{
	weapons = self GetWeaponsListPrimaries();

	for (i = 0; i < weapons.size; i++)
	{
		if (WeaponIsValid(LauncherBaseName(weapons[i])))
		{
			return weapons[i];
		}
	}

	return undefined;
}

// port: the launcher name a weapon name starts with ("iw5_smaw_mp_camo01" -> "iw5_smaw_mp"),
// or the name itself.
LauncherBaseName(weapon)
{
	names = ["iw5_smaw_mp", "rpg_mp", "m320_mp", "xm25_mp", "javelin_mp"];

	for (i = 0; i < names.size; i++)
	{
		if (weapon == names[i] || (weapon.size > names[i].size && GetSubStr(weapon, 0, names[i].size + 1) == names[i] + "_"))
		{
			return names[i];
		}
	}

	return weapon;
}

WeaponIsValid(weapon)
{
	switch (weapon)
	{
		case "iw5_smaw_mp":
			return true;
		case "rpg_mp":
			return true;
		case "m320_mp":
			return true;
		case "xm25_mp":
			return true;
		case "javelin_mp":
			return true;
		default:
			return false;
	}
}

SetLimits(kills_limit, time_limit)
{
	score_multiplier = 0;

	switch (level.gameType)
	{
		case "dm":
			score_multiplier = 50;
			break;
		case "war":
			score_multiplier = 100;
			break;
		default:
			score_multiplier = 50;
			break;
	}

	SetDvar("scr_" + level.gameType + "_scorelimit", kills_limit * score_multiplier);
	SetDvar("scorelimit", kills_limit * score_multiplier);

	if (IsDefined(time_limit))
	{
		SetDvar("scr_" + level.gameType + "_timelimit", time_limit);
		SetDvar("timelimit", time_limit);
	}
}

// Allow the AC-130 kills to be counted in player.pers["cur_kill_streak"]
WhitelistKillstreaksInKillsCount( weapon )
{	
	if ( self _id_27AF( "specialty_explosivebullets" ) )	
		return false;	
		
	if ( IsDefined( self.isJuggernautRecon ) && self.isJuggernautRecon == true )
		return false;

	if (weapon == "ac130_40mm_mp")
		return true;

	if (weapon == "ac130_105mm_mp")
		return true;
		
	if ( IsDefined( level.killstreakChainingWeapons[weapon] ) )	
	{
		for( i = KILLSTREAK_SLOT_1; i < KILLSTREAK_SLOT_3 + 1; i++ )
		{
			// only if it was earned this life
			if( IsDefined( self.pers["killstreaks"][i] ) && 
				IsDefined( self.pers["killstreaks"][i]._id_28FB ) &&
				self.pers["killstreaks"][i]._id_28FB == level.killstreakChainingWeapons[weapon] && 
				IsDefined( self.pers["killstreaks"][i].lifeId ) && 
				self.pers["killstreaks"][i].lifeId == self.pers["deaths"] )
			{
				return self streakShouldChain( level.killstreakChainingWeapons[weapon] );
			}
		}		
		return false;
	}
		
	return !_id_2829( weapon );	
}

// Prints text in the bootstrapper
Debug(text)
{
    Print(text);
}

// port: replacefunc of CodXe is script function 0x9E; gsc-tool has no name for it.
replacefunc( old, new )
{
    return _func_09E( old, new );
}
