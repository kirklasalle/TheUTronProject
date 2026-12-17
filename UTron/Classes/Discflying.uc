//=============================================================================
// DiscFlying2... experimenting with altfire mouse guidance
//=============================================================================

//=============================================================================
// projectile mesh
#exec OBJ LOAD FILE=..\Textures\UTrondiscs.utx PACKAGE=UTrondiscs
#exec mesh IMPORT MESH=DiscProj ANIVFILE=MODELS\DiscProj_a.3d DATAFILE=MODELS\DiscProj_d.3d X=0 Y=0 Z=0
#exec mesh ORIGIN MESH=DiscProj X=0 Y=40 Z=30
#exec mesh SEQUENCE MESH=DiscProj SEQ=All STARTFRAME=0 NUMFRAMES=2
#exec MESHMAP NEW MESHMAP=DiscProj MESH=DiscProj
#exec MESHMAP SCALE MESHMAP=DiscProj X=0.02 Y=0.02 Z=0.04
#exec MESHMAP SETTEXTURE MESHMAP=DiscProj NUM=1 TEXTURE=UTrondiscs.Base.metalDisc_01

//#exec OBJ LOAD FILE=..\Sounds\UTronMedia.uax PACKAGE=UTronMedia
class DiscFlying extends Projectile;

//this is the actual 'disk', a controlled projectile
var int NumWallHits,trailsize;
var bool bCanHitInstigator, bHitWater, bSwooping,bSwoop, bReturnFlightDamage;
Var float since, return_time,outward_time,maxdv,homingdv,fastseek,pull_in_radius;
var vector phases, Previous_location,oldvel, xdir,ydir,zdir , amplitudes,freqs;
var vector scaled_phases,oldloc,ServerLocation,ServerVelocity;
var rotator tempr, oldrot, storerot;
//var flightator flite;
var actor seektarget,oldseektarget;
var class <effects> blockeffect;
var bool bBlocked;  // set if disc is returning because it was blocked
var bool bHostile; //set if disc has been turned against owner
var float calmtime; // amount of time it takes a disc to calm down and become
                   // friendly when around owner, allows escape from hostile
                   // disc by dodging it for a while
var bool beenaway; // flag to stop immediate catch when shooting down from platforms
var pawn badblocker; // player who turned your disc against you with a slapback powerup
var int maxfill; //maximum number of trail segs to spawn per tick
var int Muxed,spread;
var bool bClone; //set if disc is a clone split off by a mux powerup
var discflying leader;
// robin: 28/10/01 changed a few 'instigators' to 'owners' to allow objects other than pawns to fire discs

var int oldyaw;
var float oldsmx,oldsmy,XSteeringFactor,YSteeringFactor;
var bool bDampDisc; // set true to give self levelling type guidance with altfire
var slapback slapbackr;
var OmniBlock OmniBlockr;
var bool bDebug;
var bool bDrunk;
var DeadlyDisc ThrowingDisc;
replication
{
 reliable if(role==role_authority)
                  seektarget,bSwoop,ThrowingDisc;

 unreliable if(role==role_authority)
             ServerLocation,ServerVelocity;


}

simulated function postbeginplay()
 {
  // log(" *discfly* running postbeginplay");
   if (role < role_authority && level.NetMode != NM_ListenServer)
   {
    // log(" *discfly* not running postbeginplay as role = "$role$" and netmode = "$level.NetMode);
     return;
   }

   setup();

 }

 simulated event postnetbeginplay()
 {
  setup();

 }

simulated function caught()
  {
   NotifyCatch();

 //  log("***********************caught it!");
   Destroy();
  }


simulated event destroyed()
{
 NotifyCatch();
// this will need changing if we ever get realistic catching in view working
 super.destroyed();
}

