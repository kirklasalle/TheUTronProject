class AILightCycle expands UTronMaleBotPlus; //Actor;

// vars
var int Health;

// special movement vars
var bool bTurnedLeftLastTime;			// to make sure you turn only once on a single keypress
var bool bTurnedRightLastTime;			// to make sure you turn only once on a single keypress
var float DistanceTravelledSinceLastTurn;
var vector CycleOldLocation;	// the player's location last tick
var EDodgeDir DodgeMove;
var float GroundSpeed;

// light cycle trail vars
var Wall LastWall;		// the last wall the player dropped
var vector LastWallSpot;	// location of the last wall
var float LastWallSize;		// collision radius of the last wall
var bool bDontDropWallThisTick;
var texture WallTexture;


//function BeginPlay() {
//	GotoState('Driving');
//}

//state Driving {
function PreBeginPlay()
{
	//bCanSpeak = true;
	//voicePitch = 0.25 + 0.5 * FRand();
	if ( CombatStyle == Default.CombatStyle)
		CombatStyle = CombatStyle + 0.4 * FRand() - 0.2;
	//bCanDuck = (FRand() < 0.5);
	Super.PreBeginPlay();
	CombatStyle = 1.0;
	//bCanDuck = false;
	//bCanStrafe = false;
	//startTime = Level.TimeSeconds;
}
/*
function eAttitude AttitudeToCreature(Pawn Other)
{
	if ( Other.IsA('Skaarj') )
	{
		if ( Other.IsA('SkaarjBerserker') )
			return ATTITUDE_Hate;
		else
			return ATTITUDE_Friendly;
	}

	else
		return ATTITUDE_Ignore;
}
*/
// no anims on the bike
	function PlayLanded(float f) { }
	function PlayHit(float Damage, vector HitLocation, name damageType, vector Momentum) { }
	function PlayDeathHit(float Damage, vector HitLocation, name damageType, vector Momentum) { }
	function PlayLeftHit(float tweentime) { }
	function PlayrightHit(float tweentime) { }
	function PlayGutHit(float tweentime) { }
	function PlayHeadHit(float tweentime) { }
	function PlayChatting() { }
	function PlayInAir() { }
	function PlayWaiting() { }
	function PlayFiring() { }
	function AnimEnd() { }
	exec function FeignDeath() { }  // can't feign death, you're a bike
	function ServerFeignDeath()	{ }  // can't feign death, you're a bike
	function ZoneChange( ZoneInfo NewZone ) { } // deal with bike entering water here, if needed?
	event Landed( vector HitNormal ) {
		local vector NewLocation;

		SnapLocation();
		SnapRotation();
		DesiredRotation=Rotation;
		Velocity=vector(Rotation)*GroundSpeed;
		DistanceTravelledSinceLastTurn=0;
		LastWallSpot=Location;
		LastWallSize=0;
		SetPhysics(PHYS_Projectile);
	}

	function BeginState() {
		SnapRotation();
		SnapLocation();
		SetPhysics(PHYS_Falling);
	}

	function Tick(float DeltaTime) {
		local vector OldAccel, NewLocation;
		local float distance;

		if (DodgeMove != DODGE_None && DodgeMove!=DODGE_Active) {
			//Dodge(DodgeMove);
		}
		//log("global tick, state is "$GetStateName()$" velocity="$Velocity);
		// check you are aligned to the grid
		/*
		switch(GetCurrentDirection(Rotation)) {
			case DODGE_Left: DODGE_Right:
				if (Location.Y % 50 != 0) {

				}
				break;
			case DODGE_Forward: DODGE_Back:  LastWallSpot.X=TOldLocation.X; break;
		}*/

		Mesh=LodMesh'OffsetLightCycle';		// should put this in a better place
		//Velocity=vector(Rotation)*GroundSpeed;
		//MoveTo(Location+vector(Rotation)*50, GroundSpeed);

		if (Role==ROLE_Authority) {
			If (WallInFront()) {
				CrashedIntoAWall();
			}
			distance=VSize(Location-CycleOldLocation);
			if (distance>100) distance=0;
			DistanceTravelledSinceLastTurn+=distance;
			//log("dont drop="$bDontDropWallThisTick);
			if (DistanceTravelledSinceLastTurn>=150 && !bDontDropWallThisTick) {
				//log("dropping wall, distance is "$distance$" distancesincelast="$DistanceTravelledSinceLastTurn);
				DistanceTravelledSinceLastTurn-=150;
				if (Physics==PHYS_Projectile) DropWall();
			} else if (bDontDropWallThisTick) {
				DistanceTravelledSinceLastTurn=0;
			}
			CycleOldLocation=Location;
			bDontDropWallThisTick=false;
		}

	}

