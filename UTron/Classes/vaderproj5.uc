//-----------------------------------------------------------
//
//-----------------------------------------------------------
class vaderproj5 extends UTFlakShell;

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	Velocity = Vector(Rotation) * Speed;
	if ( Level.bHighDetailMode  && !Level.bDropDetail )
		SetTimer(0.05,True);
	else
		SetTimer(0.25,True);
}


simulated singular function Touch(Actor Other)
{
	local actor HitActor;
	local vector HitLocation, HitNormal, TestLocation;

	if ( Other.IsA('BlockAll') )
	{
		HitWall( Normal(Location - Other.Location), Other);
		return;
	}
	if ( (Other.bProjTarget || (Other.bBlockActors && Other.bBlockPlayers) )&& !(other.isa('recogvader')) )
	{
		//get exact hitlocation
	 	HitActor = Trace(HitLocation, HitNormal, Location, OldLocation, true);
		if (HitActor == Other)
		{
			if ( Other.bIsPawn
				&& !Pawn(Other).AdjustHitLocation(HitLocation, Velocity) )
					return;
			if( other.bIsPawn && pawn(other).weapon.isa('deadlydisc') && pawn(other).weapon.isinstate('blocking'))
			  {
			    velocity = velocity * -1;
			    setlocation(location + normal(velocity) * abs(vsize(location-oldlocation)));
			    tournamentplayer(other).clientplaysound(Sound'Botpack.PulseGun.PulseBolt',true,true);
                return;
			  }
			ProcessTouch(Other, HitLocation);
		}
		else
			ProcessTouch(Other, Other.Location + Other.CollisionRadius * Normal(Location - Other.Location));
	}
}

defaultproperties
{
}
