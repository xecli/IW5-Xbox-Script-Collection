// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of small_scripts/disable_damages.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_disable_damages of the mod rx_disable_damages.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - The attacker is compared with the victim as an entity; the original compared their GUIDs. Ports do not read player IDs.
// - CodXe calls main() and then init(); this script only has init(), as on Plutonium.

Init()
{
    level.callbackplayerdamagestub = level.callbackplayerdamage;
    level.callbackplayerdamage = ::DisableDamages;
}

DisableDamages( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset )
{
	if (isDefined(eAttacker))
	{
		if (IsPlayer(eAttacker)) // port: was a comparison of the two players' GUIDs
		{
			if (eAttacker == self)
			{
				// Disable explosive damage on self
				switch (sMeansOfDeath)
				{
					case "MOD_PROJECTILE_SPLASH": iDamage = 0;
					break;
					case "MOD_GRENADE_SPLASH": iDamage = 0;
					break;
					case "MOD_EXPLOSIVE": iDamage = 0;
					break;
				}
			}
			else
			{
				// Disable melee knifing damage
				if (sMeansOfDeath == "MOD_MELEE")
				{
					iDamage = 0;
				}
			}
		}
	}
		
	self [[level.callbackplayerdamagestub]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset );
}
