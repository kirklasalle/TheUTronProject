//=============================================================================
// Pyramid.
//=============================================================================
class Pyramid extends Decoration;

#exec MESH IMPORT MESH=Pyramid ANIVFILE=MODELS\Pyramid_a.3d DATAFILE=MODELS\Pyramid_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=Pyramid X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=Pyramid SEQ=All     STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Pyramid SEQ=pyramid STARTFRAME=0 NUMFRAMES=1

#exec MESHMAP NEW   MESHMAP=Pyramid MESH=Pyramid
#exec MESHMAP SCALE MESHMAP=Pyramid X=0.1 Y=0.1 Z=0.2

defaultproperties
{
      Mesh=LodMesh'UTron.Pyramid'
}
