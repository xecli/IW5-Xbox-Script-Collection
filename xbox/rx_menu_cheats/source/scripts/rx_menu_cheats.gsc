// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of eight chat commands (chat_commands/chat_command_*.gsc)
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the commands goes to Resxt. Script file scripts/rx_menu_cheats of the mod rx_menu_cheats.
//
// CHEAT-LIKE COMMANDS. They are kept out of the normal mod (rx_menu is the same menu without them) and are
// for the host only. Private matches, System Link and split screen only.
//   chat_command_god_mode.gsc        God mode
//   chat_command_invisible.gsc       Invisible
//   chat_command_norecoil.gsc        No recoil
//   chat_command_unlimited_ammo.gsc  Unlimited ammo
//   chat_command_wallhack.gsc        Wallhack
//   chat_command_unfair_aimbot.gsc   Unfair aimbot
//   chat_command_teleport.gsc        Teleport to, Bring here
//   chat_command_give.gsc            Give weapon, Give killstreak, Give camo
//
// Changes in the port:
// - Trigger reworked: chat lines become entries of the menu of scripts/rx_menu, added through level.rxm_ext.
// - Host only (the original used permission levels 2 to 4).
// - Teleport took two typed names: it is "Teleport to" (you to the player) and "Bring here" (the player to you).
// - Give weapon, killstreak and camo took typed names: they offer fixed lists.
// - No recoil: turning it off works (see the port: line); in the original it stayed on until the next spawn.
// - Unlimited ammo: the loop ends on death and disconnect (see the port: lines).
// - Stock names gsc-tool does not know, written as their numbers: _hasPerk = _id_27AF, _unsetPerk = _id_282E,
//   isCACPrimaryWeapon = _id_2827, level.teamBased = level._id_26D9.

main()
{
    if ( !isdefined( level.rxm_ext ) )
        level.rxm_ext = [];

    ExtAdd( "God mode", ::CmdGodMode );
    ExtAdd( "Invisible", ::CmdInvisible );
    ExtAdd( "No recoil", ::CmdNoRecoil );
    ExtAdd( "Unlimited ammo", ::CmdUnlimitedAmmo );
    ExtAdd( "Wallhack", ::CmdWallhack );
    ExtAdd( "Unfair aimbot", ::CmdUnfairAimbot );
    ExtAdd( "Teleport to", ::CmdTeleportTo );
    ExtAdd( "Bring here", ::CmdBringHere );
    ExtAdd( "Give weapon", ::CmdGiveWeapon, WeaponValues() );
    ExtAdd( "Give killstreak", ::CmdGiveKillstreak, KillstreakValues() );
    ExtAdd( "Give camo", ::CmdGiveCamo, CamoValues() );
}

