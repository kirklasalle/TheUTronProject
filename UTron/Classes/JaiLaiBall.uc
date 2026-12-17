// ====================================================================
//  Class:  UTron.JaiLaiBall
//  Parent: Engine.Projectile
//
//  <Enter a description here>
// ====================================================================

class JaiLaiBall extends UTFlakShell;

#exec MESH IMPORT MESH=Sphere ANIVFILE=MODELS\Sphere_a.3d DATAFILE=MODELS\Sphere_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=Sphere X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=Sphere SEQ=All  STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Sphere SEQ=ball STARTFRAME=0 NUMFRAMES=1

#exec MESHMAP NEW   MESHMAP=Sphere MESH=Sphere
#exec MESHMAP SCALE MESHMAP=Sphere X=0.1 Y=0.1 Z=0.2

var int NumWallHits,trailsize;
var bool bCanHitInstigator, bHitWater;
var bool bCaught;  // set if JaiLai ball was caught
var JaiLai j;
//var JaiLaiball JBL;
var int maxfill;

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	Velocity = Vector(Rotation) * Speed;
	Velocity.z += 200;
	//SetPhysics(PHYS_Falling);
	if ( Level.bHighDetailMode  && !Level.bDropDetail )
		SetTimer(0.05,True);
	else
		SetTimer(0.25,True);
}

auto state Flying
{
	simulated function ProcessTouch (Actor Other, Vector HitLocation)
	{

	// Temporarily use Frand statement for 'catching' success.
	// Add code to keep from having a "bad catch"
	// A "bad catch" is outsite of the players "catch zone" or "reach" including
	// catching shots from behind.(same concept from Robin's Disc code)
	// =Define catch zone=
	// Later, =use frand for catch zone misses=
	// Maybe reduce the intervals of misses as player increases in skill.
	// It is pretty difficult to catch as it is.  =)
		local Pawn p;
    		local vector toTarget;
    		local float angle;

		if (jailai (pawn(other).weapon) !=none)
		j = JaiLai(pawn(other).weapon);

		if ( (j !=none) && (j.IsInState ('catching')) )
		{	//* if jalaiball is in Catch zone *//
		  	j.bLoaded=True;
			caught();
			j.gotostate('Idle');
		}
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

	simulated function SetRoll(vector NewVelocity)
	{
		local rotator newRot;

		newRot = rotator(NewVelocity);
		SetRotation(newRot);
	}

	simulated function HitWall (vector HitNormal, actor Wall)
	{
		local vector Vel2D, Norm2D;

		bCanHitInstigator = true;
		PlaySound(ImpactSound, SLOT_Misc, 2.0);
		//LoopAnim('Spin',1.0);
		if ( (Mover(Wall) != None) && Mover(Wall).bDamageTriggered )
		{
			if ( Role == ROLE_Authority )
				Wall.TakeDamage( Damage, instigator, Location, MomentumTransfer * Normal(Velocity), MyDamageType);
			//Destroy();
			return;
		}
		NumWallHits++;
		//SetTimer(0, False);
		MakeNoise(0.3);
		if ( NumWallHits > 50 )//was 6
			//Destroy();

		if ( NumWallHits == 1 )
		{
			Spawn(class'RingExplosion',,,Location, rotator(HitNormal));
			drawscale*=0.05;
			Vel2D = Velocity;
			Vel2D.Z = 0;
			Norm2D = HitNormal;
			Norm2D.Z = 0;
			Norm2D = Normal(Norm2D);
			Vel2D = Normal(Vel2D);
			if ( (Vel2D Dot Norm2D) < -0.999 )
			{
				HitNormal = Normal(HitNormal + 0.6 * Vel2D);
				Norm2D = HitNormal;
				Norm2D.Z = 0;
				Norm2D = Normal(Norm2D);
				if ( (Vel2D Dot Norm2D) < -0.999 )
				{
					if ( Rand(1) == 0 )
						HitNormal = HitNormal + vect(0.05,0,0);
					else
						HitNormal = HitNormal - vect(0.05,0,0);
					if ( Rand(1) == 0 )
						HitNormal = HitNormal + vect(0,0.05,0);
					else
						HitNormal = HitNormal - vect(0,0.05,0);
					HitNormal = Normal(HitNormal);
				}
			}
		}
		Velocity -= 2 * (Velocity dot HitNormal) * HitNormal;
		//SetRoll(Velocity); it's a completely white sphere... how can you tell roll...?
	}

	function SetUp()
	{
		local vector X;

		X = vector(Rotation);
		Velocity = Speed * X;     // Impart ONLY forward vel
		if (Instigator.HeadRegion.Zone.bWaterZone)
			bHitWater = True;
	}

	simulated function BeginState()
	{

		SetTimer(0.2, false);
		SetUp();

		if ( Level.NetMode != NM_DedicatedServer )
		{
			//LoopAnim('Spin',1.0);
			if ( Level.NetMode == NM_Standalone )
				SoundPitch = 200 + 50 * FRand();
		}
	}

	simulated function Timer()
	{
		bCanHitInstigator = false;

	}
}
//snipped from DiscFlying.uc, thatnls Robin
simulated function dotrail(float deltatime)
{
  local vector tempv, Segment_location;
  local jbtrail b;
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
	counter = 0;
	segment_location = Location + (velocity * deltatime);  // location that gets rendered seems
                                                   // to be a tick ahead of us
   //while(!abort)
   while(self !=none)
   {
       // abort=true;  //uncomment to disable trail filling
        Segment_location = Segment_location - (trailsize * tempv);
        b = Spawn(class'jbtrail',,,Segment_Location);
        if(b!=none)
           {
             b.multiskins[0]=multiskins[0];
             //need to add new skin from new texture pack
	     //b.skin = Texture'none'; //no team colors, just the ball skin
             b.fade( counter*(trailsize/vsize(velocity))); //prefade
           }

        traildist = vsize(Segment_location-Location);
        if(traildist > lasttraildist || traildist <= trailsize ) abort = true;
        else lasttraildist = traildist; // check to see if trail has gone past
        counter++;
        if(counter > maxfill)
	{
        Abort = true;
        log( "*****************trail fill aborted due to overcount");
        }

   }

 }

}


//==============================================
//code re-used from the DeadlyDisc
simulated function caught()
  	{

   		Destroy();
		j.bLoaded = True;
		if (Pawn(Owner) != None) Pawn(Owner).ClientMessage("catch successful!",'CriticalEvent');
		//j.gotostate('Idle');
		log("***********************I think we caught it!");
	}

defaultproperties
{
      NumWallHits=0
      TrailSize=0
      bCanHitInstigator=False
      bHitWater=False
      bCaught=False
      j=None
      maxfill=0
      MaxSpeed=500.000000
      Damage=60.000000
      MomentumTransfer=15000
      SpawnSound=Sound'UnrealI.Razorjack.StartBlade'
      ImpactSound=Sound'UTronMedia.SFX.SFXGeneric04'
      MiscSound=Sound'UnrealI.Razorjack.BladeThunk'
      AmbientSound=Sound'UnrealI.Razorjack.RazorHum'
      Texture=None
      Mesh=LodMesh'UTron.Sphere'
      DrawScale=0.200000
      AmbientGlow=255
      SoundRadius=12
      SoundVolume=255
      SoundPitch=200
      LightBrightness=255
      LightSaturation=255
      LightRadius=5
      bBounce=True
}