simulated function NotifyCatch()
{
    if (bClone)
        return;
    if (ThrowingDisc != None && !ThrowingDisc.bDeleteMe
        && ThrowingDisc.Owner == Instigator)
    {
        if (!ThrowingDisc.IsInState('Catching'))
            ThrowingDisc.GotoState('Catching');
    }
    else if (Role == ROLE_Authority && Instigator != None && Instigator.Health > 0)
        Log("[UTron Disc] WARNING: returning disc has no surviving owning weapon.");
}

simulated function SetRoll(vector NewVelocity)
     {
          local rotator newRot;
           // this is a bit simplistic atm, need to limit movement really
           // and maybe add slow return to horizontal.
          newRot = rotation;
          newrot.roll=(newrot.yaw-oldyaw)*128;
          SetRotation(newRot);
          oldyaw=rotation.Yaw;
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

simulated function clone(int spray)
 {
  local rotator rot;
  local vector X,Y,Z;
  local discflying splitter;
  // log("cloning myself" $spray);
   getaxes(rotation,X,Y,Z);
     rot = rotation;
     if(seektarget != none) rot.yaw=(rot.yaw + (spray* 16536))&65535;
     // make clones fly off to the side if seeking is on
     splitter=spawn(class,instigator,,location+(spray*25*y),rot);
     if(splitter!=none)
       {
         splitter.multiskins[1]=multiskins[1];
         splitter.velocity = splitter.velocity*0.9; // make the others a bit slower
         if(seektarget !=none) splitter.seektarget=seektarget;
         splitter.setamps(amplitudes);
         splitter.setfreqs(freqs);
         splitter.phases=phases;
         splitter.bClone=true;
         splitter.muxed = 0;
         splitter.leader=self;
       }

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
        b = Spawn(class'dtrail',,,Segment_Location);
        if(b!=none)
           {
             b.multiskins[1]=multiskins[1];
             if (VSize(velocity) > 1.0) b.fade(counter * (trailsize / VSize(velocity))); //prefade
           }

        traildist=vsize(Segment_location-Location);
        if(traildist > lasttraildist || traildist <= trailsize ) abort=true;
        else lasttraildist=traildist; // check to see if trail has gone past
        counter++;
        if(counter > maxfill) {
           Abort = true;
         // log( "*****************trail fill aborted due to overcount");
        }

   }
  // log("trail counter got to .. " $counter);
 }

}

