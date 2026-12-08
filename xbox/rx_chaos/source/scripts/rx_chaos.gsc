// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of gamemodes/chaos.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_chaos of the mod rx_chaos.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - Uses replacefunc, which CodXe has from IW5 v1.0.0 on, through the wrapper at the end of the file.
// - jump_disableFallDamage, jump_autoBunnyHop, g_playerCollision and g_playerEjection are dvars only Plutonium has; they are still set and do nothing. Fall damage is switched off with the stock dvars bg_fallDamageMinHeight and bg_fallDamageMaxHeight instead.
// - The explosive shot and the ammo refill run one server frame (0.05 s) after the game's weapon_fired / reload notify instead of inside it.
// - Two debug Print lines that read pers["clientData"] (set by a PC server tool, undefined here) are removed: reading a field of undefined stops the spawn thread.
// - Added for the console: the choose-class screen is skipped. Once a player has a team, the port sends the first default class for him, as the menu would (dvar rx_autoclass, default 1; 0 leaves the class screen); the same after a team change. A class chosen later in the pause menu (Change Class) is not taken: the port refuses the pick and shows "Class changes are off in this mode" (dvar rx_lockclass, default 1; 0 allows class changes; read at map start). The pick is refused in front of the game's class choice (level._id_2AD8), so it is not given in the spawn grace period or the pre-match period either: the lock holds from the moment the player has a class until he changes team. The port closes no menu; the pause menu is untouched. The code is main() and the AutoClass and LockClass functions at the end of the file.
// - 4 list entries for the Intervention (iw5_cheytac) and the AK-74u (iw5_ak74u) removed: Plutonium added those weapons, the console game does not have them.
// - Stock names gsc-tool does not know, written as their numbers: clearKillstreaks = _id_2DD6, giveLoadout = _id_2A52, guid = _id_192B, killShouldAddToKillstreak = _id_2CCE.

/*
======================================================================
|                         Game: Plutonium IW5 	                     |
|                   Description : Chaos custom mode                  |
|                            Author: Resxt                           |
======================================================================
| https://github.com/Resxt/Plutonium-IW5-Scripts/tree/main/gamemodes |
======================================================================
*/

#include maps\mp\_utility;
#include maps\mp\gametypes\_class;
//#include maps\mp\bots\_bot_utility; // Uncomment if using Bot Warfare

/* Entry point */

Init()
{
    InitChaos();
}



/* Init section */ 

InitChaos()
{
    replacefunc(maps\mp\_utility::allowClassChoice, ::ReplaceAllowClassChoice);
    replacefunc(maps\mp\_utility::allowTeamChoice, ::ReplaceAllowTeamChoice);
    replacefunc(maps\mp\_utility::_id_2CCE, ::ReplaceKillShouldAddToKillstreak);

    level.killstreakSpawnShield = 0; // Disable anti killstreak protection on player spawn
    level.callbackplayerdamagestub = level.callbackplayerdamage;
    level.callbackplayerdamage = ::ChaosDamages; // Disable direct bullet hit damage and self damage (explosions)

    InitConfigVariables();
    InitGameVariables();
    
    SetGameLimits(level.chaos_kills_limit, (level.chaos_kills_limit / 5));

    SetDvar("player_sustainAmmo", 0);
    SetDvar("jump_height", 585);
    SetDvar("g_speed", 475);
    SetDvar("g_gravity", 400);
    SetDvar("g_playerCollision", 2);
    SetDvar("g_playerEjection", 2);
    SetDvar("jump_autoBunnyHop", 1);
    SetDvar("jump_disableFallDamage", 1); // Plutonium only
    SetDvar("bg_fallDamageMinHeight", 9998); // port: the stock way to switch fall damage off
    SetDvar("bg_fallDamageMaxHeight", 9999);
    SetDvar("jump_slowdownEnable", 0);
    SetDvar("jump_spreadAdd", 0);

    level thread OnPlayerConnect();
}

