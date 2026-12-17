// ====================================================================
//  UTron.UTronTankBot
//  AI Battle Tank opponent for TankGame & UTron Arcade Classic (v2.0).
// ====================================================================
class UTronTankBot extends UTronMaleBotPlus;

#exec MESH IMPORT MESH=TankAI ANIVFILE=MODELS\Tank01_a.3d DATAFILE=MODELS\Tank01_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=TankAI X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=TankAI SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=TankAI MESH=TankAI
#exec MESHMAP SCALE MESHMAP=TankAI X=0.15 Y=0.15 Z=0.30

function PostBeginPlay()
{
    Super.PostBeginPlay();
    MultiSkins[0] = Texture'UTrondiscs.Base.RedDisc_01';
    MultiSkins[1] = Texture'UTrondiscs.Base.RedDisc_01';
}

function PlayRunning() {}
function PlayWalking() {}
function PlayWaiting() {}
function PlayTurning() {}
function TweenToRunning(float tweentime) {}
function TweenToWalking(float tweentime) {}
function TweenToWaiting(float tweentime) {}

defaultproperties
{
    Health=220
    GroundSpeed=360.000000
    MenuName="MCP Battle Tank"
    Mesh=LodMesh'UTron.TankAI'
    Skin=Texture'UTrondiscs.Base.RedDisc_01'
    AmbientGlow=180
    bUnlit=True
    CollisionRadius=38.000000
    CollisionHeight=36.000000
}