simulated function Tick(float deltatime)
{
  local rotator next, steer;
  local vector tempv;
  local int DeltaYaw, DeltaPitch;
  local int YawDiff, PitchDiff;
  local float dmx,dmy,dbx,dby;

 if(role==role_authority && instigator !=none)
 {
   ServerLocation=Location;
   ServerVelocity=velocity;
   if( !instigator.isa('bot'))  bSwoop=(instigator.bAltFire!=0);
   else bSwoop = false; // don't allow bots to control disc in flight yet, no support
 }
 else
 {
  if(serverlocation != vect(0,0,0) )
  {
     setlocation(serverlocation);
     serverlocation=vect(0,0,0);
  }

  if(servervelocity!= vect(0,0,0))
  {
    velocity=servervelocity;
    servervelocity= vect(0,0,0);
  }
 }



   // player death check
   if(pawn(owner) !=none && (pawn(owner).isinstate('Dying') || pawn(owner).isinstate('GameEnded')))
      gotostate('Dud');

   //check to prevent immediate recatch when firing down off platforms
   if(!beenaway && instigator != none && (vsize(location-instigator.Location)>instigator.collisionradius*2))
         beenaway = true;

   if(bClone && leader != none && leader.isinstate('returning') && seektarget == none) gotostate('returning');


  if(!bswooping && bswoop && playerpawn(instigator) != none) // have we just gone from free flight to controlled mode?
     {
       bswooping=true;
       oldsmx=playerpawn(instigator).SmoothMousex;
       oldsmy=playerpawn(instigator).SmoothMousey;
       //if(instigator.IsA('UTronTournamentPlayer') )
       if(instigator.IsA('UTronTournamentPlayer') ) //===============testing
         {
         // log("just started swoop" $instigator);
         // UTronTournamentPlayer(instigator).oldviewrot=instigator.viewrotation ;
         UTronTournamentPlayer(instigator).bLockView=true;



         }
     }

 if(!bSwoop ) // have we dropped flight control and gone back to free flight?
    {
      bSwooping=false;
     // if(instigator.IsA('UTronTournamentPlayer') )
      if(instigator.IsA('UTronTournamentPlayer') )//==========testing
         {

       //    instigator.viewrotation=UTronTournamentPlayer(instigator).OldViewRot;
         UTronTournamentPlayer(instigator).bLockView=False;
     }
    }

  if (bswooping && playerpawn(instigator) == None) bswooping = false;
  if(bswooping)
    {
      steer=rot(0,0,0);
      //log("smy=" $playerpawn(instigator).smoothmousey);
      dmx=playerpawn(instigator).SmoothMousex; //log("dmx"$dmx);
      if(bDampDisc) dmx=oldsmx-dmx;
      oldsmx=playerpawn(instigator).SmoothMousex;
      dmy=playerpawn(instigator).SmoothMousey; //log("dmy"$dmy);
      if(bDampDisc) dmy=dmy-oldsmy;
      oldsmy=playerpawn(instigator).SmoothMousey;
      steer.Pitch=dmy*YSteeringFactor;
      steer.Yaw=dmx*XSteeringFactor;
      next=rotator(velocity);
      steer.Pitch=(steer.Pitch+next.Pitch)&65535;
      steer.Yaw=(steer.Yaw+next.Yaw)&65535;
      speed = VSize(Velocity);
      velocity=speed * vector(steer);
      setrotation(steer);

    }
     if(bHostile==true)  // make it twirl if it's returning hostile
    {
      next=rotation;
      next.roll=(next.roll+5000)&65535;
      setrotation(next);
    }
    else setroll(velocity);

    dotrail(DeltaTime);
    if(bdebug)
      {  // do some replication checks
        if(seektarget !=oldseektarget)
           {
            // log(" *discfly* seektarget changed! old, new:"@oldseektarget@SeekTarget);
             oldseektarget=seektarget;
           }
       }
}


 simulated  function setphases( vector ph)
     {
        ph.x=fclamp(ph.x,-1.0,1.0);
        ph.y=fclamp(ph.y,-1.0,1.0);
        ph.z=fclamp(ph.z,-1.0,1.0);
        phases=ph*3.1415926;   // as we're talking radians here and we want 1==180degrees out
     //   log(phases);

      }

simulated function setfreqs(vector fr)
{
      local float fmax;
      fmax=10;
      fr.x=fclamp(fr.x,0,fmax);
      fr.y=fclamp(fr.y,0,fmax);
      fr.z=fclamp(fr.z,0,fmax);
      freqs=fr*2*3.1415926;
     // log("freqs");
     // log(freqs);
}

simulated function setamps(vector amps)
{

 amplitudes=amps;
}

simulated function SetUp()
     {
          local vector X;
          local inventory I;
        //  log(" *discfly* running setup");
          X = vector(Rotation);
          Velocity = Speed * X;    // Impart ONLY forward vel
          if (instigator !=none )
            {
              if (ThrowingDisc == None)
                  ThrowingDisc = DeadlyDisc(Instigator.Weapon);
              i=instigator.FindInventoryType(class'overclocker');
             // log( " *discfly* overclocker check returns "$i$" instigator = "$instigator);
              if(false) for( i = Instigator.Inventory ;i!=none;i=I.Inventory)
                // log(" listing pawn inventory "$i);
             log( overclocker(i).UseCharge(1));
             if(i!=none && (overclocker(i).usecharge(1.0)>0))
             {
                velocity = velocity * 4;
                maxspeed=maxspeed*4;
                maxdv=maxdv*4;
                homingdv=homingdv*4;
                fastseek=fastseek*4;
                maxfill = 50;
             }
            }
          oldvel=velocity;
          if (instigator !=none && Instigator.HeadRegion.Zone.bWaterZone)
               bHitWater = true;
          previous_location=location;
          oldyaw=rotation.yaw;
        //  log(" *discfly* setting variable in hud ");
          if( playerpawn(instigator)!=none && playerpawn(instigator).myHUD != None
              && playerpawn(instigator).myHUD.IsA('utronhud'))
               UtronHud(playerpawn(instigator).myHUD).disc=self;

     }