//}

//function Tick(float DeltaTime) {

//}

event TakeDamage( int Damage, Pawn EventInstigator, vector HitLocation, vector Momentum, name DamageType) {
	Health=Health-Damage;
	if (Health<0) {
		GotoState('Dying');
	}
}

state Dying {
	function BeginState() {
		//local UT_SpriteBallExplosion s;
		local RingExplosion s;

		s = spawn(class'RingExplosion');
		DestroyWalls();
		bHidden=true;
		SetCollision(false, false, false);
		SetPhysics(PHYS_None);
		SetTimer(5.0, false);
	}

	function Timer() {
		destroy();
	}

	event TakeDamage( int Damage, Pawn EventInstigator, vector HitLocation, vector Momentum, name DamageType) { }
	function Tick(float DeltaTime) { }
}

//-------------------------------------------------------------------------
// Special bike functions
//-------------------------------------------------------------------------

function Dodge(eDodgeDir DodgeMove) {
	local rotator NewRotation;
	local vector NewLocation, TOldLocation;
	local Effects D;

	NewRotation=Rotation;
	NewLocation=Location;

	if (DodgeMove>DODGE_None && DodgeMove<DODGE_Active) {
		TOldLocation=Location;
		NewLocation.X=int(Location.X/50)*50;
		NewLocation.Y=int(Location.Y/50)*50;
		if (!SetLocation(NewLocation)) log("Failed to set location");

		if (Role==ROLE_Authority)
			DropCornerWall();

		switch(GetCurrentDirection(Rotation)) {
			case DODGE_Left: DODGE_Right:  LastWallSpot.Y=TOldLocation.Y; break;
			case DODGE_Forward: DODGE_Back:  LastWallSpot.X=TOldLocation.X; break;
		}


		//DropDebugChipAt(LastWallSpot+vect(0,0,50), 255, 0);
		//log("dodge chip at "$LastWallSpot);

		bDontDropWallThisTick=true;

		switch (DodgeMove) {
			case DODGE_Left: NewRotation.Yaw=32768; break;
			case DODGE_Right: NewRotation.Yaw=0; break;
			case DODGE_Forward: NewRotation.Yaw=49152; break;
			case DODGE_Back: NewRotation.Yaw=16384; break;
		}
		//NewRotation.Roll=1000;
		SetRotation(NewRotation);

		PlaySound(sound'UTron.Turn', SLOT_Misc, 254,, 1024);
		Velocity=vector(Rotation)*GroundSpeed;
		Acceleration=vect(0,0,0);
		DistanceTravelledSinceLastTurn=0;
		DodgeDir = DODGE_Active;
	}
}

// snaps the player's rotation to the x/y axes
function SnapRotation() {
	local rotator NewRotation;

	NewRotation=Rotation;

	NewRotation.Yaw=NewRotation.Yaw & 65535;
	NewRotation.Yaw=int(Rotation.Yaw/16384.0)*16384.0;
	NewRotation.Pitch=0;
	NewRotation.Roll=0;
	SetRotation(NewRotation);

	DesiredRotation.Yaw=DesiredRotation.Yaw & 65535;
	DesiredRotation.Yaw=int(DesiredRotation.Yaw/16384.0)*16384.0;
}

