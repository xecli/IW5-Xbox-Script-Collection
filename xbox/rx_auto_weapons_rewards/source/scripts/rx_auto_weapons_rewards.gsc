// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of custom_killstreaks_rewards/automatic_weapons_rewards.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_auto_weapons_rewards of the mod rx_auto_weapons_rewards.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - Uses replacefunc, which CodXe has from IW5 v1.0.0 on, through the wrapper at the end of the file.
// - Fix (the match looked like plain Team Deathmatch): the original only gives rewards to a player who spawns holding iw5_m4_mp_shotgun_thermal, the class its servers force. By default the port accepts any spawn weapon (dvar rx_awr_any_class, default 1; 0 is the original check).
// - Added for the console: the choose-class screen is skipped. Once a player has a team, the port sends the first default class for him, as the menu would (dvar rx_autoclass, default 1; 0 leaves the class screen); the same after a team change. A class chosen later in the pause menu (Change Class) is not taken: the port refuses the pick and shows "Class changes are off in this mode" (dvar rx_lockclass, default 1; 0 allows class changes; read at map start). The pick is refused in front of the game's class choice (level._id_2AD8), so it is not given in the spawn grace period or the pre-match period either: the lock holds from the moment the player has a class until he changes team. The port closes no menu; the pause menu is untouched. The code is main() and the AutoClass and LockClass functions at the end of the file.
// - 1 list entries for the Intervention (iw5_cheytac) and the AK-74u (iw5_ak74u) removed: Plutonium added those weapons, the console game does not have them.
// - Stock names gsc-tool does not know, written as their numbers: _hasPerk = _id_27AF, isKillstreakWeapon = _id_2829, killShouldAddToKillstreak = _id_2CCE, streakName = _id_28FB.

#include maps\mp\_utility;

// This is required by _id_2CCE()
KILLSTREAK_GIMME_SLOT = 0;
KILLSTREAK_SLOT_1 = 1;
KILLSTREAK_SLOT_2 = 2;
KILLSTREAK_SLOT_3 = 3;
KILLSTREAK_ALL_PERKS_SLOT = 4;
KILLSTREAK_STACKING_START_SLOT = 5;

Main()
{
	AutoClassStart(); // port: see the end of the file
	replacefunc(maps\mp\_utility::_id_2CCE, ::WhitelistKillstreaksInKillsCount);
}

Init()
{
	kills_limit = 80; // Override score limit (required to make the script sync with how much kills is the limit)
	time_limit = 10; // Override time limit (optional, see SetLimits() reference)
	weapon_switch_kills = 10; // Every weapon_switch_kills the player's weapon will change (this is total kills, not killstreak)

	// Note that if you want to let bots earn rewards you need to disable custom classes or remove/change the WeaponIsValid() check in WeaponReward()
	level.bots_earn_rewards = true;
	// Create a class with the weapon and attachements you want and uncomment the Debug() line in OnPlayerSpawned() to get the full weapon name with attachments when you spawn
	level.available_weapon_rewards = [
		"iw5_m4_mp_reflex_silencer", 
		"iw5_scar_mp_reflex_silencer", 
		"iw5_cm901_mp_reflex_silencer", 
		"iw5_g36c_mp_reflex_silencer", 
		"iw5_acr_mp_reflex_silencer", 
		"iw5_ak47_mp_reflex_silencer",
		"iw5_fad_mp_reflex_silencer",
		"iw5_mp5_mp_reflexsmg_silencer",
		"iw5_ump45_mp_reflexsmg_silencer",
		"iw5_pp90m1_mp_reflexsmg_silencer",
		"iw5_p90_mp_reflexsmg_silencer",
		"iw5_m9_mp_reflexsmg_silencer",
		"iw5_mp7_mp_reflexsmg_silencer",
		
		"iw5_sa80_mp_reflexlmg_silencer",
		"iw5_mg36_mp_reflexlmg_silencer",
		"iw5_pecheneg_mp_reflexlmg_silencer",
		"iw5_mk46_mp_reflexlmg_silencer",
		"iw5_m60_mp_reflexlmg_silencer",
		"iw5_dragunov_mp_acog_silencer03",
		"iw5_rsass_mp_acog_silencer03"
	];

	level.killstreakSpawnShield = 0; // Disable anti killstreak protection on player spawn
	level.weapon_rewards = [];

	SetLimits(kills_limit, time_limit);
	InitWeaponRewards(kills_limit, weapon_switch_kills, "ac130_25mm_mp");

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

		if (!level.bots_earn_rewards)
		{
			if (isDefined(self.pers["isBot"]))
			{
				if (self.pers["isBot"])
				{
					return;
				}
			}
		}

		// Debug(self GetCurrentWeapon());
		
		self thread WeaponReward();
	}
}

