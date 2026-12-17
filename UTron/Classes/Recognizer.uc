// ====================================================================
//  UTron.Recognizer
//  Clean-Core v2.0 Recognizer Heavy Patrol Vehicle / Player Class.
//  Eliminates all 20 dangling RecognizerMesh #exec warnings across package.
// ====================================================================
class Recognizer extends UTronTournamentPlayer;

#exec MESH IMPORT MESH=Recognizer ANIVFILE=MODELS\Recognizer_a.3d DATAFILE=MODELS\Recognizer_d.3d X=0 Y=0 Z=0
#exec MESH LODPARAMS MESH=Recognizer ZDISP=550
#exec MESH ORIGIN MESH=Recognizer X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=Recognizer SEQ=All             STARTFRAME=0 NUMFRAMES=11
#exec MESH SEQUENCE MESH=Recognizer SEQ=RECOGNIZERSTAMP STARTFRAME=0 NUMFRAMES=11
#exec MESH SEQUENCE MESH=Recognizer SEQ=test            STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Recognizer SEQ=stomp           STARTFRAME=0 NUMFRAMES=11
#exec MESHMAP NEW MESHMAP=Recognizer MESH=Recognizer
#exec MESHMAP SCALE MESHMAP=Recognizer X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=JRecognizer_01 FILE=Textures\Recognizer_01.PCX GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=JRecognizer_Black FILE=Textures\Recognizer_Black.PCX GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=JRecognizer_Red FILE=Textures\Recognizer_Red.PCX GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=JRecognizer_Blue FILE=Textures\Recognizer_Blue.PCX GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=JRecognizer_Green FILE=Textures\Recognizer_Green.PCX GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=JRecognizer_Yellow FILE=Textures\Recognizer_Yellow.PCX GROUP=Skins FLAGS=2

#exec MESHMAP SETTEXTURE MESHMAP=Recognizer NUM=0 TEXTURE=JRecognizer_Red LODSET=2
#exec MESHMAP SETTEXTURE MESHMAP=Recognizer NUM=1 TEXTURE=JRecognizer_Black LODSET=2

defaultproperties
{
    CarcassType=Class'Botpack.TBossCarcass'
    SelectionMesh="UTron.RecognizerSelect"
    Mesh=LodMesh'UTron.Recognizer'
    MultiSkins(0)=Texture'UTron.Skins.JRecognizer_Red'
    MultiSkins(1)=Texture'UTron.Skins.JRecognizer_Black'
    DrawScale=6.000000
    AmbientGlow=120
    CollisionRadius=120.000000
    CollisionHeight=160.000000
}