InitConfigVariables()
{
    level.chaos_kills_limit = 125;
    
    level.chaos_config_levels[0]["weapons"] = ["iw5_cm901_mp", "iw5_cm901_mp_silencer", "iw5_mk14_mp", "iw5_mk14_mp_silencer", "iw5_ak47_mp", "iw5_ak47_mp_silencer", "iw5_ump45_mp", "iw5_ump45_mp_silencer", "iw5_mp9_mp", "iw5_mp9_mp_silencer02"];
    level.chaos_config_levels[0]["bullets"] = ["ac130_40mm_mp", "ims_projectile_mp"];
    level.chaos_config_levels[25]["weapons"] = ["iw5_dragunov_mp", "iw5_dragunov_mp_silencer03", "iw5_dragunov_mp_acog", "iw5_dragunov_mp_acog_silencer03", "iw5_rsass_mp", "iw5_rsass_mp_silencer03", "iw5_rsass_mp_acog", "iw5_rsass_mp_acog_silencer03", "iw5_usas12_mp", "iw5_usas12_mp_silencer03", "iw5_usas12_mp_reflex", "iw5_usas12_mp_reflex_silencer03"];
    level.chaos_config_levels[25]["bullets"] = ["m320_mp", "rpg_mp", "remote_mortar_missile_mp"];
    level.chaos_config_levels[50]["weapons"] = ["iw5_44magnum_mp", "iw5_usp45_mp", "iw5_deserteagle_mp", "iw5_mp412_mp", "iw5_p99_mp", "iw5_fnfiveseven_mp", "iw5_44magnum_mp_silencer02", "iw5_usp45_mp_silencer02", "iw5_deserteagle_mp_silencer02", "iw5_mp412_mp_silencer02", "iw5_p99_mp_silencer02", "iw5_fnfiveseven_mp_silencer02", "iw5_44magnum_mp_akimbo", "iw5_usp45_mp_akimbo", "iw5_deserteagle_mp_akimbo", "iw5_mp412_mp_akimbo", "iw5_p99_mp_akimbo", "iw5_fnfiveseven_mp_akimbo", "iw5_44magnum_mp_akimbo_silencer02", "iw5_usp45_mp_akimbo_silencer02", "iw5_deserteagle_mp_akimbo_silencer02", "iw5_mp412_mp_akimbo_silencer02", "iw5_p99_mp_akimbo_silencer02", "iw5_fnfiveseven_mp_akimbo_silencer02"];
    level.chaos_config_levels[50]["bullets"] = ["stinger_mp"];
    level.chaos_config_levels[75]["weapons"] = ["iw5_l96a1_mp", "iw5_msr_mp", "iw5_l96a1_mp_silencer03", "iw5_msr_mp_silencer03", "iw5_l96a1_mp_acog", "iw5_msr_mp_acog", "iw5_l96a1_mp_acog_silencer03", "iw5_msr_mp_acog_silencer03"];
    level.chaos_config_levels[75]["bullets"] = ["ac130_105mm_mp", "javelin_mp"];
    level.chaos_config_levels[100]["weapons"] = ["iw5_ksg_mp", "iw5_spas12_mp", "iw5_striker_mp", "iw5_1887_mp"];
    level.chaos_config_levels[100]["bullets"] = ["uav_strike_projectile_mp"];
}

InitGameVariables()
{
    foreach (key in GetArrayKeys(level.chaos_config_levels))
    {
        level.chaos_levels[key]["weapon"] = GetRandomElementInArray(level.chaos_config_levels[key]["weapons"]);
        level.chaos_levels[key]["bullet"] = GetRandomElementInArray(level.chaos_config_levels[key]["bullets"]);
    }
}



/* Player section */

OnPlayerConnect()
{
    for(;;)
    {
        level waittill("connected", player);

        player.pers["chaos_level"] = 0;
        player.pers["last_registered_kills"] = 0;

        player thread OnPlayerSpawned();
        player thread OnPlayerKill();
        player thread OnPlayerReload();
    }
}

OnPlayerSpawned()
{
    self endon("disconnect");
    
    for(;;)
    {
        self waittill("spawned_player");

        self GivePlayerEquipment();

    }
}

OnPlayerKill()
{
    self endon("disconnect");

    for (;;)
    {
        self waittill( "killed_enemy" );

        killsForNewWeapon = self.pers["chaos_level"] + 25;

        if (self.pers["last_registered_kills"] < killsForNewWeapon && self.kills >= killsForNewWeapon && killsForNewWeapon != level.chaos_kills_limit)
        {
            self.pers["chaos_level"] = killsForNewWeapon;

            self notify("chaos_level_up");

            self GivePlayerEquipment();
        }
    }
}

OnPlayerReload()
{
    level endon( "game_ended" );
    self endon( "disconnect" );

    for (;;)
    {
        self waittill( "reload" );
        wait 0.05; // port: do the work from the script's own tick, not inside the game's notify

        self GiveMaxAmmo(self GetCurrentWeapon());
    }
}

