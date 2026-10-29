//=============================================================================
// Cylinder.
//=============================================================================
class Cylinder extends Decoration;

#exec MESH IMPORT MESH=Cylinder ANIVFILE=MODELS\Cylinder_a.3d DATAFILE=MODELS\Cylinder_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=Cylinder X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=Cylinder SEQ=All      STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Cylinder SEQ=cylinder STARTFRAME=0 NUMFRAMES=1

#exec MESHMAP NEW   MESHMAP=Cylinder MESH=Cylinder
#exec MESHMAP SCALE MESHMAP=Cylinder X=0.1 Y=0.1 Z=0.2

defaultproperties
{
      Skin=FireTexture'Botpack.ShaneFx.Sides'
      Mesh=LodMesh'UTron.Cylinder'
}
