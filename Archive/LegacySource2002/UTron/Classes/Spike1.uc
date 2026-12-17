//=============================================================================
// Spike1.
//=============================================================================
class Spike1 extends Decoration;

#exec MESH IMPORT MESH=Spike1 ANIVFILE=MODELS\Spike1_a.3d DATAFILE=MODELS\Spike1_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=Spike1 X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=Spike1 SEQ=All    STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Spike1 SEQ=spike1 STARTFRAME=0 NUMFRAMES=1

#exec MESHMAP NEW   MESHMAP=Spike1 MESH=Spike1
#exec MESHMAP SCALE MESHMAP=Spike1 X=0.1 Y=0.1 Z=0.2

defaultproperties
{
      Skin=FireTexture'Botpack.ShaneFx.Sides'
      Mesh=LodMesh'UTron.Spike1'
      LightBrightness=255
      LightHue=170
      LightSaturation=255
      LightRadius=5
      LightPeriod=64
      LightPhase=255
      Mass=10.000000
      RotationRate=(Yaw=30000,Roll=20000)
      DesiredRotation=(Yaw=30000,Roll=20000)
}
