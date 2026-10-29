// ====================================================================
//  Class:  UTron.DeathPacket
//  Parent: Engine.Projectile
//
//  This is a UTron Project uscript class created and
//  developed by in whole or part by KennyLives, ZedSquared
//  and LedZepperus (LedZep) Some code has been added to
//  or donated by community coders and integrated by the
//  UTron team coders - Thank you for all the help
//========================================================

class DeathPacket extends UTFlakShell;


#exec MESH IMPORT MESH=Sphere ANIVFILE=MODELS\Sphere_a.3d DATAFILE=MODELS\Sphere_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=Sphere X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=Sphere SEQ=All  STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Sphere SEQ=ball STARTFRAME=0 NUMFRAMES=1

#exec MESHMAP NEW   MESHMAP=Sphere MESH=Sphere
#exec MESHMAP SCALE MESHMAP=Sphere X=0.1 Y=0.1 Z=0.2


var int NumWallHits;
var bool bCanHitInstigator, bHitWater;

var bool bCaught;  // set if JaiLai ball was caught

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
		if ( bCanHitInstigator || (Other != Instigator) )
		{
			if ( Role == ROLE_Authority )
			{
				if ( Other.bIsPawn && (HitLocation.Z - Other.Location.Z > 0.62 * Other.CollisionHeight)
					&& (!Instigator.IsA('Bot') || !Bot(Instigator).bNovice) )
					Other.TakeDamage(3.5 * damage, instigator,HitLocation,
						(MomentumTransfer * Normal(Velocity)), 'decapitated' );
				else
					Other.TakeDamage(damage, instigator,HitLocation,
						(MomentumTransfer * Normal(Velocity)), 'shredded' );
			}
			if ( Other.bIsPawn )
				PlaySound(MiscSound, SLOT_Misc, 2.0);
			else
				PlaySound(ImpactSound, SLOT_Misc, 2.0);
			destroy();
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
		SetTimer(0, False);
		MakeNoise(0.3);
		if ( NumWallHits > 50 )//testing //==========was 6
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
		SetRoll(Velocity);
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

defaultproperties
{
      NumWallHits=0
      bCanHitInstigator=False
      bHitWater=False
      bCaught=False
      Damage=1.000000
      MomentumTransfer=95000
      DrawType=DT_Sprite
      Style=STY_Translucent
      Texture=Texture'Botpack.FlareFX.utflare5'
      DrawScale=0.100000
      bMeshEnviroMap=True
      CollisionRadius=12.000000
      CollisionHeight=12.000000
      bProjTarget=True
      LightEffect=LE_NonIncidence
      LightBrightness=255
      LightHue=165
      LightSaturation=72
      LightRadius=10
      bBounce=True
}
