// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of actions_on_button_press/suicide_on_button_press.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_suicide_button of the mod rx_suicide_button.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - Trigger reworked: the original listened for a keyboard key (+actionslot 5/6/7) that a controller does not have. The port fires when aim and melee are held together (see WatchHold at the end).
// - CodXe calls main() and then init(); this script only has init(), as on Plutonium.

#include maps\mp\gametypes\_hud_util;

Init()
{
	level.suicide_hold_time = 1; // port: seconds

	DisplayButtonsText();

	level thread OnPlayerConnected();
}

OnPlayerConnected()
{
    for(;;)
    {
		level waittill("connected", player);

		player thread OnSuicideButtonPressed(level.suicide_hold_time);
    }
}

OnSuicideButtonPressed(button)
{
	self endon("disconnect");
	level endon("game_ended");

	self thread WatchHold("suicide_button", button);
	while(1)
	{
		self waittill("suicide_button");

		self Suicide();
	}
}

DisplayButtonsText()
{
	suicide_text = level createServerFontString( "Objective", 0.65 );
	suicide_text setPoint( "RIGHT", "RIGHT", -4, -227.5 );
	suicide_text setText("^1Hold [{+speed_throw}] + [{+melee}] to suicide");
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
