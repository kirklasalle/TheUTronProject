//=============================================================================
// UTronLightCycleTrailSegment
// Clean-Core v2.0 Planar Light-Wall Ribbon Segment (CRIT-09 Fixed).
// Replaces the broken circular SetCollisionSize(Length*0.5, 48.0) cylinder
// and dynamic light thrashing with exact point-to-segment planar collision!
//=============================================================================
class UTronLightCycleTrailSegment extends Actor;

var Actor OwnerCycle;
var Pawn TrailInstigator;
var float SpawnTime;
var vector StartPoint;
var vector EndPoint;
var float SegmentLength;

replication
{
    reliable if (Role == ROLE_Authority)
        StartPoint, EndPoint, SegmentLength;
}

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    SpawnTime = Level.TimeSeconds;
    Skins[0] = Texture'UTron2004.BlueTexture';
    SetCollisionSize(24.0, 48.0);
    SetCollision(True, False, False);
}

simulated function UpdateSegment(vector Start, vector End)
{
    local vector MidPoint, Scale3D;
    local rotator Rot;

    StartPoint = Start;
    EndPoint = End;
    MidPoint = (Start + End) * 0.5;
    SegmentLength = VSize(End - Start);

    SetLocation(MidPoint);
    if (SegmentLength > 1.0)
    {
        Rot = rotator(End - Start);
        SetRotation(Rot);
    }

    Scale3D.X = FMax(0.05, SegmentLength / 64.0);
    Scale3D.Y = 0.06;
    Scale3D.Z = 0.85;
    SetDrawScale3D(Scale3D);
}

function float PointToSegmentDist2D(vector P)
{
    local vector AB, AP, Closest;
    local float LenSq, T;

    AB = EndPoint - StartPoint;
    AB.Z = 0.0;
    AP = P - StartPoint;
    AP.Z = 0.0;

    LenSq = (AB.X * AB.X) + (AB.Y * AB.Y);
    if (LenSq <= 1.0)
        return VSize(AP);

    T = FClamp(((AP.X * AB.X) + (AP.Y * AB.Y)) / LenSq, 0.0, 1.0);
    Closest = StartPoint + AB * T;
    Closest.Z = P.Z;
    return VSize(P - Closest);
}

function Tick(float DeltaTime)
{
    local Controller C;
    local Pawn P;
    local float HitThreshold;

    Super.Tick(DeltaTime);

    if (Role < ROLE_Authority || SegmentLength < 8.0)
        return;

    for (C = Level.ControllerList; C != None; C = C.NextController)
    {
        P = C.Pawn;
        if (P == None || P.Health <= 0 || !P.bCanBeDamaged)
            continue;
        if (P == OwnerCycle && (Level.TimeSeconds - SpawnTime) < 0.45)
            continue;
        if (Abs(P.Location.Z - Location.Z) > (P.CollisionHeight + 52.0))
            continue;

        HitThreshold = P.CollisionRadius + 16.0;
        if (PointToSegmentDist2D(P.Location) <= HitThreshold)
        {
            P.TakeDamage(10000.0, TrailInstigator, P.Location, vect(0,0,0), class'UTronDamTypeLightWall');
            Spawn(class'XEffects.ShockExplosionCore',,, P.Location);
        }
    }
}

defaultproperties
{
    DrawType=DT_StaticMesh
    StaticMesh=StaticMesh'XGame_rc.BallMesh'
    DrawScale3D=(X=1.000000,Y=0.060000,Z=0.850000)
    bCollideActors=True
    bCollideWorld=False
    bBlockActors=False
    bBlockPlayers=False
    bBlockProjectiles=True
    bUnlit=True
    AmbientGlow=255
    bDynamicLight=False
    bAlwaysRelevant=True
    RemoteRole=ROLE_SimulatedProxy
}
