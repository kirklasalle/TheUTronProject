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

	//need to handle this login differently so a player can spawn and use a lighcycle pickup
	// and then call the cycle spawn effect.
	if (class<CyclePawn>(SpawnClass)==none)
		SpawnClass=class'CyclePawn';

    //Let player login as cyclepawn and hide mesh in tick.
	//spawn temp player mesh with ownerskin, CycleMorphmesh
	//call cycle spawn effect, destroy CycleMorphmesh
	//and end tick, then show cycle, I hope that makes sence.

	NewPlayer = Super.Login(Portal, Options, Error, SpawnClass);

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


function bool RestartPlayer( pawn aPlayer )	 {
	local bool foundStart;
	local vector NewLocation;

	foundStart=Super.RestartPlayer(aPlayer);

	if (aPlayer.IsA('CyclePawn')) {
		CyclePawn(aPlayer).DistanceTravelledSinceLastTurn=-100;
		NewLocation.X=int(aPlayer.Location.X/50)*50;
		NewLocation.Y=int(aPlayer.Location.Y/50)*50;
		SetLocation(NewLocation);
		CyclePawn(aPlayer).bDontDropWallThisTick=true;
		CyclePawn(aPlayer).DistanceTravelledSinceLastTurn=0;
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
