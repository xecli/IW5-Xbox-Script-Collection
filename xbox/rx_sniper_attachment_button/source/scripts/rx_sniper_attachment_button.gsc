// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of actions_on_button_press/sniper_attachment_switch_on_button_press.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_sniper_attachment_button of the mod rx_sniper_attachment_button.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - Trigger reworked: the original listened for a keyboard key (+actionslot 5/6/7) that a controller does not have. The port fires when aim and melee are held together (see WatchHold at the end).
// - HUD text: the original font scale 0.65 is too small on a TV; the port uses 1.0 and scales the offsets from the screen edge the text hangs from by the same factor (1/0.65, rounded to a quarter unit), so the lines keep their order and spacing and do not overlap. The anchors are unchanged. Two lines at the right edge, anchored to its middle (the top of the screen is 240 above it): 12.5 and 20 below the top -> 19.25 and 30.75 (y -227.5 -> -220.75 and -220 -> -209.25), x -4 -> -6.
// - The RSASS entry is removed: the original used it to hand out the Intervention, a weapon Plutonium added.
// - Switching with a primary weapon that is not in the list is skipped (the original read an undefined list entry).
// - Fix (the rifle was invisible at spawn until the player switched weapons): the swap at spawn is done one server frame after changed_kit, when the spawn loadout has finished, instead of inside it.
// - Fix (the rifle became invisible when the combination was held during a weapon change, or again before the last swap had finished): the combination is ignored unless the player is alive, not mantling, holds the rifle, and 1.5 s have passed since the last swap and the last weapon change; after a swap the new rifle is raised with SwitchToWeaponImmediate.
// - CodXe calls main() and then init(); this script only has init(), as on Plutonium.

#include maps\mp\_utility;
#include maps\mp\gametypes\_hud_util;

Init()
{
	level.attachment_switch_hold_time = 0.5; // port: seconds
	level.available_attachments = ["scope", "scope_silencer", "acog", "acog_silencer", "thermal", "thermal_silencer", "none", "silencer"];

	InitWeaponVariants();
		
	level thread OnPlayerConnect();

	DisplayButtonsText();
}

OnPlayerConnect()
{
    for(;;)
    {
        level waittill("connected", player);

		player.pers["attachment_variant_name"] = "scope";
		player.pers["attachment_variant_index"] = 0;

		player thread OnAttachmentSwitchButtonPressed(level.attachment_switch_hold_time);
		player thread AttachmentSwitchWatchWeapon(); // port

        player thread OnPlayerSpawned();

		// Don't thread DisplayCurrentAttachment() on bots
        if (isDefined(player.pers["isBot"]))
        {
            if (player.pers["isBot"])
            {
                continue; // skip
            }
        }

		player thread DisplayCurrentAttachment();
    }
}

OnPlayerSpawned()
{
	self endon("disconnect");
     for(;;)
     {
		self waittill("changed_kit");

		// port: changed_kit comes while the game is still giving the spawn loadout. A swap at that moment
		// left the rifle invisible on the console, so it is done one server frame later, when the spawn has
		// finished, exactly as a swap by the button.
		wait 0.05;

		if (!IsAlive(self))
		{
			continue;
		}

		current_weapon = self GetCurrentWeapon();

		// port: give the spawn weapon up to half a second to be in hand
		for (tries = 0; tries < 10 && current_weapon == "none" && IsAlive(self); tries++)
		{
			wait 0.05;
			current_weapon = self GetCurrentWeapon();
		}

		// Whenever the player spawns check if his weapon is a sniper we want and replace his weapon with the attachment he asked for
		if (IsValidWeapon(current_weapon))
		{
			ReplaceWeapon(level.snipers_variants[current_weapon][self.pers["attachment_variant_name"]]);
		}
	}
}

DisplayButtonsText()
{
	attachment_switch_text = level createServerFontString( "Objective", 1.0 ); // port: 0.65 is too small on a TV
	// port: 12.5 below the top edge (240 above the middle) / 0.65 = 19.25; x -4 / 0.65
	attachment_switch_text setPoint( "RIGHT", "RIGHT", -6, -220.75 );
	attachment_switch_text setText("^1Hold [{+speed_throw}] + [{+melee}] to switch attachment");
}

DisplayCurrentAttachment()
{
	self endon ("disconnect");
    level endon("game_ended");

	self.attachment_text = createFontString( "Objective", 1.0 ); // port: 0.65 is too small on a TV
    // port: 20 below the top edge (240 above the middle) / 0.65 = 30.75; x -4 / 0.65
    self.attachment_text setPoint( "RIGHT", "RIGHT", -6, -209.25 );
	self.current_attachment_text = "";

	while(true)
    {
		if (IsDefined(self.pers["attachment_variant_name"]))
		{
			self.new_attachment_text = "^1Current attachement: " + self.pers["attachment_variant_name"];

			// Only update when necessary, setText() is an expensive function
			if (self.current_attachment_text != self.new_attachment_text)
			{
				self.current_attachment_text = self.new_attachment_text;
				self.attachment_text setText(self.new_attachment_text);
			}
		}

        wait 0.01;
    }
}

