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

#exec TEXTURE IMPORT NAME=JLightCycleB_01 FILE=Textures\LightCycleB_01.PCX GROUP=Skins LODSET=2
#exec TEXTURE IMPORT NAME=JLightCycleR_01 FILE=Textures\LightCycleR_01.PCX GROUP=Skins LODSET=2
#exec TEXTURE IMPORT NAME=JLightCycleG_01 FILE=Textures\LightCycleG_01.PCX GROUP=Skins LODSET=2
#exec TEXTURE IMPORT NAME=JLightCycleY_01 FILE=Textures\LightCycleY_01.PCX GROUP=Skins LODSET=2

#exec MESHMAP SETTEXTURE MESHMAP=OffsetLightCycle NUM=1 TEXTURE=JLightCycleB_01
// import a couple of bike sounds
#exec AUDIO IMPORT FILE="Sounds\LoopHum.wav" NAME="LoopHum" GROUP="CycleSounds"
#exec AUDIO IMPORT FILE="Sounds\Turn.wav" NAME="Turn" GROUP="CycleSounds"
#exec AUDIO IMPORT FILE="Sounds\CYCLEengine.wav" NAME="CYCLEengine" GROUP="CycleSounds"

#exec OBJ LOAD FILE=..\Textures\UTronPawnSkins.utx PACKAGE=UTronPawnSkins
// UTronPawns.utx also contains stale copies of UTron classes (Guard, UTronTournamentMale, ...);
// loading the whole package makes the compiler resolve those names to it. Its textures are loaded on demand in ApplyTeamSkin.


// special movement vars
var bool bTurnedLeftLastTime;			// to make sure you turn only once on a single keypress
var bool bTurnedRightLastTime;			// to make sure you turn only once on a single keypress
var float DistanceTravelledSinceLastTurn;
var vector CycleOldLocation;	// the player's location last tick
var RotationActor MyRotationActor;	// controls the bike's rotation towards ViewRotation when in FreeBike mode
var float RotationMomentum;		// rotation builds up
var rotator OldActorRotation;

// light cycle trail vars
var Wall LastWall;
var Wall ActiveWall;
var byte CurrentAppliedTeam;
var string OriginalPlayerClass;
var byte OriginalPlayerTeam;		// the last wall the player dropped
var vector LastWallSpot;	// location of the last wall
var float LastWallSize;		// collision radius of the last wall
var float BaseArenaSpeed;
var bool bTurboBoost;
var float TurboTimer;
var bool bAirBrake;
var bool bDroppingTrail;
var float LastForwardTapTime;
var float LastBackTapTime;
var float OldForwardInput;
var bool bCycleDismounted;
var bool bDontDropWallThisTick;
var texture WallTexture, TeamCycleSkins[4], Skins[4];
var texture OnFootSkins[16];
var float trailtime; // wall lifetime, if zero then life is as long as players
var float maxwall; //maximum size a wall segment can grow to... reduce this for 'snake' games
var Wall TrailHead; // oldest permanent trail wall owned by this rider
var Wall TrailTail; // newest permanent trail wall owned by this rider
var int TrailWallCount;
var() config int MaxTrailWalls; // cap live trail segments per rider (0 = unlimited)
var bool bNewWall;
var float LastServerMoveInfoTime;
var int CycleThrottle;		// -1 brake input, 0 coast, 1 accelerate; authoritative copy on the server
var byte LastSentSpeedMode;
var int LastSentThrottle;
replication {
	reliable if (Role<ROLE_Authority)
		ServerMoveInfo, ServerDismountCycle, ServerSetCycleSpeed, ServerToggleCycleWall;
	reliable if (Role == ROLE_Authority && bNetOwner)
		ClientCycleMode;
	reliable if (Role == ROLE_Authority)
		bCycleDismounted;
}
// give the player the appearance of a bike
simulated function BeginPlay() {
	Super.BeginPlay();
	Mesh = LodMesh'OffsetLightCycle';
	BaseArenaSpeed = GroundSpeed;
	bDroppingTrail = true;
	PrePivot = vect(0,0,-14.0);
	setTeamSkin();
	if (MyRotationActor == None) MyRotationActor = spawn(class'RotationActor');
	if (Role == ROLE_Authority) {
		PlaySound(Sound(DynamicLoadObject("UTronMedia1.Cycle.CYCLEstart", class'sound')), SLOT_Interface, 10.0);
	}
}

simulated function PostBeginPlay() {
	Super.PostBeginPlay();
	setTeamSkin();
}

