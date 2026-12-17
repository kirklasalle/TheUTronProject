// ====================================================================
//  Class:  UTron.TankMesh
//  Parent: UTron.UTronTournamentPlayer
//
// Tank control code used from Dalai cyclepawn and modified for tank player
//
// Tank mesh controlled by player for Tank battles in UTron
// moves in a general tank manner
//-----------------------------------------------------------
class TankMesh extends UTronTournamentPlayer;

//#exec obj load file=..\Textures\Utron6.utx package=Utron6
//#exec obj load file=..\Textures\UTron1.utx package=UTron1

#exec mesh import mesh=TankMesh anivfile=Models\TankMesh_a.3d datafile=Models\TankMesh_d.3d x=0 y=0 z=0 mlod=0
#exec mesh origin mesh=TankMesh x=0 y=0 z=0 YAW=64
#exec mesh sequence mesh=TankMesh seq=All startframe=0 numframes=1

#exec meshmap new meshmap=TankMesh mesh=TankMesh
#exec meshmap scale meshmap=TankMesh x=0.5 y=0.8 z=0.8


// special movement vars
var bool bTurnedLeftLastTime;			// to make sure you turn only once on a single keypress
var bool bTurnedRightLastTime;			// to make sure you turn only once on a single keypress
var float DistanceTravelledSinceLastTurn;
var vector TankOldLocation;	// the player's location last tick
var RotationActor MyRotationActor;	// controls the bike's rotation towards ViewRotation when in FreeBike mode
var float RotationMomentum;		// rotation builds up
var rotator OldActorRotation;


// give the player the appearance of a bike
simulated function BeginPlay() {

	Super.BeginPlay();
	//Mesh=LodMesh'TankMesh';

  //Multiskins[0] = TeamTankSkins[pawn(owner).PlayerReplicationInfo.Team];

  if (MyRotationActor==none) MyRotationActor=spawn(class'RotationActor');
  if (Role==ROLE_Authority) {
                            //need new tank sounds
  	//PlaySound(Sound(DynamicLoadObject("UTronMedia1.TANK",class'sound')),SLOT_Interface, 10.0);

  }
}


