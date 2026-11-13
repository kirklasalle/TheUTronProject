class CycleLifecycleTest extends Mutator;

var int Failures, Checks;

function Check(bool bPassed, string Description)
{
    Checks++;
    if (!bPassed)
    {
        Failures++;
        Log("[CYCLE TEST] FAIL: " $ Description);
    }
}

function int CountItems(Pawn P, class<Inventory> ItemClass)
{
    local Inventory I;
    local int Count;

    for (I = P.Inventory; I != None; I = I.Inventory)
        if (I.Class == ItemClass)
            Count++;
    return Count;
}

function PostBeginPlay()
{
    Super.PostBeginPlay();
    SetTimer(1.0, False);
}

function Timer()
{
    local CyclePawn Rider;
    local NavigationPoint Start;
    local Inventory Disc, Baton;
    local Weapon OtherWeapon;
    local Actor Blocker;
    local Wall SealedWall;
    local vector HitLocation, HitNormal;
    local float FootHeight;
    local rotator Heading;
    local int Iteration, Direction;
    local bool bReady;

    foreach AllActors(class'NavigationPoint', Start)
    {
        for (Direction = 0; Direction < 4; Direction++)
        {
            Heading.Yaw = Direction * 16384;
            if (Trace(HitLocation, HitNormal, Start.Location + vector(Heading) * 180.0,
                Start.Location, True, vect(36,36,31)) != None)
                continue;
            Rider = Spawn(class'CyclePawn',,, Start.Location, Heading);
            if (Rider != None)
                break;
        }
        if (Rider != None)
            break;
    }
    Check(Rider != None, "fixture spawn");
    if (Rider == None)
    {
        Log("[CYCLE TEST] RESULT: FAIL; no clear fixture location");
        return;
    }

    Rider.Health = 100;
    FootHeight = Rider.Location.Z - Rider.CollisionHeight;
    Rider.GotoState('TrailBike');
    Rider.ExitCycle();
    Check(Rider.bCycleDismounted && Rider.IsInState('PlayerWalking'), "dismount enters walking");
    Check(Abs(Rider.Location.Z - Rider.CollisionHeight - FootHeight) < 0.1,
        "dismount retains floor height");
    Check(Rider.DrawScale == class'UTron.Flynn'.Default.DrawScale
        && Rider.GroundSpeed == class'UTron.UTronTournamentPlayer'.Default.GroundSpeed,
        "on-foot scale and movement");
    Disc = Rider.FindInventoryType(class'UTron.DeadlyDisc');
    Baton = Rider.FindInventoryType(class'CycleBaton');
    Check(Disc != None && Baton != None, "disc and baton inventory");
    Check(Rider.Weapon == Disc, "dismount equips default disc");
    if (Baton == None || Disc == None || !Rider.bCycleDismounted)
    {
        Rider.Destroy();
        Log("[CYCLE TEST] RESULT: FAIL; dismount fixture incomplete");
        return;
    }
    Check(Weapon(Baton).PlayerViewMesh != None && Weapon(Baton).PickupViewMesh != None
        && Weapon(Baton).ThirdPersonMesh != None && Baton.MultiSkins[0] != None
        && !Weapon(Baton).bHideWeapon, "baton placeholder mesh/material bindings");
    Check(!Rider.TryMountCycle(), "disc selection cannot mount");
    Rider.ExitCycle();
    Rider.EnterCycle();
    Check(Rider.bCycleDismounted, "exit/enter commands do not bypass baton");

    Rider.Weapon = Weapon(Baton);
    Rider.SetPhysics(PHYS_Walking);
    Rider.ViewRotation = Heading;
    Blocker = Spawn(class'CycleMountBlocker',,,
        Rider.Location + vector(Heading) * 75.0);
    Check(Blocker != None, "blocking fixture spawn");
    if (Blocker != None)
    {
        Check(!Rider.TryMountCycle() && Rider.bCycleDismounted, "blocked mount rejected");
        Check(Rider.FindInventoryType(class'CycleBaton') == Baton
            && Rider.Weapon == Baton, "blocked mount retains selected baton");
        Blocker.Destroy();
    }
    for (Direction = 0; Direction < 4; Direction++)
    {
        Rider.ApplyTeamSkin(Direction);
        Check(Rider.OnFootSkins[Direction * 4] != None
            && Rider.OnFootSkins[Direction * 4 + 1] != None
            && Rider.OnFootSkins[Direction * 4 + 2] != None
            && Rider.OnFootSkins[Direction * 4 + 3] != None
            && Rider.MultiSkins[0] == Rider.OnFootSkins[Direction * 4]
            && Rider.MultiSkins[3] == Rider.OnFootSkins[Direction * 4 + 3],
            "on-foot team skin " $ Direction);
    }

    OtherWeapon = Spawn(class'UTron.MPLP');
    Check(OtherWeapon != None, "extra weapon fixture");
    if (OtherWeapon != None)
        OtherWeapon.GiveTo(Rider);

    for (Iteration = 0; Iteration < 20; Iteration++)
    {
        Rider.Weapon = Weapon(Baton);
        Rider.SetPhysics(PHYS_Walking);
        Rider.ViewRotation = Heading;
        Weapon(Baton).Fire(0);
        bReady = !Rider.bCycleDismounted && Rider.IsInState('TrailBike');
        Check(bReady, "baton Fire mounts iteration " $ Iteration);
        if (!bReady)
            break;
        Check(Abs(Rider.Location.Z - Rider.CollisionHeight - FootHeight) < 0.1,
            "mount retains floor height");
        Check(Rider.DrawScale == Rider.Default.DrawScale
            && Rider.CollisionRadius == Rider.Default.CollisionRadius,
            "mounted appearance and collision");
        Check(Rider.FindInventoryType(class'UTron.DeadlyDisc') == Disc, "mount retains disc");
        if (Iteration == 0)
        {
            SealedWall = Spawn(class'UTron.Wall');
            Check(SealedWall != None, "active trail fixture spawn");
            Rider.ActiveWall = SealedWall;
        }
        Rider.ExitCycle();
        if (Iteration == 0 && SealedWall != None)
        {
            Check(Rider.ActiveWall == None && !SealedWall.bDeleteMe,
                "dismount seals rather than destroys active trail");
            SealedWall.Destroy();
        }
        Check(Rider.bCycleDismounted && Rider.IsInState('PlayerWalking'), "repeat dismount");
        Check(CountItems(Rider, class'CycleBaton') == 1, "exactly one baton");
        Check(CountItems(Rider, class'UTron.DeadlyDisc') == 1, "exactly one disc");
        Check(OtherWeapon == None || Rider.FindInventoryType(class'UTron.MPLP') == OtherWeapon,
            "unrelated inventory retained");
    }
    Rider.Weapon = Weapon(Baton);
    Rider.SetPhysics(PHYS_Falling);
    Check(!Rider.TryMountCycle() && Rider.bCycleDismounted, "falling mount rejected");
    Rider.SetPhysics(PHYS_Walking);
    Rider.Health = 0;
    Check(!Rider.TryMountCycle() && Rider.bCycleDismounted, "dead mount rejected");
    Rider.Health = 100;
    Rider.GotoState('Dying');
    Check(!Rider.TryMountCycle(), "dying-state mount rejected");
    Rider.Destroy();

    if (Failures == 0)
        Log("[CYCLE TEST] RESULT: PASS; checks=" $ Checks $ "; cycles=20");
    else
        Log("[CYCLE TEST] RESULT: FAIL; failures=" $ Failures $ "; checks=" $ Checks);
}