ExtAdd( title, func, values )
{
    item = [];
    item["title"] = title;
    item["func"] = func;
    item["access"] = 2; // host only
    item["player"] = true;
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

/* God mode */

CmdGodMode( target, value )
{
    if ( self ToggleStatus( "god", "God Mode", target ) )
    {
        target DoGodMode( true );
        target thread ThreadGodMode();
    }
    else
    {
        target DoGodMode( false );
        target notify( "chat_commands_god_mode_off" );
    }
}

ThreadGodMode()
{
    self endon( "disconnect" );
    self endon( "chat_commands_god_mode_off" );

    for (;;)
    {
        self waittill( "spawned_player" );
        self DoGodMode( true );
    }
}

DoGodMode( enabled )
{
    health = 99999;

    if ( !enabled )
        health = getdvarint( "scr_player_maxhealth" );

    deadSilencePro = "specialty_falldamage";

    if ( enabled && !self maps\mp\_utility::_id_27AF( deadSilencePro ) ) // if god mode is on and player doesn't have dead silence pro
    {
        self maps\mp\_utility::giveperk( deadSilencePro, false ); // give dead silence pro
        self.pers["god_mode_gave_perk"] = true;
    }
    else if ( !enabled && self maps\mp\_utility::_id_27AF( deadSilencePro ) && isdefined( self.pers["god_mode_gave_perk"] ) && self.pers["god_mode_gave_perk"] ) // if god mode is off and player has dead silence pro and it was given by god mode on
    {
        self maps\mp\_utility::_id_282E( deadSilencePro ); // remove dead silence pro
        self.pers["god_mode_gave_perk"] = false;
    }

    self.maxhealth = health;
    self.health = health;
}

/* Invisible */

CmdInvisible( target, value )
{
    if ( self ToggleStatus( "invisible", "Invisible", target ) )
        target hide();
    else
        target show();
}

/* No recoil */

CmdNoRecoil( target, value )
{
    recoilModifier = 100;

    if ( isdefined( target.recoilscale ) && target.recoilscale == 100 )
    {
        recoilModifier = 0;
        target.recoilscale = 0; // port: the stock setrecoilscale keeps the larger value, so OFF never took effect
    }

    target maps\mp\_utility::setrecoilscale( recoilModifier, recoilModifier );
    target.recoilscale = recoilModifier;

    self ToggleStatus( "no_recoil", "No Recoil", target );
}

/* Unlimited ammo */

CmdUnlimitedAmmo( target, value )
{
    if ( self ToggleStatus( "unlimitedammo", "Unlimited Ammo", target ) )
    {
        target thread DoUnlimitedAmmo();
        target thread ThreadUnlimitedAmmo();
    }
    else
        target notify( "chat_commands_unlimited_ammo_off" );
}

ThreadUnlimitedAmmo()
{
    self endon( "disconnect" );
    self endon( "chat_commands_unlimited_ammo_off" );

    for (;;)
    {
        self waittill( "spawned_player" );
        self thread DoUnlimitedAmmo();
    }
}

DoUnlimitedAmmo()
{
    self endon( "chat_commands_unlimited_ammo_off" );
    self endon( "disconnect" ); // port: the original loop outlived the player
    self endon( "death" ); // port: one loop per life (the original started another at every spawn)

    while ( true )
    {
        currentWeapon = self getcurrentweapon();
        currentoffhand = self getcurrentoffhand();

        if ( currentWeapon != "none" )
            self setweaponammoclip( currentWeapon, 9999 );

        if ( issubstr( currentWeapon, "akimbo" ) )
        {
            self setweaponammoclip( currentWeapon, 9999, "left" );
            self setweaponammoclip( currentWeapon, 9999, "right" );
        }

        if ( currentoffhand != "none" )
        {
            self setweaponammoclip( currentoffhand, 9999 );
            self givemaxammo( currentoffhand );
        }

        wait 0.05;
    }
}

/* Wallhack */

CmdWallhack( target, value )
{
    if ( self ToggleStatus( "wallhack", "Wallhack", target ) )
    {
        target thermalvisionfofoverlayon();
        target thread ThreadWallhack();
    }
    else
    {
        target thermalvisionfofoverlayoff();
        target notify( "chat_commands_wallhack_off" );
    }
}

ThreadWallhack()
{
    self endon( "disconnect" );
    self endon( "chat_commands_wallhack_off" );

    for (;;)
    {
        self waittill( "spawned_player" );
        self thermalvisionfofoverlayon();
    }
}

/* Unfair aimbot */

CmdUnfairAimbot( target, value )
{
    if ( self ToggleStatus( "unfairaimbot", "Unfair Aimbot", target ) )
    {
        target thread DoUnfairAimbot( true );
        target thread ThreadUnfairAimbot();
    }
    else
        target notify( "chat_commands_unfair_aimbot_off" );
}

ThreadUnfairAimbot()
{
    self endon( "disconnect" );
    self endon( "chat_commands_unfair_aimbot_off" );

    for (;;)
    {
        self waittill( "spawned_player" );
        self thread DoUnfairAimbot( true );
    }
}

DoUnfairAimbot( requiresAiming )
{
    self endon( "death" );
    self endon( "disconnect" );
    self endon( "chat_commands_unfair_aimbot_off" );

    while ( true )
    {
        targetedPlayer = undefined;

        foreach ( player in level.players )
        {
            if ( ( player == self ) || ( level._id_26D9 && self.pers["team"] == player.pers["team"] ) || ( !isalive( player ) ) ) // don't aim at yourself, allies and player that aren't spawned
                continue;

            if ( isdefined( targetedPlayer ) )
            {
                if ( closer( self gettagorigin( "j_head" ), player gettagorigin( "j_head" ), targetedPlayer gettagorigin( "j_head" ) ) )
                    targetedPlayer = player;
            }
            else
                targetedPlayer = player;
        }

        if ( isdefined( targetedPlayer ) )
        {
            if ( !isdefined( requiresAiming ) || !requiresAiming || requiresAiming && self adsbuttonpressed() )
            {
                self setplayerangles( vectortoangles( ( targetedPlayer gettagorigin( "j_head" ) ) - ( self gettagorigin( "j_head" ) ) ) );

                if ( self attackbuttonpressed() )
                    targetedPlayer thread [[ level.callbackplayerdamage ]]( self, self, 2147483600, 8, "MOD_HEAD_SHOT", self getcurrentweapon(), ( 0, 0, 0 ), ( 0, 0, 0 ), "head", 0 );
            }
        }

        wait 0.05;
    }
}

/* Teleport and give (lists and commands) */

WeaponValues()
{
    v = [];
    v[v.size] = ExtValue( "M4A1", "iw5_m4_mp" );
    v[v.size] = ExtValue( "AK-47", "iw5_ak47_mp" );
    v[v.size] = ExtValue( "ACR 6.8", "iw5_acr_mp" );
    v[v.size] = ExtValue( "MP7", "iw5_mp7_mp" );
    v[v.size] = ExtValue( "P90", "iw5_p90_mp" );
    v[v.size] = ExtValue( "PKP Pecheneg", "iw5_pecheneg_mp" );
    v[v.size] = ExtValue( "MSR", "iw5_msr_mp_msrscope" );
    v[v.size] = ExtValue( "Barrett .50cal", "iw5_barrett_mp_barrettscope" );
    v[v.size] = ExtValue( "SPAS-12", "iw5_spas12_mp" );
    v[v.size] = ExtValue( "USP .45", "iw5_usp45_mp" );
    v[v.size] = ExtValue( "SMAW", "iw5_smaw_mp" );
    v[v.size] = ExtValue( "RPG-7", "rpg_mp" );
    return v;
}

KillstreakValues()
{
    v = [];
    v[v.size] = ExtValue( "UAV", "uav" );
    v[v.size] = ExtValue( "Counter-UAV", "counter_uav" );
    v[v.size] = ExtValue( "Care Package", "airdrop_assault" );
    v[v.size] = ExtValue( "Predator Missile", "predator_missile" );
    v[v.size] = ExtValue( "Sentry Gun", "sentry" );
    v[v.size] = ExtValue( "Precision Airstrike", "precision_airstrike" );
    v[v.size] = ExtValue( "Attack Helicopter", "helicopter" );
    v[v.size] = ExtValue( "AC-130", "ac130" );
    v[v.size] = ExtValue( "Osprey Gunner", "osprey_gunner" );
    v[v.size] = ExtValue( "EMP", "emp" );
    v[v.size] = ExtValue( "M.O.A.B.", "nuke" );
    return v;
}

CamoValues()
{
    v = [];
    v[v.size] = ExtValue( "None", "" );
    v[v.size] = ExtValue( "Classic", "_camo01" );
    v[v.size] = ExtValue( "Snow", "_camo02" );
    v[v.size] = ExtValue( "Multicam", "_camo03" );
    v[v.size] = ExtValue( "Digital Urban", "_camo04" );
    v[v.size] = ExtValue( "Hex", "_camo05" );
    v[v.size] = ExtValue( "Choco", "_camo06" );
    v[v.size] = ExtValue( "Snake", "_camo07" );
    v[v.size] = ExtValue( "Blue", "_camo08" );
    v[v.size] = ExtValue( "Red", "_camo09" );
    v[v.size] = ExtValue( "Autumn", "_camo10" );
    v[v.size] = ExtValue( "Gold", "_camo11" );
    v[v.size] = ExtValue( "Marine", "_camo12" );
    v[v.size] = ExtValue( "Winter", "_camo13" );
    return v;
}

CmdTeleportTo( target, value )
{
    self setorigin( target.origin );
}

CmdBringHere( target, value )
{
    target setorigin( self.origin );
}

CmdGiveWeapon( target, value )
{
    target takeweapon( target getcurrentweapon() );
    target giveweapon( value );
    target switchtoweapon( value );
}

CmdGiveKillstreak( target, value )
{
    target maps\mp\killstreaks\_killstreaks::givekillstreak( value, false );
}

CmdGiveCamo( target, value )
{
    foreach ( weapon in target getweaponslist( "primary" ) )
    {
        if ( maps\mp\_utility::_id_2827( weapon ) && !issubstr( weapon, "alt_iw5" ) )
        {
            target takeweapon( weapon );

            if ( issubstr( weapon, "_camo" ) )
                weapon = getsubstr( weapon, 0, weapon.size - 7 );

            target giveweapon( weapon + value );
            target switchtoweapon( weapon + value );
        }
    }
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
