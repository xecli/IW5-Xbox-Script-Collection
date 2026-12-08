// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of mapvote/mapvote.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_mapvote of the mod rx_mapvote.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - Uses replacefunc, which CodXe has from IW5 v1.0.0 on, through the wrapper at the end of the file.
// - The vote menu is built one row per server frame instead of all at once (up to 12 rows for every player plus the vote counts, each a text sent to every client), and the vote inputs and the timer start when the menu is complete.
// - A vote input is handled one server frame (0.05 s) after the button: HUD work must not run inside a button notify. A second press in that frame is dropped.
// - The default map list is the 16 disc maps (Plutonium's extra maps removed).
// - Modes are game types (war, dom) instead of DSR names; load_dsr is replaced by setting g_gametype and ui_gametype.
// - The help line names only the controller buttons: the original also named the PC bind +toggleads_throw, which has no Xbox binding and showed as "Unbound".
// - After a vote has run in a match (the debug vote ends the match itself), the end of the match does not start a second vote at the final killcam.
// - Stock names gsc-tool does not know, written as their numbers: finalkillcam_winner = _id_2CFE, isRoundBased = _id_26EC, inKillcam (player) = _id_2B9B.
// - Fix (in a full match the vote opened but took no input): the game sends a player at most 31 HUD elements of each kind (31 "archived", 31 not); the vote's 26 were all archived and left one free slot. The vote counts and the timer are now not archived (the stock end-of-match texts are not either), the rows and the help line are, and at the end of the match the vote first removes HUD elements nobody uses any more (the stats line of rx_display_player_stats, the stock killcam texts). RT, LT and X are read by polling the buttons as well as by the command notifies (A by its notify only: IW5 has no jump button method), through one queue with a 0.2 s guard against counting a press twice.
// - Fix (after a long match A did nothing): the button commands are registered when a player connects instead of when the vote opens, and RB (frag, polled) selects. A is dropped: on the console it brought no notify even with the registration at connect, and the help line names RB only.

/*
======================================================================
|                         Game: Plutonium IW5 	                     |
|                   Description : Let players vote                   |
|              for a map and mode at the end of each game            |
|                            Author: Resxt                           |
======================================================================
|   https://github.com/Resxt/Plutonium-IW5-Scripts/tree/main/mapvote  |
======================================================================
*/

#include maps\mp\gametypes\_hud_util;
#include common_scripts\utility;
#include maps\mp\_utility;

/* Entry point */

Main()
{
    SetDvarIfNotInitialized("mapvote_enable", true);
}

Init()
{
    if (GetDvarInt("mapvote_enable"))
    {
        replaceFunc(maps\mp\gametypes\_gamelogic::waittillFinalKillcamDone, ::OnKillcamEnd);

        level thread RegisterVoteCommandsOnConnect(); // port
        InitMapvote();
    }
}



/* Init section */

// port: the button commands are registered when a player connects, not when the vote opens: after a
// long match a registration made at vote time brought no notifies (A did nothing; RT, LT and X worked through
// polling). Once per player and launch.
RegisterVoteCommandsOnConnect()
{
    while (true)
    {
        level waittill("connected", player);

        if (IsDefined(player.mapvote_commands))
        {
            continue;
        }

        player.mapvote_commands = true;
        player notifyonplayercommand("mapvote_down", "+attack");
        player notifyonplayercommand("mapvote_unselect", "+usereload");
        player notifyonplayercommand("mapvote_unselect", "+activate");
    }
}

InitMapvote()
{
    InitDvars();
    InitVariables();

    if (GetDvarInt("mapvote_debug"))
    {
        Print("[MAPVOTE] Debug mode is ON");
        wait 3;
        level thread StartVote();
        level thread ListenForEndVote();
    }
    else
    {
        // Starting the mapvote normally is handled by the replaceFunc in Init()
    }
}

