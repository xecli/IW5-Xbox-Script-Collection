// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of gamemodes/gun_game.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_gun_game of the mod rx_gun_game.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - Uses replacefunc, which CodXe has from IW5 v1.0.0 on, through the wrapper at the end of the file.
// - The handlers of notifies the game sends while it runs a player's commands (reload, a kill by a bullet) wait one server frame (0.05 s) before they act. A second such notify in that frame is not seen: two kills by one bullet count as one step.
// - The debug helper that advanced a weapon on any chat line (level waittill "say", a Plutonium notify) is no longer started: there is no chat.
// - Fix (the map load never finished): the original draws 50 different weapons in a loop without a wait, and its lists hold exactly 50; with the two Plutonium weapons removed they hold 48, so the loop never ended and init() never returned. The amount is now clamped to what the lists hold (48), and a draw gives up after 500 tries and takes a repeat.
// - HUD text: the original font scale 0.65 is too small on a TV; the port uses 1.0 and scales the offsets from the screen edge the text hangs from by the same factor (1/0.65, rounded to a quarter unit), so the lines keep their order and spacing and do not overlap. The anchors are unchanged. The progress line at the top centre: y 7.5 -> 11.5.
// - Added for the console: the choose-class screen is skipped. Once a player has a team, the port sends the first default class for him, as the menu would (dvar rx_autoclass, default 1; 0 leaves the class screen); the same after a team change. A class chosen later in the pause menu (Change Class) is not taken: the port refuses the pick and shows "Class changes are off in this mode" (dvar rx_lockclass, default 1; 0 allows class changes; read at map start). The pick is refused in front of the game's class choice (level._id_2AD8), so it is not given in the spawn grace period or the pre-match period either: the lock holds from the moment the player has a class until he changes team. The port closes no menu; the pause menu is untouched. The code is main() and the AutoClass and LockClass functions at the end of the file.
// - 2 list entries for the Intervention (iw5_cheytac) and the AK-74u (iw5_ak74u) removed: Plutonium added those weapons, the console game does not have them.
// - Stock names gsc-tool does not know, written as their numbers: clearKillstreaks = _id_2DD6, giveLoadout = _id_2A52, playsoundonplayers = _id_2D68.

/*
======================================================================
|                         Game: Plutonium IW5 	                     |
|                   Description : Gun game recreation                |
|                            Author: Resxt                           |
======================================================================
| https://github.com/Resxt/Plutonium-IW5-Scripts/tree/main/gamemodes |
======================================================================
*/

#include common_scripts\utility;
#include maps\mp\_utility;
#include maps\mp\gametypes\_class;
#include maps\mp\gametypes\_hud_util;
//#include maps\mp\bots\_bot_utility; // Uncomment if using Bot Warfare

/* Entry point */

Init()
{
    InitGunGame();
}



/* Init section */ 

InitGunGame()
{
    replacefunc(maps\mp\_utility::allowTeamChoice, ::ReplaceAllowTeamChoice);
	replacefunc(maps\mp\_utility::allowClassChoice, ::ReplaceAllowClassChoice);

    InitConfigVariables();
    InitWeaponVariables();
    ClampWeaponsAmount(); // port: never ask for more different weapons than the lists hold

    InitCurrentGameWeapons();
    SetGameLimits(0, (level.gun_game_weapons_amount / 5)); // Leave the kills limit at zero. The score will set itself in OnPlayerKill() whenever a player is at the last weapon. This is to prevent multi kills from counting as multi kills
    
    level thread OnPlayerConnect();
    
    if (level.gun_game_debug)
    {

        DebugArray("level.gun_game_current_game_weapons", level.gun_game_current_game_weapons);
    }
}

