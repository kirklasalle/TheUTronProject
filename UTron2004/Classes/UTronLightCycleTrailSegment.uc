class UTronLightCycleTrailSegment extends Actor;

var Actor OwnerCycle;
var Pawn TrailInstigator;
var float SpawnTime;
var vector StartPoint;
var vector EndPoint;

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    SpawnTime = Level.TimeSeconds;
    SetCollision(true, true, true);
}

simulated function UpdateSegment(vector Start, vector End)
{
    local vector MidPoint;
    local float Length;
    local rotator Rot;

    StartPoint = Start;
    EndPoint = End;
    MidPoint = (Start + End) * 0.5;
    Length = VSize(End - Start);

    SetLocation(MidPoint);
    Rot = rotator(End - Start);
    SetRotation(Rot);

    SetCollisionSize(Length * 0.5, 48.0);
}

simulated function Touch(Actor Other)
{
    if (Other == OwnerCycle && (Level.TimeSeconds - SpawnTime) < 0.4)
    {
        return; // Grace period for the bike currently laying this segment
    }

    if (Other != None && Other.bCanBeDamaged)
    {
        Other.TakeDamage(10000.0, TrailInstigator, Location, vect(0,0,0), class'UTronDamTypeLightWall');
        Spawn(class'XEffects.ShockExplosionCore',,, Location);
    }
}

defaultproperties
{
    DrawType=DT_StaticMesh
    StaticMesh=StaticMesh'XGame_rc.BallMesh'
    DrawScale3D=(X=1.000000,Y=0.080000,Z=0.800000)
    bCollideActors=True
    bCollideWorld=False
    bBlockActors=True
    bBlockPlayers=True
    bBlockProjectiles=True
    bUnlit=True
    AmbientGlow=255
    bDynamicLight=True
    LightType=LT_Steady
    LightEffect=LE_NonIncidence
    LightBrightness=255.000000
    LightHue=140
    LightSaturation=20
    LightRadius=8.000000
    bAlwaysRelevant=True
    RemoteRole=ROLE_SimulatedProxy
}
