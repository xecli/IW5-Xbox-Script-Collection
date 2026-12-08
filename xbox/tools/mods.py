# The table of the ports: one entry per mod. port.py makes the mechanical ports from it, docs.py the READMEs
# and PORTS.md. Status words: ported, needs replacefunc/cmdexec, reworked trigger, left out.

FALL = ('    SetDvar("jump_disableFallDamage", 1);',
        '    SetDvar("jump_disableFallDamage", 1); // Plutonium only\n'
        '    SetDvar("bg_fallDamageMinHeight", 9998); // port: the stock way to switch fall damage off\n'
        '    SetDvar("bg_fallDamageMaxHeight", 9999);')
FALL_NOTE = ('jump_disableFallDamage, jump_autoBunnyHop, g_playerCollision and g_playerEjection are dvars only '
             'Plutonium has; they are still set and do nothing. Fall damage is switched off with the stock dvars '
             'bg_fallDamageMinHeight and bg_fallDamageMaxHeight instead.')
BOTS = 'Only Bot Warfare bots count as bots; test clients added with `addtestclient` are treated as players.'
USES_RF = 'replacefunc'
# A thread woken by a notify the game sends from a player's command (a shot, a reload, a kill
# by a bullet) does nothing in that moment; the work runs one server frame later, from the script's own tick.
NOTIFY_KILL = ('        self waittill( "killed_enemy" );\n',
               '        self waittill( "killed_enemy" );\n'
               '        wait 0.05; // port: do the work from the script\'s own tick, not inside the game\'s notify\n')
NOTIFY_RELOAD = ('        self waittill( "reload" );\n',
                 '        self waittill( "reload" );\n'
                 '        wait 0.05; // port: do the work from the script\'s own tick, not inside the game\'s notify\n')
NOTIFY_NOTE = ('The handlers of notifies the game sends while it runs a player\'s commands (reload, a kill by a '
               'bullet) wait one server frame (0.05 s) before they act. A second such notify in '
               'that frame is not seen: two kills by one bullet count as one step.')
# rx_kamikaze: the detonator for Bot Warfare bots (a bot is known by its flag, not by its name).
KAMIKAZE_BOT = '''// port: a Bot Warfare bot never presses the detonator. While it lives, a bot gets the same "detonate" notify the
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

        if (level.teamBased && IsDefined(self.team) && player.team == self.team)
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

'''
NUKE_FX = ('\tlevel endon( "nuke_cancelled" );\n\tsetdvar( "ui_bomb_timer", 0 );',
           '\tlevel endon( "nuke_cancelled" );\n\tsetdvar( "ui_bomb_timer", 0 );\n\tlevel.nukedetonated = 1; // port: '
           'the TU24 nukeEffects sets this')
NUKE_FX_NOTE = 'level.nukedetonated = 1 added to the replacement of nukeEffects: the TU24 function sets it.'
# HUD text size on a TV: the originals draw their text at font scale 0.65; the port uses 1.0 and scales
# the offsets from the screen edge the text hangs from by the same factor (1/0.65, rounded to a quarter unit).
HUD_TAG = ' // port: 0.65 is too small on a TV'
HUD_NOTE = ('HUD text: the original font scale 0.65 is too small on a TV; the port uses 1.0 and scales '
            'the offsets from the screen edge the text hangs from by the same factor (1/0.65, rounded to a quarter '
            'unit), so the lines keep their order and spacing and do not overlap. The anchors are unchanged. ')

MAPS16 = ('Seatown,mp_seatown:Dome,mp_dome:Arkaden,mp_plaza2:Bakaara,mp_mogadishu:Resistance,mp_paris:'
          'Downturn,mp_exchange:Bootleg,mp_bootleg:Carbon,mp_carbon:Hardhat,mp_hardhat:Lockdown,mp_alpha:'
          'Village,mp_village:Fallen,mp_lambeth:Outpost,mp_radar:Interchange,mp_interchange:'
          'Underground,mp_underground:Mission,mp_bravo')


def small(name, what, behaviour, edits=None, notes=None, uses=None, limits=None, status='ported', controls=None,
          append=None):
    return {
        'mod': 'rx_' + name, 'group': 'small_scripts', 'status': status, 'what': what, 'behaviour': behaviour,
        'limits': limits or [], 'controls': controls,
        'scripts': [{'name': 'rx_' + name, 'src': 'small_scripts/' + name + '.gsc', 'edits': edits or [],
                     'notes': notes or [], 'uses': uses, 'append': append}],
    }


HOLD = ('// port: the original bound a keyboard key (+actionslot 5, 6 or 7); a controller has no such button.\n'
        '// This watches for aim and melee held together for <time> seconds, sends <event> once and waits for\n'
        '// a release before it counts again.\n'
        'WatchHold(event, time)\n{\n\tself endon("disconnect");\n\tlevel endon("game_ended");\n\n\theld = 0;\n\n'
        '\tfor (;;)\n\t{\n\t\twait 0.05;\n\n\t\tif (!(self AdsButtonPressed() && self MeleeButtonPressed()))\n'
        '\t\t{\n\t\t\theld = 0;\n\t\t\tcontinue;\n\t\t}\n\n\t\theld += 0.05;\n\n\t\tif (held < time)\n\t\t{\n'
        '\t\t\tcontinue;\n\t\t}\n\n\t\tself notify(event);\n\n'
        '\t\twhile (self AdsButtonPressed() && self MeleeButtonPressed())\n\t\t{\n\t\t\twait 0.05;\n\t\t}\n\n'
        '\t\theld = 0;\n\t}\n}')
HOLD_NOTE = ('Trigger reworked: the original listened for a keyboard key (+actionslot 5/6/7) that a controller '
             'does not have. The port fires when aim and melee are held together (see WatchHold at the end).')


def button(name, src, hold, what, behaviour, edits, notes):
    return {
        'mod': 'rx_' + name + '_button', 'group': 'actions_on_button_press', 'status': 'reworked trigger',
        'what': what, 'behaviour': behaviour,
        'controls': 'Hold aim (LT) and melee (right stick click) together for %s.' % (
            'one second' if hold == 1 else 'half a second'),
        'limits': ['The knife swings once when the combination is pressed.',
                   'The on-screen line shows the game\'s button pictures, so it follows a changed button layout.'],
        'scripts': [{'name': 'rx_' + name + '_button', 'src': 'actions_on_button_press/' + src + '.gsc',
                     'edits': edits, 'notes': [HOLD_NOTE] + notes, 'append': HOLD}],
    }


def nuke(name, what, fx):
    return {
        'mod': 'rx_nuke_' + name, 'group': 'disable_nuke_effects', 'status': 'needs replacefunc/cmdexec', 'what': what,
        'behaviour': what,
        'limits': ['Load only one of the five `rx_nuke_*` mods at a time: they replace the same functions.'],
        'scripts': [{'name': 'rx_nuke_' + name, 'src': 'disable_nuke_effects/disable_nuke_effects_' + name + '.gsc',
                     'edits': [NUKE_FX] if fx else [], 'notes': [NUKE_FX_NOTE] if fx else [], 'uses': USES_RF}],
    }


def mode(name, what, behaviour, edits, notes, uses, limits):
    return {
        'mod': 'rx_' + name, 'group': 'gamemodes', 'status': 'needs replacefunc/cmdexec' if uses else 'ported', 'what': what,
        'behaviour': behaviour, 'limits': limits,
        'scripts': [{'name': 'rx_' + name, 'src': 'gamemodes/' + name + '.gsc', 'edits': edits, 'notes': notes,
                     'uses': uses}],
    }


# The commit of the original repository the ports were made from (read from its .git folder as text).
COMMIT = '2390033f6c22faaca0a90d727d245d8340a19c82'
CODXE = 'IW5 v1.0.0'

