//=============================================================================
// RecognizerSelect.
//=============================================================================
class RecognizerSelect extends SelectionDude;
#exec MESH IMPORT MESH=recognizer ANIVFILE=MODELS\recognizer_a.3d DATAFILE=MODELS\recognizer_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=recognizer X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=recognizer SEQ=All              STARTFRAME=0 NUMFRAMES=11
#exec MESH SEQUENCE MESH=recognizer SEQ=RECOGNIZERSTAMP STARTFRAME=0 NUMFRAMES=11

#exec MESHMAP NEW   MESHMAP=recognizer MESH=recognizer
#exec MESHMAP SCALE MESHMAP=recognizer X=0.2 Y=0.2 Z=0.4


//#exec MESH MODELIMPORT MESH=RecognizerMesh MODELFILE=models\Recognizer.PSK LODSTYLE=10
#exec MESH  ORIGIN MESH=RecognizerMesh X=0 Y=0 Z=0 YAW=0 PITCH=0 ROLL=0
//#exec ANIM IMPORT ANIM=RecognizerAnims ANIMFILE=models\Recognizer.PSA COMPRESS=1 MAXKEYS=999999
#exec MESHMAP   SCALE MESHMAP=RecognizerMesh X=1.0 Y=1.0 Z=1.0
//#exec MESH DEFAULTANIM MESH=RecognizerMesh ANIM=RecognizerAnims

// Animation sequences. These can replace or override the implicit (exporter-defined) sequences.
//#EXEC ANIM SEQUENCE ANIM=RecognizerAnims SEQ=Stomp STARTFRAME=0 NUMFRAMES=13 RATE=15,0000 COMPRESS=1,00 GROUP=None 

// Digest and compress the animation data. Must come after the sequence declarations.
// 'VERBOSE' gives more debugging info in UCC.log 
//#exec ANIM DIGEST ANIM=RecognizerAnims  //VERBOSE

#exec TEXTURE IMPORT NAME=JRecognizer_01 FILE=Textures\Recognizer_01.PCX GROUP=Skins FLAGS=2    //skin0

#exec TEXTURE IMPORT NAME=JRecognizer_Red FILE=Textures\Recognizer_02.PCX GROUP=Skins FLAGS=2    //skin1
#exec TEXTURE IMPORT NAME=JRecognizer_Blue FILE=Textures\Recognizer_Blue.PCX GROUP=Skins FLAGS=2    //skin1
#exec TEXTURE IMPORT NAME=JRecognizer_Green FILE=Textures\Recognizer_Green.PCX GROUP=Skins FLAGS=2    //skin1
#exec TEXTURE IMPORT NAME=JRecognizer_Yellow FILE=Textures\Recognizer_Yellow.PCX GROUP=Skins FLAGS=2    //skin1

#exec MESHMAP SETTEXTURE MESHMAP=RecognizerMesh NUM=1 TEXTURE=JRecognizer_01 LODSET=2

#exec MESHMAP SETTEXTURE MESHMAP=RecognizerMesh NUM=0 TEXTURE=JRecognizer_Red LODSET=2
#exec MESHMAP SETTEXTURE MESHMAP=RecognizerMesh NUM=0 TEXTURE=JRecognizer_Blue LODSET=2
#exec MESHMAP SETTEXTURE MESHMAP=RecognizerMesh NUM=0 TEXTURE=JRecognizer_Green LODSET=2
#exec MESHMAP SETTEXTURE MESHMAP=RecognizerMesh NUM=0 TEXTURE=JRecognizer_Yellow LODSET=2

defaultproperties
{
}
