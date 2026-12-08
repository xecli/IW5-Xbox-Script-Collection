// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of chat_commands/chat_commands.gsc and ten of its commands
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the commands goes to Resxt. Script file scripts/rx_menu of the mods rx_menu, rx_menu_cheats
// and rx_menu_mapmode.
//
// Changes in the port:
// - Trigger reworked. The original runs commands typed into the text chat (!kill name, ...). The Xbox 360
//   game has no text chat, so the same actions are entries of a small on-screen menu, written for the port.
//   The command bodies are the author's; the menu (the Rxm functions) is the port's.
// - Permission levels (set by typing names) are replaced: the host sees every entry; a player the host gave
//   access with "Menu access" sees all but the host-only ones; everyone else sees the public entries (Help,
//   Rules, Suicide) while the dvar rxm_public is 1.
// - Layout and input: one panel at the top left; a ">" marker element moves to
//   the chosen row, so moving inside a page sends no text at all; the list turns pages of 9 rows, and a
//   row's text is only sent when it differs from what the row shows; the buttons only leave a note and
//   everything that touches the HUD runs from the script's own tick. The dvar rxm_debug 1 writes each key
//   and the number of texts sent to scriptdata/rx_menu.log in the mod folder (no player names).
// - Messages go to a status line under the menu (or the message feed when the menu is closed) instead of
//   the chat (tell). Help, Rules and Show dvars open a text page in place of the list; B closes it.
// - Dvar commands: nothing can be typed, so "Dvar" offers a fixed list and "Show dvars" prints those four.
//   setclientdvar is left out.
// - Kick is host only and off unless the dvar rxm_kick is 1 (cheat-like features are off by default).
// - Left out: command aliases, !commands, !help <command>, per-port command lists (dedicated servers).
// - Stock names gsc-tool does not know, written as their numbers: balanceTeams = _id_275A.
// - Buttons apart from Bot Warfare: the next row is d-pad left (+actionslot 3), not d-pad
//   down (+actionslot 2). Bot Warfare's host menu opens, goes back and closes on d-pad down, so one press
//   moved both menus. Bot Warfare's menu uses d-pad down, LT, RT and A; this menu now moves, chooses and goes
//   back with d-pad up, d-pad left, X and B only.
//
// Controls
//   open or close : hold aim (LT) and melee (right stick click) together for half a second
//   move          : d-pad up (previous row) and d-pad left (next row); d-pad down is Bot Warfare's
//   choose        : reload/use (X)
//   back          : crouch (B); at the first page it closes the menu
// A command that needs a player shows the player list next ("Me" first); one that needs a value shows the
// value list next.
//
// Dvars: rxm_enable (1), rxm_public (1), rxm_hold (0.5, seconds the combination is held), rxm_kick (0), rxm_debug (0).
//
// Original files in this script:
//   chat_commands.gsc                  the command system (reworked into the menu)
//   chat_command_text_help.gsc         Help
//   chat_command_text_rules.gsc        Rules
//   chat_command_suicide.gsc           Suicide
//   chat_command_balance_teams.gsc     Balance teams
//   chat_command_change_team.gsc       Change team
//   chat_command_freeze.gsc            Freeze
//   chat_command_kill.gsc              Kill
//   chat_command_kick.gsc              Kick (dvar rxm_kick)
//   chat_command_dvars.gsc             Dvar, Show dvars
//   chat_command_permissions.gsc       Menu access
// Other script files of the mod add entries through level.rxm_ext (rx_menu_cheats, rx_menu_mapmode).

#include maps\mp\gametypes\_hud_util;

main()
{
    setdvarifuninitialized( "rxm_enable", 1 );
    setdvarifuninitialized( "rxm_public", 1 );
    setdvarifuninitialized( "rxm_hold", "0.5" );
    setdvarifuninitialized( "rxm_kick", 0 );
    setdvarifuninitialized( "rxm_debug", 0 );
}