simulated function Tick(float DeltaTime) {
	Super.Tick(DeltaTime);
	// PlayerMove only runs on the controlling machine; the server owns speed for remote riders.
	if (Role == ROLE_Authority && RemoteRole == ROLE_AutonomousProxy && !bCycleDismounted && IsInState('TrailBike'))
	{
		TickCycleTurbo(DeltaTime);
		GroundSpeed = CycleTargetSpeed(CycleThrottle);
	}
	if (bCycleDismounted && Mesh != class'UTron.Flynn'.Default.Mesh)
		ApplyCycleAppearance(True);
	else if (!bCycleDismounted && Mesh != LodMesh'OffsetLightCycle')
		ApplyCycleAppearance(False);
	if (PlayerReplicationInfo != None)
	{
		if (CurrentAppliedTeam != PlayerReplicationInfo.Team && PlayerReplicationInfo.Team < 4)
			ApplyTeamSkin(PlayerReplicationInfo.Team);
	}
	else if (CurrentAppliedTeam != OriginalPlayerTeam && OriginalPlayerTeam < 4)
	{
		ApplyTeamSkin(OriginalPlayerTeam);
	}
}

static function SetMultiSkin( Actor SkinActor, string SkinName, string FaceName, byte TeamNum )
{
	local CyclePawn CP;
	CP = CyclePawn(SkinActor);
	if (CP != None)
		CP.ApplyTeamSkin(TeamNum);
}

simulated function ApplyTeamSkin(byte TeamNum)
{
	local int Slot;

	if (TeamNum >= 4)
		TeamNum = 1;
	CurrentAppliedTeam = TeamNum;

	if (bCycleDismounted)
	{
		for (Slot = 0; Slot < 4; Slot++)
		{
			// Loaded on demand: UTronPawns.utx cannot be loaded whole at compile time (see #exec note above).
			if (OnFootSkins[TeamNum * 4 + Slot] == None)
				OnFootSkins[TeamNum * 4 + Slot] = Texture(DynamicLoadObject("UTronPawns.flyn" $ (Slot + 1) $ "t_" $ TeamNum, class'Texture'));
			MultiSkins[Slot] = OnFootSkins[TeamNum * 4 + Slot];
		}
		Skin = None;
		return;
	}

	switch (TeamNum)
	{
		case 0: // Red / ViRUS (Guard / Sark)
			Skin = Texture'UTron.Skins.JLightCycleR_01';
			MultiSkins[0] = Texture'UTron.Skins.JLightCycleR_01';
			MultiSkins[1] = Texture'UTron.Skins.JLightCycleR_01';
			WallTexture = Texture'UTron.Skins.WallRedTexture';
			break;
		case 1: // Blue / Warrior Elite (Flynn / Tron)
			Skin = Texture'UTron.Skins.JLightCycleB_01';
			MultiSkins[0] = Texture'UTron.Skins.JLightCycleB_01';
			MultiSkins[1] = Texture'UTron.Skins.JLightCycleB_01';
			WallTexture = Texture'UTron.Skins.WallBlueTexture';
			break;
		case 2: // Green / Video Warrior
			Skin = Texture'UTron.Skins.JLightCycleG_01';
			MultiSkins[0] = Texture'UTron.Skins.JLightCycleG_01';
			MultiSkins[1] = Texture'UTron.Skins.JLightCycleG_01';
			WallTexture = Texture'UTron.Skins.WallGreenTexture';
			break;
		case 3: // Yellow / Hacker
			Skin = Texture'UTron.Skins.JLightCycleY_01';
			MultiSkins[0] = Texture'UTron.Skins.JLightCycleY_01';
			MultiSkins[1] = Texture'UTron.Skins.JLightCycleY_01';
			WallTexture = Texture'UTron.Skins.WallYellowTexture';
			break;
	}

	if (ActiveWall != None)
	{
		ActiveWall.Skin = WallTexture;
		ActiveWall.MultiSkins[0] = WallTexture;
	}
}

simulated function setTeamSkin()
{
	local byte TeamNum;

	TeamNum = 1; // Default Blue
	if (PlayerReplicationInfo != None && PlayerReplicationInfo.Team < 4)
		TeamNum = PlayerReplicationInfo.Team;
	else if (OriginalPlayerTeam < 4)
		TeamNum = OriginalPlayerTeam;

	ApplyTeamSkin(TeamNum);
}

function ClientChangeTeam(int N)
{
	Super.ClientChangeTeam(N);
	ApplyTeamSkin(byte(N));
}

function ChangeTeam(int N)
{
	Super.ChangeTeam(N);
	ApplyTeamSkin(byte(N));
}