MODS = [
    small('anti_hardscope', 'Stops players from holding a scope: after 0.65 s fully aimed the aim is dropped.',
          '"Hardscoping is not allowed" appears, and aiming works again once the aim button is released.'),
    small('autoassign_team', 'Puts every player who connects straight into a team; the team menu is skipped.',
          'Join a match: no team choice menu, you are assigned at once. Choosing a team from the pause menu '
          'is refused (allowTeamChoice is replaced and returns false).', uses=USES_RF, status='needs replacefunc/cmdexec',
          limits=['If `replacefunc` is refused (`codxe.log` says why), players are still assigned on connect, but the '
                  'team menu stays available.']),
    small('change_team_names', 'Sets custom team names by game mode: "Team #1" and "Team #2" in Team Deathmatch, '
          '"Solo" in Free-for-all, "Infected" and "Survivors" in Infected.',
          'The banner at spawn shows the same names.',
          edits=[('    SetDvar("g_TeamName_Allies", allies_name);\n',
                  '    SetDvar("g_TeamName_Allies", allies_name);\n\n'
                  '    // port: the banner at spawn does not read the dvars. It shows game["strings"]["<team>_name"],\n'
                  '    // which the game fills from mp/factionTable.csv ("Special Air Service"); set it as well.\n'
                  '    if (axis_name != "")\n    {\n        game["strings"]["axis_name"] = axis_name;\n    }\n\n'
                  '    if (allies_name != "")\n    {\n        game["strings"]["allies_name"] = allies_name;\n    }\n')],
          notes=['Fix: the spawn banner still showed the faction name. It reads '
                 'game["strings"]["allies_name"] / ["axis_name"], not the dvars the original sets, so the port '
                 'sets those two strings as well (the original does not change the banner on PC either).'],
          limits=['The names on the scoreboard and in the team menu: not tried on a console yet.',
                  'The names last for one match; the next match without the mod shows the faction names again.']),
    small('disable_damages', 'Removes knife damage and the damage of a player\'s own explosives.',
          'Bullets work as before.',
          edits=[('\t\tif (isDefined(eAttacker.guid) && isDefined(self.guid))',
                  '\t\tif (IsPlayer(eAttacker)) // port: was a comparison of the two players\' GUIDs'),
                 ('\t\t\tif (eAttacker.guid == self.guid)', '\t\t\tif (eAttacker == self)')],
          notes=['The attacker is compared with the victim as an entity; the original compared their GUIDs. '
                 'Ports do not read player IDs.'],
          limits=['As in the original: many rockets at once can still kill, and a cooked grenade in the hand '
                  'still kills.']),
    small('disable_nuke_killstreak', 'Players can no longer earn the M.O.A.B. by kills.',
          'At 25 kills without dying (24 with Hardline) nothing is given.'),
    small('display_player_stats', 'Shows the player\'s kill streak, kills and deaths at the top of the screen.',
          'From the first spawn a red line at the top centre: "KILLS: n | KILLSTREAK: n | DEATHS: n", '
          'updated as you play.',
          edits=[('    self.killstreak_text = createFontString( "Objective", 0.65 );\n'
                  '    self.killstreak_text setPoint( "CENTER", "TOP", "CENTER", 7.5 );\n',
                  '    self.killstreak_text = createFontString( "Objective", 1.0 );' + HUD_TAG + '\n'
                  '    self.killstreak_text setPoint( "CENTER", "TOP", "CENTER", 11.5 ); // port: y 7.5 / 0.65\n'),
                 ('    kills_text_x = -49;\n    kills_text_x_move = 2.5;\n'
                  '    self.kills_text = createFontString( "Objective", 0.65 );\n'
                  '    self.kills_text setPoint( kills_text_x, "TOP", kills_text_x, 7.5 );\n',
                  '    kills_text_x = -75.5; // port: -49 / 0.65\n    kills_text_x_move = 3.75; // port: 2.5 / 0.65\n'
                  '    self.kills_text = createFontString( "Objective", 1.0 );' + HUD_TAG + '\n'
                  '    self.kills_text setPoint( kills_text_x, "TOP", kills_text_x, 11.5 ); // port: y 7.5 / 0.65\n'),
                 ('    self.deaths_text = createFontString( "Objective", 0.65 );\n'
                  '    self.deaths_text setPoint( 56.5, "TOP", 56.5, 7.5 );\n',
                  '    self.deaths_text = createFontString( "Objective", 1.0 );' + HUD_TAG + '\n'
                  '    self.deaths_text setPoint( 87, "TOP", 87, 11.5 ); // port: x 56.5 / 0.65, y 7.5 / 0.65\n')],
          notes=[HUD_NOTE + 'Three texts on one line at the top centre: kills x -49 -> -75.5 (its shift for 10 and '
                 '100 kills 2.5 -> 3.75), kill streak x 0, deaths x 56.5 -> 87; y 7.5 -> 11.5.'],
          limits=[BOTS]),
    small('give_perks_on_spawn', 'Gives Quickdraw and Sleight of Hand (both with their Pro perk) at every spawn.',
          'Pick a class without Quickdraw or Sleight of Hand: aiming and reloading are still fast.'),
    small('hardcore_tweaks', 'Undoes two Hardcore rules: friendly fire off, killcams on.',
          'In a Hardcore match: team mates take no damage from you and the killcam plays after a death.',
          edits=[('level.teamTweaks["fftype"].value = 0;', 'level.teamTweaks["fftype"]._id_18D4 = 0;'),
                 ('level.gameTweaks["allowkillcam"].value = 1;', 'level.gameTweaks["allowkillcam"]._id_18D4 = 1;')],
          notes=['The tweak field .value is _id_18D4 in the TU24 scripts.'],
          limits=['The original notes that its killcam tweak may no longer work; the port also sets '
                  '`level.killcam`.']),
    small('jump_monitor', 'Players must keep jumping: 7.5 s on the ground and they explode.',
          'After the match countdown, stand still: a beep starts after 3.75 s and at 7.5 s you explode. Any '
          'jump resets the timer.',
          edits=[('MonitorPlayerJump()\n{\n    self thread MonitorTimer();\n\n'
                  '    self.pers["ground_status"] = "ground";\n    self notify("is_on_ground");\n\n'
                  '    self thread MonitorGround();\n}',
                  'MonitorPlayerJump()\n{\n'
                  '    // port: the original started MonitorTimer(), MonitorGround() and JumpTimer() here, three threads\n'
                  '    // that talk through notifies. On the console a jump never stopped the timer. One loop does the\n'
                  '    // same job now (JumpWatch, at the end of the file); the three functions are left in, unused.\n'
                  '    self thread JumpWatch();\n}')],
          append='// port: one loop per life. The player counts as in the air when IsOnGround() says so or when he moves\n'
                 '// upwards fast (a jump starts at about 270 units per second; walking up a slope stays under 150).\n'
                 '// The time on the ground is counted; a jump sets it back to 0. Same times and sounds as JumpTimer().\n'
                 'JumpWatch()\n{\n    self notify("jump_watch_restart"); // a class change calls this again: keep one loop\n'
                 '    self endon("jump_watch_restart");\n    self endon("disconnect");\n    self endon("death");\n\n'
                 '    limit = 7.5;\n    time = 0;\n    beep = 0;\n\n    for (;;)\n    {\n        wait 0.05;\n\n'
                 '        velocity = self GetVelocity();\n\n'
                 '        if (!self IsOnGround() || velocity[2] > 150)\n        {\n            time = 0;\n'
                 '            beep = 0;\n            continue;\n        }\n\n'
                 '        time += 0.05;\n\n'
                 '        if (time >= limit)\n        {\n            break;\n        }\n\n'
                 '        // from half of the time on, a beep every quarter second\n'
                 '        if (time >= (limit / 2))\n        {\n            beep += 0.05;\n\n'
                 '            if (beep >= 0.25)\n            {\n                beep = 0;\n'
                 '                self playlocalsound("ui_mp_suitcasebomb_timer");\n            }\n        }\n    }\n\n'
                 '    self playsound("detpack_explo_default");\n\n    playfx(level.c4death, self.origin);\n\n'
                 '    self suicide();\n}',
          notes=['Fix (everyone exploded about every 8 s, jumping or not): the jump '
                 'detection is one polling loop now (JumpWatch) instead of three threads linked by notifies. It '
                 'counts the time on the ground with IsOnGround() and, as a second sign of a jump, upward speed '
                 '(GetVelocity). Times, sounds and the explosion are the original\'s.'],
          limits=[BOTS + ' Test clients never jump, so they explode every 7.5 s.']),
    small('kill_players_under_map', 'Kills players who get below a height set per map.',
          'Nothing happens on a stock map, because no heights are set for them.',
          edits=[('                Print(self.origin[2]); // Comment this line when using on your server',
                  '                // port: Print() does nothing in the retail game. The height is shown twice a '
                  'second when rx_undermap_show is 1.\n'
                  '                if (GetDvarInt("rx_undermap_show") && (GetTime() % 500) < 50)\n'
                  '                {\n                    self IPrintLn("z " + self.origin[2]);\n                }')],
          notes=['The debug Print of the height (every frame, PC console) is replaced by a line in the message '
                 'feed twice a second, only when the dvar rx_undermap_show is 1.'],
          limits=['Heights are set only for two Plutonium custom maps (`mp_showdown_sh`, `mp_bog`). Add your own in '
                  '`GetOutOfMapValue()` and rebuild; `rx_undermap_show 1` shows your height.']),
    small('kill_stuck_bots', 'Kills a bot that got no kill and did not die for 30 seconds.',
          'With Bot Warfare bots: a bot stuck in a corner dies after 30 seconds and respawns.',
          limits=['Does nothing without Bot Warfare as a base mod: only its bots count as bots.']),
    small('remove_heavy_weapon_slow', 'Players with a heavy weapon (LMG, heavy sniper) move at normal speed.',
          'Pick an LMG class: you run as fast as with a rifle, also after switching weapons.'),
    small('show_text_on_first_spawn', 'Shows a text in the middle of the screen at a player\'s first spawn.',
          'At your first spawn of a match the red text appears in the middle of the screen, twice, 3 s apart.',
          edits=[('"^1Read the rules by typing !rules in the chat"',
                  '"^1Play fair: no camping, no spawn killing"')],
          notes=['The example text pointed to the !rules chat command; the console has no chat, so the text '
                 'is a plain rule line. Change first_spawn_message to your own.'], limits=[BOTS]),
    small('welcome_message', 'Shows a three line welcome splash with an icon at a player\'s first spawn.',
          'At your first spawn: the prestige 10 icon, "Welcome <name>", "Enjoy your game on <map>" and a '
          'third line, with the level-up sound, for 7 seconds.',
          edits=[('GetDvar("party_mapname")', 'GetDvar("mapname")'),
                 ('"Join our Discord at ^5discord.gg/plutonium"', '"Ported from Plutonium scripts by ^5Resxt"'),
                 ('Init()\n{\n    InitWelcomeMessage();\n}',
                  '// port: the icon is precached in main(), which CodXe calls before init().\n'
                  'Main()\n{\n    PreCacheShader("rank_prestige10");\n}\n\nInit()\n{\n    InitWelcomeMessage();\n}')],
          notes=['party_mapname is a Plutonium dvar: mapname is used.',
                 'The third line advertised the Plutonium Discord: it now credits the author.',
                 'The icon is also precached in main().'], limits=[BOTS]),

    nuke('all', 'No vision change, no slow motion, no EMP and no flash or fog: the M.O.A.B. only kills.', False),
    nuke('all_but_fog', 'No vision change, no slow motion and no EMP; the flash and fog stay.', True),
    nuke('emp', 'The losing team is not EMPed for 60 seconds.', False),
    nuke('slowmo', 'No slow motion while the M.O.A.B. goes off.', False),
    nuke('vision', 'No brown vision after the M.O.A.B.', True),

    button('suicide', 'suicide_on_button_press', 1,
           'Lets a player die on purpose with a button combination shown on screen.',
           'A red line at the right edge: "Hold <aim> + <melee> to suicide". Hold both for 1 second: you die.',
           [('\tlevel.suicide_button = "+actionslot 7";', '\tlevel.suicide_hold_time = 1; // port: seconds'),
            ('\t\tplayer thread OnSuicideButtonPressed(level.suicide_button);',
             '\t\tplayer thread OnSuicideButtonPressed(level.suicide_hold_time);'),
            ('\tself notifyOnPlayerCommand("suicide_button", button);',
             '\tself thread WatchHold("suicide_button", button);'),
            ('"^1Press [{" + level.suicide_button + "}] to suicide"',
             '"^1Hold [{+speed_throw}] + [{+melee}] to suicide"')], []),
    button('camera_vote', 'camera_switch_vote_on_button_press', 0.5,
           'Players vote to switch everyone between first and third person view; more than half of the human '
           'players must vote yes.',
           'Two red lines at the right edge: the combination and "Votes to switch camera: n/m". Hold aim + '
           'melee for half a second: "<name> voted to switch the camera". Alone in a match one vote is enough: '
           'the view changes to third person at once, and back with the next vote.',
           [('\tlevel.camera_switch_vote_button = "+actionslot 6";',
             '\tlevel.camera_switch_vote_hold_time = 0.5; // port: seconds'),
            ('\t\tplayer thread OnCameraSwitchVoteButtonPressed(level.camera_switch_vote_button);',
             '\t\tplayer thread OnCameraSwitchVoteButtonPressed(level.camera_switch_vote_hold_time);'),
            ('\tself notifyOnPlayerCommand("camera_switch_vote_button", button);',
             '\tself thread WatchHold("camera_switch_vote_button", button);'),
            ('"^1Press [{" + level.camera_switch_vote_button + "}] to toggle vote for camera switch"',
             '"^1Hold [{+speed_throw}] + [{+melee}] to toggle vote for camera switch"'),
            ('\t\tlevel.camera_switch_vote_count_text setText("^1Votes to switch camera: " + yes_votes + "/" + '
             'votes_required);',
             '\t\t// port: the text is only sent when it changes (the original sent it every frame)\n'
             '\t\tvote_text = "^1Votes to switch camera: " + yes_votes + "/" + votes_required;\n\n'
             '\t\tif (!IsDefined(level.camera_switch_vote_last_text) || level.camera_switch_vote_last_text != '
             'vote_text)\n\t\t{\n\t\t\tlevel.camera_switch_vote_last_text = vote_text;\n'
             '\t\t\tlevel.camera_switch_vote_count_text setText(vote_text);\n\t\t}'),
            ('\t\t\tif (player.pers["camera_switch_vote"])',
             '\t\t\tif (IsDefined(player.pers["camera_switch_vote"]) && player.pers["camera_switch_vote"])')],
           ['The vote count text is sent only when it changes, and a player without a vote entry yet is '
            'skipped instead of read.']),
    button('sniper_attachment', 'sniper_attachment_switch_on_button_press', 0.5,
           'Players with an L118A or MSR cycle its attachment set (scope, scope + silencer, ACOG, ACOG + '
           'silencer, thermal, thermal + silencer, none, silencer) with a button combination; the choice is '
           'kept across spawns. The rifle gets the gold camo.',
           'With an L118A or MSR class: two red lines at the right edge, the combination and "Current '
           'attachement: scope". Hold aim + melee for half a second: the rifle is replaced by the next '
           'variant and the line changes. Other classes: the line changes, the weapon does not.',
           [('\tlevel.attachment_switch_button = "+actionslot 5";',
             '\tlevel.attachment_switch_hold_time = 0.5; // port: seconds'),
            ('\t\tplayer thread OnAttachmentSwitchButtonPressed(level.attachment_switch_button);',
             '\t\tplayer thread OnAttachmentSwitchButtonPressed(level.attachment_switch_hold_time);'),
            ('\tself notifyOnPlayerCommand("attachment_switch_button", button);',
             '\tself thread WatchHold("attachment_switch_button", button);'),
            ('"^1Press [{" + level.attachment_switch_button + "}] to switch attachment"',
             '"^1Hold [{+speed_throw}] + [{+melee}] to switch attachment"'),
            ('\t\tif (IsDefined(self.primaryWeapon))',
             '\t\tif (IsDefined(self.primaryWeapon) && IsDefined(level.snipers_variants[self.primaryWeapon])) '
             '// port: only for the listed rifles'),
            ('\t\tcase "iw5_rsass_mp_rsassscope":\n', ''),
            ('\t\tself waittill("changed_kit");\n\n\t\tcurrent_weapon = self GetCurrentWeapon();\n',
             '\t\tself waittill("changed_kit");\n\n'
             '\t\t// port: changed_kit comes while the game is still giving the spawn loadout. A swap at that moment\n'
             '\t\t// left the rifle invisible on the console, so it is done one server frame later, when the spawn has\n'
             '\t\t// finished, exactly as a swap by the button.\n'
             '\t\twait 0.05;\n\n'
             '\t\tif (!IsAlive(self))\n\t\t{\n\t\t\tcontinue;\n\t\t}\n\n'
             '\t\tcurrent_weapon = self GetCurrentWeapon();\n\n'
             '\t\t// port: give the spawn weapon up to half a second to be in hand\n'
             '\t\tfor (tries = 0; tries < 10 && current_weapon == "none" && IsAlive(self); tries++)\n\t\t{\n'
             '\t\t\twait 0.05;\n\t\t\tcurrent_weapon = self GetCurrentWeapon();\n\t\t}\n'),
            ('ReplaceWeapon(new_weapon)\n{',
             '// port: remembers when the weapon in hand last changed (weapon_change is the game\'s own notify).\n'
             'AttachmentSwitchWatchWeapon()\n{\n\tself endon("disconnect");\n\n\tfor (;;)\n\t{\n'
             '\t\tself waittill("weapon_change", newWeapon);\n\n'
             '\t\tself.attachment_switch_change_time = GetTime();\n\t}\n}\n\n'
             '// port: a swap is allowed when the player is alive, is not climbing over something, holds the rifle\n'
             '// (the class rifle or the variant given last), and 1.5 seconds have passed since the last swap and\n'
             '// since the weapon in hand last changed.\n'
             'AttachmentSwitchAllowed()\n{\n\tif (!IsAlive(self) || self IsMantling())\n\t{\n\t\treturn false;\n\t}\n\n'
             '\tnow = GetTime();\n\n'
             '\tif (IsDefined(self.attachment_switch_time) && now - self.attachment_switch_time < 1500)\n'
             '\t{\n\t\treturn false;\n\t}\n\n'
             '\tif (IsDefined(self.attachment_switch_change_time) && now - self.attachment_switch_change_time < 1500)\n'
             '\t{\n\t\treturn false;\n\t}\n\n'
             '\tcurrent = self GetCurrentWeapon();\n\n'
             '\tif (IsDefined(self.attachment_switch_weapon) && current == self.attachment_switch_weapon)\n'
             '\t{\n\t\treturn true;\n\t}\n\n'
             '\treturn IsDefined(self.primaryWeapon) && current == self.primaryWeapon;\n}\n\n'
             'ReplaceWeapon(new_weapon)\n{'),
            ('\t\tself waittill("attachment_switch_button");\n',
             '\t\tself waittill("attachment_switch_button");\n\n'
             '\t\t// port: only swap while the rifle is the weapon in hand and no swap or weapon change happened in\n'
             '\t\t// the last 1.5 seconds. A swap during a weapon change left the rifle invisible on the console.\n'
             '\t\tif (!self AttachmentSwitchAllowed())\n\t\t{\n\t\t\tcontinue;\n\t\t}\n'),
            ('\tself SetSpawnWeapon(new_weapon); // This gives the weapon without playing the animation\n',
             '\tself SetSpawnWeapon(new_weapon); // This gives the weapon without playing the animation\n'
             '\tself SwitchToWeaponImmediate(new_weapon); // port: raise the new rifle again, so its view model is drawn\n'
             '\tself.attachment_switch_weapon = new_weapon; // port\n'
             '\tself.attachment_switch_time = GetTime(); // port\n'),
            ('\t\tplayer thread OnAttachmentSwitchButtonPressed(level.attachment_switch_hold_time);',
             '\t\tplayer thread OnAttachmentSwitchButtonPressed(level.attachment_switch_hold_time);\n'
             '\t\tplayer thread AttachmentSwitchWatchWeapon(); // port'),
            ('re', r'\tintervention = \[\];\n(?:\tintervention\[[^\n]*\n)+\tlevel\.snipers_variants\[[^\n]*\] = intervention;\n',
             ''),
            ('\tattachment_switch_text = level createServerFontString( "Objective", 0.65 );\n'
             '\tattachment_switch_text setPoint( "RIGHT", "RIGHT", -4, -227.5 );\n',
             '\tattachment_switch_text = level createServerFontString( "Objective", 1.0 );' + HUD_TAG + '\n'
             '\t// port: 12.5 below the top edge (240 above the middle) / 0.65 = 19.25; x -4 / 0.65\n'
             '\tattachment_switch_text setPoint( "RIGHT", "RIGHT", -6, -220.75 );\n'),
            ('\tself.attachment_text = createFontString( "Objective", 0.65 );\n'
             '    self.attachment_text setPoint( "RIGHT", "RIGHT", -4, -220 );\n',
             '\tself.attachment_text = createFontString( "Objective", 1.0 );' + HUD_TAG + '\n'
             '    // port: 20 below the top edge (240 above the middle) / 0.65 = 30.75; x -4 / 0.65\n'
             '    self.attachment_text setPoint( "RIGHT", "RIGHT", -6, -209.25 );\n')],
           [HUD_NOTE + 'Two lines at the right edge, anchored to its middle (the top of the screen is 240 above '
            'it): 12.5 and 20 below the top -> 19.25 and 30.75 (y -227.5 -> -220.75 and -220 -> -209.25), x -4 '
            '-> -6.',
            'The RSASS entry is removed: the original used it to hand out the Intervention, a weapon '
            'Plutonium added.',
            'Switching with a primary weapon that is not in the list is skipped (the original read an '
            'undefined list entry).',
            'Fix (the rifle was invisible at spawn until the player switched weapons): the swap at spawn '
            'is done one server frame after changed_kit, when the spawn loadout has finished, instead of '
            'inside it.',
            'Fix (the rifle became invisible when the combination was held during a '
            'weapon change, or again before the last swap had finished): the combination is ignored unless the '
            'player is alive, not mantling, holds the rifle, and 1.5 s have passed since the last swap and the '
            'last weapon change; after a swap the new rifle is raised with SwitchToWeaponImmediate.']),

    {'mod': 'rx_replace_with_snipers', 'group': 'replace_weapon_on_spawn', 'status': 'ported',
     'what': 'Replaces the class weapons with a random bolt-action sniper rifle (L118A or MSR, extended mags) and '
             'nothing else: no secondary, no grenades. For bots only by default.',
     'behaviour': 'For bots only by default.',
     'limits': ['Who gets the rifles is `level.rws_applies_to` in the source (0 bots, 1 players, 2 everyone); change '
                'it and rebuild.',
                'The Intervention is left out of the list (a Plutonium weapon).',
                BOTS + ' So with the default the port does nothing without Bot Warfare.'],
     'scripts': [{'name': 'rx_replace_with_snipers', 'src': 'replace_weapon_on_spawn/replace_with_snipers.gsc',
                  'edits': [('    level.rws_available_weapons[level.rws_available_weapons.size] = '
                             '"iw5_cheytac_mp_cheytacscope_xmags";\n', ''),
                            ('    level.rws_applies_to = 0; // 0 = bots only, 1 = players only, 2 = everyone\n',
                             '    level.rws_applies_to = 0; // 0 = bots only, 1 = players only, 2 = everyone\n'
                             '    // port: the class screen is skipped and the class locked only when the rifles replace\n'
                             '    // the players\' loadout too (1 or 2); with bots only, players pick a class as usual.\n'
                             '    level.rx_class_rules = (level.rws_applies_to != 0);\n')],
                  'class_rules_gate': True,
                  'notes': ['The Intervention (iw5_cheytac_mp), a weapon Plutonium added, is taken out of '
                            'the list.',
                            'The class screen skip (rx_autoclass) and the class lock (rx_lockclass) apply only '
                            'when level.rws_applies_to includes players (1 or 2). With the default 0 (bots only) '
                            'players pick and change their class as usual.']}]},

    {'mod': 'rx_auto_weapons_rewards', 'group': 'custom_killstreaks_rewards', 'status': 'needs replacefunc/cmdexec',
     'what': 'Gun game by total kills: random weapons are drawn for the match and a player gets the next one '
             'every 10 kills; the last tier (70 kills) is the AC-130 25 mm. Score limit 80 kills, 10 minutes.',
     'behaviour': 'Free-for-all or Team Deathmatch: right after each spawn your class weapons are taken and you '
                  'hold the match\'s weapon for your kill count (a rifle, SMG or LMG with reflex sight and '
                  'silencer, the same for everyone at the same count) plus a tactical insertion, nothing else. '
                  'At 10, 20, ... total kills the weapon is swapped; at 70 you hold the AC-130 25 mm gun. The '
                  'score limit is 80 kills and the time limit 10 minutes.',
     'dvars': [('rx_awr_any_class', '1', '1 gives the rewards with any spawn weapon; 0 only with '
                '`iw5_m4_mp_shotgun_thermal`, as in the original')],
     'limits': ['Kill-based modes only, as in the original.',
                'If `replacefunc` is refused (`codxe.log` says why), AC-130 kills do not count towards the next '
                'weapon.', BOTS,
                'The swap at a new tier only happens while the player holds the previous tier\'s weapon.'],
     'scripts': [{'name': 'rx_auto_weapons_rewards', 'src': 'custom_killstreaks_rewards/automatic_weapons_rewards.gsc',
                  'edits': [('WeaponIsValid(weapon)\n{\n',
                             'WeaponIsValid(weapon)\n{\n'
                             '\t// port: the original only acts for one spawn weapon, the class its servers force\n'
                             '\t// (iw5_m4_mp_shotgun_thermal). A console lobby has no such class, so by default any\n'
                             '\t// spawn weapon counts. Dvar rx_awr_any_class 0 brings the original check back.\n'
                             '\tif (GetDvar("rx_awr_any_class") != "0" && weapon != "none")\n\t{\n\t\treturn true;\n\t}\n\n')],
                  'notes': ['Fix (the match looked like plain Team Deathmatch): the '
                            'original only gives rewards to a player who spawns holding iw5_m4_mp_shotgun_thermal, '
                            'the class its servers force. By default the port accepts any spawn weapon (dvar '
                            'rx_awr_any_class, default 1; 0 is the original check).'],
                  'uses': USES_RF}]},
    {'mod': 'rx_launchers_rewards', 'group': 'custom_killstreaks_rewards', 'status': 'needs replacefunc/cmdexec',
     'what': 'Kill streak rewards for launcher classes: 5 kills M320, 10 RPG, 15 AC-130 40 mm, 25 AC-130 105 mm, '
             '35 the spawn weapon again; then the cycle restarts. Removes the spawn protection against streaks.',
     'behaviour': 'Spawn with a class that has a launcher (SMAW, RPG, M320, XM25 or Javelin) and get kills '
                  'without dying.',
     'limits': ['The rewards start when the spawn loadout holds a launcher in any slot, and the reward at 35 kills '
                'is that launcher. The original wanted a launcher in hand at spawn, which no MW3 class has.',
                'If `replacefunc` is refused (`codxe.log` says why), AC-130 kills do not count towards the streak.',
                BOTS],
     'scripts': [{'name': 'rx_launchers_rewards', 'src': 'custom_killstreaks_rewards/launchers_weapons_rewards.gsc',
                  'edits': [('\tspawn_weapon = self GetCurrentWeapon();\n\n\tif (WeaponIsValid(spawn_weapon))\n',
                             '\t// port: the original took the weapon in hand at spawn. On the Xbox a launcher is\n'
                             '\t// always the secondary weapon, so no class spawns holding one; the port looks for a\n'
                             '\t// launcher anywhere in the spawn loadout instead, and gives that one back at 35 kills.\n'
                             '\tspawn_weapon = self FindLoadoutLauncher();\n\n'
                             '\tif (IsDefined(spawn_weapon))\n'),
                            ('WeaponIsValid(weapon)\n{',
                             '// port: the first weapon of the loadout (primary or secondary) that is a launcher, or\n'
                             '// undefined. The weapon name may carry attachment or camo suffixes ("iw5_smaw_mp_...").\n'
                             'FindLoadoutLauncher()\n{\n'
                             '\tweapons = self GetWeaponsListPrimaries();\n\n'
                             '\tfor (i = 0; i < weapons.size; i++)\n\t{\n'
                             '\t\tif (WeaponIsValid(LauncherBaseName(weapons[i])))\n\t\t{\n'
                             '\t\t\treturn weapons[i];\n\t\t}\n\t}\n\n'
                             '\treturn undefined;\n}\n\n'
                             '// port: the launcher name a weapon name starts with ("iw5_smaw_mp_camo01" -> "iw5_smaw_mp"),\n'
                             '// or the name itself.\n'
                             'LauncherBaseName(weapon)\n{\n'
                             '\tnames = ["iw5_smaw_mp", "rpg_mp", "m320_mp", "xm25_mp", "javelin_mp"];\n\n'
                             '\tfor (i = 0; i < names.size; i++)\n\t{\n'
                             '\t\tif (weapon == names[i] || (weapon.size > names[i].size && GetSubStr(weapon, 0, names[i].size + 1) == names[i] + "_"))\n'
                             '\t\t{\n\t\t\treturn names[i];\n\t\t}\n\t}\n\n'
                             '\treturn weapon;\n}\n\n'
                             'WeaponIsValid(weapon)\n{')],
                  'notes': ['Deliberate Xbox adaptation: the rewards start when the spawn loadout holds a launcher '
                            '(primary or secondary, attachment suffixes allowed), not only when the weapon in hand '
                            'at spawn is one; on MW3 a launcher is always the secondary. The launcher found is the '
                            'reward at 35 kills, as the spawn weapon was in the original.'],
                  'uses': USES_RF}]},

    mode('all_or_nothing', 'All or Nothing: a USP .45 with no ammo and a throwing knife; Scavenger after the '
         'first kill (specialist streak). 20 kills to win.',
         'Every spawn: empty USP .45 with tactical knife, one throwing knife, fixed perks. The first kill gives '
         'Scavenger, so picking up bags gives bullets.', [], [], None,
         ['Score limits are set for Free-for-all and Team Deathmatch.', BOTS,
          'The `bots_play_*` dvars it sets are Bot Warfare\'s and do nothing without it.']),
    mode('chaos', 'Chaos: everyone has random weapons whose shots are explosive projectiles; high jump, fast '
         'movement, low gravity. Weapons and projectiles change with the leading score.',
         'Each shot fires a rocket, AC-130 shell or similar instead of a bullet; direct bullet hits and your own '
         'explosions do no damage.',
         [FALL, NOTIFY_RELOAD,
          ('self waittill( "weapon_fired" );\nMagicBullet(bulletType, self getTagOrigin("tag_eye"), self GetCursorPos(), self );',
           'self waittill( "weapon_fired" );\n'
           '// port: the projectile is fired one server frame later, from a thread of its own, so that nothing but\n'
           '// starting that thread happens inside the game\'s notify and no shot is missed\n'
           'self thread ChaosBullet(bulletType);'),
          ('GetCursorPos()\n{',
           '// port: see GiveChaosBullets()\nChaosBullet(bulletType)\n{\nself endon("disconnect");\nself endon("death");\n\n'
           'wait 0.05;\n\nMagicBullet(bulletType, self getTagOrigin("tag_eye"), self GetCursorPos(), self );\n}\n\n'
           'GetCursorPos()\n{'),
          ('        Print(self.pers["clientData"]);\n        Print(self.pers["clientData"].permissionLevel);\n',
                 '')],
         [FALL_NOTE, 'The explosive shot and the ammo refill run one server frame (0.05 s) after the game\'s '
          'weapon_fired / reload notify instead of inside it.', 'Two debug Print lines that read pers["clientData"] (set by a PC server tool, undefined '
          'here) are removed: reading a field of undefined stops the spawn thread.'], USES_RF,
         ['If `replacefunc` is refused (`codxe.log` says why), class and team menus stay available and explosive '
          'kills do not count towards streaks.', BOTS]),
    mode('gun_game', 'Gun Game with random weapons, attachments and camos drawn for each match; a kill gives '
         'the next weapon; the weapon list and the progress are shown on screen.',
         'Pick Free-for-all in the lobby (not the game\'s own Gun Game mode): everyone starts with weapon 1; '
         'each kill swaps to the next; the last kill ends the match. A progress text "WEAPON: n/48" shows the '
         'current weapon number.',
         [NOTIFY_KILL, NOTIFY_RELOAD, ('        level thread DebugOnPlayerSay();\n', ''),
          ('\tinfo_text = createFontString( "Objective", 0.65 );\n\tinfo_text setPoint( "CENTER", "TOP", 0, 7.5 );\n',
           '\tinfo_text = createFontString( "Objective", 1.0 );' + HUD_TAG + '\n'
           '\tinfo_text setPoint( "CENTER", "TOP", 0, 11.5 ); // port: y 7.5 / 0.65\n'),
          ('    InitWeaponVariables();\n',
           '    InitWeaponVariables();\n'
           '    ClampWeaponsAmount(); // port: never ask for more different weapons than the lists hold\n'),
          ('        findWeapon = true;\n\n        while (findWeapon)\n        {\n'
           '            newWeapon = GetRandomWeapon();\n',
           '        findWeapon = true;\n        tries = 0; // port\n\n        while (findWeapon)\n        {\n'
           '            newWeapon = GetRandomWeapon();\n'
           '            tries++;\n\n'
           '            // port: after 500 draws take a repeat. This loop has no wait: if it cannot end, init()\n'
           '            // never returns and the map load never finishes.\n'
           '            if (tries > 500)\n            {\n                findWeapon = false;\n'
           '                gunGameCurrentGameAcceptedWeapons = AddElementToArray(gunGameCurrentGameAcceptedWeapons, '
           'newWeapon);\n                continue;\n            }\n'),
          ('GetRandomWeapon()\n{',
           '// port: with the unique check "weapon" the draw in InitCurrentGameWeapons() can only end when the\n'
           '// configured lists hold at least level.gun_game_weapons_amount different weapons. The original asks\n'
           '// for 50 of the 50 in its lists; without the two Plutonium weapons they hold 48, and the draw never ended.\n'
           'ClampWeaponsAmount()\n{\n    if (level.gun_game_weapons_unique_check != "weapon")\n    {\n'
           '        return;\n    }\n\n'
           '    count = CountConfiguredWeapons("primary_weapons") + CountConfiguredWeapons("secondary_weapons");\n\n'
           '    if (level.gun_game_weapons_amount > count)\n    {\n        level.gun_game_weapons_amount = count;\n'
           '    }\n}\n\n'
           'CountConfiguredWeapons(typeKey)\n{\n    count = 0;\n\n'
           '    if (level.gun_game_available_weapons_config[typeKey][0] == "none")\n    {\n        return 0;\n    }\n\n'
           '    foreach (categoryKey in level.gun_game_available_weapons_config[typeKey])\n    {\n'
           '        count += level.gun_game_available_weapons[typeKey][categoryKey].size;\n    }\n\n'
           '    return count;\n}\n\n'
           'GetRandomWeapon()\n{')],
         [NOTIFY_NOTE, 'The debug helper that advanced a weapon on any chat line (level waittill "say", a Plutonium notify) '
          'is no longer started: there is no chat.',
          'Fix (the map load never finished): the original draws 50 different '
          'weapons in a loop without a wait, and its lists hold exactly 50; with the two Plutonium weapons removed they hold 48, '
          'so the loop never ended and init() never returned. The amount is now clamped to what the lists hold '
          '(48), and a draw gives up after 500 tries and takes a repeat.',
          HUD_NOTE + 'The progress line at the top centre: y 7.5 -> 11.5.'], USES_RF,
         ['Pick Free-for-all (or Team Deathmatch) in the lobby. Do not pick the game\'s own Gun Game mode: its '
          'script runs its own weapon ladder at the same time.',
          'If `replacefunc` is refused (`codxe.log` says why), class and team menus stay available.', BOTS]),
    mode('kamikaze', 'Kamikaze: every player carries the C4 detonator and explodes to kill others; '
         'high jump, fast movement. Kills make the blast larger and the wait between blasts shorter.',
         'Press the fire button near enemies: you explode, they die and you respawn. 75 kills to win, 15 minutes.',
         [FALL, ('        self waittill( "detonate" );\n',
                 '        self waittill( "detonate" );\n'
                 '        wait 0.05; // port: leave the button notify before the blast and its HUD updates run\n'),
          ('        self thread OnPlayerDetonate();\n',
           '        self thread OnPlayerDetonate();\n'
           '        self thread BotDetonate(); // port: a bot presses no button\n'),
          ('GetProPerkName(perkName)\n{', KAMIKAZE_BOT + 'GetProPerkName(perkName)\n{'),
          ('\tself.player_radius_text = createFontString( "Objective", 0.65 );\n'
           '\tself.player_radius_text setPoint( "CENTER", "TOP", 0, 18.75 );\n',
           '\tself.player_radius_text = createFontString( "Objective", 1.0 );' + HUD_TAG + '\n'
           '\tself.player_radius_text setPoint( "CENTER", "TOP", 0, 28.75 ); // port: y 18.75 / 0.65\n'),
          ('\tself.player_detonation_interval_text = createFontString( "Objective", 0.65 );\n'
           '\tself.player_detonation_interval_text setPoint( "CENTER", "TOP", 0, 7.5 );\n',
           '\tself.player_detonation_interval_text = createFontString( "Objective", 1.0 );' + HUD_TAG + '\n'
           '\tself.player_detonation_interval_text setPoint( "CENTER", "TOP", 0, 11.5 ); // port: y 7.5 / 0.65\n')],
         [FALL_NOTE, 'The blast runs one server frame (0.05 s) after the detonator press: the kills it makes '
          'update HUD values, and HUD work must not run inside a button notify.',
          'Added for bots: a bot never presses the detonator, so BotDetonate() sends the same "detonate" '
          'notify for a Bot Warfare bot (pers["isBot"], looked at after the spawn, not at connect) when a living '
          'enemy is inside nine tenths of its blast radius and the detonation is allowed, after a short random '
          'delay. Dvar rx_kamikaze_bots, default 1; 0 switches it off. The script calls nothing of Bot Warfare and '
          'loads without it.',
          HUD_NOTE + 'Two lines at the top centre: y 7.5 -> 11.5 (detonation interval) and 18.75 -> 28.75 '
          '(blast radius).'], USES_RF,
         ['If `replacefunc` is refused (`codxe.log` says why), class and team menus stay available.', BOTS,
          'Bot Warfare bots detonate when an enemy is in their blast radius; how well they close in depends on '
          'Bot Warfare\'s movement.']),
    mode('one_in_the_chamber', 'One in the Chamber: a random weapon type per match, one bullet, one hit kills; '
         'a kill gives a bullet. Weapon drops are blocked.',
         'The knife always works.',
         [NOTIFY_KILL,
          ('        self maps\\mp\\bots\\_bot_utility::botGiveLoadout(', '        //self maps\\mp\\bots\\_bot_utility::botGiveLoadout('),
          ('        player.pers["previous_score"] = 0;\n',
           '        player.pers["previous_score"] = 0;\n\n'
           '        if (!IsDefined(player.pers["previous_kills"])) // port: one bullet per kill, see OnPlayerKill\n'
           '        {\n            player.pers["previous_kills"] = 0;\n        }\n'),
          ('        self setweaponammoclip(level.one_in_the_chamber_weapon, self getweaponammoclip(level.one_in_the_chamber_weapon) + int((self.score - self.pers["previous_score"]) / 50));\n',
           '        // port: one bullet per kill in every game type. The original added (score gained) / 50 bullets: one\n'
           '        // for a 50-point Free-for-all kill, two for a 100-point Team Deathmatch kill. pers["kills"] is raised by\n'
           '        // the game for every enemy kill before it sends killed_enemy; two kills give two bullets.\n'
           '        self setweaponammoclip(level.one_in_the_chamber_weapon, self getweaponammoclip(level.one_in_the_chamber_weapon) + (self.pers["kills"] - self.pers["previous_kills"]));\n'
           '        self.pers["previous_kills"] = self.pers["kills"]; // port\n')],
         [NOTIFY_NOTE, 'The call into Bot Warfare\'s _bot_utility is commented out, as it is in the other game modes: a '
          'reference to a script the game does not have stops the map start.',
          'Bullets per kill: the original adds int((score gained since the last kill) / 50) bullets, '
          'which is one for a Free-for-all kill (50 points) but two for a Team Deathmatch kill (100 points). The '
          'port counts kills instead: pers["kills"], which the game raises for every enemy kill before it sends '
          '"killed_enemy" (_damage.gsc), against pers["previous_kills"]. Exactly one bullet per kill in every '
          'game type; two kills in one server frame give two bullets.'], USES_RF,
         ['Pick Free-for-all in the lobby, not the game\'s own One in the Chamber mode.',
          'If `replacefunc` is refused (`codxe.log` says why), class and team menus stay available.', BOTS]),

    {'mod': 'rx_mapvote', 'group': 'mapvote', 'status': 'needs replacefunc/cmdexec',
     'what': 'A map and mode vote on screen at the end of the match; the winner is announced and preset for the lobby.',
     'title': 'Map and mode vote',
     'controls': 'RT moves down, LT moves up, RB votes and X takes the vote back.',
     'behaviour': 'After the final killcam the screen blurs and a list of maps (left) and modes (right) with '
                  'vote counts and a 30 s timer appears. After the vote "Next map: <name>" is shown and the match ends to the lobby. '
                  'To see the menu without playing a match: set the dvar mapvote_debug 1 before the map '
                  'starts; the vote opens 3 s into the match.',
     'limits': ['A script cannot load a map on the console. The port shows "Next map: <name>", presets the voted '
                'map and mode for the lobby and lets the match end; the host starts the next match from the lobby.',
                'The default map list is the 16 maps on the disc. Add DLC or custom maps with `mapvote_maps`.'],
     # 'kept': rx_mapvote.gsc in the source folder has later hand edits (button polling, HUD groups) that are not
     # in the edit list below, so port.py leaves the file alone.
     'scripts': [{'name': 'rx_mapvote', 'src': 'mapvote/mapvote.gsc', 'uses': 'replacefunc', 'kept': True,
                  'edits': [('re', r'SetDvarIfNotInitialized\("mapvote_maps", "[^"]*"\);',
                             'SetDvarIfNotInitialized("mapvote_maps", "' + MAPS16 + '");'),
                            ('"Team Deathmatch,TDM_default:Domination,DOM_default"',
                             '"Team Deathmatch,war:Domination,dom"'),
                            ('"mapvote_default_rotation_maps", "mp_dome:mp_nuked:mp_rust"',
                             '"mapvote_default_rotation_maps", "mp_dome:mp_hardhat:mp_seatown"'),
                            ('"mapvote_default_rotation_modes", "TDM_default"',
                             '"mapvote_default_rotation_modes", "war"'),
                            ('        input = self waittill_any_return("mapvote_down", "mapvote_up", "mapvote_select", '
                             '"mapvote_unselect");\n',
                             '        input = self waittill_any_return("mapvote_down", "mapvote_up", "mapvote_select", '
                             '"mapvote_unselect");\n\n'
                             '        wait 0.05; // port: leave the button notify before any HUD element is changed\n'),
                            ('    level thread CreateVoteMenu();\n',
                             '    CreateVoteMenu(); // port: was a thread; the inputs start once the menu is complete\n'),
                            ('            hudLastPosY += spacing;\n',
                             '            hudLastPosY += spacing;\n\n'
                             '            wait 0.05; // port: one row per server frame instead of the whole menu at once\n'),
                            ('        cmdexec("load_dsr " + modeDsr);',
                             '    // port: the console game has no DSR files. The mode value is a game type '
                             '(war, dom, ...).\n    SetDvar("g_gametype", modeDsr);\n'
                             '    SetDvar("ui_gametype", modeDsr);'),
                            ('\tcmdexec("map " + mapName);\n',
                             '\t// port: was the console command "map <name>" (through cmdexec). On the console it does nothing in a\n'
                             '\t// private match and no script function loads a map. The voted map is put where the lobby\n'
                             '\t// keeps its map; the match then ends as usual and the host starts the next one there.\n'
                             '\tSetDvar("ui_mapname", mapName);\n'
                             '\tIPrintLnBold("Next map: ^5" + mapName);\n\n'
                             '\tif (GetDvarInt("mapvote_debug"))\n\t{\n'
                             '\t\t// the debug vote runs in the middle of a match: end it, as the host\'s End Game does\n'
                             '\t\twait 2;\n\t\tlevel thread maps\\mp\\gametypes\\_gamelogic::forceend();\n\t}\n'),
                            ('re', r'\[\{\+toggleads_throw\}\] OR \[\{\+speed_throw\}\] ', '[{+speed_throw}] '),
                            ('    DoRotation(modeDsr, mapName);\n',
                             '    level.mapvote_done = true; // port: see OnKillcamEnd()\n'
                             '    DoRotation(modeDsr, mapName);\n'),
                            ('OnKillcamEnd()\n{\n',
                             'OnKillcamEnd()\n{\n'
                             '    // port: once a vote has run in this match (the debug vote, which then ends the match), the end\n'
                             '    // of the match goes on as in the stock waittillFinalKillcamDone(), without a second vote.\n'
                             '    if (IsDefined(level.mapvote_done))\n    {\n'
                             '        if (!IsDefined(level.finalkillcam_winner))\n        {\n            return false;\n        }\n\n'
                             '        level waittill("final_killcam_done");\n        return true;\n    }\n\n')],
                  'notes': ['The vote menu is built one row per server frame instead of all at once '
                            '(up to 12 rows for every player plus the vote counts, each a text sent to every '
                            'client), and the vote inputs and the timer start when the menu is complete.',
                            'A vote input is handled one server frame (0.05 s) after the button: HUD work must '
                            'not run inside a button notify. A second press in that frame is '
                            'dropped.',
                            'The default map list is the 16 disc maps (Plutonium\'s extra maps removed).',
                            'Modes are game types (war, dom) instead of DSR names; load_dsr is replaced by '
                            'setting g_gametype and ui_gametype.',
                            'The help line names only the controller buttons: the original also named the PC '
                            'bind +toggleads_throw, which has no Xbox binding and showed as "Unbound".',
                            'After a vote has run in a match (the debug vote ends the match itself), the end of the '
                            'match does not start a second vote at the final killcam.']}]},
]

