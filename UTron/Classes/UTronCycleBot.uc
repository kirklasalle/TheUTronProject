// ====================================================================
//  UTron.UTronCycleBot
//  Server-authoritative 90-degree AI Light Cycle Rider (v2.0).
//  Detects both BSP arena perimeter walls AND Light-Cycle Wall segments via Trace().
// ====================================================================
class UTronCycleBot extends CyclePawn;

var float NextThinkTime;
var float ThinkInterval;

function PostBeginPlay()
{
    Super.PostBeginPlay();
    bIsPlayer = True;
    if (PlayerReplicationInfo == None)
        PlayerReplicationInfo = Spawn(class'Botpack.BotReplicationInfo', Self);
    if (PlayerReplicationInfo != None)
        PlayerReplicationInfo.PlayerName = "GridRider_" $ string(Rand(90) + 10);
    GotoState('AICycleActive');
}

function float ProbeClearance(rotator ProbeRot)
{
    local vector HitLoc, HitNorm, Dir;
    local Actor HitActor;

    Dir = vector(ProbeRot);
    HitActor = Trace(HitLoc, HitNorm, Location + Dir * 2400.0, Location + Dir * 48.0, True);
    if (HitActor == None)
        return 2400.0;
    return VSize(HitLoc - Location);
}

function ExecuteTurn90(int DirSign)
{
    local rotator NewRot;

    NewRot.Pitch = 0;
    NewRot.Roll = 0;
    NewRot.Yaw = (Rotation.Yaw + DirSign * 16384) & 65535;
    SetRotation(NewRot);
    ViewRotation = NewRot;
    Velocity = vector(NewRot) * GroundSpeed;
    DropWall(Location);
    LastWallSpot = Location;
    DistanceTravelledSinceLastTurn = 0;
}

state AICycleActive
{
    function BeginState()
    {
        SetPhysics(PHYS_Walking);
        bDroppingTrail = True;
        GroundSpeed = BaseArenaSpeed;
        LastWallSpot = Location;
        Velocity = vector(Rotation) * GroundSpeed;
    }

    function Tick(float DeltaTime)
    {
        local float AheadDist, LeftDist, RightDist;
        local rotator LeftRot, RightRot;

        Global.Tick(DeltaTime);
        if (Health <= 0)
            return;

        Velocity = vector(Rotation) * GroundSpeed;
        Acceleration = vector(Rotation) * AccelRate;
        DistanceTravelledSinceLastTurn += VSize(Velocity) * DeltaTime;

        if (bDroppingTrail && VSize(Location - LastWallSpot) >= 64.0)
            DropWall(Location);

        if (Level.TimeSeconds < NextThinkTime || DistanceTravelledSinceLastTurn < 120.0)
            return;

        NextThinkTime = Level.TimeSeconds + ThinkInterval;
        AheadDist = ProbeClearance(Rotation);
        if (AheadDist < 340.0 || (AheadDist < 900.0 && FRand() < 0.08))
        {
            LeftRot = Rotation;
            LeftRot.Yaw = (Rotation.Yaw - 16384) & 65535;
            RightRot = Rotation;
            RightRot.Yaw = (Rotation.Yaw + 16384) & 65535;

            LeftDist = ProbeClearance(LeftRot);
            RightDist = ProbeClearance(RightRot);

            if (LeftDist > RightDist + 40.0)
                ExecuteTurn90(-1);
            else if (RightDist > LeftDist + 40.0)
                ExecuteTurn90(1);
            else if (Rand(2) == 0)
                ExecuteTurn90(1);
            else
                ExecuteTurn90(-1);
        }
    }

    function HitWall(vector HitNormal, Actor WallActor)
    {
        if (Abs(HitNormal.Z) < 0.5)
            TakeDamage(1000, Self, Location, vect(0,0,0), 'DerezWall');
    }
}

defaultproperties
{
    ThinkInterval=0.080000
    BaseArenaSpeed=1200.000000
    GroundSpeed=1200.000000
}