// in this state the player will travel forwards in a straight line constantly
// pressing the strafe left or right key will turn the player 90 degrees
state TrailBike
{
ignores SeePlayer, HearNoise;

	exec function Fire(optional float F) {}
	exec function AltFire(optional float F) {}

	event Bump( Actor Other ) {
		if (Other.IsA('Pawn')) {
			Other.TakeDamage(1000, self, Location, Velocity, 'RunDown');
			TakeDamage(1000, Pawn(Other), Other.Location, Other.Velocity, 'RunDown');
		}
		else if (Other.IsA('Wall') && Other != ActiveWall) {
			CrashedIntoAWall();
		}
		else if (Other == Level || Other.IsA('Mover')) {
			CrashedIntoAWall();
		}
	}

	event Touch( Actor Other ) {
		if (Other.IsA('Wall') && Other != ActiveWall) {
			CrashedIntoAWall();
		}
	}

	event HitWall( vector HitNormal, actor WallActor ) {
		CrashedIntoAWall();
	}

	function Dodge(eDodgeDir DodgeMove) {
		local rotator NewRotation;
		local vector RearWheelLoc;

		NewRotation = Rotation;

		if (DodgeMove > DODGE_None && DodgeMove < DODGE_Active) {
			switch (DodgeMove) {
				case DODGE_Left: NewRotation.Yaw = 32768; break;
				case DODGE_Right: NewRotation.Yaw = 0; break;
				case DODGE_Forward: NewRotation.Yaw = 49152; break;
				case DODGE_Back: NewRotation.Yaw = 16384; break;
			}

			// Light cycles can only turn 90 degrees; reject a client-sent 180 reversal.
			if (((NewRotation.Yaw - (Rotation.Yaw & 65535)) & 65535) == 32768)
				return;

			RearWheelLoc = Location - vector(Rotation) * 55.0;

			if (Role == ROLE_Authority)
			{
				if (ActiveWall != None)
				{
					ActiveWall.SizeWall(LastWallSpot, RearWheelLoc);
					RegisterTrailWall(ActiveWall);
					ActiveWall = None; // Seal corner segment
				}
				LastWallSpot = RearWheelLoc;
			}

			bDontDropWallThisTick = true;

			SetRotation(NewRotation);

			// Snap 1st-person camera heading to new cycle direction immediately
			ViewRotation.Yaw = NewRotation.Yaw;
			ViewRotation.Pitch = 0;
			ViewRotation.Roll = 0;

			PlaySound(sound'UTron.Turn', SLOT_Misc, 254,, 1024);
			Velocity = vector(Rotation) * GroundSpeed;
			Acceleration = vect(0,0,0);
			DistanceTravelledSinceLastTurn = 0;
			DodgeDir = DODGE_Active;
		}
	}

	exec function TurnLeft90()
	{
		Dodge(TurnLeft(Rotation));
	}

	exec function TurnRight90()
	{
		Dodge(TurnRight(Rotation));
	}


	function ProcessMove(float DeltaTime, vector NewAccel, eDodgeDir DodgeMove, rotator DeltaRot) {
		local vector OldAccel, RearWheelLoc;
		local float distance;

		OldAccel = Acceleration;
		Acceleration = NewAccel;
		bIsTurning = ( Abs(DeltaRot.Yaw/DeltaTime) > 5000 );

		if ( DodgeMove == DODGE_Active )
			DodgeDir = DODGE_Active;
		else if (DodgeMove != DODGE_None) {
			Dodge(DodgeMove);
		}

		Mesh = LodMesh'OffsetLightCycle';

		if (Role == ROLE_Authority) {
			if (CheckObstaclesAhead(DeltaTime)) {
				CrashedIntoAWall();
			}
			distance = VSize(Location - CycleOldLocation);
			if (distance > 100) distance = 0;
			DistanceTravelledSinceLastTurn += distance;

			RearWheelLoc = Location - vector(Rotation) * 55.0;
			DropWall(RearWheelLoc);

			CycleOldLocation = Location;
			bDontDropWallThisTick = false;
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
		local float Speed2D, TargetSpeed;
		local bool	bSaveJump;
		local name AnimGroupName;
		local bool bBoosting, bTurningLeft, bTurningRight;

		GetAxes(Rotation,X,Y,Z);

		// Double-tap W (Turbo Boost +35% for 4s) and Double-tap S (Airbrake -50%)
		if (aForward > 500 && OldForwardInput <= 500)
		{
			if ((Level.TimeSeconds - LastForwardTapTime) < 0.28)
			{
				bTurboBoost = true;
				TurboTimer = 4.0;
				bAirBrake = false;
				PlaySound(Sound(DynamicLoadObject("UTronMedia1.disc.DSCdeflect", class'Sound')), SLOT_Misc, 2.0);
			}
			else if (bAirBrake)
			{
				bAirBrake = false;
			}
			LastForwardTapTime = Level.TimeSeconds;
		}
		else if (aForward < -500 && OldForwardInput >= -500)
		{
			if ((Level.TimeSeconds - LastBackTapTime) < 0.28)
			{
				bAirBrake = true;
				bTurboBoost = false;
				PlaySound(Sound(DynamicLoadObject("UTronMedia1.disc.DSCdeflect", class'Sound')), SLOT_Misc, 2.0);
			}
			LastBackTapTime = Level.TimeSeconds;
		}
		OldForwardInput = aForward;

		// Calculate speed based on controls (same rules as the server; see CycleTargetSpeed)
		TickCycleTurbo(DeltaTime);
		if (aForward > 0)
			CycleThrottle = 1;
		else if (aForward < 0)
			CycleThrottle = -1;
		else
			CycleThrottle = 0;
		TargetSpeed = CycleTargetSpeed(CycleThrottle);
		if (Role < ROLE_Authority)
			SendCycleSpeed();

		GroundSpeed = TargetSpeed;
		Velocity = vector(Rotation) * GroundSpeed;

		// Turning logic
		if (aStrafe<0 && !bTurnedLeftLastTime) { bTurningLeft=true; bTurnedLeftLastTime=true; }
		if (aStrafe>0 && !bTurnedRightLastTime) { bTurningRight=true; bTurnedRightLastTime=true; }
		if (aStrafe==0) { bTurnedLeftLastTime=false; bTurnedRightLastTime=false; DodgeDir=DODGE_None; }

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

		aForward = 3000;
		aStrafe  = 0;
		aLookup  = 0;
		aTurn    = 0;

		NewAccel = aForward*X + aStrafe*Y;
		NewAccel.Z = 0;

		SnapRotation();
		OldRotation = Rotation;
		SnapRotation();

		if ( bPressedJump && (AnimGroupName == 'Dodge') )
		{
			bSaveJump = true;
			bPressedJump = false;
		}
		else
			bSaveJump = false;

		if ( Role < ROLE_Authority )
			ReplicateMove(DeltaTime, NewAccel, DodgeMove, OldRotation - Rotation);
		else
			ProcessMove(DeltaTime, NewAccel, DodgeMove, OldRotation - Rotation);
		bPressedJump = bSaveJump;
	}

function BeginState() {
		bCycleDismounted = False;
		ApplyCycleAppearance(False);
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
		SnapRotation();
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
		ViewRotation.Pitch += 11.52 * DeltaTime * aLookUp;
		ViewRotation.Pitch = ViewRotation.Pitch & 65535;
		If ((ViewRotation.Pitch > 18000) && (ViewRotation.Pitch < 49152)) {
			If (aLookUp > 0)
				ViewRotation.Pitch = 18000;
			else
				ViewRotation.Pitch = 49152;
		}
		ViewRotation.Yaw += 11.52 * DeltaTime * aTurn;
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

	// Round to the nearest axis; masking first keeps negative yaw in range.
	NewRotation=Rotation;
	NewRotation.Yaw=((((NewRotation.Yaw & 65535) + 8192) / 16384) * 16384) & 65535;
	SetRotation(NewRotation);

	DesiredRotation.Yaw=((((DesiredRotation.Yaw & 65535) + 8192) / 16384) * 16384) & 65535;
}

// if player collides with any geometry, he dies
function CrashedIntoAWall() {
	log(self$" CrashedIntoAWall()");
	Spawn(class'UTron.LightCycleCrashFX',,, Location, Rotation);
	DestroyWalls();
	TakeDamage(1000, self, Location, vect(0,0,0), 'Wall');
	bnewwall=true;
}

function bool CheckObstaclesAhead(float DeltaTime)
{
	local vector StartTrace, EndTrace, HitLocation, HitNormal;
	local Actor HitActor;
	local float TraceDist;
	local Wall W;

	TraceDist = FMax(CollisionRadius + 50.0, VSize(Velocity) * DeltaTime + 35.0);
	StartTrace = Location;
	EndTrace = Location + vector(Rotation) * TraceDist;

	// 1. Trace world geometry (arena outer walls, obstacles)
	HitActor = Trace(HitLocation, HitNormal, EndTrace, StartTrace, true);
	if (HitActor != None)
	{
		if (HitActor == Level || HitActor.IsA('Mover') || HitActor.IsA('LevelInfo'))
			return true;
		if (HitActor.IsA('Wall') && HitActor != ActiveWall)
			return true;
	}

	// 2. Trace against Wall actors
	foreach TraceActors(class'Wall', W, HitLocation, HitNormal, EndTrace, StartTrace)
	{
		if (W != None && W != ActiveWall)
			return true;
	}

	// 3. Proximity check around front bumper
	foreach VisibleCollidingActors(class'Wall', W, CollisionRadius + 25.0, Location + vector(Rotation) * (CollisionRadius * 0.8))
	{
		if (W != None && W != ActiveWall)
			return true;
	}

	return false;
}

function bool WallInFront() {
	return CheckObstaclesAhead(0.016);
}

// drops a light cycle wall just behind the player, leading up to the last wall dropped
function DropWall(vector to)
{
	local float dist;
	local vector dropLoc;
	local rotator dropRot;
	local Wall newWall;

	if (!bDroppingTrail)
		return;

	dist = VSize((to - LastWallSpot) * vect(1,1,0));
	if (dist < 4.0)
		return;

	dropRot = rotator(to - LastWallSpot);
	dropRot.Pitch = 0;
	dropRot.Roll = 0;

	// Drop permanent 128 uu wall blocks
	while (dist >= 128.0)
	{
		dropLoc = LastWallSpot + vector(dropRot) * 64.0;
		dropLoc.Z = to.Z - 32.0;

		newWall = Spawn(class'UTron.Wall',,, dropLoc, dropRot);
		if (newWall != None)
		{
			newWall.Creator = self;
			newWall.Skin = WallTexture;
			newWall.MultiSkins[0] = WallTexture;
			newWall.Mesh = Mesh'panel4x4';
			newWall.DrawScale = 1.000000;
			newWall.wlen = 128.0;
			newWall.SetCollisionSize(64.0, 18.0);
			if (trailtime > 0)
				newWall.SetTimer(trailtime, false);
			RegisterTrailWall(newWall);
		}

		LastWallSpot = LastWallSpot + vector(dropRot) * 128.0;
		dist = VSize((to - LastWallSpot) * vect(1,1,0));
	}

	// Manage active lead between LastWallSpot and rear wheel
	if (dist >= 4.0)
	{
		if (ActiveWall == None || ActiveWall.bDeleteMe)
		{
			ActiveWall = Spawn(class'UTron.Wall',,, LastWallSpot, dropRot);
			if (ActiveWall != None)
			{
				ActiveWall.Creator = self;
				ActiveWall.Skin = WallTexture;
				ActiveWall.MultiSkins[0] = WallTexture;
				if (trailtime > 0)
					ActiveWall.SetTimer(trailtime, false);
			}
		}

		if (ActiveWall != None)
		{
			ActiveWall.SizeLeadWall(LastWallSpot, to);
		}
	}
}

// Tracks permanent trail segments in a per-rider list and fades the oldest when MaxTrailWalls is exceeded.
function RegisterTrailWall(Wall W)
{
	local Wall Expired;

	if (W == None || W.bDeleteMe)
		return;

	while (TrailHead != None && (TrailHead.bDeleteMe || TrailHead.IsInState('FadingOut')))
	{
		Expired = TrailHead;
		TrailHead = Expired.NextRiderWall;
		Expired.NextRiderWall = None;
		TrailWallCount = Max(0, TrailWallCount - 1);
	}
	if (TrailHead == None)
	{
		TrailTail = None;
		TrailWallCount = 0;
	}

	W.NextRiderWall = None;
	if (TrailTail != None)
		TrailTail.NextRiderWall = W;
	else
		TrailHead = W;
	TrailTail = W;
	TrailWallCount++;

	while (MaxTrailWalls > 0 && TrailWallCount > MaxTrailWalls && TrailHead != None)
	{
		Expired = TrailHead;
		TrailHead = Expired.NextRiderWall;
		Expired.NextRiderWall = None;
		TrailWallCount = Max(0, TrailWallCount - 1);
		if (!Expired.bDeleteMe && !Expired.IsInState('FadingOut'))
			Expired.GotoState('FadingOut');
	}
	if (TrailHead == None)
		TrailTail = None;
}

// makes all the player's walls fade out
function DestroyWalls() {
	local Wall W, Next;

	if (ActiveWall != None)
	{
		if (!ActiveWall.bDeleteMe && !ActiveWall.IsInState('FadingOut'))
			ActiveWall.GotoState('FadingOut');
		ActiveWall = None;
	}

	W = TrailHead;
	while (W != None)
	{
		Next = W.NextRiderWall;
		W.NextRiderWall = None;
		if (!W.bDeleteMe && !W.IsInState('FadingOut'))
			W.GotoState('FadingOut');
		W = Next;
	}
	TrailHead = None;
	TrailTail = None;
	TrailWallCount = 0;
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
function ServerMoveInfo() {
	// Client-callable RPC: throttle so a modded client cannot flood the server log.
	if (Level.TimeSeconds - LastServerMoveInfoTime < 1.0)
		return;
	LastServerMoveInfoTime = Level.TimeSeconds;
	LogMoveInfo();
}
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
		ViewRotation.Pitch += 11.52 * DeltaTime * aLookUp;
		ViewRotation.Pitch = ViewRotation.Pitch & 65535;
		If ((ViewRotation.Pitch > 18000) && (ViewRotation.Pitch < 49152))
		{
			If (aLookUp > 0)
				ViewRotation.Pitch = 18000;
			else
				ViewRotation.Pitch = 49152;
		}
		ViewRotation.Yaw += 11.52 * DeltaTime * aTurn;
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

			//log("RotationMomentum="$RotationMomentum$" actorchange="$Change);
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

simulated function TickCycleTurbo(float DeltaTime)
{
	if (!bTurboBoost)
		return;
	TurboTimer -= DeltaTime;
	if (TurboTimer <= 0.0)
	{
		bTurboBoost = false;
		TurboTimer = 0.0;
	}
}

simulated function float CycleTargetSpeed(int Throttle)
{
	local float Speed;

	if (bTurboBoost)
	{
		Speed = BaseArenaSpeed * 1.35;
		if (Throttle > 0)
			Speed *= 1.20;
	}
	else if (bAirBrake)
	{
		Speed = BaseArenaSpeed * 0.50;
		if (Throttle < 0)
			Speed *= 0.80;
	}
	else
	{
		Speed = BaseArenaSpeed;
		if (Throttle > 0)
			Speed *= 1.20;
		else if (Throttle < 0)
			Speed *= 0.80;
	}
	return Speed;
}

// Client -> server: tell the authority which speed mode and throttle the rider chose.
simulated function SendCycleSpeed()
{
	local byte Mode;

	Mode = 0;
	if (bTurboBoost)
		Mode = 1;
	else if (bAirBrake)
		Mode = 2;
	if (Mode == LastSentSpeedMode && CycleThrottle == LastSentThrottle)
		return;
	// A turbo that merely continues is not re-sent, so the server's own 4 s timer decides when it ends.
	LastSentSpeedMode = Mode;
	LastSentThrottle = CycleThrottle;
	ServerSetCycleSpeed(Mode, CycleThrottle);
}

function ServerSetCycleSpeed(byte Mode, int Throttle)
{
	if (bCycleDismounted)
		return;
	CycleThrottle = Clamp(Throttle, -1, 1);
	if (Mode == 1)
	{
		if (!bTurboBoost)
		{
			bTurboBoost = true;
			TurboTimer = 4.0;
		}
		bAirBrake = false;
	}
	else if (Mode == 2)
	{
		bAirBrake = true;
		bTurboBoost = false;
		TurboTimer = 0.0;
	}
	else
	{
		bAirBrake = false;
		bTurboBoost = false;
		TurboTimer = 0.0;
	}
	GroundSpeed = CycleTargetSpeed(CycleThrottle);
}

exec function ToggleCycleWall()
{
	// Walls are server-owned; toggling only on the client never stopped the trail online.
	ServerToggleCycleWall();
}

function ServerToggleCycleWall()
{
	if (LightCycleGame(Level.Game) != None && !LightCycleGame(Level.Game).bAllowWallToggle) return;
	bDroppingTrail = !bDroppingTrail;
	if (!bDroppingTrail)
	{
		if (ActiveWall != None)
		{
			ActiveWall.Destroy();
			ActiveWall = None;
		}
		LastWallSpot = vect(0,0,0);
		ClientMessage("CYCLE TRAIL: [OFF]");
		ClientPlaySound(Sound(DynamicLoadObject("UTronMedia1.disc.DSCreturn1", class'Sound')),, true);
	}
	else
	{
		LastWallSpot = Location - vector(Rotation) * 55.0;
		bDontDropWallThisTick = true;
		ClientMessage("CYCLE TRAIL: [ACTIVE]");
		ClientPlaySound(Sound(DynamicLoadObject("UTronMedia1.disc.DSCthrow", class'Sound')),, true);
	}
}

exec function CycleTurbo()
{
	bTurboBoost = true;
	TurboTimer = 4.0;
	bAirBrake = false;
	if (Role < ROLE_Authority)
		SendCycleSpeed();
	ClientMessage("TURBO BOOST ACTIVATED (+35%)");
	PlaySound(Sound(DynamicLoadObject("UTronMedia1.disc.DSCdeflect", class'Sound')), SLOT_Misc, 2.0);
}

exec function CycleBrake()
{
	bAirBrake = true;
	bTurboBoost = false;
	if (Role < ROLE_Authority)
		SendCycleSpeed();
	ClientMessage("AIRBRAKE ENGAGED (-50%)");
	PlaySound(Sound(DynamicLoadObject("UTronMedia1.disc.DSCdeflect", class'Sound')), SLOT_Misc, 2.0);
}

exec function TurnLeft90()
{
}

exec function TurnRight90()
{
}

exec function ExitCycle()
{
	ServerDismountCycle();
}

function bool EnsureCycleInventory()
{
	local Weapon Item;

	if (Role != ROLE_Authority || Health <= 0)
		return False;
	Item = Weapon(FindInventoryType(class'UTron.DeadlyDisc'));
	if (Item == None)
	{
		Item = Spawn(class'UTron.DeadlyDisc');
		if (Item != None)
		{
			Item.GiveTo(Self);
			Item.GiveAmmo(Self);
			Item.SetHand(Handedness);
			Item.SetSwitchPriority(Self);
		}
	}
	if (FindInventoryType(class'UTron.DeadlyDisc') == None)
	{
		Log("[UTron Cycle] Failed to grant default disc to " $ Self);
		ClientMessage("Cannot dismount: default disc grant failed.");
		return False;
	}
	Item = Weapon(FindInventoryType(class'CycleBaton'));
	if (Item == None)
	{
		Item = Spawn(class'CycleBaton');
		if (Item != None)
		{
			Item.GiveTo(Self);
			Item.SetSwitchPriority(Self);
		}
	}
	if (FindInventoryType(class'CycleBaton') == None)
	{
		Log("[UTron Cycle] Failed to grant Cycle Baton to " $ Self);
		ClientMessage("Cannot dismount: Cycle Baton grant failed.");
		return False;
	}
	return True;
}

simulated function ApplyCycleAppearance(bool bOnFoot)
{
	bCycleDismounted = bOnFoot;
	if (bOnFoot)
	{
		Mesh = class'UTron.Flynn'.Default.Mesh;
		DrawScale = class'UTron.Flynn'.Default.DrawScale;
		PrePivot = vect(0,0,0);
		GroundSpeed = class'UTron.UTronTournamentPlayer'.Default.GroundSpeed;
		bBehindView = False;
		AmbientSound = None;
	}
	else
	{
		Mesh = LodMesh'OffsetLightCycle';
		DrawScale = Default.DrawScale;
		PrePivot = vect(0,0,-14.0);
		GroundSpeed = BaseArenaSpeed;
		bBehindView = True;
	}
	setTeamSkin();
}

simulated function ClientCycleMode(bool bOnFoot)
{
	if (Role == ROLE_Authority || Health <= 0)
		return;
	ApplyCycleAppearance(bOnFoot);
	if (bOnFoot)
	{
		if (!SetCollisionSize(17.0, 39.0))
		{
			Log("[UTron Cycle] Dismount rejected: collision resize failed.");
			ClientMessage("Cannot dismount: collision resize failed.");
			return;
		}
		GotoState('PlayerWalking');
	}
	else
	{
		if (!SetCollisionSize(Default.CollisionRadius, Default.CollisionHeight))
		{
			Log("[UTron Cycle] Mount rejected: collision resize failed.");
			ClientMessage("Cannot mount: collision resize failed.");
			return;
		}
		Weapon = None;
		PendingWeapon = None;
		GotoState('TrailBike');
	}
}

function ServerDismountCycle()
{
	local vector OldLocation, NewLocation;

	if (Role != ROLE_Authority || Health <= 0 || !IsInState('TrailBike'))
		return;
	if (!EnsureCycleInventory())
		return;
	OldLocation = Location;
	NewLocation = OldLocation + vect(0,0,1) * (39.0 - CollisionHeight);
	if (!SetCollisionSize(17.0, 39.0))
	{
		Log("[UTron Cycle] Dismount rejected: collision resize failed.");
		ClientMessage("Cannot dismount: collision resize failed.");
		return;
	}
	if (!SetLocation(NewLocation))
	{
		if (!SetCollisionSize(Default.CollisionRadius, Default.CollisionHeight))
		{
			Log("[UTron Cycle] Failed to restore mounted collision after rejected dismount.");
			ClientMessage("Cycle collision restoration failed; report this test failure.");
		}
		Log("[UTron Cycle] Dismount rejected: on-foot clearance at " $ OldLocation);
		ClientMessage("Cannot dismount: insufficient on-foot clearance.");
		return;
	}
	Velocity = vect(0,0,0);
	Acceleration = vect(0,0,0);
	if (ActiveWall != None)
	{
		ActiveWall.SizeWall(LastWallSpot, OldLocation - vector(Rotation) * 55.0);
		RegisterTrailWall(ActiveWall);
		ActiveWall = None;
	}
	bTurboBoost = False;
	bAirBrake = False;
	TurboTimer = 0.0;
	ApplyCycleAppearance(True);
	GotoState('PlayerWalking');
	Weapon = Weapon(FindInventoryType(class'UTron.DeadlyDisc'));
	PendingWeapon = None;
	Weapon.BringUp();
	ChangedWeapon();
	ClientSetLocation(Location, Rotation);
	ClientCycleMode(True);
	ClientMessage("Dismounted. Select Cycle Baton + primary Fire to mount.");
}

function bool TryMountCycle()
{
	local vector NewLocation, HitLocation, HitNormal, Extent;
	local rotator Heading;

	if (Role != ROLE_Authority || CycleBaton(Weapon) == None)
		return False;
	if (Health <= 0 || !bCycleDismounted || !IsInState('PlayerWalking')
		|| Physics != PHYS_Walking || Region.Zone.bWaterZone || Region.Zone.bPainZone
		|| Level.Game.IsA('UTronHubGame'))
	{
		ClientMessage("Cannot mount: requires a safe, dry walking surface outside noncombat hubs.");
		return False;
	}
	Heading = Rotation;
	Heading.Pitch = 0;
	Heading.Roll = 0;
	Heading.Yaw = ((ViewRotation.Yaw + 8192) / 16384) * 16384;
	NewLocation = Location - vect(0,0,1) * (CollisionHeight - Default.CollisionHeight);
	Extent.X = Default.CollisionRadius;
	Extent.Y = Default.CollisionRadius;
	Extent.Z = Default.CollisionHeight - 1.0;
	if (Trace(HitLocation, HitNormal, NewLocation + vector(Heading) * 100.0,
		NewLocation, True, Extent) != None)
	{
		ClientMessage("Cannot mount: cycle clearance or forward route is obstructed.");
		return False;
	}
	if (!SetCollisionSize(Default.CollisionRadius, Default.CollisionHeight))
	{
		Log("[UTron Cycle] Mount rejected: collision resize failed.");
		ClientMessage("Cannot mount: collision resize failed.");
		return False;
	}
	if (!SetLocation(NewLocation))
	{
		if (!SetCollisionSize(17.0, 39.0))
		{
			Log("[UTron Cycle] Failed to restore on-foot collision after rejected mount.");
			ClientMessage("On-foot collision restoration failed; report this test failure.");
		}
		Log("[UTron Cycle] Mount rejected: cycle clearance at " $ NewLocation);
		ClientMessage("Cannot mount: insufficient cycle clearance.");
		return False;
	}
	SetRotation(Heading);
	ViewRotation = Heading;
	Weapon.GotoState('Idle2');
	Weapon = None;
	PendingWeapon = None;
	ApplyCycleAppearance(False);
	bDroppingTrail = True;
	bTurboBoost = False;
	bAirBrake = False;
	TurboTimer = 0.0;
	bTurnedLeftLastTime = False;
	bTurnedRightLastTime = False;
	OldForwardInput = 0.0;
	LastWallSpot = Location - vector(Rotation) * 55.0;
	CycleOldLocation = Location;
	bDontDropWallThisTick = True;
	GotoState('TrailBike');
	ClientSetLocation(Location, Rotation);
	ClientCycleMode(False);
	ClientMessage("Mounted Light Cycle.");
	return True;
}

exec function EnterCycle()
{
	ClientMessage("Select the Cycle Baton and use primary Fire to mount.");
}

state Dying
{
	ignores SeePlayer, HearNoise, KilledBy, Bump, HitWall, HeadZoneChange, FootZoneChange, ZoneChange, Falling, TakeDamage, PainTimer;

	exec function Fire( optional float F )
	{
		if ( Role < ROLE_Authority )
			return;
		ServerReStartPlayer();
	}

	exec function AltFire( optional float F )
	{
		Fire(F);
	}
}


defaultproperties
{
      CurrentAppliedTeam=255
      OriginalPlayerTeam=255
      DrawScale=1.800000
      ScaleGlow=155.000000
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
      maxwall=2048.000000
      MaxTrailWalls=120
      bNewWall=True
      StatusDoll=None
      StatusBelt=None
      GroundSpeed=1400.000000
      SelectionMesh="UTron.CyclePawn"
      PlayerReStartState="TrailBike"
      MenuName="LightCycle Vehicle"
      CollisionRadius=35.000000
      CollisionHeight=32.000000
}