MENU_CONTROLS = ['Open or close: hold aim (LT) and melee (right stick click) together for half a second.',
                 'Move: d-pad up (previous row) and d-pad left (next row). D-pad down is left to Bot Warfare\'s menu.',
                 'Choose: X. Back: B; on the first page it closes the menu.',
                 'A command that needs a player shows the player list next ("Me" first); one that needs a value '
                 'shows a fixed list.',
                 'The buttons keep their normal effect while the menu is open: the knife swings once on opening, '
                 'd-pad left switches to an underbarrel attachment, X reloads and B crouches.']
MENU_ACCESS = ('The host sees every entry. A player the host gave access (entry "Menu access") sees all entries '
               'that are not host only. Everyone else sees Help, Rules and Suicide while `rxm_public` is 1.')
MENU_DVARS = [('rxm_enable', '1', '0 switches the menu off'),
              ('rxm_public', '1', '1 shows Help, Rules and Suicide to players without access; 0 shows them nothing'),
              ('rxm_hold', '0.5', 'seconds aim and melee are held to open or close'),
              ('rxm_kick', '0', '1 adds the host-only entry "Kick"'),
              ('rxm_debug', '0', '1 logs the menu\'s input to `scriptdata/rx_menu.log` in the mod folder')]
MENU_NOTES = ['Trigger reworked: the original runs commands typed into the text chat, which the Xbox 360 game '
              'does not have. The same actions are entries of an on-screen menu written for the port.',
              'Permission levels (set by typing names) are replaced by: host, players the host gave access, '
              'everyone else.',
              'Messages go to a status line under the menu (the message feed when the menu is closed) instead of the chat. Help, Rules and Show dvars open a text page in place of the list; B closes it.',
              'Dvar commands: nothing can be typed, so "Dvar" offers a fixed list (gravity, speed, jump height, '
              'third person) and "Show dvars" prints those four. setclientdvar is left out.',
              'Kick is host only and off unless the dvar rxm_kick is 1.',
              'Left out of chat_commands.gsc: command aliases, the !commands and !help <command> texts and the '
              'per-port command lists (dedicated servers).']