// time_limit is optional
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

// The third parameter is optional. Without this parameter all weapons will be random. With a weapon passed as third parameter the last weapon will be the weapon of your choice
InitWeaponRewards(kills_limit, weapon_switch_kills, last_weapon)
{
	condition = kills_limit;
	if (IsDefined(last_weapon))
	{
		condition = kills_limit - weapon_switch_kills;
	}

	for (i = 0; i < condition; i = i + weapon_switch_kills)
	{
		is_unique = false;
		
		while (!is_unique)
		{
			random_weapon = GetRandomElementFromArray(level.available_weapon_rewards);

			weapon_already_exist = false;

			foreach (value in level.weapon_rewards)
			{
				if (value[1] == random_weapon)
				{
					weapon_already_exist = true;
					break;
				}
			}

			// If we already gave all the available weapons force the unique check to false so that we can keep giving weapons
			if (level.weapon_rewards.size >= level.available_weapon_rewards.size)
			{
				weapon_already_exist = false;
			}

			if (weapon_already_exist)
			{
				weapon_already_exist = false;
			}
			else
			{
				is_unique = true;
				level.weapon_rewards[level.weapon_rewards.size] = [i, random_weapon];
			}
		}
	}

	if (IsDefined(last_weapon))
	{
		level.weapon_rewards[level.weapon_rewards.size] = [kills_limit - weapon_switch_kills, last_weapon];

		// Because CheckWeaponReward() always excepts a next element we have to add a fake element so that the last element can still be compared with something, ignore this
		level.weapon_rewards[level.weapon_rewards.size] = [kills_limit, last_weapon];
	}
	else
	{
		// Because CheckWeaponReward() always excepts a next element we have to add a fake element so that the last element can still be compared with something, ignore this
		level.weapon_rewards[level.weapon_rewards.size] = [kills_limit, "none"];
	}
}

WeaponReward()
{
	self endon ("disconnect");
	level endon("game_ended");

	spawn_weapon = self GetCurrentWeapon();

	if (WeaponIsValid(spawn_weapon))
	{
		while(true)
		{
			CheckWeaponReward(level.weapon_rewards, spawn_weapon);
			wait 0.01;
		}
	}
}

CheckWeaponReward(weapon_rewards, spawn_weapon)
{
	player_kills = self.pers["kills"];

	for (i = 0; i < weapon_rewards.size; i++)
	{
		if (player_kills >= weapon_rewards[i][0] && player_kills < weapon_rewards[i+1][0])
		{
			if (self GetCurrentWeapon() == spawn_weapon)
			{
				self.pers["weapons_reward_tier"] = weapon_rewards[i][0];
				ReplaceWeapon(weapon_rewards[i][1]);
				break;
			}
			else if (i > 0 && self GetCurrentWeapon() == weapon_rewards[i-1][1])
			{
				self.pers["weapons_reward_tier"] = weapon_rewards[i][0];
				ReplaceWeapon(weapon_rewards[i][1]);
				break;
			}
		}
	}
}

