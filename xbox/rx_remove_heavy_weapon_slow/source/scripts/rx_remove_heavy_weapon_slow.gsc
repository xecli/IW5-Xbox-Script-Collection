// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of small_scripts/remove_heavy_weapon_slow.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_remove_heavy_weapon_slow of the mod rx_remove_heavy_weapon_slow.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - CodXe calls main() and then init(); this script only has init(), as on Plutonium.

#include maps\mp\_utility;

Init()
{
    InitRemoveHeavyWeaponSlow();
}

InitRemoveHeavyWeaponSlow()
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
        self waittill("changed_kit");

        self SetMoveSpeedScale(1);

        self thread OnPlayerWeaponSwitch();
    }
}

/*
The move speed scale is reset whenever we switch weapons so we need to re-apply it on weapon change
*/
OnPlayerWeaponSwitch()
{
    self endon("disconnect");
    self endon("death");

    for (;;)
    {
        self waittill( "weapon_change", newWeapon );

        wait 0.05; // For some reason this is needed otherwise when you fully stop and switch weapon it won't apply

        self SetMoveSpeedScale(1);
    }
}
