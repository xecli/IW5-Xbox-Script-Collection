// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of small_scripts/kill_stuck_bots.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_kill_stuck_bots of the mod rx_kill_stuck_bots.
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
		if (isDefined(self.pers["isBot"]))
		{
			if (self.pers["isBot"])
			{
				self thread KillStuckBots();
			}
		}
	}
}

KillStuckBots()
{
	self endon ("disconnect");
    level endon("game_ended");

	kills_before = self.pers["cur_kill_streak"];
	deaths_before = self.pers["deaths"];

	wait 30;

	kills_now = self.pers["cur_kill_streak"];
	deaths_now = self.pers["deaths"];

	if (kills_now == kills_before && deaths_before == deaths_now)
	{
		self Suicide();
	}
}

// Prints text in the bootstrapper
Debug(text)
{
    Print(text);
}
