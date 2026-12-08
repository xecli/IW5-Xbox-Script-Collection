// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of small_scripts/disable_nuke_killstreak.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_disable_nuke_killstreak of the mod rx_disable_nuke_killstreak.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - CodXe calls main() and then init(); this script only has init(), as on Plutonium.

Init()
{
    level thread OnPlayerConnect();
}

OnPlayerConnect()
{
    for(;;)
    {
        level waittill("connected", player);

        player thread OnPlayerSpawned();
    }
}

OnPlayerSpawned()
{
    self endon("disconnect");
    
    for(;;)
    {
        self waittill("spawned_player");

        self.pers["cur_kill_streak_for_nuke"] = -999;
    }
}
