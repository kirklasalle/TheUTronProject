//=============================================================================
// tile which, when placed in an array, acts as a Conway's game of life cell
//=============================================================================
class lifetile extends Actor;




Var int LatentDamage, count;
var vector avec;
var bool oldstate, bInvulnerable,bLocatedNeighbours;
var LifeTile Nearby;
Var() float SearchRad;
var() float AliveBright,DeadBright,DormantBright;
var() float DamageThreshold; //minimum damage to trigger
var rotator spin;
var vector x,y,z;
var lifetile neighbours[8];
var int Numhbours;

function beginplay()
 {
   super.beginplay();
   LatentDamage=0;
 }  


function int CountLives()
{

local int Lives,i;
if(!bLocatedNeighbours) // cache nearby tiles for speedup, possibly. Assumes tiles are fixed.
  {
    i=0;
    foreach RadiusActors(   class 'LifeTile', Nearby ,SearchRad)
     {
          if( Nearby != self )
          {
            neighbours[i]=Nearby;
            i++;
          }
     }
     bLocatedNeighbours=true;
     Numhbours=i;
   }


  Lives=0;
  For (i=0;i<Numhbours;i++)
  { 
    if(Neighbours[i].scaleglow > deadbright ) Lives ++;
  } 
   
  return(lives);
}



state() Alive
{
 
 function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation, 
                              Vector momentum, name damageType)
{   
    LatentDamage=0;  
    if(!bInvulnerable && Damage >= DamageThreshold )
     {
       GotoState('Dead');
     }
}

function Trigger( actor Other, pawn EventInstigator )
     {

          
          Count= Countlives();
          if ((Count < 2) || (Count >=4) ) 
          GotoState('WaitDead');
          else gotostate('WaitAlive');
          other.untrigger(self, EventInstigator);
     }

begin:  
   ScaleGlow=AliveBright;
   if (!oldstate)  // i.e. it just went from dead to alive this cycle
    {
       // Broadcast the UnTouch message to all matching actors.
          if( Event != '' )
               foreach AllActors( class 'Actor', Target, Event )
               {
                    Target.Touch( self );
                    log("*************************touched ",target.name);
               }     
     oldstate = true;

     // now set any neighbouring dormant cells to active
     foreach RadiusActors(   class 'LifeTile', Nearby ,SearchRad)
     {

        if(nearby.isinstate('verydead')) nearby.gotostate('dead');

     }          

   }
          
   if(LatentDamage>0)
    { 
      TakeDamage(LatentDamage,none,avec,avec,self.name);
    } 





}


State WaitAlive
{
 function trigger( actor Other, pawn EventInstigator)
 {
   GotoState('Alive');
 }
  


 function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation, 
                              Vector momentum, name damageType)
{     
    if(!bInvulnerable && Damage >= DamageThreshold)
     {
       LatentDamage=Damage;          
      }     
}
 
  
}










State WaitDead     /////////////////////////////////////////////
{
 function trigger( actor Other, pawn EventInstigator)
 {
 if(count == 0 ) gotostate('Verydead');
  else GotoState('Dead');
 }
  
function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation, 
                              Vector momentum, name damageType)
{     
    if(!bInvulnerable && Damage >= DamageThreshold)
     {
       LatentDamage=Damage;          
      }     
}
  
  
  
}

State() Dead
{
 function Trigger( actor Other, pawn EventInstigator )
     {
          Count= Countlives();
          if (Count == 3 ) 
          GotoState('WaitAlive');
          else GotoState('WaitDead');
          other.untrigger( self, EventInstigator);
     
     }
 
 function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation, 
                              Vector momentum, name damageType)
  {
    LatentDamage=0;
    if( !bInvulnerable && Damage>=DamageThreshold)
      {
          GotoState('Alive');
       }     
  }

begin:
  ScaleGlow=deadbright;
  if (oldstate) 
    {
       // Broadcast the UnTouch message to all matching actors.
          if( Event != '' )
               foreach AllActors( class 'Actor', Target, Event )
               {
                    Target.UnTouch( self );
                    log("*************************Untouched ",target.name);
               }     
     oldstate = false;
     }          
 

   
  if(LatentDamage>0)
    {
      TakeDamage(LatentDamage,none,avec,avec,self.name); 
     } 


 
}


 auto state verydead /////////////////////////////////////////////////////////
{
 function Trigger( actor Other, pawn EventInstigator )
     {
  // do nothing, speeds up large arrays by setting cells with no
  // neighbours to this state as only dead cells with neighbours can
  // become alive next cycle.
  // cells escape this state by being set to 'dead' when neighbouring
  // cell comes alive.
  // or by being shot in the normal fashion
     other.untrigger(self, EventInstigator);
     }

   function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation, 
                              Vector momentum, name damageType)
  {
    LatentDamage=0;
    if(!bInvulnerable && Damage>=DamageThreshold)
      {
          GotoState('Alive');
       }     
  }


  begin:
       scaleglow=dormantbright;
       oldstate=false;
}


state spinout
{

  function tick(float delattime)
     {
       setrotation(rotation+spin);
     }

 function beginstate()
   {
    disable('tick');

    bCollideWorld=true;
   }

   function landed(vector hitnormal)
    {
      destroy();
    }

 begin:
    scaleglow=1;
    sleep(frand()*10+1);  // spread the load a bit :-)
    spin = rotator(vrand())*0.2;
    scaleglow = 2;
    getaxes(rotation,x,y,z);
    setphysics(PHYS_Falling);
    velocity=((frand()*1500+500)*(-1))*z+(frand()*300*y);
    enable('tick');
 }

defaultproperties
{
      LatentDamage=0
      Count=0
      avec=(X=0.000000,Y=0.000000,Z=0.000000)
      oldstate=False
      bInvulnerable=False
      bLocatedNeighbours=False
      nearby=None
      searchrad=120.000000
      AliveBright=10.000000
      DeadBright=0.250000
      DormantBright=0.000000
      DamageThreshold=10.000000
      spin=(Pitch=0,Yaw=0,Roll=0)
      X=(X=0.000000,Y=0.000000,Z=0.000000)
      Y=(X=0.000000,Y=0.000000,Z=0.000000)
      Z=(X=0.000000,Y=0.000000,Z=0.000000)
      neighbours(0)=None
      neighbours(1)=None
      neighbours(2)=None
      neighbours(3)=None
      neighbours(4)=None
      neighbours(5)=None
      neighbours(6)=None
      neighbours(7)=None
      Numhbours=0
      Mesh=LodMesh'UTron.disktrail'
      bUnlit=True
      CollisionRadius=39.000000
      CollisionHeight=39.000000
      bCollideActors=True
      bProjTarget=True
}
