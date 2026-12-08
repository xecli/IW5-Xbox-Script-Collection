// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of small_scripts/kill_players_under_map.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_kill_players_under_map of the mod rx_kill_players_under_map.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - The debug Print of the height (every frame, PC console) is replaced by a line in the message feed twice a second, only when the dvar rx_undermap_show is 1.
// - CodXe calls main() and then init(); this script only has init(), as on Plutonium.

Init()
{
    out_of_map_y = GetOutOfMapValue(GetDvar("mapname"));
    
    level thread OnPlayerConnect(out_of_map_y);
}
OnPlayerConnect(out_of_map_y)
{
    for(;;)
    {
        level waittill("connected", player);

        player thread OnPlayerSpawned(out_of_map_y);
    }
}

OnPlayerSpawned(out_of_map_y)
{
    level endon("game_ended");
    self endon("disconnect");

    for(;;)
    {
        self waittill("spawned_player");

        while (true)
        {
            if (IsDefined(self.origin[2]))
            {
                // port: Print() does nothing in the retail game. The height is shown twice a second when rx_undermap_show is 1.
                if (GetDvarInt("rx_undermap_show") && (GetTime() % 500) < 50)
                {
                    self IPrintLn("z " + self.origin[2]);
                }

                if (self.origin[2] < out_of_map_y)
                {
                    self Suicide();
                }
            }

            wait 0.01;
        }
    }
}

GetOutOfMapValue(map_name)
{
    switch (map_name)
    {
        case "mp_showdown_sh":
        return -318;

        case "mp_bog":
        return -766;

        default:
        return -999999;
    }
}