MENU_LIMITS = ['The three `rx_menu` mods share one menu script: load only one of them.',
               'Split Screen: not tried on a console yet.']
MENU_CORE_SRCS = [
    ('chat_commands/chat_commands.gsc', 'the command system, reworked into the menu'),
    ('chat_commands/chat_command_text_help.gsc', 'Help'),
    ('chat_commands/chat_command_text_rules.gsc', 'Rules'),
    ('chat_commands/chat_command_suicide.gsc', 'Suicide'),
    ('chat_commands/chat_command_balance_teams.gsc', 'Balance teams'),
    ('chat_commands/chat_command_change_team.gsc', 'Change team'),
    ('chat_commands/chat_command_freeze.gsc', 'Freeze'),
    ('chat_commands/chat_command_kill.gsc', 'Kill'),
    ('chat_commands/chat_command_kick.gsc', 'Kick: host only, off unless the dvar rxm_kick is 1 (cheat-like)'),
    ('chat_commands/chat_command_dvars.gsc', 'Dvar (fixed list), Show dvars; setclientdvar left out'),
    ('chat_commands/chat_command_permissions.gsc', 'Menu access (a per-player toggle by the host)'),
]
MENU_CORE = {'name': 'rx_menu', 'hand': True, 'srcs': MENU_CORE_SRCS, 'notes': MENU_NOTES}