init()
{
    if ( !getdvarint( "rxm_enable" ) )
        return;

    level.rxm_lines = 9;
    level.rxm_rules = [];
    level.rxm_rules[0] = "Do not camp";
    level.rxm_rules[1] = "Do not spawnkill";
    level.rxm_rules[2] = "Do not disrespect other players";

    level.rxm_core = [];
    // title, function, access (0 public, 1 host and players with access, 2 host only), needs a player, values
    RxmAdd( "Help", ::CmdHelp, 0, false );
    RxmAdd( "Rules", ::CmdRules, 0, false );
    RxmAdd( "Suicide", ::CmdSuicide, 0, false );
    RxmAdd( "Balance teams", ::CmdBalanceTeams, 1, false );
    RxmAdd( "Change team", ::CmdChangeTeam, 1, true );
    RxmAdd( "Freeze", ::CmdFreeze, 1, true );
    RxmAdd( "Kill", ::CmdKill, 1, true );
    RxmAdd( "Dvar", ::CmdSetDvar, 1, false, DvarValues() );
    RxmAdd( "Show dvars", ::CmdShowDvars, 1, false );
    RxmAdd( "Menu access", ::CmdMenuAccess, 2, true );

    if ( getdvarint( "rxm_kick" ) )
        RxmAdd( "Kick", ::CmdKick, 2, true );

    level thread RxmOnConnect();
}

RxmAdd( title, func, access, needsPlayer, values )
{
    item = [];
    item["title"] = title;
    item["func"] = func;
    item["access"] = access;
    item["player"] = needsPlayer;
    item["values"] = values;
    level.rxm_core[level.rxm_core.size] = item;
}

RxmValue( label, value )
{
    entry = [];
    entry[0] = label;
    entry[1] = value;
    return entry;
}

// The original took any dvar name and value as typed text. Without a keyboard this is a fixed list;
// the value is "<dvar> <value>".
DvarValues()
{
    v = [];
    v[v.size] = RxmValue( "Gravity: normal (800)", "g_gravity 800" );
    v[v.size] = RxmValue( "Gravity: low (300)", "g_gravity 300" );
    v[v.size] = RxmValue( "Speed: normal (190)", "g_speed 190" );
    v[v.size] = RxmValue( "Speed: fast (300)", "g_speed 300" );
    v[v.size] = RxmValue( "Jump: normal (39)", "jump_height 39" );
    v[v.size] = RxmValue( "Jump: high (150)", "jump_height 150" );
    v[v.size] = RxmValue( "Third person: on", "camera_thirdPerson 1" );
    v[v.size] = RxmValue( "Third person: off", "camera_thirdPerson 0" );
    return v;
}

/* Players and input */

RxmOnConnect()
{
    for (;;)
    {
        level waittill( "connected", player );
        player thread RxmPlayer();
    }
}

RxmPlayer()
{
    self endon( "disconnect" );

    self.rxm_open = false;
    self.rxm_key = undefined;
    self thread RxmKey( "+actionslot 1", "up" );
    self thread RxmKey( "+actionslot 3", "down" ); // d-pad left: d-pad down opens Bot Warfare's menu
    self thread RxmKey( "+usereload", "ok" );
    self thread RxmKey( "+stance", "back" );
    held = 0;
    fired = false;

    // The buttons only leave a note in rxm_key (see RxmKey). Everything that touches the HUD runs here,
    // from the script's own 0.05 s tick, never from inside a button notify.
    for (;;)
    {
        wait 0.05;

        // aim and melee held together for rxm_hold seconds: open or close, once per hold
        if ( self adsbuttonpressed() && self meleebuttonpressed() )
        {
            held += 0.05;

            if ( !fired && held >= getdvarfloat( "rxm_hold" ) )
            {
                fired = true;
                self.rxm_key = undefined;
                RxmLog( "toggle" );

                if ( self.rxm_open )
                    self RxmClose();
                else
                    self RxmOpen();
            }

            continue;
        }

        held = 0;
        fired = false;

        if ( !isdefined( self.rxm_key ) )
            continue;

        key = self.rxm_key;
        self.rxm_key = undefined;

        if ( !self.rxm_open )
            continue;

        if ( self.rxm_state == "text" && key != "back" )
            continue;

        RxmLog( key );

        if ( key == "up" )
        {
            self.rxm_sel--;

            if ( self.rxm_sel < 0 )
                self.rxm_sel = self.rxm_labels.size - 1;

            self RxmDraw( false );
        }
        else if ( key == "down" )
        {
            self.rxm_sel++;

            if ( self.rxm_sel >= self.rxm_labels.size )
                self.rxm_sel = 0;

            self RxmDraw( false );
        }
        else if ( key == "ok" )
            self RxmChoose();
        else if ( key == "back" )
            self RxmBack();
    }
}

RxmKey( command, key )
{
    self endon( "disconnect" );

    name = "rxm_" + key;
    self notifyonplayercommand( name, command );

    // The game sends this notify while it runs the player's commands (client think). Inside it this thread
    // only stores the key: no function call, no text, not even building the notify name again.
    for (;;)
    {
        self waittill( name );
        self.rxm_key = key;
    }
}