function SnapLocation() {
	local vector NewLocation;

	NewLocation=Location;
	NewLocation.X=int(Location.X/50)*50;
	NewLocation.Y=int(Location.Y/50)*50;
	SetLocation(NewLocation);
}

// if player collides with any geometry, he dies
function CrashedIntoAWall() {
	log(self$" CrashedIntoAWall()");
	//TakeDamage(1000, self, Location, vect(0,0,0), 'Wall');
	TakeDamage(1000, Pawn(Owner), Location, vect(0,0,0), 'Wall');
}

function bool WallInFront() {
	local Actor a;
	local Wall w;
	local vector HitLocation, HitNormal, EndTrace, StartTrace;
	local Effects D;

	EndTrace=Location+vector(Rotation)*CollisionRadius*1.5;

	DropDebugChipAt(EndTrace+vect(0,0,100), 255, 1.0);

  StartTrace=CycleOldLocation;
	//a=Trace(HitLocation, HitNormal, EndTrace, Location, true);
	foreach TraceActors(class'Wall', w, HitLocation, HitNormal, EndTrace, StartTrace) {
		if (W.IsA('LevelInfo'))
			return true;
		if (w.IsA('Wall') && w!=LastWall && w.Collides(Location+vector(Rotation)*CollisionRadius*1.5))
			return true;
	}

	//TraceActors( class BaseClass, out actor Actor, out vector HitLoc, out vector HitNorm, vector End, optional vector Start, option vector Extent );

	//if (a==none) return false;	// hit nothing
	//if (a.IsA('LevelInfo')) return true;		// hit geometry
	//if (a.IsA('Wall')) return Wall(a).Collides(Location+vector(Rotation)*CollisionRadius*1.5);  // hit a special wall actor
	return false;		// hit something else, let the player go through it
}

// drops a light cycle wall just behind the player, leading up to the last wall dropped
function DropWall() {
	local vector w,x,y,z;
	local Wall wall;
	local float DistanceFromEndOfLastWall;
	local int SizeOfwall;
	local Effects D;
	local string logstring;

	w=Location-vector(Rotation)*50;
	GetAxes(Rotation, X, Y, Z);

	if (X.X~=0) {
		w.X=Location.X;
		w.Y=int(w.Y/50.0)*50;
	} else if (X.Y~=0) {
		w.Y=Location.Y;
		w.X=int(w.X/50.0)*50;	// snap wall to a 50 unit grid
	} else {
		log("WARNING, X not quite right: "$X);
	}
	SizeOfwall=4;


	//DropDebugChipAt(w+vect(0,0,100), 255, 0);
	logstring="drop wall chip at "$w;

	if (LastWall!=none) {
		DistanceFromEndOfLastWall=VSize((w-LastWallSpot)*vect(1,1,0));
		DistanceFromEndOfLastWall-=LastWallSize;
		SizeOfWall=int((DistanceFromEndOfLastWall/50)+0.5);
		w-=vector(Rotation)*(SizeOfWall/2.0)*50;
		logstring=logstring$" Distancefrom="$DistanceFromEndOfLastWall$" SizeOfWall="$SizeofWall$" hmm="$(int(DistanceFromEndOfLastWall/50.0));
	}

	//log(logstring);

	LastWall=spawn(class'UTron.Wall',,,w);
	LastWall.Multiskins[1]=WallTexture;
	LastWall.DistanceFromEndOfLastWall=DistanceFromEndOfLastWall;
	LastWall.SizeWall(LastWallSpot,Location);
	LastWall.Creator=self;
	LastWallSpot=LastWall.Location;
	LastWallSize=LastWall.CollisionRadius;
}

