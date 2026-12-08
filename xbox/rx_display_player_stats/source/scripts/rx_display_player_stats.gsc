// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of small_scripts/display_player_stats.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_display_player_stats of the mod rx_display_player_stats.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - HUD text: the original font scale 0.65 is too small on a TV; the port uses 1.0 and scales the offsets from the screen edge the text hangs from by the same factor (1/0.65, rounded to a quarter unit), so the lines keep their order and spacing and do not overlap. The anchors are unchanged. Three texts on one line at the top centre: kills x -49 -> -75.5 (its shift for 10 and 100 kills 2.5 -> 3.75), kill streak x 0, deaths x 56.5 -> 87; y 7.5 -> 11.5.
// - CodXe calls main() and then init(); this script only has init(), as on Plutonium.

#include maps\mp\gametypes\_hud_util;

Init()
{
    level thread OnPlayerConnected();
}

OnPlayerConnected()
{
    for(;;)
    {
        level waittill("connected", player);
          
        // Don't thread DisplayPlayerKillstreak() on bots
        if (isDefined(player.pers["isBot"]))
        {
            if (player.pers["isBot"])
            {
                continue; // skip
            }
        }

        player thread DisplayPlayerKillstreak();
    }
}


DisplayPlayerKillstreak()
{
    self endon ("disconnect");
    level endon("game_ended");

    self.killstreak_text = createFontString( "Objective", 1.0 ); // port: 0.65 is too small on a TV
    self.killstreak_text setPoint( "CENTER", "TOP", "CENTER", 11.5 ); // port: y 7.5 / 0.65
    self.killstreak_text.label = &"^1 | KILLSTREAK: ";

    kills_text_x = -75.5; // port: -49 / 0.65
    kills_text_x_move = 3.75; // port: 2.5 / 0.65
    self.kills_text = createFontString( "Objective", 1.0 ); // port: 0.65 is too small on a TV
    self.kills_text setPoint( kills_text_x, "TOP", kills_text_x, 11.5 ); // port: y 7.5 / 0.65
    self.kills_text.label = &"^1KILLS: ";

    self.deaths_text = createFontString( "Objective", 1.0 ); // port: 0.65 is too small on a TV
    self.deaths_text setPoint( 87, "TOP", 87, 11.5 ); // port: x 56.5 / 0.65, y 7.5 / 0.65
    self.deaths_text.label = &"^1 | DEATHS: ";

    while(true)
    {
        if(self.playerstreak != self.pers["cur_kill_streak"])
        {
            self.playerstreak = self.pers["cur_kill_streak"];
            self.killstreak_text setValue(self.pers["cur_kill_streak"]);
        }

        if (self.pers["kills"] >= 10 && self.kills_text.x == kills_text_x)
        {
            self.kills_text.x = self.kills_text.x - kills_text_x_move;
        }
        else if (self.pers["kills"] >= 100 && self.kills_text.x == kills_text_x - kills_text_x_move)
        {
            self.kills_text.x = self.kills_text.x - kills_text_x_move;
        }

        self.kills_text setValue(self.pers["kills"]);
        self.deaths_text setValue(self.pers["deaths"]);

        wait 0.01;
    }
}
