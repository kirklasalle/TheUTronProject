//===============================================================================
//  [Lightcycle_tron]
//===============================================================================

class cycleMorph extends Effects;
#exec MESH IMPORT MESH=LightCycle ANIVFILE=MODELS\LightCycle_a.3d DATAFILE=MODELS\LightCycle_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=LightCycle X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=LightCycle SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=LightCycle MESH=LightCycle
#exec MESHMAP SCALE MESHMAP=LightCycle X=0.1 Y=0.1 Z=0.2
//#exec MESH MODELIMPORT MESH=Lightcycle_tronMesh MODELFILE=models\lightcycle_tron.PSK LODSTYLE=10
//#exec MESH  ORIGIN MESH=Lightcycle_tronMesh X=0 Y=0 Z=0 YAW=0 PITCH=0 ROLL=0
//#exec ANIM IMPORT ANIM=Lightcycle_tronAnims ANIMFILE=models\Lightcycle_tron.PSA COMPRESS=1 MAXKEYS=999999
//#exec MESHMAP   SCALE MESHMAP=Lightcycle_tronMesh X=1.0 Y=1.0 Z=1.0
//#exec MESH DEFAULTANIM MESH=Lightcycle_tronMesh ANIM=Lightcycle_tronAnims

// Animation sequences. These can replace or override the implicit (exporter-defined) sequences.
//#EXEC ANIM SEQUENCE ANIM=Lightcycle_tronAnims SEQ=lightcycle_morph STARTFRAME=0 NUMFRAMES=31 RATE=30,0000 COMPRESS=1,00 GROUP=None

// Digest and compress the animation data. Must come after the sequence declarations.
// 'VERBOSE' gives more debugging info in UCC.log
//#exec ANIM DIGEST ANIM=Lightcycle_tronAnims  VERBOSE
/*
#EXEC TEXTURE IMPORT NAME=Lightcycle_tronTex0  FILE=TEXTURES\TronUprBlue.jpg  GROUP=Skins
#EXEC TEXTURE IMPORT NAME=Lightcycle_tronTex1  FILE=TEXTURES\TronHeadBlue.jpg  GROUP=Skins
#EXEC TEXTURE IMPORT NAME=Lightcycle_tronTex2  FILE=TEXTURES\TronLegs.jpg  GROUP=Skins
#EXEC TEXTURE IMPORT NAME=Lightcycle_tronTex3  FILE=TEXTURES\TronArmsBlue.jpg  GROUP=Skins

#EXEC MESHMAP SETTEXTURE MESHMAP=Lightcycle_tronMesh NUM=0 TEXTURE=Lightcycle_tronTex0
#EXEC MESHMAP SETTEXTURE MESHMAP=Lightcycle_tronMesh NUM=1 TEXTURE=Lightcycle_tronTex1
#EXEC MESHMAP SETTEXTURE MESHMAP=Lightcycle_tronMesh NUM=2 TEXTURE=Lightcycle_tronTex2
#EXEC MESHMAP SETTEXTURE MESHMAP=Lightcycle_tronMesh NUM=3 TEXTURE=Lightcycle_tronTex3
 */
// Original material [0] is [Material #179] SkinIndex: 0 Bitmap: TronUprBlue.jpg  Path: E:\UTron\Tron
// Original material [1] is [skin] SkinIndex: 0 Bitmap: TronHeadBlue.jpg  Path: E:\UTron\Tron
// Original material [2] is [skin01] SkinIndex: 1 Bitmap: TronLegs.jpg  Path: E:\UTron\Tron
// Original material [3] is [skin02] SkinIndex: 2 Bitmap: TronArmsBlue.jpg  Path: E:\UTron\Tron

function Initialize(pawn Other, bool bOut)
{

}

auto state Explode
{
	simulated function Tick(float DeltaTime)
	{
		if ( (Level.NetMode == NM_DedicatedServer) || !Level.bHighDetailMode )
		{
			Disable('Tick');
			return;
		}
		ScaleGlow = (Lifespan/Default.Lifespan);
		LightBrightness = ScaleGlow*210.0;

	}

	simulated function BeginState()
	{
		PlaySound (EffectSound1,,0.5,,500);
		PlayAnim('All',0.6);
	}
}

defaultproperties
{
      LifeSpan=1.000000
      AnimSequence="All"
      DrawType=DT_Mesh
      Mesh=LodMesh'UTron.LightCycle'
      DrawScale=0.100000
      bUnlit=True
      LightBrightness=255
      LightHue=170
      LightSaturation=96
      LightRadius=12
}