InitDvars()
{
    SetDvarIfNotInitialized("mapvote_debug", false);

    SetDvarIfNotInitialized("mapvote_maps", "Seatown,mp_seatown:Dome,mp_dome:Arkaden,mp_plaza2:Bakaara,mp_mogadishu:Resistance,mp_paris:Downturn,mp_exchange:Bootleg,mp_bootleg:Carbon,mp_carbon:Hardhat,mp_hardhat:Lockdown,mp_alpha:Village,mp_village:Fallen,mp_lambeth:Outpost,mp_radar:Interchange,mp_interchange:Underground,mp_underground:Mission,mp_bravo");
    SetDvarIfNotInitialized("mapvote_modes", "Team Deathmatch,war:Domination,dom");
    SetDvarIfNotInitialized("mapvote_additional_maps_dvars", "");
    SetDvarIfNotInitialized("mapvote_limits_maps", 0);
    SetDvarIfNotInitialized("mapvote_limits_modes", 0);
    SetDvarIfNotInitialized("mapvote_limits_max", 12);
    SetDvarIfNotInitialized("mapvote_sounds_menu_enabled", 1);
    SetDvarIfNotInitialized("mapvote_sounds_timer_enabled", 1);
    SetDvarIfNotInitialized("mapvote_colors_selected", "blue");
    SetDvarIfNotInitialized("mapvote_colors_unselected", "white");
    SetDvarIfNotInitialized("mapvote_colors_timer", "blue");
    SetDvarIfNotInitialized("mapvote_colors_timer_low", "red");
    SetDvarIfNotInitialized("mapvote_colors_help_text", "white");
    SetDvarIfNotInitialized("mapvote_colors_help_accent", "blue");
    SetDvarIfNotInitialized("mapvote_colors_help_accent_mode", "standard");
    SetDvarIfNotInitialized("mapvote_vote_time", 30);
    SetDvarIfNotInitialized("mapvote_blur_level", 2.5);
    SetDvarIfNotInitialized("mapvote_blur_fade_in_time", 2);
    SetDvarIfNotInitialized("mapvote_horizontal_spacing", 75);
    SetDvarIfNotInitialized("mapvote_display_wait_time", 1);
    SetDvarIfNotInitialized("mapvote_default_rotation_enable", false);
    SetDvarIfNotInitialized("mapvote_default_rotation_maps", "mp_dome:mp_hardhat:mp_seatown");
    SetDvarIfNotInitialized("mapvote_default_rotation_modes", "war");
    SetDvarIfNotInitialized("mapvote_default_rotation_min_players", 0);
    SetDvarIfNotInitialized("mapvote_default_rotation_max_players", 0);
}

InitVariables()
{
    mapsString = GetDvar("mapvote_maps");

    foreach (mapDvar in StrTok(GetDvar("mapvote_additional_maps_dvars"), ":"))
    {
        if (mapsString == " ")
        {
            mapsString = GetDvar(mapDvar);
        }
        else
        {
            mapsString = mapsString + ":" + GetDvar(mapDvar);
        }
    }

    mapsArray = StrTok(mapsString, ":");
    voteLimits = [];

    modesArray = StrTok(GetDvar("mapvote_modes"), ":");

    if (GetDvarInt("mapvote_limits_maps") == 0 && GetDvarInt("mapvote_limits_modes") == 0)
    {
        voteLimits = GetVoteLimits(mapsArray.size, modesArray.size);
    }
    else if (GetDvarInt("mapvote_limits_maps") > 0 && GetDvarInt("mapvote_limits_modes") == 0)
    {
        voteLimits = GetVoteLimits(GetDvarInt("mapvote_limits_maps"), modesArray.size);
    }
    else if (GetDvarInt("mapvote_limits_maps") == 0 && GetDvarInt("mapvote_limits_modes") > 0)
    {
        voteLimits = GetVoteLimits(mapsArray.size, GetDvarInt("mapvote_limits_modes"));
    }
    else
    {
        voteLimits = GetVoteLimits(GetDvarInt("mapvote_limits_maps"), GetDvarInt("mapvote_limits_modes"));
    }

    level.mapvote["limit"]["maps"] = voteLimits["maps"];
    level.mapvote["limit"]["modes"] = voteLimits["modes"];

    SetMapvoteData("map", mapsArray);
    SetMapvoteData("mode");

    level.mapvote["vote"]["maps"] = [];
    level.mapvote["vote"]["modes"] = [];
    level.mapvote["hud"]["maps"] = [];
    level.mapvote["hud"]["modes"] = [];
}



/* Player section */

/*
This is used instead of notifyonplayercommand("mapvote_up", "speed_throw") 
to fix an issue where players using toggle ads would have to press right click twice for it to register one right click.
With this instead it keeps scrolling every 0.25s until they right click again which is a better user experience
*/
// port: the polling of LT (above) now also polls RT and X (PollVoteButtons). LT keeps the
// original's repeat while held (about every 0.3 s). A (select) has no button method in IW5 (gsc-tool has no
// jumpbuttonpressed for iw5), so A stays on its command notify. Every input goes through QueueVoteInput.
PollVoteButtons()
{
    self endon("disconnect");
    level endon("mapvote_vote_end");

    // a button already held when the vote opens is not a press
    self.mapvote_held["mapvote_down"] = self AttackButtonPressed();
    self.mapvote_held["mapvote_unselect"] = self UseButtonPressed();
    self.mapvote_held["mapvote_select"] = self FragButtonPressed(); // port: RB selects (A brought no notify on the console)
    nextUp = 0;

    while (true)
    {
        if (self AdsButtonPressed())
        {
            if (gettime() >= nextUp)
            {
                self QueueVoteInput("mapvote_up");
                nextUp = gettime() + 300;
            }
        }
        else
        {
            nextUp = 0;
        }

        self PollVoteButton("mapvote_down", self AttackButtonPressed());
        self PollVoteButton("mapvote_unselect", self UseButtonPressed());
        self PollVoteButton("mapvote_select", self FragButtonPressed()); // port

        wait 0.05;
    }
}

