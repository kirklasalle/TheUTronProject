//-----------------------------------------------------------
//	A simple, invisible actor that rotates to its desired rotation
//   used by the free bikes to control the bike rotating to the viewrotation
//-----------------------------------------------------------
class RotationActor extends Actor;

defaultproperties
{
      bHidden=True
      bRotateToDesired=True
      RotationRate=(Yaw=40000)
}
