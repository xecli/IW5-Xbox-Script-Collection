// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of small_scripts/jump_monitor.gsc
// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit 2390033)
// The original repository has no license file.
// All credit for the script goes to Resxt. Script file scripts/rx_jump_monitor of the mod rx_jump_monitor.
// Lines marked "port:" are additions of the port, not the code of the author.
//
// Changes in the port:
// - Fix (everyone exploded about every 8 s, jumping or not): the jump detection is one polling loop now (JumpWatch) instead of three threads linked by notifies. It counts the time on the ground with IsOnGround() and, as a second sign of a jump, upward speed (GetVelocity). Times, sounds and the explosion are the original's.
// - Stock names gsc-tool does not know, written as their numbers: c4death = _id_17AC.
// - CodXe calls main() and then init(); this script only has init(), as on Plutonium.

//#include maps\mp\bots\_bot_utility; // Uncomment if using Bot Warfare
//#include maps\mp\bots\_bot_internal; // Uncomment if using Bot Warfare
#include maps\mp\gametypes\_hud_util;
#include common_scripts\utility;
#include maps\mp\_utility;

Init()
{
    InitJumpMonitor();
}

InitJumpMonitor()
{
    level.jump_monitor_is_monitoring = false; // don't touch, this is used to only start the timer after prematch is over
    level.jump_monitor_bot_wait_time = 3.25;

    level thread OnPlayerConnect();
    level thread OnPrematchOver();
}

OnPlayerConnect()
{
    for (;;)
    {
        level waittill("connected", player);

        player thread OnPlayerSpawned();
    }
}

OnPlayerSpawned()
{
    self endon("disconnect");
    
    for(;;)
    {
        self waittill("changed_kit");

        if (!self IsBot() && level.jump_monitor_is_monitoring)
        {
            self MonitorPlayerJump();
        }
        else if (self IsBot() && level.jump_monitor_is_monitoring)
        {
            self thread MonitorBotJump();
        }
    }
}

MonitorPlayerJump()
{
    // port: the original started MonitorTimer(), MonitorGround() and JumpTimer() here, three threads
    // that talk through notifies. On the console a jump never stopped the timer. One loop does the
    // same job now (JumpWatch, at the end of the file); the three functions are left in, unused.
    self thread JumpWatch();
}

MonitorBotJump()
{
    self endon("disconnect");
    self endon("death");
    
    for(;;)
    {
        wait level.jump_monitor_bot_wait_time;
        //self thread jump(); // Uncomment if using Bot Warfare
    }
}

MonitorTimer()
{
    self endon("disconnect");
    self endon("death");

    for(;;)
    {
        groundStatus = self waittill_any_return("is_on_ground", "is_not_on_ground");

        if (groundStatus == "is_on_ground")
        {
            self thread JumpTimer();
        }
    }
}

MonitorGround()
{
    self endon("disconnect");
    self endon("death");

    while (true)
    {
        if (self IsOnGround() && self.pers["ground_status"] != "on_ground")
        {
            self.pers["ground_status"] = "on_ground";
            self notify("is_on_ground");
        }
        else if (!self IsOnGround() && self.pers["ground_status"] != "not_on_ground")
        {
            self.pers["ground_status"] = "not_on_ground";
            self notify("is_not_on_ground");
        }

        wait 0.01;
    }
}

OnPrematchOver()
{
    for(;;)
    {
        level waittill( "prematch_over" );

        level.jump_monitor_is_monitoring = true;

        foreach (player in level.players)
        {
            if (!player IsBot() && IsReallyAlive(player))
            {
                player MonitorPlayerJump();
            }
            else if (player IsBot() && IsReallyAlive(player))
            {
                player thread MonitorBotJump();
            }
        }
    }
}

JumpTimer()
{
    self endon("disconnect");
    self endon("death");
    self endon("is_not_on_ground");

    time = 7.5;
    soundStartTime = (time / 2);
    tick = 0.25;

    while(time != 0)
    {
        wait tick;
        time -= tick;
        
        if(time <= (soundStartTime) && time != 0)
        {
            self playlocalsound("ui_mp_suitcasebomb_timer");
        }
    }

    self playsound("detpack_explo_default");

    playfx(level._id_17AC, self.origin);

    self suicide();
}

IsBot()
{
    return IsDefined(self.pers["isBot"]) && self.pers["isBot"];
}

// port: one loop per life. The player counts as in the air when IsOnGround() says so or when he moves
// upwards fast (a jump starts at about 270 units per second; walking up a slope stays under 150).
// The time on the ground is counted; a jump sets it back to 0. Same times and sounds as JumpTimer().
JumpWatch()
{
    self notify("jump_watch_restart"); // a class change calls this again: keep one loop
    self endon("jump_watch_restart");
    self endon("disconnect");
    self endon("death");

    limit = 7.5;
    time = 0;
    beep = 0;

    for (;;)
    {
        wait 0.05;

        velocity = self GetVelocity();

        if (!self IsOnGround() || velocity[2] > 150)
        {
            time = 0;
            beep = 0;
            continue;
        }

        time += 0.05;

        if (time >= limit)
        {
            break;
        }

        // from half of the time on, a beep every quarter second
        if (time >= (limit / 2))
        {
            beep += 0.05;

            if (beep >= 0.25)
            {
                beep = 0;
                self playlocalsound("ui_mp_suitcasebomb_timer");
            }
        }
    }

    self playsound("detpack_explo_default");

    playfx(level._id_17AC, self.origin);

    self suicide();
}