// port: a press is the frame the button goes down
PollVoteButton(input, pressed)
{
    if (pressed)
    {
        if (!self.mapvote_held[input])
        {
            self QueueVoteInput(input);
        }

        self.mapvote_held[input] = true;
    }
    else
    {
        self.mapvote_held[input] = false;
    }
}

// port: the command notifies of the original, kept as a second way in
ListenForVoteCommand(input)
{
    self endon("disconnect");
    level endon("mapvote_vote_end");

    while (true)
    {
        self waittill(input);
        self QueueVoteInput(input);
    }
}

// port: one press can arrive twice (the notify and the polling): the same input within 0.2 s
// counts once. Only notes the input; ListenForVoteInputs handles it a server frame later.
QueueVoteInput(input)
{
    now = gettime();

    if (IsDefined(self.mapvote_last[input]) && (now - self.mapvote_last[input]) < 200)
    {
        return;
    }

    self.mapvote_last[input] = now;

    if (self.mapvote_queue.size < 8)
    {
        self.mapvote_queue[self.mapvote_queue.size] = input;
    }
}

ListenForVoteInputs()
{
    self endon("disconnect");

    self.mapvote_queue = []; // port
    self.mapvote_last = [];
    self.mapvote_held = [];

    // port: the notifyonplayercommand lines moved to RegisterVoteCommandsOnConnect
    if (!IsDefined(self.mapvote_commands))
    {
        self.mapvote_commands = true;
        self notifyonplayercommand("mapvote_down", "+attack");
        self notifyonplayercommand("mapvote_unselect", "+usereload");
        self notifyonplayercommand("mapvote_unselect", "+activate");
    }

    self thread ListenForVoteCommand("mapvote_down"); // port: was waittill_any_return below
    self thread ListenForVoteCommand("mapvote_unselect");
    self thread PollVoteButtons(); // port: was ListenForRightClick (LT only)

    while(true)
    {
        wait 0.05; // port: leave the button notify before any HUD element is changed

        // port: the next input from the queue
        if (self.mapvote_queue.size == 0)
        {
            continue;
        }

        input = self.mapvote_queue[0];
        rest = [];

        for (i = 1; i < self.mapvote_queue.size; i++)
        {
            rest[rest.size] = self.mapvote_queue[i];
        }

        self.mapvote_queue = rest;

        if (!IsDefined(self.mapvote["vote_section"]))
        {
            continue; // port: menu not built for this player
        }

        section = self.mapvote["vote_section"];

        if (section == "end" && input != "mapvote_unselect")
        {
            continue; // stop/skip execution
        }
        else if (section == "mode" && level.mapvote["modes"]["by_index"].size <= 1 && input != "mapvote_unselect")
        {
            continue; // stop/skip execution
        }
        else if (section == "mode" && level.mapvote["maps"]["by_index"].size <= 1 && input == "mapvote_unselect")
        {
            continue; // stop/skip execution
        }

        if (input == "mapvote_down")
        {
            if (self.mapvote[section]["hovered_index"] < (level.mapvote[section + "s"]["by_index"].size - 1))
            {
                if (GetDvarInt("mapvote_sounds_menu_enabled"))
                {
                    self playlocalsound("mouse_click");
                }

                self UpdateSelection(section, (self.mapvote[section]["hovered_index"] + 1));
            }
        }
        else if (input == "mapvote_up")
        {
            if (self.mapvote[section]["hovered_index"] > 0)
            {
                if (GetDvarInt("mapvote_sounds_menu_enabled"))
                {
                    self playlocalsound("mouse_click");
                }

                self UpdateSelection(section, (self.mapvote[section]["hovered_index"] - 1));
            }
        }
        else if (input == "mapvote_select")
        {
            if (GetDvarInt("mapvote_sounds_menu_enabled"))
            {
                self playlocalsound("mp_killconfirm_tags_pickup");
            }

            self ConfirmSelection(section);
        }
        else if (input == "mapvote_unselect")
        {
            if (section != "map")
            {
                if (GetDvarInt("mapvote_sounds_menu_enabled"))
                {
                    self playlocalsound("mine_betty_click");
                }

                self CancelSelection(section);
            }
        }

        wait 0.05;
    }
}

OnPlayerDisconnect()
{
    self waittill("disconnect");

    if (self.mapvote["map"]["selected_index"] != -1)
    {
        level.mapvote["vote"]["maps"][self.mapvote["map"]["selected_index"]] = (level.mapvote["vote"]["maps"][self.mapvote["map"]["selected_index"]] - 1);
        level.mapvote["hud"]["maps"][self.mapvote["map"]["selected_index"]] SetValue(level.mapvote["vote"]["maps"][self.mapvote["map"]["selected_index"]]);
    }

    if (self.mapvote["mode"]["selected_index"] != -1)
    {
        level.mapvote["vote"]["modes"][self.mapvote["mode"]["selected_index"]] = (level.mapvote["vote"]["modes"][self.mapvote["mode"]["selected_index"]] - 1);
        level.mapvote["hud"]["modes"][self.mapvote["mode"]["selected_index"]] SetValue(level.mapvote["vote"]["modes"][self.mapvote["mode"]["selected_index"]]);
    }
}




