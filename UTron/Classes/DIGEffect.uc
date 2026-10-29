class DIGEffect extends Effects;

simulated function
PostBeginPlay()
{
	local int i,sparkCount;
	local Vector sparkLocation;

	sparkCount = FRand()*12 + 12;
	for (i = 0; i < sparkCount; i++) {
		sparkLocation.X = Location.X + 30*FRand()-15;
		sparkLocation.Y = Location.Y + 30*FRand()-15;
		sparkLocation.Z = Location.Z + 30*FRand()-15;
		Spawn(class'DIGSpark',,,sparkLocation);
	}
	Super.PostBeginPlay();
}

simulated function
Tick(float DeltaTime)
{
	if ( Level.NetMode == NM_DedicatedServer ) {
		Disable('Tick');
		return;
	}
	Fatness = 128 + 128*(Default.Lifespan-Lifespan);
	DrawScale = 0.1 + 0.2 * Lifespan;
	ScaleGlow = LifeSpan;
	LightBrightness = Default.LightBrightness * LifeSpan;
}

defaultproperties
{
      bNetOptional=True
      RemoteRole=ROLE_SimulatedProxy
      LifeSpan=1.000000
      AnimSequence="All"
      DrawType=DT_Mesh
      Style=STY_Translucent
      Texture=Texture'UnrealShare.DBEffect.de_A00'
      Skin=Texture'UnrealShare.DBEffect.de_A00'
      Mesh=LodMesh'UnrealShare.TeleEffect2'
      DrawScale=1.100000
      AmbientGlow=255
      bUnlit=True
      bParticles=True
      bMeshEnviroMap=True
      LightBrightness=210
      LightHue=30
      LightSaturation=224
      LightRadius=6
}
