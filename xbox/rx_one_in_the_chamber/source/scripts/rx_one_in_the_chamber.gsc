// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of gamemodes/one_in_the_chamber.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_one_in_the_chamber of the mod rx_one_in_the_chamber.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - Uses replacefunc, which CodXe has from IW5 v1.0.0 on, through the wrapper at the end of the file.
// - The handlers of notifies the game sends while it runs a player's commands (reload, a kill by a bullet) wait one server frame (0.05 s) before they act. A second such notify in that frame is not seen: two kills by one bullet count as one step.
// - The call into Bot Warfare's _bot_utility is commented out, as it is in the other game modes: a reference to a script the game does not have stops the map start.
// - Bullets per kill: the original adds int((score gained since the last kill) / 50) bullets, which is one for a Free-for-all kill (50 points) but two for a Team Deathmatch kill (100 points). The port counts kills instead: pers["kills"], which the game raises for every enemy kill before it sends "killed_enemy" (_damage.gsc), against pers["previous_kills"]. Exactly one bullet per kill in every game type; two kills in one server frame give two bullets.
// - Added for the console: the choose-class screen is skipped. Once a player has a team, the port sends the first default class for him, as the menu would (dvar rx_autoclass, default 1; 0 leaves the class screen); the same after a team change. A class chosen later in the pause menu (Change Class) is not taken: the port refuses the pick and shows "Class changes are off in this mode" (dvar rx_lockclass, default 1; 0 allows class changes; read at map start). The pick is refused in front of the game's class choice (level._id_2AD8), so it is not given in the spawn grace period or the pre-match period either: the lock holds from the moment the player has a class until he changes team. The port closes no menu; the pause menu is untouched. The code is main() and the AutoClass and LockClass functions at the end of the file.
// - 6 list entries for the Intervention (iw5_cheytac) and the AK-74u (iw5_ak74u) removed: Plutonium added those weapons, the console game does not have them.
// - Stock names gsc-tool does not know, written as their numbers: blockWeaponDrops = _id_2836, clearKillstreaks = _id_2DD6, giveLoadout = _id_2A52, guid = _id_192B.

#include common_scripts\utility;
#include maps\mp\_utility;
#include maps\mp\gametypes\_class;

Init()
{
    InitOneInTheChamber();
}

InitOneInTheChamber()
{
    InitWeaponVariables();
    InitOneShotDamages();

    randomCategoryArray = GetRandomElementInArray(level.one_in_the_chamber_available_weapons);
    level.one_in_the_chamber_weapon = GetRandomElementInArray(randomCategoryArray);
    level.one_in_the_chamber_kills = 50;
    level._id_2836 = true;

    replacefunc(maps\mp\_utility::allowTeamChoice, ::ReplaceAllowTeamChoice);
    replacefunc(maps\mp\_utility::allowClassChoice, ::ReplaceAllowClassChoice);

    SetGameLimits(level.one_in_the_chamber_kills, (level.one_in_the_chamber_kills / 5));

    level thread OnPlayerConnect();
}

InitWeaponVariables()
{
    level.one_in_the_chamber_available_weapons = [];

    level.one_in_the_chamber_available_weapons["automatics"] = ["iw5_m4_mp", "iw5_m4_mp_silencer", "iw5_scar_mp", "iw5_scar_mp_silencer", "iw5_g36c_mp", "iw5_g36c_mp_silencer", "iw5_mk14_mp", "iw5_mk14_mp_silencer", "iw5_fad_mp", "iw5_fad_mp_silencer", "iw5_mp5_mp", "iw5_mp5_mp_silencer", "iw5_ump45_mp", "iw5_ump45_mp_silencer", "iw5_pp90m1_mp", "iw5_pp90m1_mp_silencer", "iw5_p90_mp", "iw5_p90_mp_silencer", "iw5_m9_mp", "iw5_m9_mp_silencer", "iw5_mp7_mp", "iw5_mp7_mp_silencer"];
    level.one_in_the_chamber_available_weapons["snipers"] = ["iw5_l96a1_mp_l96a1scope", "iw5_dragunov_mp_dragunovscope", "iw5_as50_mp_as50scope", "iw5_rsass_mp_rsassscope", "iw5_msr_mp_msrscope", "iw5_l96a1_mp_l96a1scope_silencer03", "iw5_dragunov_mp_dragunovscope_silencer03", "iw5_as50_mp_as50scope_silencer03", "iw5_rsass_mp_rsassscope_silencer03", "iw5_msr_mp_msrscope_silencer03", "iw5_l96a1_mp_acog", "iw5_dragunov_mp_acog", "iw5_as50_mp_acog", "iw5_rsass_mp_acog", "iw5_msr_mp_acog", "iw5_l96a1_mp_acog_silencer03", "iw5_dragunov_mp_acog_silencer03", "iw5_as50_mp_acog_silencer03", "iw5_rsass_mp_acog_silencer03", "iw5_msr_mp_acog_silencer03"];
    level.one_in_the_chamber_available_weapons["shotguns"] = ["iw5_usas12_mp", "iw5_ksg_mp", "iw5_spas12_mp", "iw5_aa12_mp", "iw5_striker_mp", "iw5_1887_mp"];
    level.one_in_the_chamber_available_weapons["pistols"] = ["iw5_44magnum_mp_tactical", "iw5_44magnum_mp_tactical", "iw5_usp45_mp_tactical", "iw5_usp45_mp_silencer02_tactical", "iw5_deserteagle_mp_tactical", "iw5_deserteagle_mp_tactical", "iw5_mp412_mp_tactical", "iw5_mp412_mp_tactical", "iw5_p99_mp_tactical", "iw5_p99_mp_silencer02_tactical", "iw5_fnfiveseven_mp_tactical", "iw5_fnfiveseven_mp_silencer02_tactical"];
}

