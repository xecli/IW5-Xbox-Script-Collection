// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of small_scripts/welcome_message.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_welcome_message of the mod rx_welcome_message.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - party_mapname is a Plutonium dvar: mapname is used.
// - The third line advertised the Plutonium Discord: it now credits the author.
// - The icon is also precached in main().
// - Stock names gsc-tool does not know, written as their numbers: iconName = _id_0EB9, notifyMessage = _id_0EBE.

#include maps\mp\gametypes\_hud_util;

// port: the icon is precached in main(), which CodXe calls before init().
Main()
{
    PreCacheShader("rank_prestige10");
}

Init()
{
    InitWelcomeMessage();
}

InitWelcomeMessage()
{
    level.welcome_message_icon = "rank_prestige10";

    PreCacheShader(level.welcome_message_icon);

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
    notifyData = spawnstruct();

    notifyData._id_0EB9 = level.welcome_message_icon;
    notifyData.titleText = "Welcome ^5" + self.name; // line 1
    notifyData.notifyText = "Enjoy your game on ^1 " + GetDvar("mapname"); // line 2
    notifyData.notifyText2 = "Ported from Plutonium scripts by ^5Resxt"; // line 3
    notifyData.glowColor = (0, 0, 0); // (0.3, 0.6, 0.3) is the default glow
    notifyData.sound = "mp_level_up";
    notifyData.duration = 7;
    notifyData.font = "DAStacks";
    notifyData.hideWhenInMenu = false;

    self thread maps\mp\gametypes\_hud_message::_id_0EBE( notifyData );
}
