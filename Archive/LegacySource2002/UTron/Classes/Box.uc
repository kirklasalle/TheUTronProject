//=============================================================================
// Box.
//=============================================================================
class Box extends Decoration;

#exec MESH IMPORT MESH=Box ANIVFILE=MODELS\Box_a.3d DATAFILE=MODELS\Box_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=Box X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=Box SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Box SEQ=box STARTFRAME=0 NUMFRAMES=1

#exec MESHMAP NEW   MESHMAP=Box MESH=Box
#exec MESHMAP SCALE MESHMAP=Box X=0.1 Y=0.1 Z=0.2

defaultproperties
{
      Skin=FireTexture'Botpack.ShaneFx.Sides'
      Mesh=LodMesh'UTron.Box'
}
