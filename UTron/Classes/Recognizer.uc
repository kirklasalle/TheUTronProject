//=============================================================================
// Recognizer.
//=============================================================================
class Recognizer extends UTronTournamentPlayer;
#exec MESH IMPORT MESH=Recognizer ANIVFILE=MODELS\Recognizer_a.3d DATAFILE=MODELS\Recognizer_d.3d X=0 Y=0 Z=0
#exec MESH LODPARAMS MESH=Recognizer ZDISP=550
#exec MESH ORIGIN MESH=Recognizer X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=Recognizer SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Recognizer SEQ=test STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=Recognizer MESH=Recognizer
#exec MESHMAP SCALE MESHMAP=Recognizer X=0.1 Y=0.1 Z=0.2
//possible player controlled vehicle

//#exec MESH MODELIMPORT MESH=RecognizerMesh MODELFILE=models\Recognizer.PSK LODSTYLE=10
#exec MESH  ORIGIN MESH=RecognizerMesh X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0
//#exec ANIM IMPORT ANIM=RecognizerAnims ANIMFILE=models\Recognizer.PSA COMPRESS=1 MAXKEYS=999999
#exec MESHMAP   SCALE MESHMAP=RecognizerMesh X=1.0 Y=1.0 Z=1.0
//#exec MESH DEFAULTANIM MESH=RecognizerMesh ANIM=RecognizerAnims

// Animation sequences. These can replace or override the implicit (exporter-defined) sequences.
//#EXEC ANIM SEQUENCE ANIM=RecognizerAnims SEQ=Stomp STARTFRAME=0 NUMFRAMES=13 RATE=15,0000 COMPRESS=1,00 GROUP=None
//#EXEC ANIM SEQUENCE ANIM=RecognizerAnims SEQ=Stomp_end STARTFRAME=13 NUMFRAMES=13 RATE=15,0000 COMPRESS=1,00 GROUP=None

// Digest and compress the animation data. Must come after the sequence declarations.
// 'VERBOSE' gives more debugging info in UCC.log
//#exec ANIM DIGEST ANIM=RecognizerAnims  //VERBOSE

#exec TEXTURE IMPORT NAME=JRecognizer_Black FILE=Textures\Recognizer_Black.PCX GROUP=Skins FLAGS=2    //skin0
#exec TEXTURE IMPORT NAME=JRecognizer_Red FILE=Textures\Recognizer_Red.PCX GROUP=Skins FLAGS=2    //skin1
//#exec TEXTURE IMPORT NAME=JRecognizer_Blue FILE=Textures\Recognizer_Blue.PCX GROUP=Skins FLAGS=2    //skin1
//#exec TEXTURE IMPORT NAME=JRecognizer_Green FILE=Textures\Recognizer_Green.PCX GROUP=Skins FLAGS=2    //skin1
//#exec TEXTURE IMPORT NAME=JRecognizer_Yellow FILE=Textures\Recognizer_Yellow.PCX GROUP=Skins FLAGS=2    //skin1

#exec MESHMAP SETTEXTURE MESHMAP=RecognizerMesh NUM=0 TEXTURE=JRecognizer_Black LODSET=2
#exec MESHMAP SETTEXTURE MESHMAP=RecognizerMesh NUM=1 TEXTURE=JRecognizer_Red LODSET=2
//#exec MESHMAP SETTEXTURE MESHMAP=RecognizerMesh NUM=1 TEXTURE=JRecognizer_Blue LODSET=2
//#exec MESHMAP SETTEXTURE MESHMAP=RecognizerMesh NUM=1 TEXTURE=JRecognizer_Green LODSET=2
//#exec MESHMAP SETTEXTURE MESHMAP=RecognizerMesh NUM=1 TEXTURE=JRecognizer_Yellow LODSET=2

/*
static function SetMultiSkin(Actor SkinActor, string SkinName, string FaceName, byte TeamNum)
{
	local string MeshName, SkinItem, SkinPackage;

	MeshName = SkinActor.GetItemName(string(SkinActor.Mesh));

	SkinItem = SkinActor.GetItemName(SkinName);
	SkinPackage = Left(SkinName, Len(SkinName) - Len(SkinItem));

	if(SkinPackage == "")
	{
		SkinPackage="UTronPawnsSkins.";
		SkinName=SkinPackage$SkinName;
	}

	if( TeamNum != 255 )

	{
		if(!SetSkinElement(SkinActor, 0, SkinName$"1", default.DefaultSkinName))
			SkinName=default.DefaultSkinName;

		SetSkinElement(SkinActor, 1, SkinName$"2", SkinName$"2");
		SetSkinElement(SkinActor, 2, SkinName$"3", SkinName$"3");
		SetSkinElement(SkinActor, 3, SkinName$"4", SkinName$"4");
	}
//no face stuff
//	if( Pawn(SkinActor) != None )
//		Pawn(SkinActor).PlayerReplicationInfo.TalkTexture = Texture(DynamicLoadObject(SkinName$"Recognizer5", class'Texture'));
}


*/

defaultproperties
{
      CarcassType=Class'Botpack.TBossCarcass'
      SelectionMesh="UTron.RecognizerSelect"
      Mesh=LodMesh'UTron.Recognizer'
      DrawScale=6.000000
      AmbientGlow=80
      CollisionRadius=500.000000
      CollisionHeight=500.000000
}