MODS += [
    {'mod': 'rx_menu', 'group': 'chat_commands', 'status': 'reworked trigger',
     'title': 'The chat commands as an on-screen menu',
     'what': 'The chat commands as an on-screen menu: Help, Rules, Suicide, Balance teams, Change team, Freeze, '
             'Kill, Dvar, Show dvars, Menu access, and Kick when `rxm_kick` is 1. ' + MENU_ACCESS,
     'controls': MENU_CONTROLS, 'dvars': MENU_DVARS,
     'behaviour': 'As host, hold aim + melee: a list titled "Menu" appears at the left with one yellow line. '
                  'D-pad left to "Kill", X: the player list; X on another player: he dies. B twice closes the '
                  'menu. A second player sees only Help, Rules and Suicide until the host picks "Menu access" '
                  'for him.',
     'limits': MENU_LIMITS, 'scripts': [MENU_CORE]},
    {'mod': 'rx_menu_cheats', 'group': 'chat_commands', 'status': 'reworked trigger', 'cheat': True,
     'title': 'The menu with the cheat-like commands',
     'what': 'The same menu as `rx_menu` plus the cheat-like commands, for the host only: God mode, Invisible, '
             'No recoil, Unlimited ammo, Wallhack, Unfair aimbot, Teleport to, Bring here, Give weapon, Give '
             'killstreak, Give camo. ' + MENU_ACCESS,
     'controls': MENU_CONTROLS, 'dvars': MENU_DVARS,
     'behaviour': 'The eleven entries come after the others and are shown to the host only. The first '
                  'six are toggles for the chosen player ("... status changed to ON") and stay on across '
                  'spawns. God mode: health 99999 and no fall damage. Invisible: other players do not see the '
                  'model. No recoil: the weapon does not kick. Unlimited ammo: the clip never empties, grenades '
                  'come back. Wallhack: enemies show through walls (the thermal friend-or-foe overlay). Unfair '
                  'aimbot: while aiming, the view snaps to the nearest enemy\'s head and a shot kills him. '
                  'Teleport to / Bring here move you to the player or the player to you. The three Give entries '
                  'show a list after the player.',
     'limits': MENU_LIMITS,
     'scripts': [MENU_CORE, {'name': 'rx_menu_cheats', 'hand': True, 'notes': [
         'The cheat-like commands are host only (the original used permission levels 2 to 4).',
         'Teleport took two typed names: it is "Teleport to" and "Bring here". Give weapon, killstreak and '
         'camo took typed names: they offer fixed lists.',
         'No recoil: turning it off works; in the original it stayed on until the next spawn. Unlimited ammo: '
         'the loop ends on death and disconnect.'], 'srcs': [
         ('chat_commands/chat_command_god_mode.gsc', 'God mode (cheat-like)'),
         ('chat_commands/chat_command_invisible.gsc', 'Invisible (cheat-like)'),
         ('chat_commands/chat_command_norecoil.gsc', 'No recoil (cheat-like)'),
         ('chat_commands/chat_command_unlimited_ammo.gsc', 'Unlimited ammo (cheat-like)'),
         ('chat_commands/chat_command_wallhack.gsc', 'Wallhack (cheat-like)'),
         ('chat_commands/chat_command_unfair_aimbot.gsc', 'Unfair aimbot (cheat-like)'),
         ('chat_commands/chat_command_teleport.gsc', 'Teleport to, Bring here (cheat-like)'),
         ('chat_commands/chat_command_give.gsc', 'Give weapon, Give killstreak, Give camo (cheat-like)')]}]},
    {'mod': 'rx_menu_mapmode', 'group': 'chat_commands', 'status': 'reworked trigger',
     'title': 'The menu with the map and mode commands',
     'what': 'The same menu as `rx_menu` plus the map and mode commands, for the host only: Restart map, Mode now, '
             'Mode for next map, Map: end match. ' + MENU_ACCESS,
     'controls': MENU_CONTROLS, 'dvars': MENU_DVARS,
     'behaviour': 'The four entries come after the others. "Restart map": "Restarting the map" '
                  'in the screen centre, then the same map starts fresh (scores 0, countdown). "Mode now": pick '
                  'a game type; the map restarts, in that mode if the game takes the changed g_gametype. "Mode '
                  'for next map": only sets the mode dvars; the status line says so. "Map: end match": pick a '
                  'map; "Match ended by the host. Next map: <name>" is shown, the match ends as with End Game '
                  'and the party is back in the lobby, where the host starts the next match.',
     'limits': MENU_LIMITS + ['A script cannot load a map on the console. "Map: end match" ends the match and '
                              'presets the map for the lobby; the host starts the next match from there.',
                              '"Mode now" switching the mode at once: not tried on a console yet. If the restart '
                              'keeps the old mode, the new one applies to the next match.',
                              '`gtnw` is not in the mode list.'],
     'scripts': [MENU_CORE, {'name': 'rx_menu_mapmode', 'hand': True, 'notes': [
         'No console commands any more: the original\'s cmdexec("map ..."), cmdexec("load_dsr ...") and '
         'cmdexec("map_restart") are replaced by the game\'s own script functions map_restart() and the stock '
         'end of a match (forceEnd), and by setting g_gametype, ui_gametype and ui_mapname. The mod no longer '
         'needs replacefunc/cmdexec.',
         '!mapmode <map> <dsr> is "Mode for next map" followed by "Map: end match".'], 'srcs': [
         ('chat_commands/chat_command_map_mode.gsc', 'Restart map, Mode now, Mode for next map, Map: end match '
          '(a map cannot be loaded from a script)')]}]},
]

