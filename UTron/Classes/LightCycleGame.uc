//-----------------------------------------------------------
// Funky Lightcycle game -
// Originally coded and tested by Dalai
// Later adaptation by the UTron coding team
//-----------------------------------------------------------
class LightCycleGame extends TeamGamePlus	//UTronTournamentGameInfo
 Config(UTronProject);
//----------cycle walls-------------------------------------------------
#exec TEXTURE IMPORT NAME=WallBlueTexture FILE=Textures\BlueTexture.pcx GROUP=Skins LODSET=2
#exec TEXTURE IMPORT NAME=WallRedTexture FILE=Textures\RedTexture.pcx GROUP=Skins LODSET=2
#exec TEXTURE IMPORT NAME=WallGreenTexture FILE=Textures\GreenTexture.pcx GROUP=Skins LODSET=2
#exec TEXTURE IMPORT NAME=WallYellowTexture FILE=Textures\YellowTexture.pcx GROUP=Skins LODSET=2

//#exec texture IMPORT NAME=LightCycleBlue FILE=Textures\LightCycleBlue.PCX //GROUP=Skins LODSET=2
//#exec texture IMPORT NAME=LightCycleRed FILE=Textures\LightCycleRed.PCX //GROUP=Skins LODSET=2

 var bool bPause;

 var texture WallTexture[4], TeamCycleSkins[4];

// make sure the player is logging in as a lightcycle
event playerpawn Login
(
	string Portal,
	string Options,
	out string Error,
	class<playerpawn> SpawnClass
)
{
	local PlayerPawn NewPlayer;
	local string InClass, InTeam;

	InClass = ParseOption(Options, "Class");
	InTeam = ParseOption(Options, "Team");

	if (class<CyclePawn>(SpawnClass)==none)
		SpawnClass=class'CyclePawn';

	NewPlayer = Super.Login(Portal, Options, Error, SpawnClass);

	if (CyclePawn(NewPlayer) != None)
	{
		CyclePawn(NewPlayer).OriginalPlayerClass = InClass;
		if (InTeam != "")
			CyclePawn(NewPlayer).OriginalPlayerTeam = byte(InTeam);
		else if (InClass ~= "UTron.Guard" || InClass ~= "UTron.Sark" || InClass ~= "Guard" || InClass ~= "Sark")
			CyclePawn(NewPlayer).OriginalPlayerTeam = 0; // Red
		else
			CyclePawn(NewPlayer).OriginalPlayerTeam = 1; // Default Blue
		CyclePawn(NewPlayer).setTeamSkin();
	}

	return NewPlayer;
}

/*
//--------------------------------------------
// Don't know if we'll need to use a pickup or just some decoration
//and custom events
function PlayerToCycleEffect()
{

	bPause = True;
	GoToState('CycleMorph');
}

state CycleMorph
{
	function Tick(float DeltaTime)
	{
		local Pickup newWeapon;
		local PlayerPawn NowaCycle;
		Super.Tick(DeltaTime);

		// Test for weapon altfire and move on.
		if (NowaCycle.bAltFire != 0)
		{
			bPause = False;

			// need a sound
			SoundIndex++;

			// Give player a cycle stick.
			newWeapon = Spawn(class'cyclestick');
			if( newWeapon != None )
			{
				newWeapon.BecomeItem();
				newWeapon.bHeldItem = true;
				NowaCycle.AddInventory(newWeapon);
				newWeapon.Instigator = NowaCycle;
				//newWeapon.GoToState('');

			}

			GotoState('');
		}
	}
}*/
//--------------------------------------------


// do the normal UT teleport effect, but with a UTron sound
//Need to crete a LightCycles Transport Effect
function PlayTeleportEffect( actor Incoming, bool bOut, bool bSound) {

	//local PawnTeleportEffect PTE;
	local PawnTeleportEffect PTE;

	if ( bRequireReady && (Countdown > 0) )
		return;

	//if ( Incoming.bIsPawn && (Incoming.Mesh != None) ) 	{
		//if ( bSound ) {
 			PTE = Spawn(class'PawnTeleportEffect',Incoming,, Incoming.Location, Incoming.Rotation);
			PTE.Initialize(Pawn(Incoming), bOut);
            //Use actual cycle sound here.
			PTE.PlaySound(Sound(DynamicLoadObject("UTronMedia1.SFXspawn",class'sound')),SLOT_None, 10.0);
            //immediately becomes a cycle on start so add cycle engine starting sound
            Incoming.PlaySound(Sound(DynamicLoadObject("UTronMedia1.CYCLESelect",class'sound')),SLOT_Interact, 10.0);

		//}
	//}
}

