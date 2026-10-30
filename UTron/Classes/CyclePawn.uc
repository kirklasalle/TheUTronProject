//-----------------------------------------------------------
// Player is a bike that can only turn at 90 degree angles
//-----------------------------------------------------------
class CyclePawn extends UTronTournamentPlayer;
// used to extend TournamentPlayer;

// import the cycle mesh and offset it slightly
#exec MESH IMPORT MESH=OffsetLightCycle ANIVFILE=MODELS\LightCycle_a.3d DATAFILE=MODELS\LightCycle_d.3d X=0 Y=0 Z=0
#exec mesh LODPARAMS MESH=OffsetLightCycle ZDISP=550
#exec mesh ORIGIN MESH=OffsetLightCycle X=0 Y=-300 Z=0 YAW=64
#exec MESH SEQUENCE MESH=OffsetLightCycle SEQ=All                      STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=OffsetLightCycle SEQ=Blue                      STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP SCALE MESHMAP=OffsetLightCycle X=0.1 Y=0.1 Z=0.2

//#exec texture IMPORT NAME=LightCycleBlue FILE=Textures\LightCycleBlue.PCX GROUP=Skins LODSET=2
//#exec texture IMPORT NAME=LightCycleRed FILE=Textures\LightCycleRed.PCX GROUP=Skins LODSET=2
/*
#exec texture IMPORT NAME=LightCycleBlue FILE=Textures\LightCycleBlue.PCX GROUP=Skins LODSET=2
#exec MESHMAP SETTEXTURE MESHMAP=OffsetLightCycle NUM=0 TEXTURE=LightCycleBlue TLOD=30
#exec texture IMPORT NAME=LightCycleRed FILE=Textures\LightCycleRed.PCX GROUP=Skins LODSET=2
#exec MESHMAP SETTEXTURE MESHMAP=OffsetLightCycle NUM=0 TEXTURE=LightCycleRed TLOD=30

#exec TEXTURE IMPORT NAME=LightCycleGreen FILE=Textures\LightCycleGreen.PCX //GROUP=Skins LODSET=2
#exec TEXTURE IMPORT NAME=LightCycleYellow FILE=Textures\LightCycleYellow.PCX //GROUP=Skins LODSET=2
*/
// import a couple of bike sounds
#exec AUDIO IMPORT FILE="Sounds\LoopHum.wav" NAME="LoopHum" GROUP="CycleSounds"
#exec AUDIO IMPORT FILE="Sounds\Turn.wav" NAME="Turn" GROUP="CycleSounds"
#exec AUDIO IMPORT FILE="Sounds\CYCLEengine.wav" NAME="CYCLEengine" GROUP="CycleSounds"

#exec OBJ LOAD FILE=..\Textures\UTronPawnSkins.utx PACKAGE=UTronPawnSkins


// special movement vars
var bool bTurnedLeftLastTime;			// to make sure you turn only once on a single keypress
var bool bTurnedRightLastTime;			// to make sure you turn only once on a single keypress
var float DistanceTravelledSinceLastTurn;
var vector CycleOldLocation;	// the player's location last tick
var RotationActor MyRotationActor;	// controls the bike's rotation towards ViewRotation when in FreeBike mode
var float RotationMomentum;		// rotation builds up
var rotator OldActorRotation;

// light cycle trail vars
var Wall LastWall;		// the last wall the player dropped
var vector LastWallSpot;	// location of the last wall
var float LastWallSize;		// collision radius of the last wall
var bool bDontDropWallThisTick;
var texture WallTexture, TeamCycleSkins[4], Skins[4];
var float trailtime; // wall lifetime, if zero then life is as long as players
var float maxwall; //maximum size a wall segment can grow to... reduce this for 'snake' games
var bool bNewWall;
replication {
	reliable if (Role<ROLE_Authority)
		ServerMoveInfo;
}
// give the player the appearance of a bike
simulated function BeginPlay() {

	Super.BeginPlay();
	Mesh=LodMesh'OffsetLightCycle';

       // Skin = TeamCycleSkins[pawn(owner).PlayerReplicationInfo.Team];
        //setTeamSkin();

  if (MyRotationActor==none) MyRotationActor=spawn(class'RotationActor');
  if (Role==ROLE_Authority) {
  	PlaySound(Sound(DynamicLoadObject("UTronMedia1.CYCLEstart",class'sound')),SLOT_Interface, 10.0);

  }
}