/////////////////////////////////////////////////////
auto state Flying
{


simulated function ProcessTouch( Actor Other, Vector HitLocation )
  {
    local Pawn p;
    local vector toTarget;
    local float angle;

    // If we didn't hit ourselves
          if( (Other != Instigator && Other != Owner) || bHostile)
    {
      // And the target isn't blocking
      if( Other.IsA('Pawn') )
      {
        p = pawn(Other);
        if( p.Weapon != None && p.Weapon.IsA('DeadlyDisc') && p.Weapon.IsInState('Blocking') )
        {
         // log("past first block test");
          setlocation(oldlocation); //test to prevent bad blocks in netplay;
          toTarget = Normal(Location-p.Location);
          angle = Normal(vector(p.Rotation)) dot toTarget;
         // log("angle was " $angle);
         OmniBlockr=OmniBlock(p.FindInventoryType(class'OmniBlock'));
         SlapBackr=SlapBack(p.FindInventoryType(class'Slapback'));
        if( angle > 0 || (OmniBlockr != none && (OmniBlockr.usecharge(1)>0)))
        //  if(true)
          {
            Velocity *= -1; // Reverse direction, we've been blocked
            setlocation(location + normal(velocity) * abs(vsize(location-oldlocation)));
            deadlydisc(p.Weapon).PlayBlockRecoil(hitlocation.z);
            Spawn(blockeffect,,,location);
            bBlocked=true;
           // log("**********************Blocked!");
            if(slapbackr!=none && slapbackr.usecharge(1)>0 )
               {
                 bHostile=true;
                 calmtime=default.calmtime;
                 badblocker = p;
                // log("hostile mode set!!!");
               }
            GotoState('Returning');
            return;
          }//else log("failed angle test");
        }
      }

      // Then do damage
     if(!bHostile) Other.TakeDamage(Damage,Instigator,HitLocation,HitLocation,MyDamageType);
     else Other.TakeDamage(Damage,BadBlocker,HitLocation,HitLocation,MyDamageType);
     // slow down a touch to facilitate decelleration and return
     velocity = velocity / 3;
     gotostate('Returning');
    }

    if( beenaway && (other ==instigator || other == owner)) caught();   //we're back!



  }

     simulated function ZoneChange( Zoneinfo NewZone )
     {
          local Splash w;

          if (!NewZone.bWaterZone || bHitWater) Return;

          bHitWater = True;
          if ( Level.NetMode != NM_DedicatedServer )
          {
               w = Spawn(class'Splash',,,,rot(16384,0,0));
               w.DrawScale = 0.5;
               w.RemoteRole = ROLE_None;
          }
          Velocity=0.6*Velocity;
     }



     simulated function HitWall (vector HitNormal, actor Wall)
     {
          local vector Vel2D, Norm2D;
	  local Actor A;

          disable('tick');       // switch off swoop while calculating bounce
          bCanHitInstigator = true;
          PlaySound(ImpactSound, SLOT_Misc, 2.0);
         if(bswooping) velocity=oldvel; // stops accelleration on wall  bounces when swooping
          if ( (Mover(Wall) != None) && Mover(Wall).bDamageTriggered )
          {
               if ( Role == ROLE_Authority )
                    Wall.TakeDamage( Damage, instigator, Location, MomentumTransfer * Normal(Velocity), MyDamageType);
               Destroy();
               return;
          }
          NumWallHits++;
	//-----------------------------
	//Spawn(class'Spark35',,,Location, rotator(HitNormal)); //Spark3(blue), Spark32(yellow), Spark33(green),Spark35(red)
	/*  //still testing
	if (A.IsA('DiscFlying')
	{
		 if (Pawn(Owner).PlayerReplicationInfo.Team == 0)
		 	Spawn(class'Spark35',,,Location, rotator(HitNormal));

		else if (Owner(A).PlayerReplicationInfo.Team == 1)
			Spawn(class'Spark3',,,Location, rotator(HitNormal));

		else if (Owner(A).PlayerReplicationInfo.Team == 2)
			Spawn(class'Spark33',,,Location, rotator(HitNormal));

		else if (Owner(A).PlayerReplicationInfo.Team == 3)
			Spawn(class'Spark32',,,Location, rotator(HitNormal));

		else Spawn(class'SmallSpark',,,Location, rotator(HitNormal));
	}
	*/
	//-----------------------------
          MakeNoise(0.3);
          if ( NumWallHits > 40 )
               gotostate('returning');

          if ( NumWallHits == 1 )
          {


           Vel2D = Velocity;
               Vel2D.Z = 0;
               Norm2D = HitNormal;
               Norm2D.Z = 0;
               Norm2D = Normal(Norm2D);
               Vel2D = Normal(Vel2D);
               if ( (Vel2D dot Norm2D) < -0.999 )
               {
                    HitNormal = Normal(HitNormal + 0.6 * Vel2D);
                    Norm2D = HitNormal;
                    Norm2D.Z = 0;
                    Norm2D = Normal(Norm2D);
                    if ( (Vel2D dot Norm2D) < -0.999 )
                    {
                         if ( Rand(2) == 0 )
                              HitNormal = HitNormal + vect(0.05,0,0);
                         else
                              HitNormal = HitNormal - vect(0.05,0,0);
                         if ( Rand(2) == 0 )
                              HitNormal = HitNormal + vect(0,0.05,0);
                         else
                              HitNormal = HitNormal - vect(0,0.05,0);
                         HitNormal = Normal(HitNormal);
                    }
               }
          }
          Velocity -= 2 * (Velocity dot HitNormal) * HitNormal;
          SetRoll(Velocity);
          oldvel=velocity;
          oldrot=rotation;
          GetAxes(rotation,xdir,ydir,zdir);


   enable('tick');
     }


simulated function BeginState()
  {
          if (bClone ) SetTimer(0.6, false);
          else SetTimer(0.3, false);
         // SetUp();

          if ( Level.NetMode != NM_DedicatedServer )
          {
                    if ( Level.NetMode == NM_Standalone )
                    SoundPitch = 200 + 50 * FRand();
          }
  }



 simulated function Timer()
{
   local rotator dest;
   if(muxed>0)
   {
    clone(1*spread); // send one to the left
    muxed--;
    if(muxed > 0)
    {
     clone(-1*spread); // then to the right
     muxed--;
     if(muxed > 0 )
       {
         spread=spread+1;
         settimer(0.3,false); // and if there's more to go then do it again in a bit
       }
    }
   }



   if(seektarget !=none)
   {
    dest = rotator(Normal(seektarget.Location-Location));
    SetRotation(dest);
    // speed up turn rate when in close to avoid orbit traps
    if (VSize(seektarget.Location - Location) < Pull_in_radius) maxdv = fastseek;
    Velocity = capv(Speed * vector(Rotation));
   /*
   velocity=capv(velocity+(seektarget.location -location));
   SetRotation(rotator(velocity));
   */
    }
    outward_time=outward_time-0.1;
    if(outward_time <=0) gotostate('returning');
    if(pawn(seektarget) != none && pawn(seektarget).isinstate('Dying'))
      gotostate('returning'); // need to put this in tick if death and
                              // respawn takes less than 0.1sec
   settimer(0.1,false);
}
}


