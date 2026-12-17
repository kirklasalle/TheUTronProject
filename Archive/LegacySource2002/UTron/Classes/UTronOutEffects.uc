// ====================================================================
//  Class:  UTron.UTronOutEffects
//  Parent: Engine.Effects
//
//  <Enter a description here>
// ====================================================================

class UTronOutEffects extends Effects;

#exec TEXTURE IMPORT NAME=TPEffect FILE=Textures\Teleport.PCX GROUP="Skins"

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	if ( Level.bDropDetail )
	{
		LightType = LT_None;
		LifeSpan *= 0.7;
	}
}

auto state Explode
{
	simulated function Tick(float DeltaTime)
	{
		if ( Level.NetMode == NM_DedicatedServer )
		{
			Disable('Tick');
			return;
		}
		ScaleGlow = Lifespan;
		DrawScale = 0.1 + 0.2 * (Scaleglow);	
		LightBrightness = (ScaleGlow) * 210.0;
		if ( LifeSpan < 0.3 )
			SetPhysics(PHYS_Projectile);
	}
}

defaultproperties
{
      LifeSpan=1.000000
      AnimSequence="All"
      DrawType=DT_Mesh
      Style=STY_Translucent
      Texture=None
      DrawScale=0.600000
      bParticles=True
      bMeshEnviroMap=True
      LightBrightness=255
      LightHue=170
      LightSaturation=96
      LightRadius=6
}
