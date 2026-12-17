// ====================================================================
//  UTron.UTronMCPCoreBoss
//  Master Control Program Boss (Game 4 of UTron Arcade Classic & Redigitized).
//  32-frame animated Cyber-Cone + Face surrounded by 8 rotating shield blocks.
// ====================================================================
class UTronMCPCoreBoss extends Pawn;

#exec OBJ LOAD FILE=..\Textures\UTrondiscs.utx PACKAGE=UTrondiscs
#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax PACKAGE=UTronMedia1
#exec MESH IMPORT MESH=MCPCore ANIVFILE=MODELS\MCPCore_a.3d DATAFILE=MODELS\MCPCore_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=MCPCore X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=MCPCore SEQ=All   STARTFRAME=0  NUMFRAMES=32 RATE=12
#exec MESH SEQUENCE MESH=MCPCore SEQ=Pulse STARTFRAME=0  NUMFRAMES=16 RATE=10
#exec MESH SEQUENCE MESH=MCPCore SEQ=Speak STARTFRAME=16 NUMFRAMES=16 RATE=14
#exec MESHMAP NEW MESHMAP=MCPCore MESH=MCPCore
#exec MESHMAP SCALE MESHMAP=MCPCore X=0.35 Y=0.35 Z=0.70
#exec MESHMAP SETTEXTURE MESHMAP=MCPCore NUM=0 TEXTURE=UTrondiscs.Base.RedDisc_01
#exec MESHMAP SETTEXTURE MESHMAP=MCPCore NUM=1 TEXTURE=UTrondiscs.Base.YellowDisc_01

var UTronMCPShieldRing Shields[8];
var() int NumShieldBlocks;
var() float ShieldOrbitRadius;
var() name VictoryQuestTag;
var float NextTauntTime;

function PostBeginPlay()
{
    local int i;

    Super.PostBeginPlay();
    MultiSkins[0] = Texture'UTrondiscs.Base.RedDisc_01';
    MultiSkins[1] = Texture'UTrondiscs.Base.YellowDisc_01';
    LoopAnim('Pulse', 1.0);

    NumShieldBlocks = Clamp(NumShieldBlocks, 4, 8);
    // Leave 1 sector gap open initially like classic 1982 TRON arcade MCP cone, closing faster as damaged
    for (i = 0; i < NumShieldBlocks - 1; i++)
    {
        Shields[i] = Spawn(class'UTron.UTronMCPShieldRing', Self, , Location);
        if (Shields[i] != None)
        {
            Shields[i].CoreBoss = Self;
            Shields[i].OrbitRadius = ShieldOrbitRadius;
            Shields[i].OrbitAngleDeg = float(i) * (360.0 / float(NumShieldBlocks));
        }
    }

    SetTimer(2.5, True);
}

function Timer()
{
    local Pawn P, TargetPawn;
    local float BestDist, Dist;
    local DiscFlying Bolt;
    local rotator AimRot;

    if (Health <= 0)
        return;

    BestDist = 4096.0;
    for (P = Level.PawnList; P != None; P = P.NextPawn)
    {
        if (P != Self && P.bIsPlayer && P.Health > 0 && !P.IsA('Spectator'))
        {
            Dist = VSize(P.Location - Location);
            if (Dist < BestDist)
            {
                BestDist = Dist;
                TargetPawn = P;
            }
        }
    }

    if (TargetPawn != None)
    {
        AimRot = rotator(TargetPawn.Location - Location);
        SetRotation(rot(0, 1, 0) * AimRot.Yaw);
        LoopAnim('Speak', 1.0);

        if (Level.TimeSeconds >= NextTauntTime)
        {
            NextTauntTime = Level.TimeSeconds + 9.0;
            PlaySound(Sound'UTronMedia1.MCP.MCPEndOfLine', SLOT_Talk, 8.0);
        }

        Bolt = Spawn(class'UTron.DiscFlying', Self, , Location + vector(AimRot) * 120.0, AimRot);
        if (Bolt != None)
        {
            Bolt.Instigator = Self;
            Bolt.outward_time = 4.0;
            Bolt.MultiSkins[1] = Texture'UTrondiscs.Base.RedDisc_01';
        }
    }
}

event TakeDamage(int Damage, Pawn EventInstigator, vector HitLocation, vector Momentum, name DamageType)
{
    local int i;
    local UTronQuestManager QM;
    local Actor A;

    if (Health <= 0 || Damage <= 0 || EventInstigator == Self)
        return;

    Health -= Damage;
    // Speed up shield rotation as MCP weakens
    for (i = 0; i < 8; i++)
    {
        if (Shields[i] != None)
            Shields[i].OrbitSpeedDeg = Default.ShieldOrbitRadius * 0.4 + float(Default.Health - Max(0, Health)) * 0.12;
    }

    if (Health <= 0)
    {
        PlaySound(Sound'UTronMedia1.MCP.MCPDiesPlaying', SLOT_Talk, 12.0);
        for (i = 0; i < 8; i++)
        {
            if (Shields[i] != None)
                Shields[i].Destroy();
        }

        if (EventInstigator != None)
        {
            if (EventInstigator.PlayerReplicationInfo != None)
                EventInstigator.PlayerReplicationInfo.Score += 5000;
            if (UTronArcadeGame(Level.Game) != None)
                UTronArcadeGame(Level.Game).scorepoints(EventInstigator, 5000);
            foreach AllActors(class'UTron.UTronQuestManager', QM)
            {
                QM.NotifyObjectiveReached(EventInstigator, VictoryQuestTag);
                break;
            }
        }

        if (Event != '')
        {
            foreach AllActors(class'Actor', A, Event)
                A.Trigger(Self, EventInstigator);
        }
        Spawn(class'UTron.LightCycleCrashFX', , , Location);
        Destroy();
    }
}

defaultproperties
{
    NumShieldBlocks=8
    ShieldOrbitRadius=220.000000
    VictoryQuestTag=MCP_CoreEscape
    Health=800
    MenuName="Master Control Program"
    Physics=PHYS_None
    DrawType=DT_Mesh
    Mesh=LodMesh'UTron.MCPCore'
    DrawScale=1.750000
    AmbientGlow=255
    bUnlit=True
    bCollideActors=True
    bCollideWorld=True
    bBlockActors=True
    bBlockPlayers=True
    bProjTarget=True
    CollisionRadius=96.000000
    CollisionHeight=160.000000
    LightType=LT_Steady
    LightBrightness=255
    LightHue=0
    LightSaturation=32
    LightRadius=16
}