// drops a light cycle wall exactly to the player's location, leading up to the last wall dropped
function DropCornerWall() {
	local vector w,x,y,z;
	local Wall wall;
	local float DistanceFromEndOfLastWall;
	local int SizeOfwall;

	w=Location;
	GetAxes(Rotation, X, Y, Z);
	if (X.X~=0) {
		w.X=Location.X;
		w.Y=int(w.Y/50.0)*50;
	} else if (X.Y~=0) {
		w.Y=Location.Y;
		w.X=int(w.X/50.0)*50;	// snap wall to a 50 unit grid
	} else {
		log("WARNING, X not quite right: "$X);
	}
	SizeOfwall=4;

	if (LastWall!=none) {
		DistanceFromEndOfLastWall=VSize((w-LastWallSpot)*vect(1,1,0));
		DistanceFromEndOfLastWall-=LastWallSize;
		SizeOfWall=DistanceFromEndOfLastWall/50;
		w-=vector(Rotation)*(SizeOfWall/2.0)*50;
	}

	LastWall=spawn(class'UTron.Wall',,,w);
	LastWall.Multiskins[1]=WallTexture;
	LastWall.SizeWall(LastwallSpot,Location);
	LastWall.Creator=self;
	LastWallSpot=Location;
	LastWallSize=0;
}

// makes all the player's walls fade out
function DestroyWalls() {
	local Wall w;

	foreach AllActors(class'Wall', w) {
		if (w.Creator==self) w.GotoState('FadingOut');
	}
}

// returns a dodge move indicating your current direction
function eDodgeDir GetCurrentDirection(Rotator r) {
	local eDodgeDir dir;

	r.Yaw=r.Yaw & 65535;
	r.Yaw=int(r.Yaw/16384.0)*16384;

	if (r.Yaw~=0) dir=DODGE_Right;
	if (r.Yaw~=16384) dir=DODGE_Back;
	if (r.Yaw~=32768) dir=DODGE_Left;
	if (r.Yaw~=49152) dir=DODGE_Forward;

	return dir;
}

// returns the relevant dodgemove to turn the player left 90 degrees
function eDodgeDir TurnLeft(Rotator r) {
	local eDodgeDir dir;

	r.Yaw=r.Yaw & 65535;
	r.Yaw=int(r.Yaw/16384.0)*16384;

	if (r.Yaw~=0) dir=DODGE_Forward;
	if (r.Yaw~=16384) dir=DODGE_Right;
	if (r.Yaw~=32768) dir=DODGE_Back;
	if (r.Yaw~=49152) dir=DODGE_Left;

	log("TurnLeft ("$Rotation$") = "$dir);

	return dir;
}

// returns the relevant dodgemove to turn the player right 90 degrees
function eDodgeDir TurnRight(Rotator r) {
	local eDodgeDir dir;

	r.Yaw=r.Yaw & 65535;
	r.Yaw=int(r.Yaw/16384.0)*16384;

	if (r.Yaw~=0) dir=DODGE_Back;
	if (r.Yaw~=16384) dir=DODGE_left;
	if (r.Yaw~=32768) dir=DODGE_Forward;
	if (r.Yaw~=49152) dir=DODGE_Right;

	log("TurnRight ("$Rotation$") = "$dir);

	return dir;
}

//-------------------------------------------------------------------------
// Debug functions
//-------------------------------------------------------------------------

function DropDebugChipAt(vector L, int glow, float life) {
	local Effects D;

	D=spawn(Class'Chip',self,'',L);
	if (D!=none) {
		D.AmbientGlow=glow;
		D.Style=STY_Normal;
		D.Lifespan=life;
		D.GotoState('');
		D.SetPhysics(PHYS_None);
	}
}

defaultproperties
{
      Health=100
      bTurnedLeftLastTime=False
      bTurnedRightLastTime=False
      DistanceTravelledSinceLastTurn=0.000000
      CycleOldLocation=(X=0.000000,Y=0.000000,Z=0.000000)
      DodgeMove=DODGE_None
      GroundSpeed=1500.000000
      LastWall=None
      LastWallSpot=(X=0.000000,Y=0.000000,Z=0.000000)
      LastWallSize=0.000000
      bDontDropWallThisTick=False
      WallTexture=None
      CollisionRadius=20.000000
      CollisionHeight=36.000000
}
