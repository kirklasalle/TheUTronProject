//-----------------------------------------------------------
//
//-----------------------------------------------------------
class MPLPGuardbolt extends AltMPLPBolt;
var vector offset;



simulated function tick(float deltatime)
{
 Super.tick(deltatime);

 if (followme == none && gotthere)
 {
         velocity=instigator.velocity;
         setrotation(rotator(velocity));
         if(vsize(velocity) <0.1) setrotation(instigator.rotation);
         setlocation(instigator.location + offset);
  }
 else offset=location - instigator.location;

}

defaultproperties
{
      Offset=(X=0.000000,Y=0.000000,Z=0.000000)
      HoldRadius=150.000000
      steerinterval=0.200000
}