InitOneShotDamages()
{
	level.callbackplayerdamagestub = level.callbackplayerdamage;
    level.callbackplayerdamage = ::OneShotDamages;
}

OnPlayerConnect()
{
    for(;;)
    {
        level waittill("connected", player);

        player.pers["previous_score"] = 0;

        if (!IsDefined(player.pers["previous_kills"])) // port: one bullet per kill, see OnPlayerKill
        {
            player.pers["previous_kills"] = 0;
        }

        player thread OnPlayerSpawned();
        player thread OnPlayerKill();
    }
}

OnPlayerSpawned()
{
	self endon("disconnect");

    for(;;)
    {
		self waittill("changed_kit");

        self DisableWeaponPickup();

        self thread ReplaceKillstreaks();
        self thread ReplacePerks();
        self thread ReplaceWeapons(level.one_in_the_chamber_weapon);
	}
}

OnPlayerKill()
{
    self endon("disconnect");

    for (;;)
    {
        self waittill( "killed_enemy" );
        wait 0.05; // port: do the work from the script's own tick, not inside the game's notify

        // port: one bullet per kill in every game type. The original added (score gained) / 50 bullets: one
        // for a 50-point Free-for-all kill, two for a 100-point Team Deathmatch kill. pers["kills"] is raised by
        // the game for every enemy kill before it sends killed_enemy; two kills give two bullets.
        self setweaponammoclip(level.one_in_the_chamber_weapon, self getweaponammoclip(level.one_in_the_chamber_weapon) + (self.pers["kills"] - self.pers["previous_kills"]));
        self.pers["previous_kills"] = self.pers["kills"]; // port

        self.pers["previous_score"] = self.score;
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

ReplaceWeapons(new_weapon)
{
    self TakeAllWeapons();
    self GiveWeapon(new_weapon);

    self setweaponammoclip( new_weapon, 1 );
    self setweaponammostock( new_weapon, 0 );

    self SetSpawnWeapon(new_weapon);
}

ReplacePerks()
{
    self ClearPerks();

    self GivePerk("specialty_fastreload", false); // Sleight of hand
    self GivePerk(GetProPerkName("specialty_fastreload"), false); // Sleight of hand PRO
    self GivePerk("specialty_longersprint", false); // Extreme conditioning
    self GivePerk(GetProPerkName("specialty_longersprint"), false); // Extreme conditioning PRO

    self GivePerk("specialty_quickdraw", false); // Quickdraw
    self GivePerk(GetProPerkName("specialty_quickdraw"), false); // Quickdraw

    self GivePerk("specialty_bulletaccuracy", false); // Steady aim
    self GivePerk(GetProPerkName("specialty_bulletaccuracy"), false); // Steady aim PRO
    self GivePerk(GetProPerkName("specialty_quieter"), false); // Dead silence PRO

    self GivePerk("specialty_fastermelee", 0);
}

ReplaceKillstreaks()
{
    self.pers["gamemodeLoadout"] = self cloneLoadout();	
    self.pers["gamemodeLoadout"]["loadoutJuggernaut"] = false;

    self.pers["gamemodeLoadout"]["loadoutStreakType"] = "streaktype_assault"; // don't give specialist bonus
    self.pers["gamemodeLoadout"]["loadoutKillstreak1"] = "none";
    self.pers["gamemodeLoadout"]["loadoutKillstreak2"] = "none";
    self.pers["gamemodeLoadout"]["loadoutKillstreak3"] = "none";

    if (self IsBot())
	{
        //self maps\mp\bots\_bot_utility::botGiveLoadout(self.team, "gamemode", false, true);
    }
    else
    {
        self maps\mp\gametypes\_class::_id_2A52(self.team, "gamemode", false, true);
    }

	maps\mp\killstreaks\_killstreaks::_id_2DD6();
}

ReplaceAllowClassChoice()
{
    return false;
}

IsBot()
{
    return IsDefined(self.pers["isBot"]) && self.pers["isBot"];
}

GetRandomElementInArray(array)
{
    return array[GetArrayKeys(array)[randomint(array.size)]];
}

GetProPerkName(perkName)
{
    return tablelookup( "mp/perktable.csv", 1, perkName, 8 );
}

OneShotDamages( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset )
{
	if (isDefined(eAttacker))
	{
		if (isDefined(eAttacker._id_192B) && isDefined(self._id_192B))
		{
			if (eAttacker._id_192B != self._id_192B)
			{
				iDamage = 999;
			}
		}
	}
		
	self [[level.callbackplayerdamagestub]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset );
}

ReplaceAllowTeamChoice()
{
	gametype = getDvar("g_gametype");	
	
	if (gametype == "dm" || gametype == "oitc") return false;
	else
	{
		allowed = int( tableLookup( "mp/gametypesTable.csv", 0, level.gameType, 4 ) );
		assert( isDefined( allowed ) );
	
		return allowed;
	}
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