static function SetMultiSkin( Actor SkinActor, string SkinName, string FaceName, byte TeamNum )
{
	local Texture NewSkin;
	local string MeshName;
	local int i;
	local string TeamColor[4];

	TeamColor[0]="Red";
    TeamColor[1]="Blue";
    TeamColor[2]="Green";
    TeamColor[3]="Gold";


	MeshName = SkinActor.GetItemName(string(SkinActor.Mesh));

	if( InStr(SkinName, ".") == -1 )
		SkinName = MeshName$"Skins."$SkinName;

	if(TeamNum >=0 && TeamNum <= 3)
		NewSkin = texture(DynamicLoadObject(MeshName$"Skins.T_"$TeamColor[TeamNum], class'Texture'));
	else if( Left(SkinName, Len(MeshName)) ~= MeshName )
		NewSkin = texture(DynamicLoadObject(SkinName, class'Texture'));

	// Set skin
	if ( NewSkin != None )
		SkinActor.Skin = NewSkin;
}

simulated function setTeamSkin()
{
//	if(pawn(owner).PlayerReplicationInfo.Team == 0)
//       Skin = Texture'UTronPawnSkins.LightCycleBlue';
//        else
//        Skin = Texture'UTronPawnSkins.LightCycleRed';

    //TeamCycleSkins(1)=Texture'UTronPawnSkins.LightCycleRed'
    //TeamCycleSkins(2)=Texture'LightCycleGreen'
    //TeamCycleSkins(3)=Texture'LightCycleYellow'
    //if(pawn(owner).PlayerReplicationInfo.Team != 255)
    //    Skin = TeamCycleSkins[pawn(owner).PlayerReplicationInfo.Team];

/*   local Pawn P;
    P = Pawn(Owner);
    if(pawn(owner).PlayerReplicationInfo.Team !=255)
    {
      P.multiskins[0] = TeamCycleSkins[pawn(owner).PlayerReplicationInfo.Team];

    }
*/
}