/* Vote section */

CreateVoteMenu()
{
    spacing = 20;
    hudLastPosY = 0;
    sectionsSeparation = 0;

    if (level.mapvote["modes"]["by_index"].size > 1 && level.mapvote["maps"]["by_index"].size > 1)
    {
        sectionsSeparation = 1;
    }

    hudLastPosY = 0 - ((((level.mapvote["maps"]["by_index"].size + level.mapvote["modes"]["by_index"].size + sectionsSeparation) * spacing) / 2) - (spacing / 2));

    if (level.mapvote["maps"]["by_index"].size > 1)
    {
        for (mapIndex = 0; mapIndex < level.mapvote["maps"]["by_index"].size; mapIndex++)
        {
            mapVotesHud = CreateHudText(&"", "default", 1.5, "LEFT", "CENTER", GetDvarInt("mapvote_horizontal_spacing"), hudLastPosY, true, 0);
            mapVotesHud.color = GetGscColor(GetDvar("mapvote_colors_selected"));

            level.mapvote["hud"]["maps"][mapIndex] = mapVotesHud;

            foreach (player in GetHumanPlayers())
            {
                mapName = level.mapvote["maps"]["by_index"][mapIndex];

                player.mapvote["map"][mapIndex]["hud"] = player CreateHudText(mapName, "default", 1.5, "LEFT", "CENTER", 0 - (GetDvarInt("mapvote_horizontal_spacing")), hudLastPosY);

                if (mapIndex == 0)
                {
                    player UpdateSelection("map", 0);
                }
                else
                {
                    SetElementUnselected(player.mapvote["map"][mapIndex]["hud"]);
                }
            }

            hudLastPosY += spacing;

            wait 0.05; // port: one row per server frame instead of the whole menu at once
        }
    }

    if (level.mapvote["modes"]["by_index"].size > 1)
    {
        hudLastPosY += spacing; // Space between maps and modes sections

        for (modeIndex = 0; modeIndex < level.mapvote["modes"]["by_index"].size; modeIndex++)
        {
            modeVotesHud = CreateHudText(&"", "default", 1.5, "LEFT", "CENTER", GetDvarInt("mapvote_horizontal_spacing"), hudLastPosY, true, 0);
            modeVotesHud.color = GetGscColor(GetDvar("mapvote_colors_selected"));

            level.mapvote["hud"]["modes"][modeIndex] = modeVotesHud;

            foreach (player in GetHumanPlayers())
            {
                player.mapvote["mode"][modeIndex]["hud"] = player CreateHudText(level.mapvote["modes"]["by_index"][modeIndex], "default", 1.5, "LEFT", "CENTER", 0 - (GetDvarInt("mapvote_horizontal_spacing")), hudLastPosY);

                SetElementUnselected(player.mapvote["mode"][modeIndex]["hud"]);
            }

            hudLastPosY += spacing;

            wait 0.05; // port: one row per server frame instead of the whole menu at once
        }

        if (level.mapvote["maps"]["by_index"].size <= 1)
        {
            player UpdateSelection("mode", 0);
        }
    }

    foreach(player in GetHumanPlayers())
    {
        player.mapvote["map"]["selected_index"] = -1;
        player.mapvote["mode"]["selected_index"] = -1;

        buttonsHelpMessage = "";

        if (GetDvar("mapvote_colors_help_accent_mode") == "standard")
        {
            buttonsHelpMessage = GetChatColor(GetDvar("mapvote_colors_help_text")) + "Press " + GetChatColor(GetDvar("mapvote_colors_help_accent")) + "[{+attack}] " + GetChatColor(GetDvar("mapvote_colors_help_text")) + "to go down - Press " + GetChatColor(GetDvar("mapvote_colors_help_accent")) + "[{+speed_throw}] " + GetChatColor(GetDvar("mapvote_colors_help_text")) + "to go up - Press " + GetChatColor(GetDvar("mapvote_colors_help_accent")) + "[{+frag}] " + GetChatColor(GetDvar("mapvote_colors_help_text")) + "to select - Press " + GetChatColor(GetDvar("mapvote_colors_help_accent")) + "[{+activate}] " + GetChatColor(GetDvar("mapvote_colors_help_text")) + "to undo";
        }
        else if(GetDvar("mapvote_colors_help_accent_mode") == "max")
        {
            buttonsHelpMessage = GetChatColor(GetDvar("mapvote_colors_help_text")) + "Press " + GetChatColor(GetDvar("mapvote_colors_help_accent")) + "[{+attack}] " + GetChatColor(GetDvar("mapvote_colors_help_text")) + "to go " + GetChatColor(GetDvar("mapvote_colors_help_accent")) + "down " + GetChatColor(GetDvar("mapvote_colors_help_text")) + "- Press " + GetChatColor(GetDvar("mapvote_colors_help_accent")) + "[{+speed_throw}] " + GetChatColor(GetDvar("mapvote_colors_help_text")) + "to go " + GetChatColor(GetDvar("mapvote_colors_help_accent")) + "up " + GetChatColor(GetDvar("mapvote_colors_help_text")) + "- Press " + GetChatColor(GetDvar("mapvote_colors_help_accent")) + "[{+frag}] " + GetChatColor(GetDvar("mapvote_colors_help_text")) + "to " + GetChatColor(GetDvar("mapvote_colors_help_accent")) + "select " + GetChatColor(GetDvar("mapvote_colors_help_text")) + "- Press " + GetChatColor(GetDvar("mapvote_colors_help_accent")) + "[{+activate}] " + GetChatColor(GetDvar("mapvote_colors_help_text")) + "to " + GetChatColor(GetDvar("mapvote_colors_help_accent")) + "undo";
        }

        player CreateHudText(buttonsHelpMessage, "default", 1.5, "CENTER", "CENTER", 0, 210); 
    }
}

