class DIGHealthSparker extends Effects;

simulated function
PostBeginPlay()
{
	SetTimer(0.1,true);
}

simulated function
Timer()
{
	local int i,sparkCount;
	local Vector sparkLocation;
	local DIGSpark spark;
	
	if (Owner == None) {
		Destroy();
//		log("*Health sparker lost its owner");
		return;
	}
	if ((Pawn(Owner).Health > 0) && !Owner.bHidden) {
//		log("*Considering sparking");
		if ((Rand(10)+1) > sqrt(Pawn(Owner).Health)) {
//			log("*Sparking");
			sparkLocation.X = Location.X + 40*FRand()-20;
			sparkLocation.Y = Location.Y + 60*FRand()-30;
			sparkLocation.Z = Location.Z + 40*FRand()-20;
			sparkCount = FRand()*4 + 2;
			for (i = 0; i < sparkCount; i++) {
				spark = Spawn(class'DIGHealthSpark',,,sparkLocation);
				spark.velocity *= 2;
				spark.velocity += Owner.velocity/2;
			}
		}
	}
}

defaultproperties
{
}