// in this state the player will travel forwards in a straight line constantly
// pressing the strafe left or right key will turn the player 90 degrees
state TrailBike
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

	// use the dodge for the 90 degree turns
	function Dodge(eDodgeDir DodgeMove) {
		local rotator NewRotation;
		local vector NewLocation, TOldLocation;
		local Effects D;

		NewRotation=Rotation;
		NewLocation=Location;

		if (DodgeMove>DODGE_None && DodgeMove<DODGE_Active) {
		/*	TOldLocation=Location;
			NewLocation.X=int(Location.X/50)*50;
			NewLocation.Y=int(Location.Y/50)*50;
			if (!SetLocation(NewLocation)) log("Failed to set location");
         */
			if (Role==ROLE_Authority)
				 DropWall(location);
                 lastwallspot=location;
                 bNewWall=true;

		/*	switch(GetCurrentDirection(Rotation)) {
				case DODGE_Left: DODGE_Right:  LastWallSpot.Y=TOldLocation.Y; break;
				case DODGE_Forward: DODGE_Back:  LastWallSpot.X=TOldLocation.X; break;
			}
                 */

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

	// updates the player's acceleration, executes the dodgemoves, checks for collision with walls
	function ProcessMove(float DeltaTime, vector NewAccel, eDodgeDir DodgeMove, rotator DeltaRot) {
		local vector OldAccel, NewLocation;
		local float distance;

		OldAccel = Acceleration;
		Acceleration = NewAccel;
		bIsTurning = ( Abs(DeltaRot.Yaw/DeltaTime) > 5000 );

		if ( DodgeMove == DODGE_Active )
			DodgeDir = DODGE_Active;
		else if (DodgeMove != DODGE_None) {
			Dodge(DodgeMove);
		}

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



		if (Role==ROLE_Authority) {
			If (WallInFront()) {
				CrashedIntoAWall();
			}
			distance=VSize(Location-CycleOldLocation);
			if (distance>100) distance=0;
			DistanceTravelledSinceLastTurn+=distance;
			//log("dont drop="$bDontThisTick);
		//	if (DistanceTravelledSinceLastTurn>=150 && !bDontDropWallThisTick) {
				//log("dropping wall, distance is "$distance$" distancesincelast="$DistanceTravelledSinceLastTurn);
		//		DistanceTravelledSinceLastTurn-=150;
				if (Physics==PHYS_Walking) DropWall(Location-vector(Rotation)*100);
		//	} else if (bDontDropWallThisTick) {
		//		DistanceTravelledSinceLastTurn=0;
		//	}
			CycleOldLocation=Location;
			bDontDropWallThisTick=false;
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

		// lock the view in the direction you're facing
		SnapRotation();
		//ViewRotation=Rotation;

		// Update rotation.
		OldRotation = Rotation;
		SnapRotation();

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
			SnapRotation();
		}
		DistanceTravelledSinceLastTurn=-100;
	}

	function EndState() {
		WalkBob = vect(0,0,0);
		bIsCrouching = false;
		AmbientSound=none;
		if (Health<=0) DestroyWalls();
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

	// give the player a third person bike view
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
		local RingExplosion s;

		s = spawn(class'RingExplosion');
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
		SnapRotation();
		Velocity=vector(Rotation)*GroundSpeed;
		DistanceTravelledSinceLastTurn=0;
		LastWallSpot=Location;
		LastWallSize=0;
	}
}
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

// if player collides with any geometry, he dies
function CrashedIntoAWall() {
	log(self$" CrashedIntoAWall()");
	TakeDamage(1000, self, Location, vect(0,0,0), 'Wall');
	bnewwall=true;
}

function bool WallInFront() {
	local Actor a;
	local Wall w;
	local vector HitLocation, HitNormal, EndTrace, StartTrace;
	local Effects D;

	EndTrace=Location+vector(Rotation)*CollisionRadius*1.5;

	//DropDebugChipAt(EndTrace+vect(0,0,100), 255, 1.0);

  StartTrace=Location;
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
function DropWall(vector to)
{
//	DropDebugChipAt(w+vect(0,0,100), 255, 0);
//	logstring="drop wall chip at "$w;
	if (LastWall == none) lastwallspot = to-vector(Rotation)*32;

	//log(logstring);
	if(bNewWall || lastwallsize > maxwall)
      {
        LastWall=spawn(class'UTron.Wall',,,to);
        bNewwall=false;
        LastWall.Creator=self;
        if (PlayerReplicationInfo != None && PlayerReplicationInfo.Team == 1)
            LastWall.Skin = Texture'UTron.Skins.WallRedTexture';
        else
            LastWall.Skin = Texture'UTron.Skins.WallBlueTexture';
        LastWall.MultiSkins[0] = LastWall.Skin;
        LastWall.SetTimer(trailtime,false);
      }

	LastWallSize=LastWall.SizeWall(LastWallSpot,to);

	if(lastwallsize > maxwall || to==location )

	  {
	    lastwallspot=to;
	    bNewWall=true;
	    lastwall.SetCollisionSize(lastwallsize/2,maxwall/2);
	  }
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

//-------------------------------------------------------------------------
// Debug functions
//-------------------------------------------------------------------------

// calling ReportMoveInfo will log movement stats about the player on both client and server
exec function ReportMoveInfo() { LogMoveInfo(); ServerMoveInfo(); }
function ServerMoveInfo() { LogMoveInfo(); }
simulated function LogMoveInfo() {
	log("Level.TimeSeconds="$Level.TimeSeconds);
	log("Velocity:"$Velocity);
	log("Acceleration:"$Acceleration);
	log("Rotation:"$Rotation);
	log("ViewRotation:"$ViewRotation);
	log("GroundSpeed:"$GroundSpeed);
	log("Physics:"$Physics);
	log("State:"$GetStateName());
}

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

// in this state the player can drive about on the bike freely, going at any angle, etc
// note, the collision with the TrailBike walls probably won't work properly while in this state

state FreeBike
{
ignores SeePlayer, HearNoise;

	// if two players collide, they both die
	event Bump( Actor Other ) {
		if (Other.IsA('Pawn')) {
			Other.TakeDamage(1000, self, Location, Velocity, 'RunDown');
			TakeDamage(1000, Pawn(Other), Other.Location, Other.Velocity, 'RunDown');
		}
	}

		// updates the player's acceleration, executes the dodgemoves, checks for collision with walls
	function ProcessMove(float DeltaTime, vector NewAccel, eDodgeDir DodgeMove, rotator DeltaRot) {
		local vector OldAccel;
		local float distance;

		OldAccel = Acceleration;
		Acceleration = NewAccel;
		bIsTurning = ( Abs(DeltaRot.Yaw/DeltaTime) > 5000 );

		//Mesh=LodMesh'UTron.LightCyclePawn';		// should put this in a better place
		Mesh=LodMesh'OffsetLightCycle';		// should put this in a better place

		if (Role==ROLE_Authority) {
			If (WallInFront()) {
				//CrashedIntoAWall();
			}
			CycleOldLocation=Location;
		}
	}

	event PlayerTick( float DeltaTime )
	{
		if ( bUpdatePosition )
			ClientUpdatePosition();

		PlayerMove(DeltaTime);
	}

	// runs clientside, reads the player's input, sets their acceleration
	// then sends this to the server while simulating the movement locally
	function PlayerMove( float DeltaTime )
	{
		local vector X,Y,Z, NewAccel;
		local EDodgeDir OldDodge;
		local eDodgeDir DodgeMove;
		local rotator OldRotation;
		local float Speed2D;
		local bool	bSaveJump;
		local name AnimGroupName;
		local bool bBoosting;

		GetAxes(Rotation,X,Y,Z);

		// clear all the inputs to standards, bike only travels straight forward
		aForward *= 3000;
		aStrafe  = 0;
		aLookup  *= 0.4;
		aTurn    *= 0.4;

		// alter the soundvolume based on the acceleration  (bad code here, needs to be time dependent)
		if (aForward~=0) {
			if (SoundVolume>0) SoundVolume=SoundVolume-1;
		} else {
			if (SoundVolume<254) SoundVolume=SoundVolume+1;
		}

		// Update acceleration.
		NewAccel = aForward*X + aStrafe*Y;
		//NewAccel.Z = 0;

		// Update rotation.
		OldRotation = Rotation;
		UpdateRotation(DeltaTime, 1);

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
		GroundSpeed=5000;
	}

		// give the player a third person bike view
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
			CameraLocation += WalkBob;
		}
	}

	function CalcBehindView(out vector CameraLocation, out rotator CameraRotation, float Dist)
	{
		local vector View,HitLocation,HitNormal;
		local float ViewDist;

		CameraRotation = ViewRotation;
		//CameraRotation.Yaw = CameraRotation.Yaw - 1000;
		CameraRotation.Pitch=-5000;
		View = vect(1,0,0) >> CameraRotation;
		//if( Trace( HitLocation, HitNormal, CameraLocation - (Dist + 30) * vector(CameraRotation), CameraLocation ) != None )
	//		ViewDist = FMin( (CameraLocation - HitLocation) Dot View, Dist );
	//	else
			ViewDist = Dist;
		CameraLocation -= (ViewDist - 30) * View;
	}

	// when player dies, make a big explosion
	function PlayDying(name DamageType, vector HitLoc) {
		local RingExplosion s;

		s = spawn(class'RingExplosion');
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

	function UpdateRotation(float DeltaTime, float maxPitch) {
		local rotator NewRotation;
		local vector a,b ;
		local float d, Change, TurnNeeded;

		DesiredRotation = ViewRotation; //save old rotation
		DesiredRotation.Pitch=0;
		ViewRotation.Pitch += 32.0 * DeltaTime * aLookUp;
		ViewRotation.Pitch = ViewRotation.Pitch & 65535;
		If ((ViewRotation.Pitch > 18000) && (ViewRotation.Pitch < 49152))
		{
			If (aLookUp > 0)
				ViewRotation.Pitch = 18000;
			else
				ViewRotation.Pitch = 49152;
		}
		ViewRotation.Yaw += 32.0 * DeltaTime * aTurn;
		ViewShake(deltaTime);
		ViewFlash(deltaTime);


		MyRotationActor.DesiredRotation=ViewRotation;
		TurnNeeded=(Rotation.Yaw-ViewRotation.Yaw);
		TurnNeeded=TurnNeeded & 65535;
		if (TurnNeeded>32768) TurnNeeded-=65536;
		TurnNeeded=abs(TurnNeeded);

		Change=(MyRotationActor.Rotation.Yaw-OldActorRotation.Yaw);
		Change=Change & 65535;
		if (Change>32768) Change-=65536;

		if (TurnNeeded<500 && abs(RotationMomentum)<50) {
			NewRotation=Rotation;
			NewRotation.Yaw=ViewRotation.Yaw;
			RotationMomentum=0;
		} else {

			if (RotationMomentum>0)
				RotationMomentum=FMax(0,RotationMomentum-2000*deltatime);
			else if (RotationMomentum<0)
				RotationMomentum=FMin(0,RotationMomentum+2000*deltatime);

			//RotationMomentum*=0.99;	// momentum decay rate

			RotationMomentum+=Change*0.1;

			log("RotationMomentum="$RotationMomentum$" actorchange="$Change);
			NewRotation=Rotation;
			NewRotation.Yaw+=RotationMomentum;
		}
		SetRotation(NewRotation);
		MyRotationActor.SetRotation(Rotation);
		OldActorRotation=MyRotationActor.Rotation;
/*
		FlatViewRotation=ViewRotation;		FlatViewRotation.Roll=0;	FlatViewRotation.Pitch=0;
		FlatRotation=Rotation;		FlatRotation.Roll=0;	FlatRotation.Pitch=0;
		a=vector(FlatRotation);
		b=vector(FlatViewRotation);

		d=ACos(a dot b);
		if (b.X<0) d=(2*PI) - d;




		newRotation = Rotation;
		newRotation.Yaw = ViewRotation.Yaw;
		//newRotation.Pitch = ViewRotation.Pitch;
		newRotation.Pitch=0;
		setRotation(newRotation);    */
	}
}


//-------------------------------------------------------------------------
// End of FreeBike state
//-------------------------------------------------------------------------
 /*
static function SetMultiSkin( Actor SkinActor, string SkinName, string FaceName, byte TeamNum )
{
	local Texture NewSkin;
	local string MeshName;
	local int i;
	local string TeamColor[4];

	TeamColor[0]="Red";
    TeamColor[1]="Blue";
    TeamColor[2]="Green";
    TeamColor[3]="Yellow";


	//MeshName = SkinActor.GetItemName(string(SkinActor.Mesh));

	if( InStr(SkinName, ".") == -1 )
	//	SkinName = MeshName$"UTronPawnSkins."$SkinName;
		SkinName = "UTronPawnSkins."$SkinName;

	if(TeamNum >=0 && TeamNum <= 3)
	//	NewSkin = texture(DynamicLoadObject(MeshName$"UTronPawnSkins.UTronLightCycles.UTronLightCycle"$TeamColor[TeamNum], class'Texture'));
		NewSkin = texture(DynamicLoadObject("UTronPawnSkins.UTronLightCycle"$TeamColor[TeamNum], class'Texture'));
	else if( Left(SkinName, Len(MeshName)) ~= MeshName )
		NewSkin = texture(DynamicLoadObject(SkinName, class'Texture'));




			if(TeamNum == 0)
                 Skin = texture"UTronPawnSkins.UTronLightCycleBlue";

            else if(TeamNum == 1)
                 Skin = texture"UTronPawnSkins.UTronLightCycleRed";
	// Set skin
	if ( Skin != None )
		SkinActor.Skin = Skin;
}                  */

defaultproperties
{
      bTurnedLeftLastTime=False
      bTurnedRightLastTime=False
      DistanceTravelledSinceLastTurn=0.000000
      CycleOldLocation=(X=0.000000,Y=0.000000,Z=0.000000)
      MyRotationActor=None
      RotationMomentum=0.000000
      OldActorRotation=(Pitch=0,Yaw=0,Roll=0)
      LastWall=None
      LastWallSpot=(X=0.000000,Y=0.000000,Z=0.000000)
      LastWallSize=0.000000
      bDontDropWallThisTick=False
      WallTexture=Texture'UTron.Skins.WallBlueTexture'
      TeamCycleSkins(0)=None
      TeamCycleSkins(1)=None
      TeamCycleSkins(2)=None
      TeamCycleSkins(3)=None
      Skins(0)=None
      Skins(1)=None
      Skins(2)=None
      Skins(3)=None
      trailtime=0.000000
      maxwall=4096.000000
      bNewWall=True
      StatusDoll=None
      StatusBelt=None
      GroundSpeed=1400.000000
      SelectionMesh="UTron.CyclePawn"
      PlayerReStartState="TrailBike"
      MenuName="LightCycle Vehicle"
      CollisionRadius=20.000000
      CollisionHeight=36.000000
}
