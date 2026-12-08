// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of small_scripts/anti_hardscope.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_anti_hardscope of the mod rx_anti_hardscope.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - CodXe calls main() and then init(); this script only has init(), as on Plutonium.

//#include maps\mp\bots\_bot_utility; // Uncomment if using Bot Warfare

Init()
{
    level thread OnPlayerConnect();
}

OnPlayerConnect()
{
    for(;;)
    {
        level waittill("connected", player);

        // Uncomment if using Bot Warfare
        /*if (!player IsBot())
        {
            player thread OnPlayerSpawned();
        }*/

        player thread OnPlayerSpawned(); // Remove/comment if using Bot Warfare
    }
}

OnPlayerSpawned()
{
    self endon("disconnect");

    for(;;)
    {
        self waittill("spawned_player");

        self.pers["allow_ads"] = true;

        self thread AntiHardscope();
    }
}

AntiHardscope()
{
    self endon("disconnect");
    self endon("death");

    while (true)
    {
        if (self PlayerAds() >= 0.75)
        {
            wait 0.65;

            if (self PlayerAds() >= 0.75)
            {
                self IPrintLn("^1Hardscoping is not allowed");
                self AllowAds(false);
                self.pers["allow_ads"] = false;
            }
        }
        else if (self PlayerAds() < 0.75 && self.pers["allow_ads"] == false && self AdsButtonPressed() == false)
        {
            self.pers["allow_ads"] = true;
            self AllowAds(true);
        }

        wait 0.01;
    }
}

IsBot()
{
    //return IsDefined(self.pers["isBot"]) && self.pers["isBot"]; // Uncomment if using Bot Warfare
}