/////////////////////////////////////////////////////////////////////////////
simulated state Returning extends flying
{




  // Home in on the owner of the disk
simulated function Timer()
  {
    local rotator dest;

    if (Owner == None || Owner.bDeleteMe) { Destroy(); return; }
    dest = rotator(Normal(Owner.Location-Location));
    SetRotation(dest);
    // speed up turn rate when in close to avoid orbit traps
    if ((VSize(Owner.Location - Location) < Pull_in_radius))
       {
          if(!bHostile)  maxdv = fastseek;
          else
             {
              if(calmtime <=0) bHostile = false; //phew! dodged it enough
              calmtime = calmtime - TimerRate;
              // maybe put message with countdown in here
             }
       }


    Velocity = capv(Speed * vector(Rotation));

    return_time=return_time-TimerRate;
    if(return_time <0) caught();
  }



  // Timer handles tracking, is always on for disk return
  Begin:
    seektarget=instigator;
    maxdv=homingdv; // get home faster
    SetTimer(0.1,true);
    }


/////////////////////////////////////////////////////////////
simulated State dud  // disc now has dead owner
{
  simulated function landed(vector hitnormal)
  {
    destroy();
  }


  Simulated function tick(float deltatime)
  {
    DoTrail(deltatime);
  }

  Simulated function processtouch(actor other, vector hotlocation)
  {
  // make disc harmless when falling
  destroy(); // and pop when it hits anything
  }

  Begin:
  setphysics(PHYS_Falling);
  velocity=velocity*vect(0,0,1);// kill motion apart from vertical
  LifeSpan = 5; // stops hovering discs in mesa and other maps where you can fall and
                // bounce without hitting the ground

}

