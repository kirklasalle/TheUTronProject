//=============================================================================
// LightCycleR.
//=============================================================================
class LightCycleR extends Actor;

#exec MESH IMPORT MESH=LightCycleR ANIVFILE=MODELS\LightCycleR_a.3d DATAFILE=MODELS\LightCycleR_d.3d X=0 Y=0 Z=0
#exec MESH LODPARAMS MESH=LightCycleR ZDISP=550
#exec MESH ORIGIN MESH=LightCycleR X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=LightCycleR SEQ=All                      STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=LightCycleR SEQ=Red                      STARTFRAME=0 NUMFRAMES=1


#exec MESHMAP SCALE MESHMAP=LightCycleR X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=JLightCycleR_01 FILE=Textures\LightCycleR_01.PCX GROUP=Skins LODSET=2

#exec MESHMAP SETTEXTURE MESHMAP=LightCycleR NUM=1 TEXTURE=JLightCycleR_01 TLOD=30

defaultproperties
{
      DrawType=DT_Mesh
      Mesh=LodMesh'UTron.LightCycleR'
      DrawScale=1.800000
      ScaleGlow=155.000000
}
