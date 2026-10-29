//=============================================================================
// Sphere.
//=============================================================================
class Sphere extends Decoration;

#exec MESH IMPORT MESH=Sphere ANIVFILE=MODELS\Sphere_a.3d DATAFILE=MODELS\Sphere_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=Sphere X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=Sphere SEQ=All  STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Sphere SEQ=ball STARTFRAME=0 NUMFRAMES=1

#exec MESHMAP NEW   MESHMAP=Sphere MESH=Sphere
#exec MESHMAP SCALE MESHMAP=Sphere X=0.05 Y=0.05 Z=0.1

defaultproperties
{
      Mesh=LodMesh'UTron.Sphere'
      bUnlit=True
}