defaultproperties
{
      NumWallHits=0
      TrailSize=6
      bCanHitInstigator=False
      bHitWater=False
      bSwooping=False
      bSwoop=False
      bReturnFlightDamage=True
      since=0.000000
      return_time=15.000000
      outward_time=15.000000
      maxdv=360.000000
      homingdv=480.000000
      fastseek=640.000000
      pull_in_radius=170.000000
      phases=(X=0.000000,Y=0.000000,Z=0.000000)
      Previous_location=(X=0.000000,Y=0.000000,Z=0.000000)
      oldvel=(X=0.000000,Y=0.000000,Z=0.000000)
      xdir=(X=0.000000,Y=0.000000,Z=0.000000)
      ydir=(X=0.000000,Y=0.000000,Z=0.000000)
      zdir=(X=0.000000,Y=0.000000,Z=0.000000)
      amplitudes=(X=0.000000,Y=0.000000,Z=0.000000)
      freqs=(X=0.000000,Y=0.000000,Z=0.000000)
      scaled_phases=(X=0.000000,Y=0.000000,Z=0.000000)
      OldLoc=(X=0.000000,Y=0.000000,Z=0.000000)
      ServerLocation=(X=0.000000,Y=0.000000,Z=0.000000)
      ServerVelocity=(X=0.000000,Y=0.000000,Z=0.000000)
      tempr=(Pitch=0,Yaw=0,Roll=0)
      OldRot=(Pitch=0,Yaw=0,Roll=0)
      storerot=(Pitch=0,Yaw=0,Roll=0)
      seektarget=None
      oldseektarget=None
      blockeffect=Class'UTron.DiscBlockFX'
      bBlocked=False
      bHostile=False
      calmtime=3.000000
      beenaway=False
      badblocker=None
      maxfill=50
      Muxed=0
      Spread=1
      bClone=False
      Leader=None
      oldYaw=0
      oldsmx=0.000000
      oldsmy=0.000000
      XSteeringFactor=1.000000
      YSteeringFactor=1.000000
      bDampDisc=False
      SlapBackr=None
      OmniBlockr=None
      bDebug=False
      bDrunk=False
      speed=2700.000000
      MaxSpeed=10000.000000
      Damage=100.000000
      MomentumTransfer=15000
      MyDamageType="'"
      bNetTemporary=False
      RemoteRole=ROLE_SimulatedProxy
      LifeSpan=60.000000
      Mesh=LodMesh'UTron.DiscProj'
      AmbientGlow=255
      SoundRadius=12
      SoundVolume=255
      SoundPitch=200
      LightBrightness=255
      LightSaturation=255
      LightRadius=5
      bBounce=True
}
