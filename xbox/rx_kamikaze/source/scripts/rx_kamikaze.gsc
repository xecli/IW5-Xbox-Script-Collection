// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of gamemodes/kamikaze.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_kamikaze of the mod rx_kamikaze.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - Uses replacefunc, which CodXe has from IW5 v1.0.0 on, through the wrapper at the end of the file.
// - jump_disableFallDamage, jump_autoBunnyHop, g_playerCollision and g_playerEjection are dvars only Plutonium has; they are still set and do nothing. Fall damage is switched off with the stock dvars bg_fallDamageMinHeight and bg_fallDamageMaxHeight instead.
// - The blast runs one server frame (0.05 s) after the detonator press: the kills it makes update HUD values, and HUD work must not run inside a button notify.
// - Added for bots: a bot never presses the detonator, so BotDetonate() sends the same "detonate" notify for a Bot Warfare bot (pers["isBot"], looked at after the spawn, not at connect) when a living enemy is inside nine tenths of its blast radius and the detonation is allowed, after a short random delay. Dvar rx_kamikaze_bots, default 1; 0 switches it off. The script calls nothing of Bot Warfare and loads without it.
// - HUD text: the original font scale 0.65 is too small on a TV; the port uses 1.0 and scales the offsets from the screen edge the text hangs from by the same factor (1/0.65, rounded to a quarter unit), so the lines keep their order and spacing and do not overlap. The anchors are unchanged. Two lines at the top centre: y 7.5 -> 11.5 (detonation interval) and 18.75 -> 28.75 (blast radius).
// - Added for the console: the choose-class screen is skipped. Once a player has a team, the port sends the first default class for him, as the menu would (dvar rx_autoclass, default 1; 0 leaves the class screen); the same after a team change. A class chosen later in the pause menu (Change Class) is not taken: the port refuses the pick and shows "Class changes are off in this mode" (dvar rx_lockclass, default 1; 0 allows class changes; read at map start). The pick is refused in front of the game's class choice (level._id_2AD8), so it is not given in the spawn grace period or the pre-match period either: the lock holds from the moment the player has a class until he changes team. The port closes no menu; the pause menu is untouched. The code is main() and the AutoClass and LockClass functions at the end of the file.
// - Stock names gsc-tool does not know, written as their numbers: c4death = _id_17AC, clearKillstreaks = _id_2DD6, giveLoadout = _id_2A52, teamBased = _id_26D9.

#include maps\mp\gametypes\_hud_util;
#include maps\mp\gametypes\_class;
//#include maps\mp\bots\_bot_utility; // Uncomment if using Bot Warfare
#include maps\mp\_utility;

Init()
{
    InitKamikazeMode();
}

