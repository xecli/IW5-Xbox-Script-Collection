// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of actions_on_button_press/camera_switch_vote_on_button_press.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_camera_vote_button of the mod rx_camera_vote_button.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - Trigger reworked: the original listened for a keyboard key (+actionslot 5/6/7) that a controller does not have. The port fires when aim and melee are held together (see WatchHold at the end).
// - The vote count text is sent only when it changes, and a player without a vote entry yet is skipped instead of read.
// - CodXe calls main() and then init(); this script only has init(), as on Plutonium.

#include maps\mp\gametypes\_hud_util;

Init()
{
	level.camera_switch_vote_hold_time = 0.5; // port: seconds

	DisplayButtonsText();

	level thread DisplayVoteCount();
	level thread OnPlayerConnected();
}

OnPlayerConnected()
{
    for(;;)
    {
		level waittill("connected", player);

		player.pers["camera_switch_vote"] = false;

		player thread OnCameraSwitchVoteButtonPressed(level.camera_switch_vote_hold_time);

		player thread OnPlayerSpawned(player);
    }
}

OnPlayerSpawned(player)
{
	self endon("disconnect");

     for(;;)
     {	
		self waittill("spawned_player");

		player DisableDof();
	}
}

OnCameraSwitchVoteButtonPressed(button)
{
	self endon("disconnect");
	level endon("game_ended");

	self thread WatchHold("camera_switch_vote_button", button);
	while(1)
	{
		self waittill("camera_switch_vote_button");
		self.pers["camera_switch_vote"] = !self.pers["camera_switch_vote"];
		if (self.pers["camera_switch_vote"])
		{
			CustomPrintLn(self.name + " voted to switch the camera");
		}
		else
		{
			CustomPrintLn(self.name + " removed his vote to switch the camera");
		}
	} 
}

DisplayButtonsText()
{
	camera_switch_vote_text = level createServerFontString( "Objective", 0.65 );
	camera_switch_vote_text setPoint( "RIGHT", "RIGHT", -4, -227.5 );
	camera_switch_vote_text setText("^1Hold [{+speed_throw}] + [{+melee}] to toggle vote for camera switch");
}

DisplayVoteCount()
{
	level.camera_switch_vote_count_text = level createServerFontString( "Objective", 0.65 );
	level.camera_switch_vote_count_text setPoint( "RIGHT", "RIGHT", -4, -220 );

	while(true)
	{
		yes_votes = 0;
		human_players = [];

		foreach (player in level.players)
		{
			if (IsDefined(player.pers["camera_switch_vote"]) && player.pers["camera_switch_vote"])
			{
				yes_votes++;
			}

			if (!isDefined(player.pers["isBot"]))
			{
				human_players[human_players.size] = player;
			}
			else
			{
				if (!player.pers["isBot"])
				{
					human_players[human_players.size] = player;
				}
			}
		}

		votes_required = 0;

		// Votes required = more than 50% of the players: 1/1 | 2/2 | 3/4 | 3/5 | 4/6 etc.
		if (human_players.size % 2 == 1)
		{	
			votes_required = (human_players.size / 2 + 0.5);
		}
		else if (human_players.size % 2 == 0)
		{
			votes_required = (human_players.size / 2 + 1);
		}

		// port: the text is only sent when it changes (the original sent it every frame)
		vote_text = "^1Votes to switch camera: " + yes_votes + "/" + votes_required;

		if (!IsDefined(level.camera_switch_vote_last_text) || level.camera_switch_vote_last_text != vote_text)
		{
			level.camera_switch_vote_last_text = vote_text;
			level.camera_switch_vote_count_text setText(vote_text);
		}

		if (yes_votes >= votes_required && human_players.size > 0)
		{
			// Logic here
			setDvar( "camera_thirdPerson", !getDvarInt( "camera_thirdPerson" ) );
			
			// Mention changes to all players (if there is more than one player)
			if (human_players.size > 1)
			{
				if (getDvarInt( "camera_thirdPerson" ) == 0)
				{
					CustomPrintLn("Switching to 1st person (+50% votes)");
				}
				else
				{
					CustomPrintLn("Switching to 3rd person (+50% votes)");
				}
			}
			
			// Reset votes variables	
			yes_votes = 0;
			
			foreach (player in human_players)
			{
				player.pers["camera_switch_vote"] = false;
			}
		}

		wait 0.01;
	}
}

EnableDof()
{
	self setDepthOfField( 0, 110, 512, 4096, 6, 1.8 );
}

DisableDof()
{	
	self setDepthOfField( 0, 0, 512, 512, 4, 0 );
}

CustomPrintLn(text)
{
	IPrintLn("^1" + text);
}

Debug(text)
{
	print(text);
}

// port: the original bound a keyboard key (+actionslot 5, 6 or 7); a controller has no such button.
// This watches for aim and melee held together for <time> seconds, sends <event> once and waits for
// a release before it counts again.
WatchHold(event, time)
{
	self endon("disconnect");
	level endon("game_ended");

	held = 0;

	for (;;)
	{
		wait 0.05;

		if (!(self AdsButtonPressed() && self MeleeButtonPressed()))
		{
			held = 0;
			continue;
		}

		held += 0.05;

		if (held < time)
		{
			continue;
		}

		self notify(event);

		while (self AdsButtonPressed() && self MeleeButtonPressed())
		{
			wait 0.05;
		}

		held = 0;
	}
}