ClearPlayerClass()
{
    self.pers["gamemodeLoadout"] = self cloneLoadout();	
    
    self.pers["gamemodeLoadout"]["loadoutJuggernaut"] = false;
    self.pers["gamemodeLoadout"]["loadoutPrimary"] = "none";
    self.pers["gamemodeLoadout"]["loadoutSecondary"] = "none";
    self.pers["gamemodeLoadout"]["loadoutKillstreak1"] = "none";
    self.pers["gamemodeLoadout"]["loadoutKillstreak2"] = "none";
    self.pers["gamemodeLoadout"]["loadoutKillstreak3"] = "none";
    self.pers["gamemodeLoadout"]["loadoutPerk1"] = "none";
    self.pers["gamemodeLoadout"]["loadoutPerk2"] = "none";
    self.pers["gamemodeLoadout"]["loadoutPerk3"] = "none";

    if (!self IsBot())
	{
		self maps\mp\gametypes\_class::_id_2A52(self.team, "gamemode", false, true);
	}
	else
	{
        //self botGiveLoadout(self.team, "gamemode", false, true); // Uncomment if using Bot Warfare
	}

    maps\mp\killstreaks\_killstreaks::_id_2DD6();
}

GiveChaosWeapon()
{
    self TakeAllWeapons();

    newWeapon = level.chaos_levels[self.pers["chaos_level"]]["weapon"];

    self GiveWeapon(newWeapon);
    self SwitchToWeapon(newWeapon);
    self GiveMaxAmmo(newWeapon);
    self SetSpawnWeapon(newWeapon);

    self thread GiveChaosBullets(level.chaos_levels[self.pers["chaos_level"]]["bullet"]);
}

GiveChaosBullets(bulletType)
{
self endon("death");
self endon("chaos_level_up");

for(;; )
{
self waittill( "weapon_fired" );
// port: the projectile is fired one server frame later, from a thread of its own, so that nothing but
// starting that thread happens inside the game's notify and no shot is missed
self thread ChaosBullet(bulletType);		  
}
}
// port: see GiveChaosBullets()
ChaosBullet(bulletType)
{
self endon("disconnect");
self endon("death");

wait 0.05;

MagicBullet(bulletType, self getTagOrigin("tag_eye"), self GetCursorPos(), self );
}

GetCursorPos()
{
return BulletTrace( self getTagOrigin("tag_eye"), vector_scal(anglestoforward(self getPlayerAngles()),1000000), 0, self )[ "position" ];
}
vector_scal(vec, scale)
{
return (vec[0] * scale, vec[1] * scale, vec[2] * scale);
}

GiveChaosPerks()
{
    self GivePerk("specialty_longersprint", false); // Extreme conditioning
    self GivePerk(GetProPerkName("specialty_longersprint"), false); // Extreme conditioning PRO

    self GivePerk("specialty_bulletaccuracy", false); // Steady aim
    self GivePerk(GetProPerkName("specialty_bulletaccuracy"), false); // Steady aim PRO

    self GivePerk(GetProPerkName("specialty_quieter"), false); // Dead silence PRO
}

GivePlayerEquipment()
{
    self ClearPlayerClass();
    self DisableWeaponPickup();
        
    self GiveChaosWeapon();
    self GiveChaosPerks();
}



/* Utils section */

GetRandomElementInArray(array)
{
    return array[GetArrayKeys(array)[randomint(array.size)]];
}


GetProPerkName(perkName)
{
    return tablelookup( "mp/perktable.csv", 1, perkName, 8 );
}

/*
<kills_limit> the amount of kills to win
<time_limit> the amount of minutes until the game ends (optional)
Example:
SetGameLimits(20); will change the kills limit to 20
SetGameLimits(40, 15); will change the kills limit to 40 and the time limit to 15 minutes
*/
SetGameLimits(kills_limit, time_limit)
{
    score_multiplier = 0;

    switch(level.gameType)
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

IsBot()
{
    return IsDefined(self.pers["isBot"]) && self.pers["isBot"];
}



/* Replaced functions section */

ReplaceAllowClassChoice()
{
	return false;	
}

ReplaceAllowTeamChoice()
{   
    return false;
}

ReplaceKillShouldAddToKillstreak()
{
    return true;
}

ChaosDamages( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset )
{
	if (isDefined(eAttacker))
	{
		if (isDefined(eAttacker._id_192B) && isDefined(self._id_192B))
		{
			if (eAttacker._id_192B == self._id_192B)
			{
				iDamage = 0;
			}
			else
			{
				if (sMeansOfDeath == "MOD_RIFLE_BULLET" || sMeansOfDeath == "MOD_PISTOL_BULLET")
				{
					iDamage = 0;
				}
			}
		}
	}
		
	self [[level.callbackplayerdamagestub]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset );
}

// port: this mod replaces what a class gives, so the choose-class screen is skipped: as soon as a player
// has a team, the first default class is sent for him, the same answer the menu sends (the game then
// closes the menu and spawns him). Dvar rx_autoclass, default 1; 0 leaves the class screen as it is.
// CodXe calls main() before init(), at every map start and round.
Main()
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
