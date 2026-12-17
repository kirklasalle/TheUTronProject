class DIGHitSpark extends DIGSpark;

simulated function
PostBeginPlay()
{
	Super.PostBeginPlay();
	Velocity *= 2;
}

defaultproperties
{
      LifeSpan=1.000000
}
