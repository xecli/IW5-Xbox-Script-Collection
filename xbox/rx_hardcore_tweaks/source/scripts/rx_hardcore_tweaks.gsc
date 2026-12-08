// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of small_scripts/hardcore_tweaks.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_hardcore_tweaks of the mod rx_hardcore_tweaks.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - The tweak field .value is _id_18D4 in the TU24 scripts.
// - Stock names gsc-tool does not know, written as their numbers: killcam = _id_2B9B, teamTweaks = _id_2706.
// - CodXe calls main() and then init(); this script only has init(), as on Plutonium.

Init()
{
	level._id_2706["fftype"]._id_18D4 = 0; // Disable friendly fire
	level.gameTweaks["allowkillcam"]._id_18D4 = 1; // Enable killcams - doesn't seem to work anymore
	level._id_2B9B = true; // Enable killcams
}