CreateVoteTimer()
{
	soundFX = spawn("script_origin", (0,0,0));
	soundFX hide();
	
	timerhud = CreateTimer(GetDvarInt("mapvote_vote_time"), &"Vote ends in: ", "default", 1.5, "CENTER", "CENTER", 0, -210);		
    timerhud.color = GetGscColor(GetDvar("mapvote_colors_timer"));
	for (i = GetDvarInt("mapvote_vote_time"); i > 0; i--)
	{	
		if(i <= 5) 
		{
			timerhud.color = GetGscColor(GetDvar("mapvote_colors_timer_low"));

            if (GetDvarInt("mapvote_sounds_timer_enabled"))
            {
                soundFX playSound( "ui_mp_timer_countdown" );
            }
		}
		wait(1);
	}	
	level notify("mapvote_vote_end");
}

StartVote()
{
    level endon("end_game");

    for (i = 0; i < level.mapvote["maps"]["by_index"].size; i++)
    {
        level.mapvote["vote"]["maps"][i] = 0;
    }

    for (i = 0; i < level.mapvote["modes"]["by_index"].size; i++)
    {
        level.mapvote["vote"]["modes"][i] = 0;
    }

    PrepareHudForVote(); // port
    CreateVoteMenu(); // port: was a thread; the inputs start once the menu is complete
    level thread CreateVoteTimer();

    foreach (player in GetHumanPlayers())
    {
        player SetBlurForPlayer(GetDvarInt("mapvote_blur_level"), GetDvarInt("mapvote_blur_fade_in_time"));

        player thread ListenForVoteInputs();
        player thread OnPlayerDisconnect();
    }
}

// port: at the end of the match, free the HUD slots of elements nobody uses any more, so the vote's
// elements are all sent (at most 31 archived and 31 not archived per player). During a match (mapvote_debug)
// nothing is removed. Bot Warfare's menu closes itself at the end of the match; wait for it up to 1 s.
PrepareHudForVote()
{
    if (!IsDefined(level.gameended) || !level.gameended)
    {
        return;
    }

    foreach (player in GetHumanPlayers())
    {
        player ClearLeftoverHud();
    }

    for (i = 0; i < 20; i++)
    {
        menuOpen = false;

        foreach (player in GetHumanPlayers())
        {
            if (IsDefined(player.bwm_open) && player.bwm_open)
            {
                menuOpen = true;
            }
        }

        if (!menuOpen)
        {
            break;
        }

        wait 0.05;
    }
}

ClearLeftoverHud()
{
    // rx_display_player_stats: its loop ends at game_ended, its three texts stay (3 archived elements)
    if (IsDefined(self.killstreak_text))
    {
        self.killstreak_text Destroy();
        self.killstreak_text = undefined;
    }

    if (IsDefined(self.kills_text))
    {
        self.kills_text Destroy();
        self.kills_text = undefined;
    }

    if (IsDefined(self.deaths_text))
    {
        self.deaths_text Destroy();
        self.deaths_text = undefined;
    }

    // stock killcam texts (4 not archived), made the first time the player watched a killcam and kept;
    // the final killcam is over here, and the stock code makes them again if they are missing
    if (IsDefined(self._id_2B9B))
    {
        return; // still in a killcam
    }

    if (IsDefined(self.kc_skiptext))
    {
        self.kc_skiptext Destroy();
        self.kc_skiptext = undefined;
    }

    if (IsDefined(self.kc_othertext))
    {
        self.kc_othertext Destroy();
        self.kc_othertext = undefined;
    }

    if (IsDefined(self.kc_icon))
    {
        self.kc_icon Destroy();
        self.kc_icon = undefined;
    }

    if (IsDefined(self.kc_timer))
    {
        self.kc_timer Destroy();
        self.kc_timer = undefined;
    }
}