// Debug aid: with the dvar rxm_debug 1 each line goes to scriptdata/rx_menu.log in the mod folder (CodXe's
// openfile). The file is opened and closed per line so that the last line survives a freeze.
RxmLog( text )
{
    if ( !getdvarint( "rxm_debug" ) )
        return;

    file = openfile( "scriptdata/rx_menu.log", "append" );

    if ( !isdefined( file ) || !file )
        return;

    fprintln( file, gettime() + " " + text );
    closefile( file );
}

RxmAccess()
{
    if ( self ishost() )
        return 2;

    if ( isdefined( self.pers["rxm_access"] ) && self.pers["rxm_access"] )
        return 1;

    if ( getdvarint( "rxm_public" ) )
        return 0;

    return -1;
}

/* Pages */

RxmOpen()
{
    access = self RxmAccess();
    self.rxm_items = [];

    foreach ( item in level.rxm_core )
    {
        if ( item["access"] <= access )
            self.rxm_items[self.rxm_items.size] = item;
    }

    if ( isdefined( level.rxm_ext ) )
    {
        foreach ( item in level.rxm_ext )
        {
            if ( item["access"] <= access )
                self.rxm_items[self.rxm_items.size] = item;
        }
    }

    if ( self.rxm_items.size == 0 )
    {
        self RxmSay( "^1The menu is for the host" );
        return;
    }

    self.rxm_hud = [];
    self.rxm_row = [];
    self.rxm_help_text = undefined;
    self.rxm_status_text = undefined;
    self.rxm_hud_title = self RxmText( 1.5, 30, 80 );
    self.rxm_hud_title.color = ( 0.4, 0.7, 1 );

    for ( i = 0; i < level.rxm_lines; i++ )
        self.rxm_hud[i] = self RxmText( 1.3, 42, 98 + i * 14 );

    // the marker of the chosen row: its text is set once, afterwards it only moves
    self.rxm_hud_mark = self RxmText( 1.3, 30, 98 );
    self.rxm_hud_mark.color = ( 1, 0.8, 0.2 );
    self.rxm_hud_mark settext( ">" );
    self.rxm_hud_help = self RxmText( 1.1, 30, 228 );
    self.rxm_hud_status = self RxmText( 1.2, 30, 242 );
    self.rxm_open = true;
    self RxmShowMain();
}

RxmText( scale, x, y )
{
    text = self createfontstring( "default", scale );
    text setpoint( "TOPLEFT", "TOPLEFT", x, y );
    text.hidewheninmenu = true;
    text.foreground = true;
    return text;
}

RxmClose()
{
    self.rxm_open = false;

    if ( isdefined( self.rxm_hud_title ) )
        self.rxm_hud_title destroy();

    if ( isdefined( self.rxm_hud_mark ) )
        self.rxm_hud_mark destroy();

    if ( isdefined( self.rxm_hud_help ) )
        self.rxm_hud_help destroy();

    if ( isdefined( self.rxm_hud_status ) )
        self.rxm_hud_status destroy();

    if ( isdefined( self.rxm_hud ) )
    {
        foreach ( text in self.rxm_hud )
            text destroy();
    }

    self.rxm_hud = undefined;
    self.rxm_hud_title = undefined;
    self.rxm_hud_mark = undefined;
    self.rxm_hud_help = undefined;
    self.rxm_hud_status = undefined;
}

// A page of plain text in place of the list (Help, Rules, Show dvars); B goes back to the list.
RxmShowText( title, lines )
{
    self.rxm_state = "text";
    self.rxm_labels = lines;
    self.rxm_sel = -1;
    self.rxm_hud_title settext( title );
    self RxmDraw( true );
}

RxmShowMain()
{
    self.rxm_state = "main";
    self.rxm_labels = [];

    foreach ( item in self.rxm_items )
        self.rxm_labels[self.rxm_labels.size] = item["title"];

    self.rxm_sel = 0;

    if ( isdefined( self.rxm_main_sel ) && self.rxm_main_sel < self.rxm_labels.size )
        self.rxm_sel = self.rxm_main_sel;

    self.rxm_hud_title settext( "Menu" );
    self RxmDraw( true );
}

