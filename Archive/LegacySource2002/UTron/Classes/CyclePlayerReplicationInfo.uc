// ============================================================
// CyclePlayerReplicationInfo
// ============================================================

class CyclePlayerReplicationInfo extends UTronPRI; 

// These are the new variables we need for LightCycle
// TotalTime being the total time tallied after leaving
// the kothZone, ZoneEnterTime is set when we entered
// the zone, and ZoneExitTime is set when we left.
// bIsInZone is just a boolean to determine if we need
// to calculate the latest time in the Hud/Scoreboard,
// or if we can just use TotalTime
var float TotalTime;         // in seconds
var float ZoneEnterTime;
var float ZoneExitTime;
var bool bIsInZone;

defaultproperties
{
      TotalTime=0.000000
      ZoneEnterTime=0.000000
      ZoneExitTime=0.000000
      bIsInZone=False
}
