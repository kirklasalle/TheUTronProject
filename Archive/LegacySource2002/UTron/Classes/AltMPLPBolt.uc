//-----------------------------------------------------------
//
//-----------------------------------------------------------
class AltMPLPBolt extends StingerProjectile;

var actor followme;
var bool gotthere;
var float HoldRadius;  // distance away from instigator that projectile
                       // holds until there's a leader to follow

var float maxdv, thistime, steerinterval, scatter;

replication
{
 unreliable if(role==role_authority)
                  followme;
}


simulated function vector capv(vector newV)
{
 local vector deltaV;
 local float f;

 DeltaV =  newv - velocity;
 f=vsize(deltav);
 if (f > maxdv)
 {
   deltav=normal(deltav);
   deltav=deltav*maxdv;
   return velocity+deltav;
 }
 else return(newV);
}



simulated event tick(float deltatime)
{
  if (followme != none )
      {
        thistime=thistime+deltatime;
        if(thistime > steerinterval)
           {
              velocity = capv(followme.location-location);
             //random components in next line compromises repeatbility on client.
             // maybe get better swarm code, unlikely to be noticable though so leave for now
              if(frand() <0.3)velocity = velocity + vrand() * scatter;
              thistime=0;
              setrotation(rotator(velocity));
           }
       if(followme.bdeleteme) gotostate('limbo');
       }
 else
    {
     // velocity = (HoldRadius - vsize(location - instigator.location))* normal(location-instigator.location);
     if ( !(gotthere) && vsize(location-instigator.location) > HoldRadius)
     {
       velocity =vect(0,0,0);
       gotthere=true;
      }

    }
if (instigator.isinstate('Dying')) gotostate('dud');

}

simulated state limbo extends flying
{
 // go here just after leader has been destroyed, disables velocity update
 // and lets projectile fly on.
 // allows slave missiles (like this one) to get to the target after main
 // projectile has hit
 begin:
   // log("in limbo");
    disable('tick');
    velocity=vector(rotation)*speed;
}


state dud extends flying
{
// instigator has died, stop and fall to the ground

begin:
   disable('tick');
   velocity = velocity * 0.0;
   setphysics(PHYS_Falling);
}

defaultproperties
{
      followme=None
      GotThere=False
      HoldRadius=200.000000
      maxdv=800.000000
      thistime=0.000000
      steerinterval=0.100000
      scatter=200.000000
      speed=1000.000000
      bNetTemporary=False
      LifeSpan=240.000000
      Mesh=LodMesh'UnrealShare.arcM'
      DrawScale=0.500000
}