ListenForEndVote()
{
    level endon("end_game");
    level waittill("mapvote_vote_end");

    mostVotedMapIndex = 0;
    mostVotedMapVotes = 0;
    mostVotedModeIndex = 0;
    mostVotedModeVotes = 0;

    foreach (mapIndex in GetArrayKeys(level.mapvote["vote"]["maps"]))
    {
        if (level.mapvote["vote"]["maps"][mapIndex] > mostVotedMapVotes)
        {
            mostVotedMapIndex = mapIndex;
            mostVotedMapVotes = level.mapvote["vote"]["maps"][mapIndex];
        }
    }

    foreach (modeIndex in GetArrayKeys(level.mapvote["vote"]["modes"]))
    {
        if (level.mapvote["vote"]["modes"][modeIndex] > mostVotedModeVotes)
        {
            mostVotedModeIndex = modeIndex;
            mostVotedModeVotes = level.mapvote["vote"]["modes"][modeIndex];
        }
    }

    if (mostVotedMapVotes == 0)
    {
        mostVotedMapIndex = GetRandomElementInArray(GetArrayKeys(level.mapvote["vote"]["maps"]));

        if (GetDvarInt("mapvote_debug"))
        {
            Print("[MAPVOTE] No vote for map. Chosen random map index: " + mostVotedMapIndex);
        }
    }
    else
    {
        if (GetDvarInt("mapvote_debug"))
        {
            Print("[MAPVOTE] Most voted map has " + mostVotedMapVotes + " votes. Most voted map index: " + mostVotedMapIndex);
        }
    }

    if (mostVotedModeVotes == 0)
    {
        mostVotedModeIndex = GetRandomElementInArray(GetArrayKeys(level.mapvote["vote"]["modes"]));

        if (GetDvarInt("mapvote_debug"))
        {
            Print("[MAPVOTE] No vote for mode. Chosen random mode index: " + mostVotedModeIndex);
        }
    }
    else
    {
        if (GetDvarInt("mapvote_debug"))
        {
            Print("[MAPVOTE] Most voted mode has " + mostVotedModeVotes + " votes. Most voted mode index: " + mostVotedModeIndex);
        }
    }

    modeName = level.mapvote["modes"]["by_index"][mostVotedModeIndex];
    modeDsr = level.mapvote["modes"]["by_name"][level.mapvote["modes"]["by_index"][mostVotedModeIndex]];
    mapName = level.mapvote["maps"]["by_name"][level.mapvote["maps"]["by_index"][mostVotedMapIndex]];

    if (GetDvarInt("mapvote_debug"))
    {
        Print("[MAPVOTE] mapName: " + mapName);
        Print("[MAPVOTE] modeName: " + modeName);
        Print("[MAPVOTE] modeDsr: " + modeDsr);
        Print("[MAPVOTE] Rotating to " + mapName + " | " + modeName + " (" + modeDsr + ".dsr)");
    }

    level.mapvote_done = true; // port: see OnKillcamEnd()
    DoRotation(modeDsr, mapName);
}

SetMapvoteData(type, elements)
{
    limit = level.mapvote["limit"][type + "s"];

    availableElements = [];

    if (IsDefined(elements))
    {
        availableElements = elements;
    }
    else
    {
        availableElements = StrTok(GetDvar("mapvote_" + type + "s"), ":");
    }

    if (availableElements.size < limit)
    {
        limit = availableElements.size;
    }

    if (type == "map")
    {
        finalMapElements = [];

        foreach (mapElement in availableElements)
        {
            finalMapElement = StrTok(mapElement, ",");
            finalMapElements = AddElementToArray(finalMapElements, finalMapElement[0]);
            
            level.mapvote["maps"]["by_name"][finalMapElement[0]] = finalMapElement[1];
        }

        level.mapvote["maps"]["by_index"] = GetRandomUniqueElementsInArray(finalMapElements, limit);
    }
    else if (type == "mode")
    {
        finalElements = [];

        foreach (mode in GetRandomUniqueElementsInArray(availableElements, limit))
        {
            splittedMode = StrTok(mode, ",");
            finalElements = AddElementToArray(finalElements, splittedMode[0]);

            level.mapvote["modes"]["by_name"][splittedMode[0]] = splittedMode[1];
        }

        level.mapvote["modes"]["by_index"] = finalElements;
    }
}

