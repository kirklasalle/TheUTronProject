//=============================================================================
// Spike2.
//=============================================================================
class Spike2 extends Decoration;

#exec MESH IMPORT MESH=Spike2 ANIVFILE=MODELS\Spike2_a.3d DATAFILE=MODELS\Spike2_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=Spike2 X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=Spike2 SEQ=All    STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Spike2 SEQ=spike2 STARTFRAME=0 NUMFRAMES=1

#exec MESHMAP NEW   MESHMAP=Spike2 MESH=Spike2
#exec MESHMAP SCALE MESHMAP=Spike2 X=0.1 Y=0.1 Z=0.2

defaultproperties
{
      Skin=FireTexture'Botpack.ShaneFx.Sides'
      Mesh=LodMesh'UTron.Spike2'
}