InitConfigVariables()
{
    level.gun_game_debug = false;
    level.gun_game_weapons_amount = 50; // If level.gun_game_weapons_unique_check is set to weapon then this cannot be higher than 51 (the amount of usable weapons)
    level.gun_game_weapons_attachment_scope_percent = 75; // The percent of chance a weapon will have a scope (max 100)
    level.gun_game_weapons_attachment_other_percent = 75; // The percent of chance a weapon will have an attachment other than a scope (max 100)
    level.gun_game_snipers_shotguns_normal_scope_percent = 90; // The percent of chance a sniper will have the default scope (max 100)
    level.gun_game_weapons_primary_weapons_percent = 90; // The percent of chance a random weapon will be a primary weapon. This is used when both level.gun_game_available_weapons_config arrays values aren't "none" (max 100)
    level.gun_game_available_weapons_config["primary_weapons"] = ["assault_rifles", "sub_machine_guns", "light_machine_guns", "sniper_rifles", "shotguns"]; // ["none"] OR array of level.gun_game_available_weapons["primary_weapons"] keys
    level.gun_game_available_weapons_config["secondary_weapons"] = ["machine_pistols", "handguns", "launchers"]; // ["none"] OR array of level.gun_game_available_weapons["secondary_weapons"] keys
    level.gun_game_weapons_unique_check = "weapon"; // weapon OR weapon_attachments OR none
}

InitWeaponVariables()
{
    level.gun_game_available_weapons["primary_weapons"]["assault_rifles"] = ["iw5_m4_mp", "iw5_m16_mp", "iw5_scar_mp", "iw5_cm901_mp", "iw5_type95_mp", "iw5_g36c_mp", "iw5_acr_mp", "iw5_mk14_mp", "iw5_ak47_mp", "iw5_fad_mp"];
    level.gun_game_available_weapons["primary_weapons"]["sub_machine_guns"] = ["iw5_mp5_mp", "iw5_ump45_mp", "iw5_pp90m1_mp", "iw5_p90_mp", "iw5_m9_mp", "iw5_mp7_mp"];
    level.gun_game_available_weapons["primary_weapons"]["light_machine_guns"] = ["iw5_sa80_mp", "iw5_mg36_mp", "iw5_pecheneg_mp", "iw5_mk46_mp", "iw5_m60_mp"];
    level.gun_game_available_weapons["primary_weapons"]["sniper_rifles"] = ["iw5_barrett_mp", "iw5_l96a1_mp", "iw5_dragunov_mp", "iw5_as50_mp", "iw5_rsass_mp", "iw5_msr_mp"];
    level.gun_game_available_weapons["primary_weapons"]["shotguns"] = ["iw5_usas12_mp", "iw5_ksg_mp", "iw5_spas12_mp", "iw5_aa12_mp", "iw5_striker_mp", "iw5_1887_mp"];
    level.gun_game_available_weapons["primary_weapons"]["riot_shield"] = ["riotshield_mp"];

    level.gun_game_available_weapons["secondary_weapons"]["machine_pistols"] = ["iw5_g18_mp", "iw5_fmg9_mp", "iw5_mp9_mp", "iw5_skorpion_mp"];
    level.gun_game_available_weapons["secondary_weapons"]["handguns"] = ["iw5_44magnum_mp", "iw5_usp45_mp", "iw5_deserteagle_mp", "iw5_mp412_mp", "iw5_p99_mp", "iw5_fnfiveseven_mp"];
    level.gun_game_available_weapons["secondary_weapons"]["launchers"] = ["iw5_smaw_mp", "javelin_mp", "xm25_mp", "m320_mp", "rpg_mp"]; // stinger is removed. Cannot shoot at enemies (at least without a GSC script that I don't have)

    level.gun_game_available_attachments["weapon_assault"][0] = ["reflex", "acog", "eotech", "hybrid", "thermal"];
    level.gun_game_available_attachments["weapon_assault"][1] = ["silencer", "heartbeat", "xmags"]; // gl and shotgun are removed and untested. I believe an attachment that changes the weapon's attack/fire to a generic one doesn't belong in gun game
    level.gun_game_available_attachments["weapon_smg"][0] = ["reflexsmg", "acogsmg", "eotechsmg", "hamrhybrid", "thermalsmg"];
    level.gun_game_available_attachments["weapon_smg"][1] = ["silencer", "rof", "xmags"];
    level.gun_game_available_attachments["weapon_lmg"][0] = ["reflexlmg", "acog", "eotechlmg", "thermal"];
    level.gun_game_available_attachments["weapon_lmg"][1] = ["silencer", "grip", "rof", "heartbeat", "xmags"];
    level.gun_game_available_attachments["weapon_sniper"][0] = ["acog", "thermal"]; // variable scope is removed and untested. Doesn't really add anything useful and would mess the percent of chance a sniper has a different scope
    level.gun_game_available_attachments["weapon_sniper"][1] = ["silencer03", "heartbeat", "xmags"];
    level.gun_game_available_attachments["weapon_shotgun"][0] = ["reflex", "eotech"];
    level.gun_game_available_attachments["weapon_shotgun"][1] = ["grip", "silencer03", "xmags"];

    level.gun_game_available_attachments["weapon_machine_pistol"][0] = ["reflexsmg", "eotechsmg"]; // thanks to this you can have a scope with a silencer/akimbo/xmags attachment
    level.gun_game_available_attachments["weapon_machine_pistol"][1] = ["silencer02", "akimbo", "xmags"];
    level.gun_game_available_attachments["weapon_pistol"][0] = ["akimbo", "tactical"]; // thanks to this you can have akimbo silencers/xmags and tactical silencers/xmags pistols
    level.gun_game_available_attachments["weapon_pistol"][1] = ["silencer02", "xmags"];

    level.gun_game_available_camos = ["camo01", "camo02", "camo03", "camo04", "camo05", "camo06", "camo07", "camo08", "camo09", "camo10", "camo11", "camo12", "camo13"]; // camos are ordered the same way that they are in-game. camo11 is gold
}