# Ports that replace the class or the weapons a class gives: the class choice means nothing there, so the port
# picks the first default class for the player. Dvar rx_autoclass.
AUTOCLASS = ['rx_all_or_nothing', 'rx_gun_game', 'rx_one_in_the_chamber', 'rx_chaos', 'rx_kamikaze',
             'rx_replace_with_snipers', 'rx_auto_weapons_rewards']
AUTOCLASS_NOTE = ('Added for the console: the choose-class screen is skipped. Once a player has a '
                  'team, the port sends the first default class for him, as the menu would (dvar rx_autoclass, '
                  'default 1; 0 leaves the class screen); the same after a team change. A class chosen later in the '
                  'pause menu (Change Class) is not taken: the port refuses the pick and shows "Class '
                  'changes are off in this mode" (dvar rx_lockclass, default 1; 0 allows class changes; read at '
                  'map start). The pick is refused in front of the game\'s class choice (level._id_2AD8), so it '
                  'is not given in the spawn grace period or the pre-match period either: the lock holds from the '
                  'moment the player has a class until he changes team. The port closes no menu; the pause menu is '
                  'untouched. The code is main() and the AutoClass and LockClass '
                  'functions at the end of the file.')
AUTOCLASS_DVAR = [('rx_autoclass', '1', '1 picks the first default class for every player and skips the class '
                   'screen; 0 leaves the class screen'),
                  ('rx_lockclass', '1', '1 refuses a later Change Class ("Class changes are off in this mode"); 0 '
                   'allows it. Read at map start')]