// in this state the player will travel forwards in a straight line constantly
// pressing the strafe left or right key will turn the player 90 degrees
state TankPlayer
{
ignores SeePlayer, HearNoise;

	// if two players collide, they both die
	event Bump( Actor Other ) {
		//log(self$" bump "$Other);
		if (Other.IsA('Pawn')) {
			Other.TakeDamage(1000, self, Location, Velocity, 'RunDown');
			TakeDamage(1000, Pawn(Other), Other.Location, Other.Velocity, 'RunDown');
		}
	}

	// use the dodge for turns
	function Dodge(eDodgeDir DodgeMove) {
		local rotator NewRotation;
		local vector NewLocation, TOldLocation;
		local Effects D;

		NewRotation=Rotation;
		NewLocation=Location;

		if (DodgeMove>DODGE_None && DodgeMove<DODGE_Active) {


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

	// updates the player's acceleration, executes the dodgemoves
	function ProcessMove(float DeltaTime, vector NewAccel, eDodgeDir DodgeMove, rotator DeltaRot) {
		local vector OldAccel, NewLocation;
		local float distance;

		OldAccel = Acceleration;
		Acceleration = NewAccel;
		bIsTurning = ( Abs(DeltaRot.Yaw/DeltaTime) > 100 );

		if ( DodgeMove == DODGE_Active )
			DodgeDir = DODGE_Active;
		else if (DodgeMove != DODGE_None) {
			Dodge(DodgeMove);
		}


		//Mesh=LodMesh'TankMesh';		// should put this in a better place


			distance=VSize(Location-TankOldLocation);
			if (distance>100) distance=0;
			DistanceTravelledSinceLastTurn+=distance;
		    TankOldLocation=Location;
		}
	}

	event PlayerTick( float DeltaTime )
	{
		if ( bUpdatePosition )
			ClientUpdatePosition();

		PlayerMove(DeltaTime);
	}

	// runs clientside, reads the player's input, sets their acceleration and dodgemove accordingly
	// then sends these to the server while simulating the movement locally
	function PlayerMove( float DeltaTime )
	{
		local vector X,Y,Z, NewAccel;
		local EDodgeDir OldDodge;
		local eDodgeDir DodgeMove;
		local rotator OldRotation;
		local float Speed2D;
		local bool	bSaveJump;
		local name AnimGroupName;
		local bool bBoosting, bTurningLeft, bTurningRight;

		GetAxes(Rotation,X,Y,Z);

		// read in the player's inputs to decide certain things
		if (aForward>0) bBoosting=true; else bBoosting=false;
		if (aStrafe<0 && !bTurnedLeftLastTime) { bTurningLeft=true; bTurnedLeftLastTime=true; }
		if (aStrafe>0 && !bTurnedRightLastTime) { bTurningRight=true; bTurnedRightLastTime=true; }
		if (aStrafe==0) { bTurnedLeftLastTime=false; bTurnedRightLastTime=false; DodgeDir=DODGE_None; }

		// Bikes can't dodge, but we're going to use this var to pass the special 90 degree turns
		if ( DodgeDir == DODGE_Active )
			DodgeMove = DODGE_Active;
		else if (bTurningLeft) {
			DodgeMove=TurnLeft(Rotation);
		} else if (bTurningRight) {
			DodgeMove=TurnRight(Rotation);
		} else {
			DodgeMove = DODGE_None;
		}

		UpdateRotation(DeltaTime, 1);

		// clear all the inputs to standards, bike only travels straight forward
		aForward = 3000;
		aStrafe  = 0;
		aLookup  = 0;
		aTurn    = 0;

		// Update acceleration.
		NewAccel = aForward*X + aStrafe*Y;
		NewAccel.Z = 0;
        OldRotation = Rotation;

		if ( bPressedJump && (AnimGroupName == 'Dodge') )
		{
			bSaveJump = true;
			bPressedJump = false;
		}
		else
			bSaveJump = false;

		if ( Role < ROLE_Authority ) // then save this move and replicate it
			ReplicateMove(DeltaTime, NewAccel, DodgeMove, OldRotation - Rotation);
		else
			ProcessMove(DeltaTime, NewAccel, DodgeMove, OldRotation - Rotation);
		bPressedJump = bSaveJump;
	}

	function BeginState() {
		local rotator NewRotation;
		if ( Mesh == None )
			SetMesh();
		WalkBob = vect(0,0,0);
		DodgeDir = DODGE_None;
		bIsCrouching = false;
		bIsTurning = false;
		bPressedJump = false;
		bBehindView=true;
		if (Physics != PHYS_Falling) SetPhysics(PHYS_Walking);
		if ( !IsAnimating() )
			PlayWaiting();
		AmbientSound=sound'LoopHum';
		SoundRadius=254;
		SoundVolume=254;
		while (Rotation.Yaw<0) {
			NewRotation.Yaw=NewRotation.Yaw+65536;
			SetRotation(NewRotation);

		}
		DistanceTravelledSinceLastTurn=-100;
	}

	function EndState() {
		WalkBob = vect(0,0,0);
		bIsCrouching = false;
		AmbientSound=none;

	}

	// DALAI: Similar to the normal UpdateRotation, except the player's rotation doesn't follow the ViewRotation
	function UpdateRotation(float DeltaTime, float maxPitch) {
		local rotator newRotation;

		//DesiredRotation = ViewRotation; //save old rotation
		ViewRotation.Pitch += 32.0 * DeltaTime * aLookUp;
		ViewRotation.Pitch = ViewRotation.Pitch & 65535;
		If ((ViewRotation.Pitch > 18000) && (ViewRotation.Pitch < 49152)) {
			If (aLookUp > 0)
				ViewRotation.Pitch = 18000;
			else
				ViewRotation.Pitch = 49152;
		}
		ViewRotation.Yaw += 32.0 * DeltaTime * aTurn;
		ViewShake(deltaTime);
		ViewFlash(deltaTime);
	}

	//
	// Send movement to the server.
	// Passes acceleration in components so it doesn't get rounded.
	// DALAI: Similar to the normal ServerMove, except the player's rotation doesn't follow the ViewRotation
	//
	function ServerMove
	(
		float TimeStamp,
		vector InAccel,
		vector ClientLoc,
		bool NewbRun,
		bool NewbDuck,
		bool NewbJumpStatus,
		bool bFired,
		bool bAltFired,
		bool bForceFire,
		bool bForceAltFire,
		eDodgeDir DodgeMove,
		byte ClientRoll,
		int View,
		optional byte OldTimeDelta,
		optional int OldAccel
	)
	{
		local float DeltaTime, clientErr, OldTimeStamp;
		local rotator DeltaRot, Rot;
		local vector Accel, LocDiff;
		local int maxPitch, ViewPitch, ViewYaw;
		local actor OldBase;
		local bool NewbPressedJump, OldbRun, OldbDuck;
		local eDodgeDir OldDodgeMove;

		// If this move is outdated, discard it.
		if ( CurrentTimeStamp >= TimeStamp )
			return;

		// if OldTimeDelta corresponds to a lost packet, process it first
		if (  OldTimeDelta != 0 ) {
			OldTimeStamp = TimeStamp - float(OldTimeDelta)/500 - 0.001;
			if ( CurrentTimeStamp < OldTimeStamp - 0.001 ) {
				// split out components of lost move (approx)
				Accel.X = OldAccel >>> 23;
				if ( Accel.X > 127 )
					Accel.X = -1 * (Accel.X - 128);
				Accel.Y = (OldAccel >>> 15) & 255;
				if ( Accel.Y > 127 )
					Accel.Y = -1 * (Accel.Y - 128);
				Accel.Z = (OldAccel >>> 7) & 255;
				if ( Accel.Z > 127 )
					Accel.Z = -1 * (Accel.Z - 128);
				Accel *= 20;

				OldbRun = ( (OldAccel & 64) != 0 );
				OldbDuck = ( (OldAccel & 32) != 0 );
				NewbPressedJump = ( (OldAccel & 16) != 0 );
				if ( NewbPressedJump )
					bJumpStatus = NewbJumpStatus;

				switch (OldAccel & 7) {
					case 0:
						OldDodgeMove = DODGE_None;
						break;
					case 1:
						OldDodgeMove = DODGE_Left;
						break;
					case 2:
						OldDodgeMove = DODGE_Right;
						break;
					case 3:
						OldDodgeMove = DODGE_Forward;
						break;
					case 4:
						OldDodgeMove = DODGE_Back;
						break;
				}
				//log("Recovered move from "$OldTimeStamp$" acceleration "$Accel$" from "$OldAccel);
				MoveAutonomous(OldTimeStamp - CurrentTimeStamp, OldbRun, OldbDuck, NewbPressedJump, OldDodgeMove, Accel, rot(0,0,0));
				CurrentTimeStamp = OldTimeStamp;
			}
		}

		// View components
		ViewPitch = View/32768;
		ViewYaw = 2 * (View - 32768 * ViewPitch);
		ViewPitch *= 2;
		// Make acceleration.
		Accel = InAccel/10;

		NewbPressedJump = (bJumpStatus != NewbJumpStatus);
		bJumpStatus = NewbJumpStatus;

		// handle firing and alt-firing
		if ( bFired ) {
			if ( bForceFire && (Weapon != None) )
				Weapon.ForceFire();
			else if ( bFire == 0 )
				Fire(0);
			bFire = 1;
		}
		else
			bFire = 0;


		if ( bAltFired ) {
			if ( bForceAltFire && (Weapon != None) )
				Weapon.ForceAltFire();
			else if ( bAltFire == 0 )
				AltFire(0);
			bAltFire = 1;
		}
		else
			bAltFire = 0;

		// Save move parameters.
		DeltaTime = TimeStamp - CurrentTimeStamp;
		if ( ServerTimeStamp > 0 ) {
			// allow 1% error
			TimeMargin += DeltaTime - 1.01 * (Level.TimeSeconds - ServerTimeStamp);
			if ( TimeMargin > MaxTimeMargin ) {
				// player is too far ahead
				TimeMargin -= DeltaTime;
				if ( TimeMargin < 0.5 )
					MaxTimeMargin = Default.MaxTimeMargin;
				else
					MaxTimeMargin = 0.5;
				DeltaTime = 0;
			}
		}

		CurrentTimeStamp = TimeStamp;
		ServerTimeStamp = Level.TimeSeconds;
		Rot.Roll = 256 * ClientRoll;
		ViewRotation.Pitch = ViewPitch;
		ViewRotation.Yaw = ViewYaw;
		ViewRotation.Roll = 0;
		//SetRotation(Rot);

		OldBase = Base;

		// Perform actual movement.
		if ( (Level.Pauser == "") && (DeltaTime > 0) )
			MoveAutonomous(DeltaTime, NewbRun, NewbDuck, NewbPressedJump, DodgeMove, Accel, DeltaRot);

		// Accumulate movement error.
		if ( Level.TimeSeconds - LastUpdateTime > 500.0/Player.CurrentNetSpeed )
			ClientErr = 10000;
		else if ( Level.TimeSeconds - LastUpdateTime > 180.0/Player.CurrentNetSpeed ) {
			LocDiff = Location - ClientLoc;
			ClientErr = LocDiff Dot LocDiff;
		}

		// If client has accumulated a noticeable positional error, correct him.
		if ( ClientErr > 3 ) {
			if ( Mover(Base) != None )
				ClientLoc = Location - Base.Location;
			else
				ClientLoc = Location;
			if (ClientErr!=10000) log("Client Error at "$TimeStamp$" is "$ClientErr$" with acceleration "$Accel$" LocDiff "$LocDiff$" Physics "$Physics);
			LastUpdateTime = Level.TimeSeconds;
			ClientAdjustPosition
			(
				TimeStamp,
				GetStateName(),
				Physics,
				ClientLoc.X,
				ClientLoc.Y,
				ClientLoc.Z,
				Velocity.X,
				Velocity.Y,
				Velocity.Z,
				Base
			);
		}
		//log("Server "$Role$" moved "$self$" stamp "$TimeStamp$" location "$Location$" Acceleration "$Acceleration$" Velocity "$Velocity);
	}

	// give the player a third person view
	event PlayerCalcView(out actor ViewActor, out vector CameraLocation, out rotator CameraRotation ) {
		local Pawn PTarget;

		if ( ViewTarget != None ) {
			ViewActor = ViewTarget;
			CameraLocation = ViewTarget.Location;
			CameraRotation = ViewTarget.Rotation;
			PTarget = Pawn(ViewTarget);
			if ( PTarget != None ) {
				if ( Level.NetMode == NM_Client ) {
					if ( PTarget.bIsPlayer )
						PTarget.ViewRotation = TargetViewRotation;
					PTarget.EyeHeight = TargetEyeHeight;
					if ( PTarget.Weapon != None )
						PTarget.Weapon.PlayerViewOffset = TargetWeaponViewOffset;
				}
				if ( PTarget.bIsPlayer )
					CameraRotation = PTarget.ViewRotation;
				if ( !bBehindView )
					CameraLocation.Z += PTarget.EyeHeight;
			}
			if ( bBehindView )
				CalcBehindView(CameraLocation, CameraRotation, 700); // if viewing another object, give a nice high view of it
			return;
		}

		ViewActor = Self;
		CameraLocation = Location;

		if( bBehindView ) //up and behind
			CalcBehindView(CameraLocation, CameraRotation, 450);
		else
		{
			// First-person view.
			CameraRotation = ViewRotation;
			CameraLocation.Z += EyeHeight;
			// no bob on a bike! CameraLocation += WalkBob;
		}

	}

	function CalcBehindView(out vector CameraLocation, out rotator CameraRotation, float Dist)
	{
		local vector View,HitLocation,HitNormal;
		local float ViewDist;

		CameraRotation = ViewRotation;
		CameraRotation.Yaw = CameraRotation.Yaw - 1000;
		//CameraRotation.Pitch=-5000;
		View = vect(1,0,0) >> CameraRotation;
		//if( Trace( HitLocation, HitNormal, CameraLocation - (Dist + 30) * vector(CameraRotation), CameraLocation ) != None )
	//		ViewDist = FMin( (CameraLocation - HitLocation) Dot View, Dist );
	//	else
			ViewDist = Dist;
		CameraLocation -= (ViewDist - 30) * View;
		if(CameraLocation.Z < (location.Z + 5))
          {
            cameralocation.Z = location.Z + 5; //stop camera sinking beneath floor
           // CameraLocation=(normal(location-cameralocation) * viewdist)+cameralocation;
            CameraRotation.Pitch = 0;
          }
	}



	// when player dies, make a big explosion
	function PlayDying(name DamageType, vector HitLoc) {
		local SHockWave sw;

		sw = spawn(class'ShockWave');
	}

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

		NewLocation=Location;
		NewLocation.X=int(Location.X/50)*50;
		NewLocation.Y=int(Location.Y/50)*50;
		if (!SetLocation(NewLocation)) log("Failed to set location");
//		SnapRotation();
		Velocity=vector(Rotation)*GroundSpeed;
		DistanceTravelledSinceLastTurn=0;

	}
//}
//-------------------------------------------------------------------------
// End of TrailBike state
//-------------------------------------------------------------------------

//-------------------------------------------------------------------------
// Special bike functions
//-------------------------------------------------------------------------

// snaps the player's rotation to the x/y axes
function SnapRotation() {
	local rotator NewRotation;

	NewRotation=Rotation;

	NewRotation.Yaw=NewRotation.Yaw & 65535;
	NewRotation.Yaw=int(Rotation.Yaw/16384.0)*16384.0;
	SetRotation(NewRotation);

	DesiredRotation.Yaw=DesiredRotation.Yaw & 65535;
	DesiredRotation.Yaw=int(DesiredRotation.Yaw/16384.0)*16384.0;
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

	//log("TurnLeft ("$Rotation$") = "$dir);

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

	//log("TurnRight ("$Rotation$") = "$dir);

	return dir;
}

defaultproperties
{
      bTurnedLeftLastTime=False
      bTurnedRightLastTime=False
      DistanceTravelledSinceLastTurn=0.000000
      TankOldLocation=(X=0.000000,Y=0.000000,Z=0.000000)
      MyRotationActor=None
      RotationMomentum=0.000000
      OldActorRotation=(Pitch=0,Yaw=0,Roll=0)
      GroundSpeed=350.000000
      PlayerReStartState="TankPlayer"
      Mesh=Mesh'UTron.TankMesh'
      bCollideWhenPlacing=True
      MultiSkins(0)=Texture'Editor.BkgndHi'
      MultiSkins(1)=Texture'Editor.BkgndHi'
      MultiSkins(2)=Texture'Editor.BkgndHi'
      CollisionRadius=116.750000
      CollisionHeight=101.910004
}
