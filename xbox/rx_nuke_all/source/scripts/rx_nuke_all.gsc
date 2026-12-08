// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of disable_nuke_effects/disable_nuke_effects_all.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_nuke_all of the mod rx_nuke_all.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - Uses replacefunc, which CodXe has from IW5 v1.0.0 on, through the wrapper at the end of the file.
// - Stock names gsc-tool does not know, written as their numbers: nuke_EMPJam = _id_30FC, nukeSlowMo = _id_30F7.

#include maps\mp\killstreaks\_nuke;

main()
{
	replacefunc(maps\mp\killstreaks\_nuke::nukeVision, ::disableNukeVision); 
	replacefunc(maps\mp\killstreaks\_nuke::_id_30F7, ::disableNukeSlowMo);
	replacefunc(maps\mp\killstreaks\_nuke::_id_30FC, ::disableNukeEmp);
	replacefunc(maps\mp\killstreaks\_nuke::nukeEffects, ::disableNukeEffects);
}

disableNukeVision()
{

}

disableNukeSlowMo()
{

}

disableNukeEmp()
{

}

disableNukeEffects()
{
	level endon( "nuke_cancelled" );
	setdvar( "ui_bomb_timer", 0 );
}

// port: replacefunc of CodXe is script function 0x9E; gsc-tool has no name for it.
replacefunc( old, new )
{
    return _func_09E( old, new );
}
