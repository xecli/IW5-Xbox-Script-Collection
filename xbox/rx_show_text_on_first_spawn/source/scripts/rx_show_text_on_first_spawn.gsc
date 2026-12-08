// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of small_scripts/show_text_on_first_spawn.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_show_text_on_first_spawn of the mod rx_show_text_on_first_spawn.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - The example text pointed to the !rules chat command; the console has no chat, so the text is a plain rule line. Change first_spawn_message to your own.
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

		player thread OnPlayerSpawned();
    }
}

OnPlayerSpawned()
{
	self endon("disconnect");

	for(;;)
	{
		self waittill("spawned_player");

		// Don't show first spawn text to bots
		if (isDefined(self.pers["isBot"]))
		{
			if (self.pers["isBot"])
			{
				continue; // skip
			}
		}

		if (!IsDefined(self.pers["saw_first_spawn_message"]) || !self.pers["saw_first_spawn_message"])
		{
			self.pers["saw_first_spawn_message"] = true;
			self ShowFirstSpawnMessage();
		}
	}
}

ShowFirstSpawnMessage()
{
	first_spawn_message = "^1Play fair: no camping, no spawn killing";

	self IPrintLnBold(first_spawn_message);
	wait 3;
	self IPrintLnBold(first_spawn_message);
}
