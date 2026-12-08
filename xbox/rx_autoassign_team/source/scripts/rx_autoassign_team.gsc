// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of small_scripts/autoassign_team.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_autoassign_team of the mod rx_autoassign_team.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - Uses replacefunc, which CodXe has from IW5 v1.0.0 on, through the wrapper at the end of the file.
// - Stock names gsc-tool does not know, written as their numbers: autoassign = _id_2AD5.
// - CodXe calls main() and then init(); this script only has init(), as on Plutonium.

Init()
{
    InitTest();
}

InitTest()
{
    replacefunc(maps\mp\_utility::allowTeamChoice, ::ReplaceAllowTeamChoice);

    level thread OnPlayerConnect();
}

OnPlayerConnect()
{
    for(;;)
    {
        level waittill("connected", player); 

        if (!IsDefined(player.pers["autoassign_connected"]) || !player.pers["autoassign_connected"])
        {
            player.pers["autoassign_connected"] = true;

            player [[level._id_2AD5]]();
        }
    }
}

ReplaceAllowTeamChoice()
{   
    return false;
}

// port: replacefunc of CodXe is script function 0x9E; gsc-tool has no name for it.
replacefunc( old, new )
{
    return _func_09E( old, new );
}
