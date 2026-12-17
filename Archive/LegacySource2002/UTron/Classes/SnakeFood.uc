//-----------------------------------------------------------
// Food for lightcycle snakes... makes trails grow
//-----------------------------------------------------------
class SnakeFood extends Actor;

var float trailsize;
var float points,minscale;

event destroyed()
{
  if(owner.IsA('snakefooddropper'))
  {
    log(" *snakefood* dropping new one");
    SnakeFoodDropper(owner).dropone();
  }
  super.destroyed();
}

simulated function dotrail(float deltatime)
{
  local vector tempv, Segment_location;
  local dtrail b;
  local float traildist, lasttraildist;
  local bool abort;
  local int counter;
  local float prefade;

 if(role<role_authority || (Level.NetMode != NM_DedicatedServer))
 //don't bother spawning trail on server
 {


  // to catch up when disc moves more than one trail seg per tick
  // tralsize should be set to whatever the dimension of the trail segment is in dir of travel
   tempv=normal(velocity);
   abort=false;
   lasttraildist=99999;
   counter =0;
   segment_location=Location+(velocity*deltatime);  // location that gets rendered seems
                                                   // to be a tick ahead of us
   while(!abort)
   {
       // abort=true;  //uncomment to disable trail filling
        Segment_location=Segment_location-(trailsize*tempv);
        b = Spawn(class'SFTrail',,,Segment_Location);
        if(b!=none)
           {
             b.multiskins[1]=multiskins[1];
             b.fade( counter*(trailsize/vsize(velocity))); //prefade
           }

        traildist=vsize(Segment_location-Location);
        if(traildist > lasttraildist || traildist <= trailsize ) abort=true;
        else lasttraildist=traildist; // check to see if trail has gone past
        counter++;
        if(counter > 30) {
           Abort = true;
         // log( "*****************trail fill aborted due to overcount");
        }

   }
  // log("trail counter got to .. " $counter);
 }

}


auto state dropping
{

simulated event tick(float deltatime)
{
  Dotrail(deltatime);
}

function landed(vector hitnormal)
{
 gotostate('down');
}



begin: setphysics(Phys_Falling);


}

state down
{

event touch( actor other)
{
 log("snakefood touched"$other);
 if(other.IsA('cyclepawn'))
 {
  log("snake food adding points to "$other);
  cyclepawn(other).trailtime=cyclepawn(other).trailtime + (points/default.points);
  log(" *snake* food touched, trailtime is now "$cyclepawn(other).trailtime);
  if(level.Game.isa('UtronArcadeGame') )
   {
     UtronArcadeGame(level.Game).scorepoints(pawn(other),points);
   }
  destroy();
 }

}

function timer()
{
  drawscale = default.Drawscale*(points/default.points);
  drawscale = drawscale + minscale;
  scaleglow=1;
  settimer(0.5,false);
  if(points >0 )points =points-1;
  if (points == 0 ) destroy();//play a sound perhaps?
}

event tick(float deltatime)
{
  if (scaleglow > default.scaleglow) scaleglow = scaleglow-(4*deltatime);
  else scaleglow=default.scaleglow;
}


begin: settimer(0.5,false);
setphysics(PHYS_Rotating); // FIXME doesn't seem to work for some reason

}

defaultproperties
{
      TrailSize=80.000000
      points=20.000000
      minscale=1.000000
      DrawType=DT_Mesh
      Style=STY_Translucent
      Texture=None
      Mesh=LodMesh'UTron.Spike1'
      DrawScale=5.000000
      ScaleGlow=0.300000
      bUnlit=True
      CollisionRadius=72.000000
      CollisionHeight=64.000000
      bCollideActors=True
      bCollideWorld=True
      RotationRate=(Yaw=5000)
}
