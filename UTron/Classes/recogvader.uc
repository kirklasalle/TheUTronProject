//-----------------------------------------------------------
//
//-----------------------------------------------------------
class Recogvader extends actor;

//#exec AUDIO IMPORT FILE="vadersnd\peeow.wav" NAME="vaderhit" GROUP=vaders


var central_scrutiniser boss;
var int index;
var int health;
var class<actor> proj[6];
var rotator spin;
var vector x,y,z, velo,destination;


event TakeDamage( int Damage, Pawn EventInstigator, vector HitLocation, vector Momentum, name DamageType)
{
  if(eventinstigator!=none ) // don't allow them to shoot each other
    {
      health = health - damage;
      if(health <=0)
        {
         instigator = eventinstigator;
         gotostate('spinout');
         playdead(eventinstigator);
        }
    }
}


function touch(actor other)
{
 if(pawn(other)!=none)
   {
     other.takedamage(50,none,location,velocity,'crushed');
   }
}

function shift(vector newlocation)
{
 // set things up to move smoothly to next location
 local float cycletime;
 cycletime=boss.vadercount * boss.steprate;
 velo=((newlocation-location)/cycletime)*1.25;
 enable('tick');
 destination=newlocation;

}

function tick(float deltatime)
{
 local vector nextloc;
 nextloc=location+(velo*deltatime);

 if( (destination-nextloc) dot (velo) <=0 )
   {
     velo=vect(0,0,0);
     disable('tick');
     setlocation(destination);
   }
 else
   {
     setlocation(nextloc);
   }
}


function projectile shoot(actor target, int level)
{
 local vector projspawnpoint, aimpoint;
 local rotator rot;
 local actor da;


 //log("shooting! " $target );

 //upgrade projectile every now and then during second half of sheet
 if(frand() < 0.05 && (boss.vadercount < boss.maxvaders /2)) level ++;
 level=level%6;
 //log("projlevel is" $level $" projclass is " $proj[level]);
 projspawnpoint=location;
 aimpoint=target.location;
 aimpoint.z=aimpoint.z + (0.9 * target.collisionheight);
 rot=rotator(aimpoint - projspawnpoint );
 projspawnpoint = projspawnpoint + (collisionradius+20)*vector(rot);
 rot=rotator(aimpoint - projspawnpoint ); //correct aim for new proj origin
 // add in predictive aiming later at higher levels?
da = spawn(proj[level],,,projspawnpoint,rot);
da.instigator=none; //utronarcadegame(level.game).scapegoat; //this gets set to the player otherwise and no damage occurs
return (projectile(da));
}

function playdead(pawn p)
{
    if(p.isa('tournamentplayer'))tournamentplayer(p).clientplaysound(Sound'Botpack.PulseGun.PulseBolt',true,true);
      //animation here maybe?
}

function prebeginplay()
{
  multiskins[1]= Texture'UTrondiscs.Base.RedDisc_01';
  multiskins[2]= Texture'UTrondiscs.Base.RedDisc_01';
  disable('tick');
  destination=location;
}


state spinout       // fly away and die
{

  function tick(float delattime)
     {
       setrotation(rotation+spin);
     }

  function beginstate()
   {
    bCollideWorld=true;
    enable('tick');
   }

  function landed(vector hitnormal)
    {
     utronarcadegame(level.game).scorepoints(instigator,boss.sheetcount+1);
    // log("vader idx " $index $"marking dead now");
     boss.markdead(index);
     destroy();
    }

    event TakeDamage( int Damage, Pawn eventInstigator, vector HitLocation, vector Momentum, name DamageType)
    {
    }

   
   
   
 begin:
    spin = rotator(vrand())*0.2;
    getaxes(rotation,x,y,z);
    setphysics(PHYS_Falling);
    velocity=((frand()*1500+500)*(-1))*z+(frand()*300*y);
    enable('tick');
 }

defaultproperties
{
      Boss=None
      Index=0
      Health=0
      Proj(0)=Class'UTron.vaderproj1'
      Proj(1)=Class'UTron.vaderproj2'
      Proj(2)=Class'UTron.vaderproj3'
      Proj(3)=Class'UTron.vaderproj4'
      Proj(4)=Class'UTron.vaderproj5'
      Proj(5)=Class'UTron.vaderproj6'
      spin=(Pitch=0,Yaw=0,Roll=0)
      X=(X=0.000000,Y=0.000000,Z=0.000000)
      Y=(X=0.000000,Y=0.000000,Z=0.000000)
      Z=(X=0.000000,Y=0.000000,Z=0.000000)
      velo=(X=0.000000,Y=0.000000,Z=0.000000)
      Destination=(X=0.000000,Y=0.000000,Z=0.000000)
      DrawType=DT_Mesh
      Mesh=LodMesh'UTron.Recognizer'
      DrawScale=0.750000
      ScaleGlow=0.700000
      CollisionRadius=100.000000
      CollisionHeight=100.000000
      bCollideActors=True
      bProjTarget=True
}
