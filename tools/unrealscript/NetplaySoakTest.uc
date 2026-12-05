class NetplaySoakTest extends Mutator;

var int Checks, Failures;

function Check(bool bPassed, string Description)
{
    Checks++;
    if (!bPassed)
    {
        Failures++;
        Log("[NETPLAY SOAK] FAIL: " $ Description);
    }
}

function PostBeginPlay()
{
    Super.PostBeginPlay();
    SetTimer(1.0, False);
}

function Timer()
{
    local vector Offsets[4];
    local NavigationPoint Start;
    local CyclePawn Riders[4];
    local IOPortHarness PortActor;
    local Wall W;
    local int RIdx, Count, SpawnedCount;
    local float BaseSpd;

    Offsets[0] = vect(0, 0, 60);
    Offsets[1] = vect(256, 0, 60);
    Offsets[2] = vect(-256, 0, 60);
    Offsets[3] = vect(0, 256, 60);

    foreach AllActors(class'NavigationPoint', Start)
    {
        for (RIdx = 0; RIdx < 4; RIdx++)
        {
            if (SpawnedCount >= 4)
                break;
            Riders[SpawnedCount] = Spawn(class'UTron.CyclePawn',,,
                Start.Location + Offsets[RIdx], rot(0,0,0));
            if (Riders[SpawnedCount] != None)
                SpawnedCount++;
        }
        if (SpawnedCount >= 4)
            break;
    }

    Check(SpawnedCount == 4, "spawned 4 CyclePawn riders (got " $ SpawnedCount $ ")");

    for (RIdx = 0; RIdx < SpawnedCount; RIdx++)
    {
        if (Riders[RIdx].PlayerReplicationInfo != None)
            Riders[RIdx].PlayerReplicationInfo.Team = 0;
        Riders[RIdx].Health = 100;
        Riders[RIdx].BaseArenaSpeed = 1400.0;
        Riders[RIdx].GotoState('TrailBike');
        BaseSpd = Riders[RIdx].BaseArenaSpeed;

        // Exercise ServerSetCycleSpeed modes: 1 (Turbo), 2 (Airbrake), 0 (Cruise)
        Riders[RIdx].ServerSetCycleSpeed(1, 1);
        Check(Riders[RIdx].bTurboBoost && !Riders[RIdx].bAirBrake
            && Riders[RIdx].GroundSpeed > BaseSpd, "rider " $ RIdx $ " turbo boost speed");

        Riders[RIdx].ServerSetCycleSpeed(2, -1);
        Check(!Riders[RIdx].bTurboBoost && Riders[RIdx].bAirBrake
            && Riders[RIdx].GroundSpeed < BaseSpd, "rider " $ RIdx $ " airbrake speed");

        Riders[RIdx].ServerSetCycleSpeed(0, 0);
        Check(!Riders[RIdx].bTurboBoost && !Riders[RIdx].bAirBrake
            && Abs(Riders[RIdx].GroundSpeed - BaseSpd) < 0.1, "rider " $ RIdx $ " base speed");

        // Exercise ServerToggleCycleWall
        Riders[RIdx].ServerToggleCycleWall();
        Check(!Riders[RIdx].bDroppingTrail, "rider " $ RIdx $ " trail toggled OFF");
        Riders[RIdx].ServerToggleCycleWall();
        Check(Riders[RIdx].bDroppingTrail, "rider " $ RIdx $ " trail toggled ON");

        // Drop 160 wall segments (exceeding MaxTrailWalls=120) and verify bounded list
        Riders[RIdx].LastWallSpot = Riders[RIdx].Location;
        Riders[RIdx].DropWall(Riders[RIdx].Location + vect(20480, 0, 0));
        Check(Riders[RIdx].TrailWallCount == Riders[RIdx].MaxTrailWalls,
            "rider " $ RIdx $ " trail capped at MaxTrailWalls (" $ Riders[RIdx].TrailWallCount $ ")");
        Check(Riders[RIdx].TrailHead != None && Riders[RIdx].TrailTail != None,
            "rider " $ RIdx $ " trail list populated");

        Riders[RIdx].DestroyWalls();
        Check(Riders[RIdx].TrailWallCount == 0
            && Riders[RIdx].TrailHead == None
            && Riders[RIdx].TrailTail == None,
            "rider " $ RIdx $ " DestroyWalls resets linked list");
    }

    for (RIdx = 0; RIdx < SpawnedCount; RIdx++)
        if (Riders[RIdx] != None)
            Riders[RIdx].Destroy();

    // Clean up any fading walls spawned during the soak check
    Count = 0;
    foreach AllActors(class'UTron.Wall', W)
    {
        if (W.IsInState('FadingOut'))
            Count++;
        W.Destroy();
    }
    Check(Count > 0, "fading walls generated and cleaned");

    // Verify SEC-06 UTronIOPort destination allow-list policy
    PortActor = Spawn(class'UTronNetSoak.IOPortHarness');
    Check(PortActor != None, "spawn UTronIOPort");
    if (PortActor != None)
    {
        PortActor.bAllowExternalTravel = False;
        Check(PortActor.IsAllowedDestination("DDA-UTron4-BETA1?Game=UTron.UTronDDA"),
            "allow local map URL");
        Check(PortActor.IsAllowedDestination("#LocalPortal"),
            "allow intra-level tag");
        Check(PortActor.IsAllowedDestination("127.0.0.1:7777"),
            "allow loopback IP");
        Check(PortActor.IsAllowedDestination("unreal://localhost:7777/UTronIntro.unr"),
            "allow unreal://localhost");
        Check(!PortActor.IsAllowedDestination("unreal://evil.example.com:7777/Map"),
            "block unapproved external domain");
        Check(!PortActor.IsAllowedDestination("203.0.113.5:7777"),
            "block unapproved external IP");
        Check(!PortActor.IsAllowedDestination("http://evil.example.com/payload"),
            "block non-unreal URI scheme");
        Check(!PortActor.IsAllowedDestination("..\\System\\Map.unr"),
            "block backslash traversal");
        Check(!PortActor.IsAllowedDestination("Map" $ Chr(10) $ "Inject"),
            "block control character");
        PortActor.AllowedHosts[0] = "grid.utron.local";
        Check(PortActor.IsAllowedDestination("unreal://grid.utron.local:7777/UTronIntro"),
            "allow explicitly configured AllowedHosts[0]");
        PortActor.Destroy();
    }

    if (Failures == 0)
        Log("[NETPLAY SOAK] RESULT: PASS; checks=" $ Checks $ "; failures=0");
    else
        Log("[NETPLAY SOAK] RESULT: FAIL; checks=" $ Checks $ "; failures=" $ Failures);
}
