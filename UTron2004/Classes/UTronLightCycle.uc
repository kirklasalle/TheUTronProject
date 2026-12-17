//=============================================================================
// UTronLightCycle
// Clean-Core v2.0 90-Degree Orthogonal Light Cycle for UT2004 (CRIT-09 Fixed).
// - FIFO-bounded trail wall history (MaxTrailSegments = 120)
// - Authoritative ServerTurn90 RPC for dedicated servers
// - Authentic UTron CYCLEengine, CYCLEcycturn, CYCLEstart, and SFXDeRez sounds
//=============================================================================
class UTronLightCycle extends ONSVehicle
    config(User);

var int HeadingYaw;
var float TurnCooldown;
var float CycleSpeed;
var float BoostSpeed;
var bool bBoosting;
var int MaxTrailSegments;
var vector LastCornerLocation;
var UTronLightCycleTrailSegment CurrentSegment;
var array<UTronLightCycleTrailSegment> TrailHistory;

replication
{
    reliable if (Role < ROLE_Authority)
        ServerTurn90;
    reliable if (Role == ROLE_Authority)
        HeadingYaw;
}

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    HeadingYaw = (Rotation.Yaw + 8192) & 49152;
    LastCornerLocation = Location;
    Skins[0] = Texture'UTron2004.BlueDisc_01';
    if (Role == ROLE_Authority)
        StartNewTrailSegment();
}

function ServerTurn90(int Dir)
{
    if (TurnCooldown > 0.0 || Driver == None)
        return;

    if (Dir < 0)
        HeadingYaw = (HeadingYaw - 16384) & 65535;
    else
        HeadingYaw = (HeadingYaw + 16384) & 65535;

    TurnCooldown = 0.20;
    PlaySound(Sound'UTron2004.CYCLEcycturn', SLOT_Misc, 1.4,, 600.0);
    StartNewTrailSegment();
}

function StartNewTrailSegment()
{
    // Evict oldest trail segment when FIFO cap is reached (CRIT-09)
    while (TrailHistory.Length >= MaxTrailSegments && MaxTrailSegments > 0)
    {
        if (TrailHistory[0] != None)
            TrailHistory[0].Destroy();
        TrailHistory.Remove(0, 1);
    }

    CurrentSegment = Spawn(class'UTronLightCycleTrailSegment', self,, Location, rot(0,0,0));
    if (CurrentSegment != None)
    {
        CurrentSegment.OwnerCycle = self;
        CurrentSegment.TrailInstigator = Driver;
        CurrentSegment.UpdateSegment(Location, Location);
        TrailHistory[TrailHistory.Length] = CurrentSegment;
        LastCornerLocation = Location;
    }
}

simulated function Destroyed()
{
    local int i;
    for (i = 0; i < TrailHistory.Length; i++)
    {
        if (TrailHistory[i] != None)
            TrailHistory[i].Destroy();
    }
    TrailHistory.Length = 0;
    Super.Destroyed();
}

simulated function Died(Controller Killer, class<DamageType> damageType, vector HitLocation)
{
    PlaySound(Sound'UTron2004.SFXDeRez', SLOT_Pain, 2.0,, 800.0);
    Spawn(class'XEffects.ShockExplosionCore',,, Location);
    Super.Died(Killer, damageType, HitLocation);
}

simulated function Tick(float DeltaTime)
{
    local rotator TargetRot;
    local vector MoveVec;
    local float CurrentForwardSpeed;

    Super.Tick(DeltaTime);

    if (TurnCooldown > 0)
        TurnCooldown -= DeltaTime;

    if (Driver != None)
    {
        if (TurnCooldown <= 0.0)
        {
            if (Steering < -0.3 || (PlayerController(Controller) != None && PlayerController(Controller).aStrafe < -0.3))
            {
                if (Role == ROLE_Authority)
                    ServerTurn90(-1);
                else
                {
                    TurnCooldown = 0.20;
                    ServerTurn90(-1);
                }
            }
            else if (Steering > 0.3 || (PlayerController(Controller) != None && PlayerController(Controller).aStrafe > 0.3))
            {
                if (Role == ROLE_Authority)
                    ServerTurn90(1);
                else
                {
                    TurnCooldown = 0.20;
                    ServerTurn90(1);
                }
            }
        }

        bBoosting = (Throttle > 0.5);
        if (bBoosting)
            CurrentForwardSpeed = BoostSpeed;
        else
            CurrentForwardSpeed = CycleSpeed;

        TargetRot = rot(0, 0, 0);
        TargetRot.Yaw = HeadingYaw;
        SetRotation(TargetRot);

        MoveVec = Vector(TargetRot) * CurrentForwardSpeed;
        Velocity.X = MoveVec.X;
        Velocity.Y = MoveVec.Y;

        if (Role == ROLE_Authority && CurrentSegment != None)
            CurrentSegment.UpdateSegment(LastCornerLocation, Location);
    }
}

defaultproperties
{
    VehicleNameString="UTron Light Cycle"
    VehiclePositionString="in a Light Cycle"
    VehicleDescription="The iconic high-speed Light Cycle from TRON. Travels at extreme velocities and executes strict instantaneous 90-degree orthogonal snap turns, leaving a fatal planar light wall barrier in its wake."
    CycleSpeed=1800.000000
    BoostSpeed=2600.000000
    MaxTrailSegments=120
    Health=300
    HealthMax=300
    DrawType=DT_Mesh
    Mesh=SkeletalMesh'ONSVehicles-A.HoverBike'
    DrawScale=1.200000
    AmbientGlow=255
    bUnlit=True
    bDynamicLight=False
    SoundVolume=200
    SoundRadius=600.000000
    IdleSound=Sound'UTron2004.CYCLEengine'
    StartUpSound=Sound'UTron2004.CYCLEstart'
    TPCamDistance=380.000000
    TPCamLookat=(X=-20.000000,Y=0.000000,Z=40.000000)
    TPCamWorldOffset=(X=0.000000,Y=0.000000,Z=80.000000)
}
