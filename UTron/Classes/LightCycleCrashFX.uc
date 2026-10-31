//=============================================================================
// LightCycleCrashFX: Authentic 1982 film Tron crash explosion effect
// Spawns shockwave ring, dispersed geometric derez sparks, and heavy audio impact.
//=============================================================================
class LightCycleCrashFX extends Effects;

simulated function PostBeginPlay()
{
	local int i;
	local vector Dir;
	local DIGSpark Spark;
	local UT_RingExplosion Ring;

	Super.PostBeginPlay();

	if (Level.NetMode != NM_DedicatedServer)
	{
		// 1. Expanding shockwave ring at point of impact
		Ring = Spawn(class'Botpack.UT_RingExplosion',,, Location, Rotation);
		if (Ring != None)
			Ring.DrawScale = 2.0;

		// 2. High-intensity geometric derez sparks (16 flying fragments)
		for (i = 0; i < 16; i++)
		{
			Dir = VRand();
			Dir.Z = Abs(Dir.Z) + 0.35; // Disperse upward and outward
			Spark = Spawn(class'UTron.DIGHitSpark',,, Location + Dir * 25.0);
			if (Spark != None)
			{
				Spark.Velocity = Dir * (350.0 + Rand(500));
				Spark.DrawScale = 1.2 + FRand() * 1.5;
			}
		}

		// 3. Play authentic cybernetic crash explosion sound
		PlaySound(Sound(DynamicLoadObject("UTronSFX.Explosion1", class'Sound')), SLOT_Misc, 12.0);
	}
}

defaultproperties
{
      bNetTemporary=True
      bAlwaysRelevant=True
      RemoteRole=ROLE_SimulatedProxy
      LifeSpan=2.000000
      DrawType=DT_None
}
