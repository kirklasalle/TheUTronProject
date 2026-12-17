// ====================================================================
//  UTron.UTronDigitronCar
//  Apex Digitron Cyber Pursuit Sports Car for UTron Redigitized (REDIG_02).
// ====================================================================
class UTronDigitronCar extends Decoration;

#exec OBJ LOAD FILE=..\Textures\UTrondiscs.utx PACKAGE=UTrondiscs
#exec MESH IMPORT MESH=DigitronCar ANIVFILE=MODELS\DigitronCar_a.3d DATAFILE=MODELS\DigitronCar_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=DigitronCar X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=DigitronCar SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=DigitronCar MESH=DigitronCar
#exec MESHMAP SCALE MESHMAP=DigitronCar X=0.25 Y=0.25 Z=0.50
#exec MESHMAP SETTEXTURE MESHMAP=DigitronCar NUM=0 TEXTURE=UTrondiscs.Base.BlueDisc_01
#exec MESHMAP SETTEXTURE MESHMAP=DigitronCar NUM=1 TEXTURE=UTrondiscs.Base.metalDisc_01

var Pawn Driver;

function PostBeginPlay()
{
    Super(Actor).PostBeginPlay();
    MultiSkins[0] = Texture'UTrondiscs.Base.BlueDisc_01';
    MultiSkins[1] = Texture'UTrondiscs.Base.metalDisc_01';
}

function Touch(Actor Other)
{
    local Pawn P;
    local UTronQuestManager QM;

    P = Pawn(Other);
    if (P == None || !P.bIsPlayer || P.Health <= 0)
        return;

    // Grant pursuit turbo speed & advance REDIG_02 Vehicle_Depot objective
    P.GroundSpeed = FMax(P.GroundSpeed, 780.0);
    if (PlayerPawn(P) != None)
        PlayerPawn(P).ClientMessage("Apex Digitron Pursuit Vector synced (+95% Grid Velocity)!");

    foreach AllActors(class'UTron.UTronQuestManager', QM)
    {
        QM.NotifyObjectiveReached(P, 'Vehicle_Depot');
        break;
    }
}

defaultproperties
{
    bStatic=False
    DrawType=DT_Mesh
    Mesh=LodMesh'UTron.DigitronCar'
    DrawScale=1.500000
    AmbientGlow=230
    bUnlit=True
    bCollideActors=True
    bBlockActors=False
    bBlockPlayers=False
    CollisionRadius=84.000000
    CollisionHeight=42.000000
}