InitKamikazeMode()
{
    SetGameLimits(75, 15);

    replacefunc(maps\mp\_utility::allowClassChoice, ::ReplaceAllowClassChoice);
    replacefunc(maps\mp\_utility::allowTeamChoice, ::ReplaceAllowTeamChoice);

    level.kamikaze_attack_detonate_interval_time = 0.75; // The time between two attacks when holding the attack button

    level.kamikaze_player_default_radius = 350;
    level.kamikaze_player_default_max_damage = 2000;
    level.kamikaze_player_default_min_damage = 1000;

    level.kamikaze_player_detonate_reduce_time = 0.375;
    level.kamikaze_player_increase_radius = 12.5;

    level.kamikaze_bonus_increase_radius_kills = 5;
    level.kamikaze_bonus_decrease_detonate_interval_kills = 15;

    SetDvar("player_sustainAmmo", 1);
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

OnPlayerConnect()
{
    for (;;)
    {
        level waittill("connected", player);

        player.pers["kamikaze_radius"] = level.kamikaze_player_default_radius;
        player.pers["kamikaze_max_damage"] = level.kamikaze_player_default_max_damage;
        player.pers["kamikaze_min_damage"] = level.kamikaze_player_default_min_damage;
        player.pers["kamikaze_detonate_interval_time"] = 3;
        player.pers["kamikaze_radius_increase_kills"] = level.kamikaze_bonus_increase_radius_kills;
        player.pers["kamikaze_detonate_decrease_kills"] = level.kamikaze_bonus_decrease_detonate_interval_kills;

        player.last_registered_kills = 0;

        player thread OnPlayerSpawned();
        player thread OnPlayerKill();

        if (!player IsBot())
        {
            player DisplayPlayerRadius();
            player DisplayPlayerDetonationInterval();
        }
    }
}

OnPlayerSpawned()
{
    self endon("disconnect");
    
    for(;;)
    {
        self waittill("changed_kit");

        self.pers["detonate_allowed"] = true;

        self ClearPlayerClass();
        self ReplaceWeapons();
        self GiveKamikazePerks();

        self thread OnPlayerDetonate();
        self thread BotDetonate(); // port: a bot presses no button
        self thread OnDetonateAllowed();
        self thread OnDetonateDisallowed();
    }
}

OnPlayerDetonate()
{
    self endon("disconnect");
    self endon("death");

    for(;;)
    {
        self waittill( "detonate" );
        wait 0.05; // port: leave the button notify before the blast and its HUD updates run

        if (self.pers["detonate_allowed"])
        {
            self DetonatePlayer();
            
            self notify("detonate_disallowed");
        }
    }
}

OnDetonateAllowed()
{
    self endon("disconnect");
    self endon("death");

    for(;;)
    {
        self waittill( "detonate_allowed" );

        self.pers["detonate_allowed"] = true;
        self playlocalsound("ammo_crate_use");
    }
}

OnDetonateDisallowed()
{
    self endon("disconnect");
    self endon("death");

    for(;;)
    {
        self waittill( "detonate_disallowed" );

        self.pers["detonate_allowed"] = false;

        wait self.pers["kamikaze_detonate_interval_time"];

        self notify("detonate_allowed");
    }
}

OnPlayerKill()
{
    self endon("disconnect");

    for (;;)
    {
        self waittill( "killed_enemy" );

        if (self.kills >= self.pers["kamikaze_radius_increase_kills"] && self.last_registered_kills < self.pers["kamikaze_radius_increase_kills"])
        {
            self playlocalsound("copycat_steal_class");

            self.pers["kamikaze_radius_increase_kills"] = self.pers["kamikaze_radius_increase_kills"] + level.kamikaze_bonus_increase_radius_kills;
            self.pers["kamikaze_radius"] = self.pers["kamikaze_radius"] + level.kamikaze_player_increase_radius;
            
            self.player_radius_text setValue(self.pers["kamikaze_radius"]);
        }

        if (self.kills >= self.pers["kamikaze_detonate_decrease_kills"] && self.last_registered_kills < self.pers["kamikaze_detonate_decrease_kills"])
        {
            self playlocalsound("copycat_steal_class");

            self.pers["kamikaze_detonate_decrease_kills"] = self.pers["kamikaze_detonate_decrease_kills"] + level.kamikaze_bonus_decrease_detonate_interval_kills;
            self.pers["kamikaze_detonate_interval_time"] = self.pers["kamikaze_detonate_interval_time"] - level.kamikaze_player_detonate_reduce_time;

            self.player_detonation_interval_text setValue(self.pers["kamikaze_detonate_interval_time"]);
        }

        self.last_registered_kills = self.kills;
    }
}

DetonatePlayer()
{
    self playsound("detpack_explo_default");
    playfx(level._id_17AC, self.origin);
    self radiusdamage( self.origin, self.pers["kamikaze_radius"], self.pers["kamikaze_max_damage"], self.pers["kamikaze_min_damage"], self );
}

ReplaceWeapons()
{
    self TakeAllWeapons();

    newWeapon = "c4death_mp";

    self GiveWeapon(newWeapon);
    self SwitchToWeapon(newWeapon);
    self SetSpawnWeapon(newWeapon);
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

GiveKamikazePerks()
{
    self GivePerk("specialty_longersprint", false); // Extreme conditioning
    self GivePerk(GetProPerkName("specialty_longersprint"), false); // Extreme conditioning PRO

    self GivePerk(GetProPerkName("specialty_bulletaccuracy"), false); // Steady aim PRO
    self GivePerk(GetProPerkName("specialty_quieter"), false); // Dead silence PRO
}

DisplayPlayerRadius()
{
    self endon ("disconnect");
    level endon("game_ended");

	self.player_radius_text = createFontString( "Objective", 1.0 ); // port: 0.65 is too small on a TV
	self.player_radius_text setPoint( "CENTER", "TOP", 0, 28.75 ); // port: y 18.75 / 0.65
    self.player_radius_text.label = &"^5Your explosions radius: ";
	self.player_radius_text.hideWhenInMenu = false;
    self.player_radius_text.foreground = false;

    if (!self IsBot())
    {
        self.player_radius_text setValue(self.pers["kamikaze_radius"]);
    }
}

DisplayPlayerDetonationInterval()
{
    self endon ("disconnect");
    level endon("game_ended");

	self.player_detonation_interval_text = createFontString( "Objective", 1.0 ); // port: 0.65 is too small on a TV
	self.player_detonation_interval_text setPoint( "CENTER", "TOP", 0, 11.5 ); // port: y 7.5 / 0.65
    self.player_detonation_interval_text.label = &"^5Your detonations interval: ";
	self.player_detonation_interval_text.hideWhenInMenu = false;
    self.player_detonation_interval_text.foreground = false;

    if (!self IsBot())
    {
        self.player_detonation_interval_text setValue(self.pers["kamikaze_detonate_interval_time"]);
    }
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

ReplaceAllowClassChoice()
{
	return false;	
}

ReplaceAllowTeamChoice()
{   
    return false;
}

// port: a Bot Warfare bot never presses the detonator. While it lives, a bot gets the same "detonate" notify the
// button sends when a living enemy is well inside its blast radius and the detonation is allowed. Bot Warfare sets
// pers["isBot"] after the connect, so the flag is looked at here, after the spawn. Nothing of Bot Warfare is called.
// Dvar rx_kamikaze_bots, default 1; 0 switches this off.
BotDetonate()
{
    self endon("disconnect");
    self endon("death");
    self notify("rx_kamikaze_bot_detonate");
    self endon("rx_kamikaze_bot_detonate");

    wait 0.5;

    if (!self IsBot())
    {
        return;
    }

    SetDvarIfUninitialized("rx_kamikaze_bots", 1);

    for (;;)
    {
        wait 0.25;

        if (!GetDvarInt("rx_kamikaze_bots") || !self.pers["detonate_allowed"] || !self BotEnemyInBlast())
        {
            continue;
        }

        wait RandomFloatRange(0.1, 0.4); // a person does not press in the same frame either

        self notify("detonate");
    }
}

BotEnemyInBlast()
{
    reach = self.pers["kamikaze_radius"] * 0.9;

    foreach (player in level.players)
    {
        if (player == self || !IsAlive(player) || !IsDefined(player.team))
        {
            continue;
        }

        if (level._id_26D9 && IsDefined(self.team) && player.team == self.team)
        {
            continue;
        }

        if (Distance(self.origin, player.origin) < reach)
        {
            return true;
        }
    }

    return false;
}

GetProPerkName(perkName)
{
    return tablelookup( "mp/perktable.csv", 1, perkName, 8 );
}

IsBot()
{
    return IsDefined(self.pers["isBot"]) && self.pers["isBot"];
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