RxmShowPlayers()
{
    self.rxm_state = "player";
    self.rxm_targets = [];
    self.rxm_targets[0] = self;
    self.rxm_labels = [];
    self.rxm_labels[0] = "Me";

    foreach ( player in level.players )
    {
        if ( player == self )
            continue;

        self.rxm_targets[self.rxm_targets.size] = player;
        self.rxm_labels[self.rxm_labels.size] = player.name;
    }

    self.rxm_sel = 0;
    self.rxm_hud_title settext( self.rxm_item["title"] + ": player" );
    self RxmDraw( true );
}

RxmShowValues()
{
    self.rxm_state = "value";
    self.rxm_labels = [];

    foreach ( entry in self.rxm_item["values"] )
        self.rxm_labels[self.rxm_labels.size] = entry[0];

    self.rxm_sel = 0;
    self.rxm_hud_title settext( self.rxm_item["title"] );
    self RxmDraw( true );
}

// The list is shown in pages of level.rxm_lines rows. Moving inside a page sends no text: only the marker
// moves. A row's text is sent only when it differs from what the row shows, so a page turn sends at most
// level.rxm_lines texts, all of them texts the menu has shown before (titles, names, list values).
RxmDraw( all )
{
    top = 0;

    if ( self.rxm_sel > 0 )
        top = int( self.rxm_sel / level.rxm_lines ) * level.rxm_lines;

    sent = 0;

    for ( i = 0; i < level.rxm_lines; i++ )
    {
        text = "";

        if ( top + i < self.rxm_labels.size )
            text = self.rxm_labels[top + i];

        if ( !isdefined( self.rxm_row[i] ) || self.rxm_row[i] != text )
        {
            self.rxm_row[i] = text;
            self.rxm_hud[i] settext( text );
            sent++;
        }
    }

    if ( all )
    {
        // the footer sits under the last row in use, the status line under the footer
        rows = self.rxm_labels.size;

        if ( rows > level.rxm_lines )
            rows = level.rxm_lines;

        if ( self.rxm_hud_help.y != 102 + rows * 14 )
        {
            self.rxm_hud_help.y = 102 + rows * 14;
            self.rxm_hud_status.y = 116 + rows * 14;
        }

        help = "[{+actionslot 1}] [{+actionslot 3}] move   [{+usereload}] choose   [{+stance}] back";

        if ( self.rxm_state == "text" )
            help = "[{+stance}] back";

        if ( !isdefined( self.rxm_help_text ) || self.rxm_help_text != help )
        {
            self.rxm_help_text = help;
            self.rxm_hud_help settext( help );
            sent++;
        }

        if ( isdefined( self.rxm_status_text ) && self.rxm_status_text != "" )
        {
            self.rxm_status_text = "";
            self.rxm_hud_status settext( "" );
            sent++;
        }
    }

    if ( self.rxm_sel < 0 )
        self.rxm_hud_mark.alpha = 0;
    else
    {
        self.rxm_hud_mark.alpha = 1;
        self.rxm_hud_mark.y = 98 + ( self.rxm_sel - top ) * 14;
    }

    RxmLog( "draw sel " + self.rxm_sel + " top " + top + " texts " + sent );
}

RxmChoose()
{
    if ( self.rxm_state == "main" )
    {
        self.rxm_main_sel = self.rxm_sel;
        self.rxm_item = self.rxm_items[self.rxm_sel];
        self.rxm_target = undefined;

        if ( self.rxm_item["player"] )
            self RxmShowPlayers();
        else if ( isdefined( self.rxm_item["values"] ) )
            self RxmShowValues();
        else
            self RxmRun( undefined );
    }
    else if ( self.rxm_state == "player" )
    {
        self.rxm_target = self.rxm_targets[self.rxm_sel];

        if ( !isdefined( self.rxm_target ) )
        {
            self RxmSay( "^1That player has left" );
            self RxmShowPlayers();
        }
        else if ( isdefined( self.rxm_item["values"] ) )
            self RxmShowValues();
        else
            self RxmRun( undefined );
    }
    else
        self RxmRun( self.rxm_item["values"][self.rxm_sel][1] );
}

RxmBack()
{
    if ( self.rxm_state == "value" && self.rxm_item["player"] )
        self RxmShowPlayers();
    else if ( self.rxm_state == "main" )
        self RxmClose();
    else
        self RxmShowMain();
}

// The command runs with self = the player using the menu; the menu stays on its page.
RxmRun( value )
{
    target = self.rxm_target;

    if ( self.rxm_item["player"] && !isdefined( target ) )
    {
        self RxmSay( "^1That player has left" );
        return;
    }

    self thread [[ self.rxm_item["func"] ]]( target, value );
}

/* Helpers of the commands (from chat_commands.gsc) */

