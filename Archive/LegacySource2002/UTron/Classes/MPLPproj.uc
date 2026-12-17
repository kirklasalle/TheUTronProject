//-----------------------------------------------------------
//
//-----------------------------------------------------------
class MPLPproj extends Razor2;
// need to think about blocking support for this one
var bool bSecondproj;

replication
{
 unreliable if(role==role_authority)
                  bSecondProj;
}

simulated function prebeginplay()
{
 disable('tick');
 super.PreBeginPlay();
}

simulated function postnetbeginplay()
{
 enable('tick');  
}

function postbeginplay() 
{
 enable('tick');
} 

auto state flying
{

simulated function tick(float deltatime)
{
 local altMPLPBolt B;
 local vector x;
 local int toggle;
 //log("mplp proj owner is" $owner);
 if (Owner != none )  // have to wait for owner to replicate first
 {
    //  log("checking for bolts");
    foreach  AllActors( class'AltMPLPBolt',B)
    {
      //    log("found a bolt, owner is: " $b.owner);
      if( (b.owner == owner) && b.followme == none)
      {
       if(toggle == 1 || bSecondProj ) 
         {
       //       log("got a follower!" $B);
          b.followme = self;
          toggle = 0;
         }
         else toggle = 1; // use toggle to skip every other bolt as the mplp fires two projectiles 
       }
    }
    disable('Tick');
 }
}

}

defaultproperties
{
      bSecondproj=False
}
