class Recogtutor extends actor;


var() float maxinterval,mininterval;
var() float detectradius; //how far out to look for actors to target with disc

var discflying d;
var bool discback;
var pawn b;


#exec OBJ LOAD FILE=..\Textures\UTronDiscs.utx PACKAGE=UTronDiscs


function postbeginplay()
{
  settimer(frand()*maxinterval + mininterval,false);
super.postbeginplay();

}

function tick(float deltatime)
{
  local rotator dir;
  if(b !=none)
   {
    dir = rotator( b.location-location);
   //dir.roll=0;
    dir.pitch=0;
    dir.yaw=(dir.yaw-16534)&65535;
    if (vsize(b.location - location) > detectradius)
      {
        b=none;
      }
    setrotation(dir);
    
   }
}

function timer()
{
  local pawn a;
  
  local bool gotone, no_one_in_range;
  local rotator dir;
  local Vector Start, X,Y,Z;

  gotone=false;
  
  if(d.bDeleteme==true || d == none)
  {
    do 
    {
         no_one_in_range= true;
         foreach radiusactors(class'pawn',a,detectradius,)  
          {
            no_one_in_range=false;
            if(frand()<0.25 ) 
              {
               b=a;
               dir = rotator(a.location - location );
               gotone=true;
              }
          }
    }
    until (gotone==true || no_one_in_range == true)

    if (no_one_in_Range==true)  
      {
         dir=rotator(vrand()); 
         dir.pitch=frand()*256;
      }
  
    GetAxes(dir,X,Y,Z);
    Start = Location  + (5* X) +(5 * Y)+(-48 * Z);
    d = Spawn(class'utron.discflying',self,, Start,dir);
  
    if(no_one_in_range==false &&  frand()<0.5) // 50% chance of homing missile emerging
     {
       d.seektarget=b; 
       d.maxdv = (frand() * 70)+10;  
       d.Multiskins[1]=Texture'UTronDiscs.base.RedDisc_01';        
     } 
     else d.outward_time=5.0;// so disc doesn't bounce around aimlessly for too long

    dir.pitch=0;
    dir.roll=0;
    dir.yaw=(dir.yaw-16534)&65535; //correct for orientation of recogniser model
    setrotation(dir);  

  }
  settimer(frand()*maxinterval + mininterval,false);
   
}

defaultproperties
{
      maxinterval=1.000000
      mininterval=3.000000
      detectradius=1024.000000
      D=None
      discback=True
      B=None
      CollisionRadius=80.000000
      CollisionHeight=80.000000
      bCollideActors=True
      bBlockActors=True
      bBlockPlayers=True
      bProjTarget=True
}