AUTOCLASS_CODE = '''// port: this mod replaces what a class gives, so the choose-class screen is skipped: as soon as a player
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
        level.rx_classchoice_prev = maps\\mp\\gametypes\\_menus::_id_2AEA;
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
}'''

# Opt-in for a mod whose replacement may not reach the players: level.rx_class_rules (set by the mod's init())
# false switches the auto pick and the lock off for that map. port.py applies these to AUTOCLASS_CODE.
AUTOCLASS_GATE = [
    ('    level.rx_lockclass_on = GetDvarInt("rx_lockclass");\n',
     '    level.rx_lockclass_on = GetDvarInt("rx_lockclass");\n'
     '    // false switches the auto pick and the lock off for this map; the mod\'s init() sets it\n'
     '    level.rx_class_rules = true;\n'),
    ('    if (level.rx_lockclass_on && IsDefined(self.pers["class"]) && self.pers["class"] != "")',
     '    if (level.rx_lockclass_on && level.rx_class_rules && IsDefined(self.pers["class"]) && self.pers["class"] != "")'),
    ('        if (!isClassMenu || !GetDvarInt("rx_lockclass"))',
     '        if (!isClassMenu || !GetDvarInt("rx_lockclass") || !level.rx_class_rules)'),
    ('        if (!GetDvarInt("rx_autoclass"))', '        if (!GetDvarInt("rx_autoclass") || !level.rx_class_rules)'),
]

# Sources that are not ported, with the reason.
LEFT_OUT = [
    ('small_scripts/get_player_guid.gsc', 'Its whole purpose is to print each player\'s GUID to the PC console. '
     'The console has no such output, and the ports do not show or store player IDs.'),
    ('small_scripts/manage_bots_fill.gsc', 'Sets Bot Warfare\'s bots_manage_fill dvar by the dedicated server\'s '
     'port (net_port) and includes Bot Warfare\'s _bot_utility. The console has no dedicated servers and no '
     'net_port, so there is nothing to set.'),
    ('replace_weapon_on_spawn/replace_rsass_with_intervention.gsc', 'Gives the Intervention (iw5_cheytac_mp), '
     'a weapon Plutonium added. The console game does not have it.'),
]
