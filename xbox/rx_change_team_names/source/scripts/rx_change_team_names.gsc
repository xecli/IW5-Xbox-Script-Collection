// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of small_scripts/change_team_names.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_change_team_names of the mod rx_change_team_names.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - Fix: the spawn banner still showed the faction name. It reads game["strings"]["allies_name"] / ["axis_name"], not the dvars the original sets, so the port sets those two strings as well (the original does not change the banner on PC either).
// - CodXe calls main() and then init(); this script only has init(), as on Plutonium.

Init()
{
    switch (GetDvar("g_gametype"))
    {
        case "infect":
            ReplaceTeamNames("^1Infected", "^2Survivors");
        break;
        case "dm":
            ReplaceTeamNames("^1Solo", "");
        break;
        default:
            ReplaceTeamNames("^1Team #1", "^1Team #2");
        break;
    }
}

ReplaceTeamNames(axis_name, allies_name)
{
    SetDvar("g_TeamName_Axis", axis_name);
    SetDvar("g_TeamName_Allies", allies_name);

    // port: the banner at spawn does not read the dvars. It shows game["strings"]["<team>_name"],
    // which the game fills from mp/factionTable.csv ("Special Air Service"); set it as well.
    if (axis_name != "")
    {
        game["strings"]["axis_name"] = axis_name;
    }

    if (allies_name != "")
    {
        game["strings"]["allies_name"] = allies_name;
    }
}
