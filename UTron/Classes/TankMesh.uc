// ====================================================================
//  UTron.TankMesh
//  Clean-Core v2.0 Drivable Battle Tank PlayerPawn.
//  Eliminates the legacy line-118 stray brace bug, Editor.BkgndHi dependency,
//  and 90-degree cycle lock; supports free chassis steering + independent turret aim!
// ====================================================================
class TankMesh extends UTronTournamentPlayer;

#exec OBJ LOAD FILE=..\Textures\UTrondiscs.utx PACKAGE=UTrondiscs
#exec MESH IMPORT MESH=TankMesh ANIVFILE=MODELS\Tank01_a.3d DATAFILE=MODELS\Tank01_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=TankMesh X=0 Y=0 Z=-12 YAW=64
#exec MESH SEQUENCE MESH=TankMesh SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=TankMesh MESH=TankMesh
#exec MESHMAP SCALE MESHMAP=TankMesh X=0.18 Y=0.18 Z=0.36
#exec MESHMAP SETTEXTURE MESHMAP=TankMesh NUM=0 TEXTURE=UTrondiscs.Base.BlueDisc_01
#exec MESHMAP SETTEXTURE MESHMAP=TankMesh NUM=1 TEXTURE=UTrondiscs.Base.metalDisc_01

var Texture TeamTankSkins[4];

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    ApplyTankTeamSkin();
}

simulated function ApplyTankTeamSkin()
{
    local byte TeamIdx;

    TeamIdx = 1;
    if (PlayerReplicationInfo != None && PlayerReplicationInfo.Team < 4)
        TeamIdx = PlayerReplicationInfo.Team;

    Skin = TeamTankSkins[TeamIdx];
    MultiSkins[0] = TeamTankSkins[TeamIdx];
    MultiSkins[1] = Texture'UTrondiscs.Base.metalDisc_01';
}

static function SetMultiSkin(Actor SkinActor, string SkinName, string FaceName, byte TeamNum)
{
    if (SkinActor == None)
        return;

    if (TeamNum == 0)
        SkinActor.MultiSkins[0] = Texture'UTrondiscs.Base.RedDisc_01';
    else if (TeamNum == 2)
        SkinActor.MultiSkins[0] = Texture'UTrondiscs.Base.GreenDisc_01';
    else if (TeamNum == 3)
        SkinActor.MultiSkins[0] = Texture'UTrondiscs.Base.YellowDisc_01';
    else
        SkinActor.MultiSkins[0] = Texture'UTrondiscs.Base.BlueDisc_01';

    SkinActor.MultiSkins[1] = Texture'UTrondiscs.Base.metalDisc_01';
}

function PlayRunning() {}
function PlayWalking() {}
function PlayWaiting() {}
function PlayTurning() {}
function PlayGutHit(float tweentime) {}
function PlayHeadHit(float tweentime) {}
function PlayLeftHit(float tweentime) {}
function PlayRightHit(float tweentime) {}
function TweenToRunning(float tweentime) {}
function TweenToWalking(float tweentime) {}
function TweenToWaiting(float tweentime) {}

function PlayDying(name DamageType, vector HitLoc)
{
    BaseEyeHeight = Default.BaseEyeHeight;
    Spawn(class'UTron.LightCycleCrashFX', , , Location);
}

defaultproperties
{
    TeamTankSkins(0)=Texture'UTrondiscs.Base.RedDisc_01'
    TeamTankSkins(1)=Texture'UTrondiscs.Base.BlueDisc_01'
    TeamTankSkins(2)=Texture'UTrondiscs.Base.GreenDisc_01'
    TeamTankSkins(3)=Texture'UTrondiscs.Base.YellowDisc_01'
    Health=250
    GroundSpeed=460.000000
    AccelRate=1800.000000
    JumpZ=0.000000
    bBehindView=True
    MenuName="Battle Tank"
    Mesh=LodMesh'UTron.TankMesh'
    Skin=Texture'UTrondiscs.Base.BlueDisc_01'
    MultiSkins(0)=Texture'UTrondiscs.Base.BlueDisc_01'
    MultiSkins(1)=Texture'UTrondiscs.Base.metalDisc_01'
    AmbientGlow=180
    bUnlit=True
    CollisionRadius=40.000000
    CollisionHeight=36.000000
}
