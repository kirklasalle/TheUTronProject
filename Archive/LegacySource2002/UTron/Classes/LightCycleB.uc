//=============================================================================
// LightCycleB.
//=============================================================================
class LightCycleB extends Actor;
 
#exec MESH IMPORT MESH=LightCycleB ANIVFILE=MODELS\LightCycleB_a.3d DATAFILE=MODELS\LightCycleB_d.3d X=0 Y=0 Z=0
#exec MESH LODPARAMS MESH=LightCycleB ZDISP=550 MLOD=0
#exec MESH ORIGIN MESH=LightCycleB X=0 Y=0 Z=0  

#exec MESH SEQUENCE MESH=LightCycleB SEQ=All                      STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=LightCycleB SEQ=Blue                     STARTFRAME=0 NUMFRAMES=1


#exec MESHMAP SCALE MESHMAP=LightCycleB X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=JLightCycleB_01 FILE=Textures\LightCycleB_01.PCX GROUP=Skins LODSET=2

#exec MESHMAP SETTEXTURE MESHMAP=LightCycleB NUM=1 TEXTURE=JLightCycleB_01

defaultproperties
{
      DrawType=DT_Mesh
      Mesh=LodMesh'UTron.LightCycleB'
      DrawScale=1.800000
      ScaleGlow=155.000000
}