InitCurrentGameWeapons()
{
    level.gun_game_current_game_weapons = [];
    gunGameCurrentGameAcceptedWeapons = [];
    gunGameCurrentGameBaseWeapons = [];
    gunGameCurrentGameWeapons = [];

    for (i = 0; i < level.gun_game_weapons_amount; i++)
    {
        findWeapon = true;
        tries = 0; // port

        while (findWeapon)
        {
            newWeapon = GetRandomWeapon();
            tries++;

            // port: after 500 draws take a repeat. This loop has no wait: if it cannot end, init()
            // never returns and the map load never finishes.
            if (tries > 500)
            {
                findWeapon = false;
                gunGameCurrentGameAcceptedWeapons = AddElementToArray(gunGameCurrentGameAcceptedWeapons, newWeapon);
                continue;
            }

            if (level.gun_game_weapons_unique_check == "weapon" && !ArrayContainsValue(gunGameCurrentGameBaseWeapons, GetBaseWeaponName(newWeapon)))
            {
                findWeapon = false;
                gunGameCurrentGameAcceptedWeapons = AddElementToArray(gunGameCurrentGameAcceptedWeapons, newWeapon);
                gunGameCurrentGameBaseWeapons = AddElementToArray(gunGameCurrentGameBaseWeapons, GetBaseWeaponName(newWeapon));
            }
            else if (level.gun_game_weapons_unique_check == "weapon_attachments" && !ArrayContainsValue(gunGameCurrentGameWeapons, GetWeaponNameWithoutCamo(newWeapon)))
            {
                findWeapon = false;
                gunGameCurrentGameAcceptedWeapons = AddElementToArray(gunGameCurrentGameAcceptedWeapons, newWeapon);
                gunGameCurrentGameWeapons = AddElementToArray(gunGameCurrentGameWeapons, GetWeaponNameWithoutCamo(newWeapon));
            }
            else if (level.gun_game_weapons_unique_check == "none")
            {
                findWeapon = false;
                gunGameCurrentGameAcceptedWeapons = AddElementToArray(gunGameCurrentGameAcceptedWeapons, newWeapon);
            }
        }
    }

    level.gun_game_current_game_weapons = gunGameCurrentGameAcceptedWeapons;
}



/* Logic section */

