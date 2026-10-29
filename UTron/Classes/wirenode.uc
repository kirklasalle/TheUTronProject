//-----------------------------------------------------------
//  Wirenodes are actors which can spawn lines of other actors
//  between themselves when triggered or at load time.
//  Originally meant for use with diffuser tiles, can be used
//  to make activatable force field fences etc if suitable
//  actors are spawned.
//  Set templatetag to the tag of an example of the actors
//  to be spawned.
//-----------------------------------------------------------
class wirenode extends Keypoint;

var() float unitsize;
var() float gapsize;
var() float spawnrate;
var() bool bPreSpawn;
var() bool bChain;
var() bool bTriggerOnSpawn;
var() bool bForcescan; //force tiles to scan for neighbours after all have spawned
var() bool bLogTags; // list all tags in map when no template found, for debugging
var() bool bLockPitch, bLockRoll, bLockYaw;
var() bool bDebug;
var wirenode destinations[32];
var actor template;
var() name templatetag;
var int destcount,progress;
var bool bPreSpawning;

//TODO ... make triggerable? write up howto,
//copy texture and other properties from template also

function prebeginplay()
{
  local rotator rot;
  local tile t;
  local actor a;

  destcount=0;

  // find template actor
  foreach allactors(class'Actor',a,templatetag) template=a;
  if(template == none)
    {
      log("***************Wirenode couldn't locate template, " $self);
      log("tag we're looking for is " $templatetag);
      if(bLogTags)
         {
         log("tags in map are: ");
         foreach allactors(class'actor',template,) log( template $" tag is " $template.tag);
         }
      return;
    }
  // setup some vars
  if(unitsize==0) unitsize=template.collisionradius ;
  if(spawnrate==0) spawnrate= 1;

  findDestinations();

  progress=0;
  bPreSpawning=bPreSpawn;
  if(bPreSpawn && destcount > 0 ) while(bPreSpawning) timer();
  bPreSpawn=false;
}



function FindDestinations()
{
  local wirenode w;
  local int i;

  i=0;
   // look for destinations
  if(event !='') //leave event blank on last node in a chain
    {
     foreach allactors(class'wirenode', w ,event)
      {
        destinations[i] = w;
        if(bdebug) log("destination found " $w);
        i++;
        if(i==32)
          {
            log("********************** too many destinations on wirenode"$self$tag );
            break;
          }
      }
     }
     destcount=i;
}


event trigger(actor other, pawn eventinstigator)
{
  if(bdebug) log("************************ wirenode triggered" $self);
  if(bdebug) log("************************ instigator was " $eventinstigator);
  if(bPreSpawning) return;
  instigator=eventinstigator;
  progress=0;
  FindDestinations();
  bPreSpawning=true;
  if(destcount > 0) settimer(1/spawnrate,false);
  if(bdebug) log("************************** timmerrate is" $timerrate);

}


function timer()
{
   local bool bReset;
   local int i;
   local vector SpawnHere,To_There;
   local rotator rot;
   local actor a;
   local tile t;
   bReset=false;
   i=0;
   if(bDebug) log("*********************************wirenode timercall" $self);
   for (i=0;i<=destcount; i++)
     {
       if(destinations[i] !=none)
         {
          if(bDebug) log(" **************************** destination number " $i $" " $destinations[i].tag);
          to_there= normal(destinations[i].location - location );
          spawnhere=location+progress*((unitsize+gapsize)*to_there);
          rot = rotator(to_there);
          if (bLockPitch) rot.pitch=template.rotation.pitch;
          if (bLockYaw)   rot.yaw=template.rotation.yaw;
          if (bLockRoll)  rot.roll=template.rotation.roll;
          a=spawn(template.class,,,spawnhere,rot);
          if(bdebug) log("*********************** Spawned " $a $"  " $spawnhere);
          setprops(a);
          if(bTriggerOnSpawn) a.trigger(self,none);
          if(abs(vsize(destinations[i].location-spawnhere))<= unitsize)
            {
              if(bChain ) destinations[i].trigger(self,instigator);
              destinations[i]=none;
            }
          else bReset=true;

         }

     }
   progress++;
   bPreSpawning=bReset;
   if(bReset && !bPreSpawn) settimer(1/spawnrate,false);
   if((!bReset) && bForcescan) foreach allactors(class'tile', t ) t.neighbourscan();
}

function setprops(actor a)
{
  // this is ugly, anyone know of a better way to copy actors?
  local int i;

  a.Texture = template.Texture;
  for(i=0;i<=7;i++) a.MultiSkins[i]=template.MultiSkins[i];
  a.Style = template.Style;
  a.DrawType = template.DrawType;
  a.ScaleGlow = template.ScaleGlow;
  a.DrawScale = template.DrawScale;
  a.mesh = template.Mesh;
  a.SetCollisionSize(template.CollisionRadius,template.CollisionHeight);
  // maybe do something about state setting here?
  if(a.IsA('tile'))
     {
       tile(a).bInvulnerable = tile(template).bInvulnerable;
       tile(a).Searchradius = tile(template).Searchradius;
       if(a.IsA('diffuser'))
          {
            diffuser(a).faderate=diffuser(template).faderate;
            diffuser(a).transfer=diffuser(template).transfer;
            diffuser(a).touchiness=diffuser(template).touchiness;
            diffuser(a).baseglow=diffuser(template).baseglow;
            diffuser(a).bfadeout=diffuser(template).bfadeout;
          }
     }
  if(a.IsA('projectile'))
    {
      projectile(a).speed=projectile(template).speed;
      if(projectile(a).speed == 0) a.Velocity=vect(0,0,0);  // bodge to account for
      // the fact that velocity is set up in prebeginplay in most projectiles
      // so altering speed here has no effect, therefore catch a common case explicitly.
    }
// that'll do for now, add more when necessary
}

defaultproperties
{
      unitsize=64.000000
      gapsize=16.000000
      spawnrate=0.000000
      bPreSpawn=False
      bChain=True
      bTriggerOnSpawn=False
      bForcescan=True
      bLogTags=False
      bLockPitch=True
      bLockRoll=True
      bLockYaw=True
      bDebug=False
      Destinations(0)=None
      Destinations(1)=None
      Destinations(2)=None
      Destinations(3)=None
      Destinations(4)=None
      Destinations(5)=None
      Destinations(6)=None
      Destinations(7)=None
      Destinations(8)=None
      Destinations(9)=None
      Destinations(10)=None
      Destinations(11)=None
      Destinations(12)=None
      Destinations(13)=None
      Destinations(14)=None
      Destinations(15)=None
      Destinations(16)=None
      Destinations(17)=None
      Destinations(18)=None
      Destinations(19)=None
      Destinations(20)=None
      Destinations(21)=None
      Destinations(22)=None
      Destinations(23)=None
      Destinations(24)=None
      Destinations(25)=None
      Destinations(26)=None
      Destinations(27)=None
      Destinations(28)=None
      Destinations(29)=None
      Destinations(30)=None
      Destinations(31)=None
      Template=None
      templatetag="None"
      destcount=0
      Progress=0
      bPreSpawning=False
      bStatic=False
      bDirectional=True
      bEdShouldSnap=True
}