OnAttachmentSwitchButtonPressed(button)
{
	self endon("disconnect");
	level endon("game_ended");

	self thread WatchHold("attachment_switch_button", button);
	while(1)
	{
		self waittill("attachment_switch_button");

		// port: only swap while the rifle is the weapon in hand and no swap or weapon change happened in
		// the last 1.5 seconds. A swap during a weapon change left the rifle invisible on the console.
		if (!self AttachmentSwitchAllowed())
		{
			continue;
		}

		if (self.pers["attachment_variant_index"] < level.available_attachments.size - 1)
		{
			self.pers["attachment_variant_index"] = self.pers["attachment_variant_index"] + 1;
		}
		else
		{
			self.pers["attachment_variant_index"] = 0;
		}
		
		self.pers["attachment_variant_name"] = level.available_attachments[self.pers["attachment_variant_index"]];

		// Here we give the weapon right when the player ask for a new attachement. 
		// If you don't want that remove this line and the new weapon will only be given on next spawn
		if (IsDefined(self.primaryWeapon) && IsDefined(level.snipers_variants[self.primaryWeapon])) // port: only for the listed rifles
		{
			ReplaceWeapon(level.snipers_variants[self.primaryWeapon][self.pers["attachment_variant_name"]]);
		}
	} 
}

IsValidWeapon(weapon)
{
	switch (weapon)
	{
		case "iw5_l96a1_mp_l96a1scope":
		case "iw5_msr_mp_msrscope":
		return true;
	}

	return false;
}

// port: remembers when the weapon in hand last changed (weapon_change is the game's own notify).
AttachmentSwitchWatchWeapon()
{
	self endon("disconnect");

	for (;;)
	{
		self waittill("weapon_change", newWeapon);

		self.attachment_switch_change_time = GetTime();
	}
}

// port: a swap is allowed when the player is alive, is not climbing over something, holds the rifle
// (the class rifle or the variant given last), and 1.5 seconds have passed since the last swap and
// since the weapon in hand last changed.
AttachmentSwitchAllowed()
{
	if (!IsAlive(self) || self IsMantling())
	{
		return false;
	}

	now = GetTime();

	if (IsDefined(self.attachment_switch_time) && now - self.attachment_switch_time < 1500)
	{
		return false;
	}

	if (IsDefined(self.attachment_switch_change_time) && now - self.attachment_switch_change_time < 1500)
	{
		return false;
	}

	current = self GetCurrentWeapon();

	if (IsDefined(self.attachment_switch_weapon) && current == self.attachment_switch_weapon)
	{
		return true;
	}

	return IsDefined(self.primaryWeapon) && current == self.primaryWeapon;
}

ReplaceWeapon(new_weapon)
{
	secondary_weapon = self.secondaryWeapon;
	new_weapon = new_weapon + "_camo11"; // Change/remove this line to change the camo or have none

	self TakeAllWeapons();
	self GiveWeapon(new_weapon);
	self GiveWeapon(secondary_weapon); // Re-give secondary weapon because TakeAllWeapons() removes it
	self SetSpawnWeapon(secondary_weapon); // This ensures we don't have the animation when switching to the secondary weapon
	self SetSpawnWeapon(new_weapon); // This gives the weapon without playing the animation
	self SwitchToWeaponImmediate(new_weapon); // port: raise the new rifle again, so its view model is drawn
	self.attachment_switch_weapon = new_weapon; // port
	self.attachment_switch_time = GetTime(); // port

	GiveLethalAndTactical();
}

// TakeAllWeapons() removes lethal and tactical as well so we give default items after calling it
GiveLethalAndTactical()
{
	self GiveWeapon("throwingknife_mp"); // Found in dsr files
	self GiveWeapon("flare_mp"); // Tactical insertion - found in common_mp.ff
}

// For each weapon we want we declare an array with every possible value as key, example: l188a["scope"] and then we put the full weapon code as the value
// Then once that array has been filled with all possible values we add it to the level.snipers_variants array
// This could be optimized by having a generic function that builds those arrays by passing the base weapon name (example: iw5_l96a1) as parameter but this was enough for my use case
InitWeaponVariants()
{
	level.snipers_variants = [];

	l118a = [];
	l118a["scope"] = "iw5_l96a1_mp_l96a1scope";
	l118a["scope_silencer"] = "iw5_l96a1_mp_l96a1scope_silencer03";
	l118a["acog"] = "iw5_l96a1_mp_acog";
	l118a["acog_silencer"] = "iw5_l96a1_mp_acog_silencer03";
	l118a["thermal"] = "iw5_l96a1_mp_thermal";
	l118a["thermal_silencer"] = "iw5_l96a1_mp_silencer03_thermal";
	l118a["none"] = "iw5_l96a1_mp";
	l118a["silencer"] = "iw5_l96a1_mp_silencer03";
	level.snipers_variants["iw5_l96a1_mp_l96a1scope"] = l118a;

	msr = [];
	msr["scope"] = "iw5_msr_mp_msrscope";
	msr["scope_silencer"] = "iw5_msr_mp_msrscope_silencer03";
	msr["acog"] = "iw5_msr_mp_acog";
	msr["acog_silencer"] = "iw5_msr_mp_acog_silencer03";
	msr["thermal"] = "iw5_msr_mp_thermal";
	msr["thermal_silencer"] = "iw5_msr_mp_silencer03_thermal";
	msr["none"] = "iw5_msr_mp";
	msr["silencer"] = "iw5_msr_mp_silencer03";
	level.snipers_variants["iw5_msr_mp_msrscope"] = msr;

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
