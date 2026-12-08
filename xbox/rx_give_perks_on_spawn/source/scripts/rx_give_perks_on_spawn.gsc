// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of small_scripts/give_perks_on_spawn.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_give_perks_on_spawn of the mod rx_give_perks_on_spawn.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - Stock names gsc-tool does not know, written as their numbers: _hasPerk = _id_27AF.
// - CodXe calls main() and then init(); this script only has init(), as on Plutonium.

#include maps\mp\_utility;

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
		self waittill("changed_kit");

		GivePerks();
	}
}

GivePerks()
{
	if ( !self _id_27AF( "specialty_quickdraw" ))
	{
		self givePerk( "specialty_quickdraw", false ); // Quickdraw
		self givePerk( "specialty_fastoffhand", false ); // Quickdraw Pro
	}

	if ( !self _id_27AF( "specialty_fastreload" ))
	{
		self givePerk( "specialty_fastreload", false ); // Sleight of hand
		self givePerk( "specialty_quickswap", false ); // Sleight of hand Pro
	}
}
