//=============================================================================
// Ring.
//=============================================================================
class Ring extends Decoration;

#exec MESH IMPORT MESH=Ring ANIVFILE=MODELS\Ring_a.3d DATAFILE=MODELS\Ring_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=Ring X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=Ring SEQ=All  STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Ring SEQ=ring STARTFRAME=0 NUMFRAMES=1

#exec MESHMAP NEW   MESHMAP=Ring MESH=Ring
#exec MESHMAP SCALE MESHMAP=Ring X=0.1 Y=0.1 Z=0.2

defaultproperties
{
      Skin=FireTexture'Botpack.ShaneFx.Sides'
      Mesh=LodMesh'UTron.Ring'
}