/*
Gets the amount of maps and modes to display on screen
This is used to get default values if the limits dvars are not set
It will dynamically adjust the amount of maps and modes to show
*/
GetVoteLimits(mapsAmount, modesAmount)
{
    maxLimit = GetDvarInt("mapvote_limits_max");
    limits = [];

    if (!IsDefined(modesAmount))
    {
        if (mapsAmount <= maxLimit)
        {
            return mapsAmount;
        }
        else
        {
            return maxLimit;
        }
    }

    if ((mapsAmount + modesAmount) <= maxLimit)
    {
        limits["maps"] = mapsAmount;
        limits["modes"] = modesAmount;
    }
    else
    {
        if (mapsAmount >= (maxLimit / 2) && modesAmount >= (maxLimit))
        {
            limits["maps"] = (maxLimit / 2);
            limits["modes"] = (maxLimit / 2);
        }
        else
        {
            if (mapsAmount > (maxLimit / 2))
            {
                finalMapsAmount = 0;

                if (modesAmount <= 1)
                {
                    limits["maps"] = maxLimit;
                }
                else
                {
                    limits["maps"] = (maxLimit - modesAmount);
                }
                
                limits["modes"] = modesAmount;
            }
            else if (modesAmount > (maxLimit / 2))
            {
                limits["maps"] = mapsAmount;
                limits["modes"] = (maxLimit - mapsAmount);
            }
        }
    }
    
    return limits;
}

OnKillcamEnd()
{
    // port: once a vote has run in this match (the debug vote, which then ends the match), the end
    // of the match goes on as in the stock waittillFinalKillcamDone(), without a second vote.
    if (IsDefined(level.mapvote_done))
    {
        if (!IsDefined(level._id_2CFE))
        {
            return false;
        }

        level waittill("final_killcam_done");
        return true;
    }

    if (!IsDefined(level._id_2CFE))
	{
	    if (_id_26EC() && !wasLastRound())
			return false;	

		wait GetDvarInt("mapvote_display_wait_time");
		StartRotation();

        return false;
    }
	
    level waittill("final_killcam_done");
	if (_id_26EC() && !wasLastRound())
		return true;

	wait GetDvarInt("mapvote_display_wait_time");
    StartRotation();

    return true;
}

RotateDefault()
{
    DoRotation(GetRandomElementInArray(StrTok(GetDvar("mapvote_default_rotation_modes"), ":")), GetRandomElementInArray(StrTok(GetDvar("mapvote_default_rotation_maps"), ":")));
}

DoRotation(modeDsr, mapName)
{
    // port: the console game has no DSR files. The mode value is a game type (war, dom, ...).
    SetDvar("g_gametype", modeDsr);
    SetDvar("ui_gametype", modeDsr);
	wait(0.05);
	// port: was the console command "map <name>" (through cmdexec). On the console it does nothing in a
	// private match and no script function loads a map. The voted map is put where the lobby
	// keeps its map; the match then ends as usual and the host starts the next one there.
	SetDvar("ui_mapname", mapName);
	IPrintLnBold("Next map: ^5" + mapName);

	if (GetDvarInt("mapvote_debug"))
	{
		// the debug vote runs in the middle of a match: end it, as the host's End Game does
		wait 2;
		level thread maps\mp\gametypes\_gamelogic::forceend();
	}
}

StartRotation()
{
    humanPlayersCount = GetHumanPlayers().size;

	if (GetDvarInt("mapvote_default_rotation_enable") && humanPlayersCount >= GetDvarInt("mapvote_default_rotation_min_players") && humanPlayersCount <= GetDvarInt("mapvote_default_rotation_max_players"))
	{
		RotateDefault();
	}
	else
	{
        StartVote();
        ListenForEndVote();
	}
}



/* HUD section */

UpdateSelection(type, index)
{
    if (type == "map" || type == "mode")
    {
        if (!IsDefined(self.mapvote[type]["hovered_index"]))
        {
            self.mapvote[type]["hovered_index"] = 0;
        }

        self.mapvote["vote_section"] = type;

        if (IsDefined(self.mapvote[type][self.mapvote[type]["hovered_index"]]))
        {
            SetElementUnselected(self.mapvote[type][self.mapvote[type]["hovered_index"]]["hud"]); // Unselect previous element
        }

        if (IsDefined(self.mapvote[type][index]))
        {
            SetElementSelected(self.mapvote[type][index]["hud"]); // Select new element
        }

        self.mapvote[type]["hovered_index"] = index; // Update the index
    }
    else if (type == "end")
    {
        self.mapvote["vote_section"] = "end";
    }
}

ConfirmSelection(type)
{
    self.mapvote[type]["selected_index"] = self.mapvote[type]["hovered_index"];
    level.mapvote["vote"][type + "s"][self.mapvote[type]["selected_index"]] = (level.mapvote["vote"][type + "s"][self.mapvote[type]["selected_index"]] + 1);
    level.mapvote["hud"][type + "s"][self.mapvote[type]["selected_index"]] SetValue(level.mapvote["vote"][type + "s"][self.mapvote[type]["selected_index"]]);

    if (type == "map")
    {
        modeIndex = 0;

        if (IsDefined(self.mapvote["mode"]["hovered_index"]))
        {
            modeIndex = self.mapvote["mode"]["hovered_index"];
        }

        self UpdateSelection("mode", modeIndex);
    }
    else if (type == "mode")
    {
        self UpdateSelection("end");
    }
}

