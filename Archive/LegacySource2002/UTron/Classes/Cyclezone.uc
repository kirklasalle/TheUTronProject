// ============================================================
// koth.kothZone
// ============================================================

class CycleZone extends UTronZoneInfo;

// ActorEntered() is called whenever an actor enters the zone
// and we use it here to log the time so that we can calculate
// the total time spent in the zone when the actor leaves.
event ActorEntered( actor Other )
{
  // These are just some vars to save us from extra typing :)
  local CyclePlayerReplicationInfo cPRI;
  local CycleBotReplicationInfo cBRI;

  // Okay, if they are a player and have the right replication
  // info we set the time they entered and set bIsInZone to
  // true.  The code is the same for bots, except since they
  // have a different replication info class than players we
  // have to special handle it.
  if (Other.IsA('PlayerPawn'))
  {
    if (PlayerPawn(Other).PlayerReplicationInfo.IsA('CyclePlayerReplicationInfo'))
    {
      cPRI = CyclePlayerReplicationInfo(PlayerPawn(Other).PlayerReplicationInfo);
      cPRI.ZoneEnterTime = Level.TimeSeconds;
      BroadcastMessage(cPRI.PlayerName$" transported to the grid.");
      cPRI.bIsInZone = true;
    }
  } else if (Other.IsA('Bot'))
  {
    if (Bot(Other).PlayerReplicationInfo.IsA('CycleBotReplicationInfo'))
    {
      cBRI = CycleBotReplicationInfo(Bot(Other).PlayerReplicationInfo);
      cBRI.ZoneEnterTime = Level.TimeSeconds;

      BroadcastMessage(cBRI.PlayerName$" transported to the grid.");
      cBRI.bIsInZone = true;
    }
  }

  // Always be sure to call the parent's version of the function
  // unless we want to break things.
  Super.ActorEntered(Other);
}

// ActorLeaving() is called when an actor leaves the zone, and
// here we calculate the time they spent in the zone and set their
// TotalTime.  Note that when a player dies they don't leave the
// zone until they actually respawn, so we have to check for
// death in kothGame so that a player can't just sit and rack
// up kothTime waiting to respawn.
event ActorLeaving( actor Other )
{
  local CyclePlayerReplicationInfo cPRI;
  local CycleBotReplicationInfo cBRI;

  // If they are a player and have the right replication info
  // just add the difference from when they entered and left
  // to the total time, and then reset everything.  Same code
  // for bots, just have to special handle it.
  if (Other.IsA('PlayerPawn'))
  {
    if (PlayerPawn(Other).PlayerReplicationInfo.IsA('CyclePlayerReplicationInfo'))
    {
      cPRI = CyclePlayerReplicationInfo(PlayerPawn(Other).PlayerReplicationInfo);
      if (cPRI.ZoneEnterTime != 0)
        cPRI.ZoneExitTime = Level.TimeSeconds;
      cPRI.TotalTime += cPRI.ZoneExitTime - cPRI.ZoneEnterTime;
      cPRI.ZoneExitTime = 0;
      cPRI.ZoneEnterTime = 0;
      cPRI.bIsInZone = false;
      BroadcastMessage(cPRI.PlayerName$" left with "$cPRI.TotalTime$" total time.");
    }
  }
  else if (Other.IsA('Bot'))
  {
    if (Bot(Other).PlayerReplicationInfo.IsA('CycleBotReplicationInfo'))
    {
      cBRI = CycleBotReplicationInfo(Bot(Other).PlayerReplicationInfo);
      if (cBRI.ZoneEnterTime != 0)
        cBRI.ZoneExitTime = Level.TimeSeconds;
      cBRI.TotalTime += cBRI.ZoneExitTime - cBRI.ZoneEnterTime;
      cBRI.ZoneExitTime = 0;
      cBRI.ZoneEnterTime = 0;
      cBRI.bIsInZone = false;
      BroadcastMessage(cBRI.PlayerName$" left with "$cBRI.TotalTime$" total time.");
    }
  }

  Super.ActorLeaving(Other);
}

defaultproperties
{
}
