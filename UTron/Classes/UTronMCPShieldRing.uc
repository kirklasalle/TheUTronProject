// ====================================================================
//  UTron.UTronMCPShieldRing
//  Orbiting destructible Barrier Shield sector protecting UTronMCPCoreBoss.
// ====================================================================
class UTronMCPShieldRing extends Actor;

#exec OBJ LOAD FILE=..\Textures\UTrondiscs.utx PACKAGE=UTrondiscs
#exec MESH IMPORT MESH=MCPShield ANIVFILE=MODELS\MCPShield_a.3d DATAFILE=MODELS\MCPShield_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=MCPShield X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=MCPShield SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=MCPShield MESH=MCPShield
#exec MESHMAP SCALE MESHMAP=MCPShield X=0.25 Y=0.25 Z=0.50
#exec MESHMAP SETTEXTURE MESHMAP=MCPShield NUM=0 TEXTURE=UTrondiscs.Base.RedDisc_01

var UTronMCPCoreBoss CoreBoss;
var float OrbitAngleDeg;
var float OrbitRadius;
var float OrbitSpeedDeg;
var int ShieldHealth;
var float RespawnDelay;

function PostBeginPlay()
{
    Super.PostBeginPlay();
    MultiSkins[0] = Texture'UTrondiscs.Base.RedDisc_01';
}

function Tick(float DeltaTime)
{
    local vector NewPos;
    local rotator Facing;
    local float Rad;

    if (CoreBoss == None || CoreBoss.bDeleteMe)
    {
        Destroy();
        return;
    }

    OrbitAngleDeg += OrbitSpeedDeg * DeltaTime;
    if (OrbitAngleDeg >= 360.0)
        OrbitAngleDeg -= 360.0;
    else if (OrbitAngleDeg < 0.0)
        OrbitAngleDeg += 360.0;

    Rad = OrbitAngleDeg * 0.01745329;
    NewPos = CoreBoss.Location;
    NewPos.X += OrbitRadius * Cos(Rad);
    NewPos.Y += OrbitRadius * Sin(Rad);
    SetLocation(NewPos);

    Facing.Yaw = int((OrbitAngleDeg / 360.0) * 65536.0) & 65535;
    SetRotation(Facing);
}

event TakeDamage(int Damage, Pawn EventInstigator, vector HitLocation, vector Momentum, name DamageType)
{
    if (bHidden || Damage <= 0)
        return;

    ShieldHealth -= Damage;
    if (ShieldHealth <= 0)
    {
        bHidden = True;
        SetCollision(False, False, False);
        SetTimer(RespawnDelay, False);
    }
}

function Timer()
{
    if (CoreBoss != None && !CoreBoss.bDeleteMe && CoreBoss.Health > 0)
    {
        ShieldHealth = Default.ShieldHealth;
        bHidden = False;
        SetCollision(True, True, True);
    }
}

defaultproperties
{
    OrbitRadius=210.000000
    OrbitSpeedDeg=75.000000
    ShieldHealth=80
    RespawnDelay=7.000000
    DrawType=DT_Mesh
    Mesh=LodMesh'UTron.MCPShield'
    DrawScale=1.600000
    AmbientGlow=255
    bUnlit=True
    bCollideActors=True
    bBlockActors=True
    bBlockPlayers=True
    bProjTarget=True
    CollisionRadius=42.000000
    CollisionHeight=90.000000
    RemoteRole=ROLE_SimulatedProxy
}
