// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of chat_commands/chat_command_map_mode.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the commands goes to Resxt. Script file scripts/rx_menu_mapmode of the mod rx_menu_mapmode.
//
// Changes in the port:
// - No console commands. The original runs "map <name>", "load_dsr <dsr>" and "map_restart" with cmdexec.
//   On the console, in a private match, those commands did nothing, and the game
//   has no script function that loads another map. The port uses what the game's own scripts use:
//   map_restart() to restart, and the normal end of a match (forceEnd) to go back to the lobby.
// - Trigger reworked. The original commands are !map <name>, !mode <dsr> and !mapmode <name> <dsr>. Here they
//   are entries of the menu of scripts/rx_menu (added through level.rxm_ext), for the host only:
//     Restart map      : map_restart( false ), a fresh start of the same map
//     Mode now         : sets g_gametype and ui_gametype to the chosen game type, then map_restart( false )
//     Mode for next map: sets the two dvars only
//     Map: end match   : sets ui_mapname to the chosen map and ends the match, so the party returns to the
//                        lobby; the host starts the next match there. A map cannot be loaded from a script.
// - The console game has no DSR files, so the mode is a game type. Whether map_restart takes a changed
//   g_gametype, and whether the lobby keeps ui_mapname / ui_gametype, has not been tried on a console yet.
// - The mode list leaves out gtnw: the map load can hang on a map without its zone.

main()
{
    if ( !isdefined( level.rxm_ext ) )
        level.rxm_ext = [];

    ExtAdd( "Restart map", ::CmdRestartMap, undefined );
    ExtAdd( "Mode now", ::CmdModeNow, ModeValues() );
    ExtAdd( "Mode for next map", ::CmdModeNext, ModeValues() );
    ExtAdd( "Map: end match", ::CmdChangeMap, MapValues() );
}

ExtAdd( title, func, values )
{
    item = [];
    item["title"] = title;
    item["func"] = func;
    item["access"] = 2; // host only
    item["player"] = false;
    item["values"] = values;
    level.rxm_ext[level.rxm_ext.size] = item;
}

ExtValue( label, value )
{
    entry = [];
    entry[0] = label;
    entry[1] = value;
    return entry;
}

MapValues()
{
    v = [];
    v[v.size] = ExtValue( "Seatown", "mp_seatown" );
    v[v.size] = ExtValue( "Dome", "mp_dome" );
    v[v.size] = ExtValue( "Arkaden", "mp_plaza2" );
    v[v.size] = ExtValue( "Bakaara", "mp_mogadishu" );
    v[v.size] = ExtValue( "Resistance", "mp_paris" );
    v[v.size] = ExtValue( "Downturn", "mp_exchange" );
    v[v.size] = ExtValue( "Bootleg", "mp_bootleg" );
    v[v.size] = ExtValue( "Carbon", "mp_carbon" );
    v[v.size] = ExtValue( "Hardhat", "mp_hardhat" );
    v[v.size] = ExtValue( "Lockdown", "mp_alpha" );
    v[v.size] = ExtValue( "Village", "mp_village" );
    v[v.size] = ExtValue( "Fallen", "mp_lambeth" );
    v[v.size] = ExtValue( "Outpost", "mp_radar" );
    v[v.size] = ExtValue( "Interchange", "mp_interchange" );
    v[v.size] = ExtValue( "Underground", "mp_underground" );
    v[v.size] = ExtValue( "Mission", "mp_bravo" );
    return v;
}

ModeValues()
{
    v = [];
    v[v.size] = ExtValue( "Team Deathmatch", "war" );
    v[v.size] = ExtValue( "Free-for-all", "dm" );
    v[v.size] = ExtValue( "Domination", "dom" );
    v[v.size] = ExtValue( "Search and Destroy", "sd" );
    v[v.size] = ExtValue( "Kill Confirmed", "conf" );
    v[v.size] = ExtValue( "Capture the Flag", "ctf" );
    v[v.size] = ExtValue( "Headquarters", "koth" );
    v[v.size] = ExtValue( "Infected", "infect" );
    v[v.size] = ExtValue( "Gun Game", "gun" );
    return v;
}

CmdChangeMap( target, value )
{
    ChangeMap( value );
}

CmdModeNow( target, value )
{
    ChangeMode( value, true );
}

CmdModeNext( target, value )
{
    ChangeMode( value, false );
    self RxmSay( "Mode for the next map: ^5" + value );
}

CmdRestartMap( target, value )
{
    RestartMap();
}

/* Logic section */

// port: was cmdexec("map " + mapName). No script function loads another map, so the choice is put where the
// private match lobby keeps its map (ui_mapname) and the match is ended the way the host's "End Game" does.
ChangeMap( mapName )
{
    setdvar( "ui_mapname", mapName );
    iprintlnbold( "Match ended by the host. Next map: ^5" + mapName );
    wait 2;
    level thread maps\mp\gametypes\_gamelogic::forceend();
}

ChangeMode( modeName, restart )
{
    // port: was cmdexec("load_dsr " + modeName + ";")
    setdvar( "g_gametype", modeName );
    setdvar( "ui_gametype", modeName );

    if ( restart )
        RestartMap();
}

// port: was cmdexec("map_restart"). map_restart() is the game's own script function (the stock scripts use it
// between rounds); false starts the map fresh instead of keeping the round's state.
RestartMap()
{
    iprintlnbold( "Restarting the map" );
    wait 1;
    map_restart( false );
}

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