CancelSelection(type)
{
    typeToCancel = "";

    if (type == "mode")
    {
        typeToCancel = "map";
    }
    else if (type == "end")
    {
        typeToCancel = "mode";
    }

    level.mapvote["vote"][typeToCancel + "s"][self.mapvote[typeToCancel]["selected_index"]] = (level.mapvote["vote"][typeToCancel + "s"][self.mapvote[typeToCancel]["selected_index"]] - 1);
    level.mapvote["hud"][typeToCancel + "s"][self.mapvote[typeToCancel]["selected_index"]] SetValue(level.mapvote["vote"][typeToCancel + "s"][self.mapvote[typeToCancel]["selected_index"]]);

    self.mapvote[typeToCancel]["selected_index"] = -1;

    if (type == "mode")
    {
        if (IsDefined(self.mapvote["mode"][self.mapvote["mode"]["hovered_index"]]))
        {
            SetElementUnselected(self.mapvote["mode"][self.mapvote["mode"]["hovered_index"]]["hud"]);
        }

        self.mapvote["vote_section"] = "map";
    }
    else if (type == "end")
    {
        self.mapvote["vote_section"] = "mode";
    }
}

SetElementSelected(element)
{
    element.color = GetGscColor(GetDvar("mapvote_colors_selected"));
}

SetElementUnselected(element)
{
    element.color = GetGscColor(GetDvar("mapvote_colors_unselected"));
}

CreateHudText(text, font, fontScale, relativeToX, relativeToY, relativeX, relativeY, isServer, value)
{
    hudText = "";

    if (IsDefined(isServer) && isServer)
    {
        hudText = CreateServerFontString( font, fontScale );
        hudText.archived = 0; // port: the counts are not archived (see the header)
    }
    else
    {
        hudText = CreateFontString( font, fontScale );
        hudText.archived = 1; // port: the rows and the help line are
    }

    if (IsDefined(value))
    {
        hudText.label = text;
        hudText SetValue(value);
    }
    else
    {
        hudText SetText(text);
    }

    hudText SetPoint(relativeToX, relativeToY, relativeX, relativeY);
    
    hudText.hideWhenInMenu = 1;
    hudText.glowAlpha = 0;

    return hudText;
}

CreateTimer(time, label, font, fontScale, relativeToX, relativeToY, relativeX, relativeY)
{
	timer = createServerTimer(font, fontScale);	
	timer setpoint(relativeToX, relativeToY, relativeX, relativeY);
	timer.label = label; 
    timer.archived = 0; // port: not archived, as the counts
    timer.hideWhenInMenu = 1;
    timer.glowAlpha = 0;
	timer setTimer(time);
	
	return timer;
}



/* Utils section */

SetDvarIfNotInitialized(dvar, value)
{
	if (!IsInitialized(dvar))
    {
        SetDvar(dvar, value);
    }
}

IsInitialized(dvar)
{
	result = GetDvar(dvar);
	return result != "";
}

IsBot()
{
    return IsDefined(self.pers["isBot"]) && self.pers["isBot"];
}

GetHumanPlayers()
{
    humanPlayers = [];

    foreach (player in level.players)
    {
        if (!player IsBot())
        {
            humanPlayers = AddElementToArray(humanPlayers, player);
        }
    }

    return humanPlayers;
}

GetRandomElementInArray(array)
{
    return array[GetArrayKeys(array)[randomint(array.size)]];
}

GetRandomUniqueElementsInArray(array, limit)
{
    finalElements = [];

    for (i = 0; i < limit; i++)
    {
        findElement = true;

        while (findElement)
        {
            randomElement = GetRandomElementInArray(array);

            if (!ArrayContainsValue(finalElements, randomElement))
            {
                finalElements = AddElementToArray(finalElements, randomElement);

                findElement = false;
            }
        }
    }

    return finalElements;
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

AddElementToArray(array, element)
{
    array[array.size] = element;
    return array;
}

GetGscColor(colorName)
{
    switch (colorName)
	{
        case "red":
        return (1, 0, 0.059);

        case "green":
        return (0.549, 0.882, 0.043);

        case "yellow":
        return (1, 0.725, 0);

        case "blue":
        return (0, 0.553, 0.973);

        case "cyan":
        return (0, 0.847, 0.922);

        case "purple":
        return (0.427, 0.263, 0.651);

        case "white":
        return (1, 1, 1);

        case "grey":
        case "gray":
        return (0.137, 0.137, 0.137);

        case "black":
        return (0, 0, 0);
	}
}

GetChatColor(colorName)
{
    switch(colorName)
    {
        case "red":
        return "^1";

        case "green":
        return "^2";

        case "yellow":
        return "^3";

        case "blue":
        return "^4";

        case "cyan":
        return "^5";

        case "purple":
        return "^6";

        case "white":
        return "^7";

        case "grey":
        case "gray":
        return "^0";

        case "black":
        return "^0";
    }
}

// port: replacefunc of CodXe is script function 0x9E; gsc-tool has no name for it.
replacefunc( old, new )
{
    return _func_09E( old, new );
}
