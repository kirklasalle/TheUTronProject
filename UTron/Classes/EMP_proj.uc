// ====================================================================
//  Class:  UTron.EMP_proj
//  Parent: UnrealShare.Grenade
//
//  <Enter a description here>
// ====================================================================

class EMP_proj extends Grenade;
var bool bHitWater;


simulated function PostBeginPlay()
{
	local vector X,Y,Z;
	local rotator RandRot;

	Super.PostBeginPlay();
	
	

	if ( Role == ROLE_Authority )
	{
		GetAxes(Instigator.ViewRotation,X,Y,Z);	
		Velocity = X * (Instigator.Velocity Dot X)*0.4 + Vector(Rotation) * (Speed +
			FRand() * 100);
		Velocity.z += 210;
	
		if (Instigator.HeadRegion.Zone.bWaterZone)
		{
			bHitWater = True;
			Velocity=0.8*Velocity;			
		}
	}	
}

simulated function ZoneChange( Zoneinfo NewZone )
{
	local waterring w;
	
	if (!NewZone.bWaterZone || bHitWater) Return;

	bHitWater = True;
	w = Spawn(class'WaterRing',,,,rot(16384,0,0));
	w.DrawScale = 0.2;
	w.RemoteRole = ROLE_None;
	Velocity=0.8*Velocity;
}

simulated function Tick(float DeltaTime)
{
}

simulated function Landed( vector HitNormal )
{
	HitWall( HitNormal, None );
}

simulated function ProcessTouch( actor Other, vector HitLocation )
{
	if ( Other!=instigator )
		Explosion(HitLocation);
		
}

simulated function HitWall( vector HitNormal, actor Wall )
{
	Explosion(Location+Vect(0,0,1)*16);
}

///////////////////////////////////////////////////////
function BlowUp(vector HitLocation)
{
	
	
	Spawn(Class'EMPulse',,'',Location, Instigator.ViewRotation);
	//Spawn(Class'Shockwave',,'',Location, Instigator.ViewRotation);
	PlaySound( Sound'UTronMedia1.SFX.SFXHitEchoEffect',,256.0,True,2000,0.9 );	
}

simulated function Explosion(vector HitLocation)
{
	BlowUp(HitLocation);
 	Destroy();
}

defaultproperties
{
      bHitWater=False
      DrawType=DT_Sprite
      Style=STY_Translucent
      Texture=Texture'Botpack.BoltCap.pEnd_a00'
      DrawScale=0.100000
      CollisionRadius=12.000000
      CollisionHeight=12.000000
      LightBrightness=255
      LightHue=165
      LightSaturation=255
      LightRadius=64
}