// port: with the unique check "weapon" the draw in InitCurrentGameWeapons() can only end when the
// configured lists hold at least level.gun_game_weapons_amount different weapons. The original asks
// for 50 of the 50 in its lists; without the two Plutonium weapons they hold 48, and the draw never ended.
ClampWeaponsAmount()
{
    if (level.gun_game_weapons_unique_check != "weapon")
    {
        return;
    }

    count = CountConfiguredWeapons("primary_weapons") + CountConfiguredWeapons("secondary_weapons");

    if (level.gun_game_weapons_amount > count)
    {
        level.gun_game_weapons_amount = count;
    }
}

CountConfiguredWeapons(typeKey)
{
    count = 0;

    if (level.gun_game_available_weapons_config[typeKey][0] == "none")
    {
        return 0;
    }

    foreach (categoryKey in level.gun_game_available_weapons_config[typeKey])
    {
        count += level.gun_game_available_weapons[typeKey][categoryKey].size;
    }

    return count;
}

GetRandomWeapon()
{
    randomWeapon = GetRandomBaseWeapon();

    if (GetWeaponClass(randomWeapon) != "weapon_projectile" && randomWeapon != "riotshield_mp")
    {
        randomWeapon = randomWeapon + GetRandomAttachments(randomWeapon);
    }

    if (IsPrimaryWeapon(randomWeapon) && randomWeapon != "riotshield_mp")
    {
        randomWeapon = randomWeapon + GetRandomCamo();
    }

    return randomWeapon;
}

GetRandomBaseWeapon()
{
    weaponsFilteredByType = []; // Example: primary_weapons
    weaponsFilteredByCategory = []; // Example: assault_rifles
    randomWeapon = "";

    // Array of primaries and array of secondaries
    if (level.gun_game_available_weapons_config["primary_weapons"][0] != "none" && level.gun_game_available_weapons_config["secondary_weapons"][0] != "none" )
    {
        typeKey = "";

        if (BooleanFromPercentage(level.gun_game_weapons_primary_weapons_percent))
        {
            typeKey = "primary_weapons";
        }
        else
        {
            typeKey = "secondary_weapons";
        }

        categoryKey = GetRandomElementInArray(level.gun_game_available_weapons_config[typeKey]);

        weaponsFilteredByCategory = level.gun_game_available_weapons[typeKey][categoryKey];
    }
    // Array of primaries and no secondaries
    else if (level.gun_game_available_weapons_config["primary_weapons"][0] != "none" && level.gun_game_available_weapons_config["secondary_weapons"][0] == "none")
    {
        typeKey = "primary_weapons";
        categoryKey = GetRandomElementInArray(level.gun_game_available_weapons_config[typeKey]);

        weaponsFilteredByCategory = level.gun_game_available_weapons[typeKey][categoryKey];
    }
    // No primaries and array of secondaries
    else if (level.gun_game_available_weapons_config["primary_weapons"][0] == "none" && level.gun_game_available_weapons_config["secondary_weapons"][0] != "none")
    {
        typeKey = "secondary_weapons";
        categoryKey = GetRandomElementInArray(level.gun_game_available_weapons_config[typeKey]);

        weaponsFilteredByCategory = level.gun_game_available_weapons[typeKey][categoryKey];
    }

    randomWeapon = GetRandomElementInArray(weaponsFilteredByCategory); // Example: iw5_acr_mp

    return randomWeapon;
}

GetRandomAttachments(weaponName)
{
    weaponClass = GetWeaponClass(weaponName);
    scopeChancePercent = level.gun_game_weapons_attachment_scope_percent;
    attachments = "";

    if (weaponClass == "weapon_sniper" || weaponClass == "weapon_shotgun")
    {
        scopeChancePercent = (100 - level.gun_game_snipers_shotguns_normal_scope_percent);
    }
    else if (!IsPrimaryWeapon(weaponName))
    {
        scopeChancePercent = (scopeChancePercent / 2.5);
    }

    if (BooleanFromPercentage(scopeChancePercent))
    {
        attachment = GetRandomElementInArray(level.gun_game_available_attachments[weaponClass][0]);

        if (!AttachmentIsBanned(weaponName, attachment))
        {
            attachments = "_" + attachment;
        }
    }
    else
    {
        defaultScope = GetDefaultWeaponScope(weaponName);

        if (defaultScope != "")
        {
            attachments = "_" + defaultScope;
        }
    }

    if (BooleanFromPercentage(level.gun_game_weapons_attachment_other_percent))
    {
        attachment = GetRandomElementInArray(level.gun_game_available_attachments[weaponClass][1]);

        if (!AttachmentIsBanned(weaponName, attachment))
        {
            attachments = attachments + "_" + attachment;
        }
    }

    attachments = FixReversedAttachments(weaponName, attachments);
    
    return attachments;
}