// port: a message for a player goes to the status line of the menu while his menu is open (the game's
// message feed lies under the menu), and to the message feed otherwise.
RxmSay( text )
{
    if ( isdefined( self.rxm_open ) && self.rxm_open && isdefined( self.rxm_hud_status ) )
    {
        // only sent when it differs from what the line shows
        if ( !isdefined( self.rxm_status_text ) || self.rxm_status_text != text )
        {
            self.rxm_status_text = text;
            self.rxm_hud_status settext( text );
        }
    }
    else
        self iprintln( text );
}

ToggleStatus( commandName, commandDisplayName, player )
{
    if ( !isdefined( player.pers["rxm_status"] ) )
        player.pers["rxm_status"] = [];

    status = !( isdefined( player.pers["rxm_status"][commandName] ) && player.pers["rxm_status"][commandName] );
    player.pers["rxm_status"][commandName] = status;
    statusMessage = "^1OFF";

    if ( status )
        statusMessage = "^2ON";

    // port: the texts are a small fixed set (no player names), so the menu never makes new strings in play
    self RxmSay( commandDisplayName + ": " + statusMessage );

    if ( self != player )
        player RxmSay( commandDisplayName + ": " + statusMessage );

    return status;
}

/* Commands */

CmdHelp( target, value )
{
    lines = [];
    lines[0] = "Hold [{+speed_throw}] + [{+melee}]: open or close the menu";
    lines[1] = "[{+actionslot 1}] up, [{+actionslot 3}] down, [{+usereload}] choose, [{+stance}] back";
    lines[2] = "A command that needs a player shows the player list next";
    self RxmShowText( "Help", lines );
}

CmdRules( target, value )
{
    self RxmShowText( "Rules", level.rxm_rules );
}

CmdSuicide( target, value )
{
    self suicide();
}

CmdBalanceTeams( target, value )
{
    if ( !maps\mp\gametypes\_teams::getteambalance() )
    {
        self RxmSay( "Balancing teams" );
        level maps\mp\gametypes\_teams::_id_275A();
    }
    else
        self RxmSay( "Teams are already balanced" );
}

CmdChangeTeam( target, value )
{
    if ( target.team == "axis" )
        target [[ level.allies ]]();
    else if ( target.team == "allies" )
        target [[ level.axis ]]();
}

CmdFreeze( target, value )
{
    if ( self ToggleStatus( "freeze", "Freeze", target ) )
    {
        target freezecontrols( 1 );
        target thread ThreadFreeze();
    }
    else
    {
        target freezecontrols( 0 );
        target notify( "rxm_freeze_off" );
    }
}

ThreadFreeze()
{
    self endon( "disconnect" );
    self endon( "rxm_freeze_off" );

    for (;;)
    {
        self waittill( "spawned_player" );
        self freezecontrols( 1 );
    }
}

CmdKill( target, value )
{
    if ( target == self )
    {
        self suicide();
        return;
    }

    playerTeam = self.team;
    self.team = "noteam"; // we change the player's team to bypass the friendly fire limitation
    target thread [[ level.callbackplayerdamage ]]( self, self, 2147483600, 8, "MOD_SUICIDE", self getcurrentweapon(), ( 0, 0, 0 ), ( 0, 0, 0 ), "torso", 0 );
    self.team = playerTeam; // sets the player's team to his original team again
}

CmdKick( target, value )
{
    if ( target ishost() )
    {
        self RxmSay( "^1The host cannot be kicked" );
        return;
    }

    kick( target getentitynumber() );
}

CmdSetDvar( target, value )
{
    parts = strtok( value, " " );
    setdvar( parts[0], parts[1] );
    self RxmSay( "^5" + parts[0] + " ^7set to ^5" + parts[1] );
}

CmdShowDvars( target, value )
{
    lines = [];
    lines[0] = "g_gravity: " + getdvar( "g_gravity" );
    lines[1] = "g_speed: " + getdvar( "g_speed" );
    lines[2] = "jump_height: " + getdvar( "jump_height" );
    lines[3] = "camera_thirdPerson: " + getdvar( "camera_thirdPerson" );
    self RxmShowText( "Dvars", lines );
}

// In place of the permission levels: the host lets a player use the menu (all entries below host level).
CmdMenuAccess( target, value )
{
    if ( target == self )
    {
        self RxmSay( "The host always has access" );
        return;
    }

    target.pers["rxm_access"] = self ToggleStatus( "access", "Menu access", target );

    if ( !target.pers["rxm_access"] && target.rxm_open )
        target RxmClose();
}