// player gets no equip by default. Although,
// may add pickup items for shieldbelt, chestarmor and jumpboots for
// LightShield, CycleArmor, and "jumpBOOST" respectively
function AddDefaultInventory( pawn PlayerPawn ) { }

// insert code to spawn CPU lightcycles here, when the class is coded, obv ;)
function bool AddBot() {
	return true;
}


function bool RestartPlayer( pawn aPlayer )
{
	local bool foundStart;
	local vector NewLocation, ToCenter, HitLoc, HitNorm;
	local rotator NewRot;
	local Actor HitActor;

	foundStart = Super.RestartPlayer(aPlayer);

	if (CyclePawn(aPlayer) != None) {
		CyclePawn(aPlayer).DistanceTravelledSinceLastTurn = -100;
		NewLocation = aPlayer.Location;
		NewLocation.X = int(aPlayer.Location.X / 50.0) * 50.0;
		NewLocation.Y = int(aPlayer.Location.Y / 50.0) * 50.0;
		aPlayer.SetLocation(NewLocation);

		// Determine cardinal direction facing toward center of arena (0,0)
		ToCenter = vect(0,0,0) - aPlayer.Location;
		ToCenter.Z = 0;

		NewRot.Pitch = 0;
		NewRot.Roll = 0;
		if (abs(ToCenter.X) > abs(ToCenter.Y))
		{
			if (ToCenter.X > 0)
				NewRot.Yaw = 0;      // Face East (Right)
			else
				NewRot.Yaw = 32768;  // Face West (Left)
		}
		else
		{
			if (ToCenter.Y > 0)
				NewRot.Yaw = 16384;  // Face North/Forward
			else
				NewRot.Yaw = 49152;  // Face South/Back
		}

		// Double-check clearance ahead: if obstacle is within 600 units, flip 180 degrees
		HitActor = aPlayer.Trace(HitLoc, HitNorm, aPlayer.Location + vector(NewRot) * 600.0, aPlayer.Location, true);
		if (HitActor != None)
		{
			NewRot.Yaw = (NewRot.Yaw + 32768) & 65535;
		}

		aPlayer.SetRotation(NewRot);
		aPlayer.ViewRotation = NewRot;
		aPlayer.Velocity = vector(NewRot) * aPlayer.GroundSpeed;
		aPlayer.Acceleration = vect(0,0,0);

		CyclePawn(aPlayer).bDontDropWallThisTick = true;
		CyclePawn(aPlayer).DistanceTravelledSinceLastTurn = 0;
		CyclePawn(aPlayer).LastWallSpot = aPlayer.Location - vector(NewRot) * 55.0;
		CyclePawn(aPlayer).PrePivot = vect(0,0,-14.0);
		CyclePawn(aPlayer).setTeamSkin();
	}

	return foundStart;
}

defaultproperties
{
      bPause=False
      WallTexture(0)=Texture'UTron.Skins.WallRedTexture'
      WallTexture(1)=Texture'UTron.Skins.WallBlueTexture'
      WallTexture(2)=Texture'UTron.Skins.WallGreenTexture'
      WallTexture(3)=Texture'UTron.Skins.WallYellowTexture'
      TeamCycleSkins(0)=Texture'UTron.Skins.JLightCycleR_01'
      TeamCycleSkins(1)=Texture'UTron.Skins.JLightCycleB_01'
      TeamCycleSkins(2)=Texture'UTron.Skins.JLightCycleG_01'
      TeamCycleSkins(3)=Texture'UTron.Skins.JLightCycleY_01'
      MaxTeams=4
      GoalTeamScore=0.000000
      MaxTeamSize=4
      MinPlayers=1
      FragLimit=0
      bChangeLevels=False
      StartUpMessage="Transport to LightCycle grid complete!"
      TourneyMessage="Greeting Program!"
      WaitingMessage1="Waiting for other transport signals."
      MaxCommanders=1
      InitialBots=1
      bNoMonsters=True
      GamePassword="mrredwood"
      HUDType=Class'UTron.LightCycleHUD'
      MapListType=Class'UTron.DMLCMaplist'
      MapPrefix="DOT"
      BeaconName="DOT"
      GameName="Light Cycle Arena"
      MaxPlayers=4
      ServerLogName="UTronServer.log"
      bLocalLog=True
      bWorldLog=True
}
