//-----------------------------------------------------------
//
//-----------------------------------------------------------
class BonusSaucer extends recogvader;

var texture tex1,tex2;
var int lifecount;
var bool suicide;
var class <actor> gifts[10];

//#exec AUDIO IMPORT FILE="vadersnd\weeooo.wav" name="saucernoise" GROUP=vaders
//#exec AUDIO IMPORT FILE="vadersnd\woowoowoo.wav" name="saucerhit" GROUP=vaders

function shift(vector newlocation)
{
 // set things up to move smoothly to next location
 local float cycletime;
 cycletime=3.0;
 velo=((newlocation-location)/cycletime)*1.25;
 enable('tick');
 destination=newlocation;

}


function timer()
{
  if (multiskins[1]==tex1)  multiskins[1]=tex2;
  else multiskins[1]=tex1;
  lifecount--;
  if(lifecount <= 0)
   {
     // play some sound,
     // spawn an effect
     Suicide=true;
     cutambient();
     destroy();
   }

}



function destroyed()
{
  local int points;
  central_scrutiniser(owner).saucer=none;
  // check for suicide and spawn goodies here
  if(!suicide)
    {
      if(frand()<0.2)
        {
          spawn(gifts[int(frand()*central_scrutiniser(owner).sheetcount*2)+int(frand()*1.1)],none,,,);
          spawn(class'botpack.UTTeleportEffect');
        }
       else
        {
          points=(rand(7)+1)*50;
          utronarcadegame(level.game).scorepoints(instigator,points);
        }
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
projectile(da).speed=projectile(da).speed * 16;
da.instigator=none; //utronarcadegame(level.game).scapegoat; //this gets set to the player otherwise and no damage occurs
return (projectile(da));
}

function playdead(pawn q)
{
   local pawn p;
   cutambient();
     for(p=level.pawnlist;p!=none;p=p.nextpawn)
       if(p.isa('tournamentplayer'))tournamentplayer(p).clientplaysound(Sound'Botpack.PulseGun.PulseBolt',true,true);
}

function cutambient()
{
   local pawn p;
    // kill ambient sound;
     for(p=level.pawnlist;p!=none;p=p.nextpawn)
      if(p.isa('tournamentplayer')) p.ambientsound=p.default.ambientsound;
}

function prebeginplay()
{
  local pawn p;
   tex1=texture'reddisc_01';
  tex2=texture'greendisc_01';
  multiskins[1]= tex1;
  disable('tick');
  destination=location;
  lifecount=200;
  settimer(0.1,true);
  gifts[0]=class'utron.overclocker';
  gifts[1]=class'utron.mux';
  //gifts[2]=class'utron.energyorb';
  //gifts[3]=class'utron.mplp';
  //gifts[4]=class'utron.mplpbooster';
  //gifts[5]=class'utron.energyorb';
  //gifts[6]=class'utron.mplpbooster';
  //gifts[7]=class'utron.mplp';
  gifts[8]=class'utron.mux';
  gifts[9]=class'utron.overclocker';
  // etc etc
 // log("***********Saucer is here!");
 for(p=level.pawnlist;p!=none;p=p.nextpawn)
      if(p.isa('tournamentplayer')) p.ambientsound=Sound'Botpack.ASMD.ImpactLoop';
}

defaultproperties
{
      tex1=None
      tex2=None
      lifecount=0
      Suicide=False
      gifts(0)=None
      gifts(1)=None
      gifts(2)=None
      gifts(3)=None
      gifts(4)=None
      gifts(5)=None
      gifts(6)=None
      gifts(7)=None
      gifts(8)=None
      gifts(9)=None
      Mesh=LodMesh'UTron.DiscProj'
      DrawScale=20.000000
      CollisionRadius=400.000000
      CollisionHeight=40.000000
      bCollideWorld=True
}
