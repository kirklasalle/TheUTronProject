//Program DerezEffect
class DerezBody extends Actor;

var DIGEffect effect;

simulated function Tick(float DeltaTime)
{
	if ( Level.NetMode == NM_DedicatedServer )
	{
		Disable('Tick');
		return;
	}
	
	ScaleGlow = LifeSpan;
	LightBrightness = Default.LightBrightness * LifeSpan;
	
}

defaultproperties
{
      effect=None
      bAlwaysRelevant=True
      LifeSpan=1.000000
      Style=STY_Translucent
      CollisionRadius=0.000000
      CollisionHeight=0.000000
      NetPriority=3.000000
}
