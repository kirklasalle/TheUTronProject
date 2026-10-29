class UTronLightCycle extends ONSVehicle
    config(User);

var int HeadingYaw;
var float TurnCooldown;
var float CycleSpeed;
var float BoostSpeed;
var bool bBoosting;
var vector LastCornerLocation;
var UTronLightCycleTrailSegment CurrentSegment;
var array<UTronLightCycleTrailSegment> TrailHistory;

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    HeadingYaw = (Rotation.Yaw + 8192) & 49152; // Snap initial heading to nearest 90 degrees (0, 16384, 32768, 49152)
    LastCornerLocation = Location;
    StartNewTrailSegment();
}

function StartNewTrailSegment()
{
    CurrentSegment = Spawn(class'UTronLightCycleTrailSegment', self,, Location, rot(0,0,0));
    if (CurrentSegment != None)
    {
        CurrentSegment.OwnerCycle = self;
        CurrentSegment.TrailInstigator = Driver;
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
        {
            TrailHistory[i].Destroy();
        }
    }
    Super.Destroyed();
}

simulated function Died(Controller Killer, class<DamageType> damageType, vector HitLocation)
{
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
    {
        TurnCooldown -= DeltaTime;
    }

    if (Driver != None)
    {
        // Check for Discrete 90-Degree Orthogonal Turns (Movie & Arcade Accurate)
        if (TurnCooldown <= 0.0)
        {
            if (Steering < -0.3 || (PlayerController(Controller) != None && PlayerController(Controller).aStrafe < -0.3))
            {
                // Turn Left 90 Degrees
                HeadingYaw = (HeadingYaw - 16384) & 65535;
                TurnCooldown = 0.22;
                PlaySound(Sound'WeaponSounds.ShockRifle.ShockRifleAltFire', SLOT_Misc, 1.2,, 500.0);
                StartNewTrailSegment();
            }
            else if (Steering > 0.3 || (PlayerController(Controller) != None && PlayerController(Controller).aStrafe > 0.3))
            {
                // Turn Right 90 Degrees
                HeadingYaw = (HeadingYaw + 16384) & 65535;
                TurnCooldown = 0.22;
                PlaySound(Sound'WeaponSounds.ShockRifle.ShockRifleAltFire', SLOT_Misc, 1.2,, 500.0);
                StartNewTrailSegment();
            }
        }

        bBoosting = (Throttle > 0.5);
        if (bBoosting)
        {
            CurrentForwardSpeed = BoostSpeed;
        }
        else
        {
            CurrentForwardSpeed = CycleSpeed;
        }

        TargetRot = rot(0, 0, 0);
        TargetRot.Yaw = HeadingYaw;
        SetRotation(TargetRot);

        MoveVec = Vector(TargetRot) * CurrentForwardSpeed;
        Velocity.X = MoveVec.X;
        Velocity.Y = MoveVec.Y;

        // Update active light wall segment
        if (CurrentSegment != None)
        {
            CurrentSegment.UpdateSegment(LastCornerLocation, Location);
        }
    }
}

simulated function Bump(Actor Other)
{
    if (Other.IsA('UTronLightCycleTrailSegment'))
    {
        TakeDamage(10000.0, None, Location, vect(0,0,0), class'UTronDamTypeLightWall');
    }
    Super.Bump(Other);
}

defaultproperties
{
    VehicleNameString="UTron Light Cycle"
    VehiclePositionString="in a Light Cycle"
    VehicleDescription="The iconic high-speed Light Cycle from TRON. Travels at extreme velocities and executes strict instantaneous 90-degree orthogonal snap turns, leaving a fatal light wall barrier in its wake."
    CycleSpeed=1800.000000
    BoostSpeed=2600.000000
    Health=300
    HealthMax=300
    DrawType=DT_Mesh
    Mesh=SkeletalMesh'ONSVehicles-A.HoverBike'
    DrawScale=1.200000
    AmbientGlow=255
    bUnlit=True
    bDynamicLight=True
    LightType=LT_Steady
    LightEffect=LE_NonIncidence
    LightBrightness=255.000000
    LightHue=140
    LightSaturation=20
    LightRadius=10.000000
    SoundVolume=180
    SoundRadius=600.000000
    IdleSound=Sound'WeaponSounds.ShockRifle.ShockRifleFire'
    TPCamDistance=380.000000
    TPCamLookat=(X=-20.000000,Y=0.000000,Z=40.000000)
    TPCamWorldOffset=(X=0.000000,Y=0.000000,Z=80.000000)
}
