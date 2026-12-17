class DIGSpark extends Effects;

simulated function
PostBeginPlay()
{
	local rotator RandRot;

	RandRot.Pitch += FRand() * 65534;
	RandRot.Yaw += FRand() * 65534;
	RandRot.Roll += FRand() * 65534;
	Velocity = Vector(RandRot) * (200+(FRand() * 100 - 50));

	if (Region.zone.bWaterZone)
		Velocity *= 0.65;
	Super.PostBeginPlay();
}

simulated function
Tick(float DeltaTime)
{
	if ( Level.NetMode!=NM_DedicatedServer ) 
		DrawScale = 0.1 + 0.2 * Lifespan;
	else
		Disable('Tick');
}

defaultproperties
{
      RemoteRole=ROLE_SimulatedProxy
      LifeSpan=0.500000
      DrawType=DT_SpriteAnimOnce
      Style=STY_Translucent
      Sprite=Texture'Botpack.FlakGlow.fglow_a00'
      Texture=Texture'UnrealShare.DBEffect.de_A00'
      Skin=Texture'UnrealShare.DBEffect.de_A00'
      DrawScale=0.350000
      ScaleGlow=0.600000
      bUnlit=True
      bBounce=True
      Mass=30.000000
}