ReplaceWeapon(new_weapon)
{
	self TakeAllWeapons();
	self GiveWeapon(new_weapon);
	self GiveWeapon("flare_mp"); // Tactical insertion - weapon_already_exist in common_mp.ff
	self SetSpawnWeapon(new_weapon); // This gives the weapon without playing the animation
}

WeaponIsValid(weapon)
{
	// port: the original only acts for one spawn weapon, the class its servers force
	// (iw5_m4_mp_shotgun_thermal). A console lobby has no such class, so by default any
	// spawn weapon counts. Dvar rx_awr_any_class 0 brings the original check back.
	if (GetDvar("rx_awr_any_class") != "0" && weapon != "none")
	{
		return true;
	}

	switch (weapon)
	{
		case "iw5_m4_mp_shotgun_thermal":
			return true;
		default:
			return false;
	}
}

GetRandomElementFromArray( array )
{
	new_array = [];
	foreach ( index, value in array )
	{
		new_array[ new_array.size ] = value;
	}

	if ( !new_array.size )
		return undefined;
	
	return new_array[ randomint( new_array.size ) ];
}

// Allow the AC-130 kills to be counted in player.pers["cur_kill_streak"]
WhitelistKillstreaksInKillsCount( weapon )
{	
	if ( self _id_27AF( "specialty_explosivebullets" ) )	
		return false;	
		
	if ( IsDefined( self.isJuggernautRecon ) && self.isJuggernautRecon == true )
		return false;

	if (weapon == "ac130_25mm_mp")
		return true;
		
	if ( IsDefined( level.killstreakChainingWeapons[weapon] ) )	
	{
		for( i = KILLSTREAK_SLOT_1; i < KILLSTREAK_SLOT_3 + 1; i++ )
		{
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

// port: this mod replaces what a class gives, so the choose-class screen is skipped: as soon as a player
// has a team, the first default class is sent for him, the same answer the menu sends (the game then
// closes the menu and spawns him). Dvar rx_autoclass, default 1; 0 leaves the class screen as it is.
// Called from the script's main(), which CodXe runs at every map start and round.
AutoClassStart()
{
    SetDvarIfUninitialized("rx_autoclass", 1);
    SetDvarIfUninitialized("rx_lockclass", 1);

    // port: the game calls level._id_2AD8 (the menus' class choice) for every class picked in the class
    // menu. Inside the grace period after a spawn it gives the new loadout at once; later it stores the
    // class for the next spawn. LockClassChoice sits in front of it, so a locked player's pick changes
    // nothing on either path. The dvar is read here, once per map start, because the choice runs inside
    // the menu notify, where no dvar is read.
    level.rx_lockclass_on = GetDvarInt("rx_lockclass");
    level.rx_classchoice_prev = level._id_2AD8;

    if (!IsDefined(level.rx_classchoice_prev))
    {
        level.rx_classchoice_prev = maps\mp\gametypes\_menus::_id_2AEA;
    }

    level._id_2AD8 = ::LockClassChoice;
    level thread AutoClassOnConnect();
}

// port: the class choice of the game's menus, with the lock in front. In the TU24 scripts every class
// pick goes through level._id_2AD8: the class menus (changeclass, and the split screen default and custom
// lists) in the menu loop of _menus.gsc, and the automatic "class0" pick; nothing else gives a class.
// The lock depends only on what the game keeps itself: a player who already has a class (pers["class"])
// is locked from that moment on, in the pre-match period, the grace period and later. A first class goes
// through, and so does the class after a team change, because the game clears pers["class"] when the team
// changes. It runs inside the menu notify, so it reads fields only and starts a thread that waits a frame
// before it shows the line.
LockClassChoice(response)
{
    if (level.rx_lockclass_on && IsDefined(self.pers["class"]) && self.pers["class"] != "")
    {
        self thread LockClassSay();
        return;
    }

    self [[ level.rx_classchoice_prev ]](response);
}

// port: the line for a refused pick, one server frame after the menu notify.
LockClassSay()
{
    self endon("disconnect");

    wait 0.05;

    self IPrintLnBold("Class changes are off in this mode");
}

// port: players who are already connected when this starts (the host can be) get the threads too.
AutoClassOnConnect()
{
    foreach (player in level.players)
    {
        player AutoClassThreads();
    }

    for (;;)
    {
        level waittill("connected", player);

        player AutoClassThreads();
    }
}

AutoClassThreads()
{
    if (IsDefined(self.rx_class_threads))
    {
        return;
    }

    self.rx_class_threads = true;
    self thread AutoClass();
    self thread LockClass();
}

// port: the class means nothing in this mode, so a class chosen in the pause menu (Change Class) is not
// taken: LockClassChoice refuses it, and the player is told why. What follows is the older fallback,
// kept in case another script bypasses level._id_2AD8: the choice is undone. No menu is closed by this code; the pause menu
// and the class list stay the game's own business. The game's handler has already stored the new class
// when this runs, so the class the player had before is put back one server frame later (never inside
// the notify itself). The first class of a player, and the class after a team change, are accepted.
// Dvar rx_lockclass, default 1; 0 lets players change class as usual.
LockClass()
{
    self endon("disconnect");

    // after a round switch the player still has his class and team
    if (IsDefined(self.pers["class"]) && self.pers["class"] != "" && IsDefined(self.pers["team"]))
    {
        self.rx_class_team = self.pers["team"];
    }

    for (;;)
    {
        // what the player has before the next menu answer
        lockedClass = self.pers["class"];
        lockedPrimary = self.pers["primary"];

        self waittill("menuresponse", menu, response);

        wait 0.05;

        if (!IsString(menu))
        {
            continue;
        }

        isClassMenu = (menu == game["menu_changeclass"]);

        if (IsDefined(game["menu_changeclass_defaults_splitscreen"]) && menu == game["menu_changeclass_defaults_splitscreen"])
        {
            isClassMenu = true;
        }

        if (IsDefined(game["menu_changeclass_custom_splitscreen"]) && menu == game["menu_changeclass_custom_splitscreen"])
        {
            isClassMenu = true;
        }

        if (!isClassMenu || !GetDvarInt("rx_lockclass"))
        {
            continue;
        }

        // the port's own pick, a first class, or a class after a team change (the game cleared the old one)
        if (IsDefined(self.rx_autopick) || !IsDefined(lockedClass) || lockedClass == "" || !IsDefined(self.rx_class_team) || self.rx_class_team != self.pers["team"])
        {
            self.rx_autopick = undefined;
            self.rx_class_team = self.pers["team"];
            continue;
        }

        if (IsDefined(self.pers["class"]) && self.pers["class"] == lockedClass)
        {
            continue;
        }

        self.pers["class"] = lockedClass;
        self._id_2AD8 = lockedClass; // the field the PC scripts call self.class
        self.pers["primary"] = lockedPrimary;
        self IPrintLnBold("Class changes are off in this mode");
    }
}

// Every half second: a player who has a team and no class gets the first default class. That covers the
// first join and a team change (the game clears the class then).
AutoClass()
{
    self endon("disconnect");

    for (;;)
    {
        wait 0.5;

        if (!GetDvarInt("rx_autoclass"))
        {
            continue;
        }

        if (!IsDefined(self.pers["team"]) || (self.pers["team"] != "allies" && self.pers["team"] != "axis"))
        {
            continue;
        }

        if (IsDefined(self.pers["class"]) && self.pers["class"] != "")
        {
            continue;
        }

        self.rx_autopick = true;
        self notify("menuresponse", game["menu_changeclass"], "class0");
    }
}

// port: replacefunc of CodXe is script function 0x9E; gsc-tool has no name for it.
replacefunc( old, new )
{
    return _func_09E( old, new );
}
