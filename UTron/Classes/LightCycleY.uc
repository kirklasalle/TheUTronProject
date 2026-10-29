//=============================================================================
// LightCycleY.
//=============================================================================
class LightCycleY extends Actor;

#exec MESH IMPORT MESH=LightCycleY ANIVFILE=MODELS\LightCycleY_a.3d DATAFILE=MODELS\LightCycleY_d.3d X=0 Y=0 Z=0
#exec MESH LODPARAMS MESH=LightCycleY ZDISP=550 MLOD=0
#exec MESH ORIGIN MESH=LightCycleY X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=LightCycleY SEQ=All                      STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=LightCycleY SEQ=Yellow                   STARTFRAME=0 NUMFRAMES=1


#exec MESHMAP SCALE MESHMAP=LightCycleY X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=JLightCycleY_01 FILE=Textures\LightCycleY_01.PCX GROUP=Skins LODSET=2

#exec MESHMAP SETTEXTURE MESHMAP=LightCycleY NUM=1 TEXTURE=JLightCycleY_01

defaultproperties
{
      DrawType=DT_Mesh
      Mesh=LodMesh'UTron.LightCycleY'
      DrawScale=1.800000
      ScaleGlow=155.000000
}