GetRandomCamo()
{
    return "_" + GetRandomElementInArray(level.gun_game_available_camos);
}

GiveGunGameWeapon(spawn)
{
    self TakeAllWeapons();

    newWeapon = level.gun_game_current_game_weapons[self.pers["gun_game_current_index"]];

    self GiveWeapon(newWeapon);
    self SwitchToWeapon(newWeapon);
    self GiveMaxAmmo(newWeapon);

    if (spawn)
    {
        self SetSpawnWeapon(newWeapon);
    }
}

GiveGunGamePerks()
{
    self GivePerk("specialty_fastreload", false); // Sleight of hand
    self GivePerk("specialty_longersprint", false); // Extreme conditioning
    self GivePerk(GetProPerkName("specialty_longersprint"), false); // Extreme conditioning PRO
    self GivePerk("specialty_quickdraw", false); // Quickdraw
    self GivePerk("specialty_bulletaccuracy", false); // Steady aim
    self GivePerk(GetProPerkName("specialty_bulletaccuracy"), false); // Steady aim PRO
    self GivePerk(GetProPerkName("specialty_quieter"), false); // Dead silence PRO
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

AttachmentIsBanned(weaponName, attachmentName)
{
    if (GetBaseWeaponName(weaponName) == "iw5_ak74u_mp")
    {
        if (attachmentName == "hamrhybrid") // doesn't exist
        {
            return true;
        }
    }
    else if (GetWeaponClass(weaponName) == "weapon_shotgun")
    {
        if (GetBaseWeaponName(weaponName) == "iw5_1887_mp") // doesn't exist
        {
            return true;
        }
        else if (attachmentName == "silencer03") // bad/unfun
        {
            return true;
        }
    }
    else if (GetBaseWeaponName(weaponName) == "iw5_mp412_mp" || GetBaseWeaponName(weaponName) == "iw5_44magnum_mp" || GetBaseWeaponName(weaponName) == "iw5_deserteagle_mp")
    {
        if (attachmentName == "silencer02") // works but makes a silencer float on top of the player's on his screen
        {
            return true;
        }
    }

    return false;
}

/*
In some cases certain attachments considered as primary attachments (for example scopes) should come after the other attachment, here we fix this
*/
FixReversedAttachments(weaponName, attachments)
{
    reverse = false;
    attachmentsArray = StrTok(attachments, "_");

    if (attachmentsArray.size < 2)
    {
        return attachments;
    }

    if (GetWeaponClass(weaponName) == "weapon_assault")
    {
        if (attachmentsArray[1] == "heartbeat" && attachmentsArray[0] != "eotech" && attachmentsArray[0] != "acog" && attachmentsArray[0] != "thermal")
        {
            reverse = true;
        }
        else if (attachmentsArray[0] == "thermal" && attachmentsArray[1] != "xmags")
        {
            reverse = true;
        }
        else if (attachmentsArray[0] == "hybrid" && attachmentsArray[1] != "xmags" && attachmentsArray[1] != "silencer")
        {
            reverse = true;
        }
    }
    else if (GetWeaponClass(weaponName) == "weapon_smg")
    {
        if (attachmentsArray[0] == "thermalsmg" && attachmentsArray[1] != "xmags")
        {
            reverse = true;
        }
    }
    else if (GetWeaponClass(weaponName) == "weapon_lmg")
    {
        if (attachmentsArray[1] == "grip" && attachmentsArray[0] != "acog" && attachmentsArray[0] != "eotechlmg")
        {
            reverse = true;
        }
        else if (attachmentsArray[1] == "heartbeat" && attachmentsArray[0] != "eotechlmg" && attachmentsArray[0] != "acog")
        {
            reverse = true;
        }
        else if (attachmentsArray[0] == "thermal" && attachmentsArray[1] != "xmags")
        {
            reverse = true;
        }
    }
    else if (GetWeaponClass(weaponName) == "weapon_sniper")
    {
        if (attachmentsArray[1] == "heartbeat" && (attachmentsArray[0] == "rsassscope" || attachmentsArray[0] == "l96a1scope" || attachmentsArray[0] == "msrscope"))
        {
            reverse = true;
        }
        else if (attachmentsArray[0] == "thermal" && (attachmentsArray[1] != "xmags" || attachmentsArray[1] == "silencer03"))
        {
            reverse = true;
        }
    }
    else if (GetWeaponClass(weaponName) == "weapon_shotgun")
    {
        if (attachmentsArray[1] == "grip" && attachmentsArray[0] != "eotech")
        {
            reverse = true;
        }
    }
    else if (GetWeaponClass(weaponName) == "weapon_machine_pistol")
    {
        if (attachmentsArray[1] == "akimbo")
        {
            reverse = true;
        }
    }
    else if (GetWeaponClass(weaponName) == "weapon_pistol")
    {
        if (attachmentsArray[0] == "tactical" && attachmentsArray[1] == "silencer02")
        {
            reverse = true;
        }
    }

    if (reverse)
    {
        return "_" + attachmentsArray[1] + "_" + attachmentsArray[0];
    }
    else
    {
        return attachments;
    }
}

GetDefaultWeaponScope(weaponName)
{
    switch(GetBaseWeaponName(weaponName))
    {
        case "iw5_barrett_mp":
            return "barrettscope";
        case "iw5_l96a1_mp":
            return "l96a1scope";
        case "iw5_dragunov_mp":
            return "dragunovscope";
        case "iw5_as50_mp":
            return "as50scope";
        case "iw5_rsass_mp":
            return "rsassscope";
        case "iw5_msr_mp":
            return "msrscope";
        case "iw5_cheytac_mp":
            return "cheytacscope";
    }

    return "";
}



/* Player section */

OnPlayerConnect()
{
    for(;;)
    {
        level waittill("connected", player);

        player.pers["gun_game_current_index"] = 0;
        player.pers["gun_game_current_weapon"] = level.gun_game_current_game_weapons[0];
        player.pers["previous_score"] = 0;

        player thread OnPlayerSpawned();
        player thread OnPlayerKill();
        player thread OnPlayerReload();

        if (!player IsBot())
        {
            player thread DisplayWeaponProgression();
        }
    }
}

OnPlayerSpawned()
{
    self endon("disconnect");
    
    for(;;)
    {
        self waittill("spawned_player");

        self ClearPlayerClass();
        self DisableWeaponPickup();
        
        GiveGunGameWeapon(true);
        GiveGunGamePerks();
    }
}

OnPlayerKill()
{
    self endon("disconnect");

    for (;;)
    {
        self waittill( "killed_enemy" );
        wait 0.05; // port: do the work from the script's own tick, not inside the game's notify

        self.pers["previous_score"] = (self.pers["previous_score"] + 50); // Prevent multi kills from giving score multiple times. This way our score is always equal to our current weapon index
        self.score = self.pers["previous_score"];
        self.pers["score"] = self.pers["previous_score"];

        if (self.score == (50 * level.gun_game_weapons_amount) - 50) // If we are at the last weapon
        {
            SetGameLimits(level.gun_game_weapons_amount); // Change the score limit (originally at 0 to prevent a multi kill bug) to one kill from now
        }

        self.pers["gun_game_current_index"]++;
        self.pers["gun_game_current_weapon"] = level.gun_game_current_game_weapons[self.pers["gun_game_current_index"]];

        if (self.pers["gun_game_current_index"] < level.gun_game_weapons_amount)
        {
            GiveGunGameWeapon(false);
            
            if (self.pers["gun_game_current_index"] == (level.gun_game_weapons_amount - 1   )) // last weapon obtained
            {
                maps\mp\_utility::_id_2D68( "mp_enemy_obj_captured" ); 
            }
            else
            {
                self playlocalsound( "mp_war_objective_taken" );
            }
        }
        else
        {
            self.pers["gun_game_current_index"] = (level.gun_game_weapons_amount - 1); // Reset the index to max weapon index. This is so that we don't display Weapon: 19/18 for example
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

        self GiveMaxAmmo( self.pers["gun_game_current_weapon"] );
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



/* HUD section */

DisplayWeaponProgression()
{
    self endon( "disconnect" );

	info_text = createFontString( "Objective", 1.0 ); // port: 0.65 is too small on a TV
	info_text setPoint( "CENTER", "TOP", 0, 11.5 ); // port: y 7.5 / 0.65
	info_text.hideWhenInMenu = false;

    while(true)
    {
        if (!IsDefined(self.pers["gun_game_current_index_display"]) || self.pers["gun_game_current_index_display"] != (self.pers["gun_game_current_index"] + 1))
        {
            self.pers["gun_game_current_index_display"] = self.pers["gun_game_current_index"] + 1; // since the index starts at 0 we add 1 to display an index that makes sense for players
            info_text setText("^7WEAPON: " + self.pers["gun_game_current_index_display"] + "/" + level.gun_game_weapons_amount);
        }

        wait 0.01;
    }
}



/* Utils section */

GetProPerkName(perkName)
{
    return tablelookup( "mp/perktable.csv", 1, perkName, 8 );
}

GetRandomElementInArray(array)
{
    return array[GetArrayKeys(array)[randomint(array.size)]];
}

GetRandomArrayKey(array)
{
    return GetArrayKeys(array)[randomint(array.size)];
}

GetBaseWeaponName(weaponName)
{
    weaponCode = StrTok(weaponName, "_");

    if (weaponCode.size < 3)
    {
        return weaponName;
    }
	
	return weaponCode[0] + "_" + weaponCode[1] + "_" + weaponCode[2]; // Example: iw5_msr_mp
}

GetWeaponNameWithoutCamo(weaponName)
{
    return GetSubStr(weaponName, 0, weaponName.size - 7); // Example: iw5_acr_mp_camo01 = iw5_acr_mp
}

AddElementToArray(array, element)
{
    array[array.size] = element;
    return array;
}

ArrayContainsValue(array, valueToFind)
{
    if (array.size == 0)
    { 
        return false;
    }

    foreach (value in array)
    {
        if (value == valueToFind)
        {
            return true;
        }
    }

    return false;
}

IsBot()
{
    return IsDefined(self.pers["isBot"]) && self.pers["isBot"];
}

IsPrimaryWeapon(weaponName)
{
    if (GetWeaponClass(weaponName) == "weapon_machine_pistol" || GetWeaponClass(weaponName) == "weapon_pistol" || GetWeaponClass(weaponName) == "weapon_projectile")
    {
        return false;
    }

    return true;
}

/*
<percent> The percent of chance that it will return true
*/
BooleanFromPercentage(percent)
{
    return randomint(100) <= percent;
}



/* Replaced functions section */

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

ReplaceAllowClassChoice()
{
	return false;	
}



/* Debug section */

Debug(key, value)
{
    Print("[DEBUG] " + key + ": " + value);
}

DebugArray(key, array)
{
    Print("[DEBUG] " + key);
    
    foreach (value in array)
    {
        Print(value);
    }
}

/*
Go to the next weapon whenever you type something in the chat
To quickly cycle through weapons it is recommend to use the bootstrapper and type `say text`
Then use up arrow to quickly get the command again and press enter to run it
Allows you to quickly go to the next weapon, useful to find broken weapon combinations and update FixReversedAttachments()
*/
DebugOnPlayerSay()
{
    level endon( "game_ended" );

    for(;;)
    {
        level waittill( "say", message, player );

        if (player.pers["gun_game_current_index"] < (level.gun_game_weapons_amount - 1))
        {
            player notify("killed_enemy");
        }
        else
        {
            player IPrintLnBold("CANNOT GIVE WEAPON, YOU ARE AT THE MAX INDEX");
        }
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
