//-----------------------------------------------------------
// Funky Lightcycle game -
// Originally coded and tested by Dalai
// Later adaptation by the UTron coding team
//-----------------------------------------------------------
class TankGame extends TeamGamePlus	//UTronTournamentGameInfo
 Config(UTronProject);


 var bool bPause;


//=======================
event InitGame( string Options, out string Error )
{
  Super.InitGame(Options, Error);

  Fraglimit = 0;
}
//======================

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


	if (class<CyclePawn>(SpawnClass)==none)
		SpawnClass=class'TankMesh';
		NewPlayer = Super.Login(Portal, Options, Error, SpawnClass);

	return NewPlayer;
}

// player gets no equip by default
function AddDefaultInventory( pawn PlayerPawn )
{
   local Weapon NewWeapon;
     local Bot B;

     if ( PlayerPawn.IsA('UTronSpectator') || (bRequireReady && (CountDown > 0)) )
          return;

     // Spawn Deadly Disc
    GiveWeapon(PlayerPawn, "UTron.TankGun");
}

// insert code to spawn CPU Tank here, when the class is coded, obv ;)
function bool AddBot() {
	return true;
}


function bool RestartPlayer( pawn aPlayer )	 {
	local bool foundStart;
	local vector NewLocation;

    foundStart=Super.RestartPlayer(aPlayer);
     // don't know if this is needed for our TankMesh, left over from cycle game
	if (aPlayer.IsA('TankMesh')) {
	//	TankMesh(aPlayer).DistanceTravelledSinceLastTurn=-100;
		//NewLocation.X=int(aPlayer.Location.X/50)*50;
		//NewLocation.Y=int(aPlayer.Location.Y/50)*50;
		SetLocation(NewLocation);
		//TankMesh(aPlayer).bDontDropWallThisTick=true;
		//TankMesh(aPlayer).DistanceTravelledSinceLastTurn=0;
	}

	return foundStart;
}
/*

// Bot's aren't as easy to change the default PlayerReplicationInfo,
// we have to alter the SpawnBot() function to change the class, and
// unfortunately we can't just call the Parent function after we
// make our change, so this is just another cut & paste.
function Bot SpawnBot(out NavigationPoint StartSpot)
{
  local bot NewBot;
  local int BotN;
  local Pawn P;
  local class<bot> BotSpawnClass;

  if ( bRatedGame )
    return SpawnRatedBot(StartSpot);

  Difficulty = BotConfig.Difficulty;

  if ( Difficulty >= 4 )
  {
    bNoviceMode = false;
    Difficulty = Difficulty - 4;
  }
  else
  {
    if ( Difficulty > 3 )
    {
      Difficulty = 3;
      bThreePlus = true;
    }
    bNoviceMode = true;
  }
  BotN = BotConfig.ChooseBotInfo();

  // Find a start spot.
  StartSpot = FindPlayerStart(None, 255);
  if( StartSpot == None )
  {
  log("Could not find starting spot for Bot");
  return None;
  }

  // Get the spawn class and then change the replication
  // info class, then try to spawn it normally.
  BotSpawnClass = BotConfig.CHGetBotClass(BotN);
  BotSpawnClass.Default.PlayerReplicationInfoClass = class'CycleBotReplicationInfo';
  NewBot = Spawn(BotSpawnClass,,,StartSpot.Location,StartSpot.Rotation);

  if ( NewBot == None )
    log("Couldn't spawn LightCycle at "$StartSpot);

  if ( (bHumansOnly || Level.bHumansOnly) && !NewBot.bIsHuman )
  {
    log("can't add non-Cycle bot to this game");
    NewBot.Destroy();
    NewBot = None;
  }

  if ( NewBot == None )
    {
        BotSpawnClass = BotConfig.CHGetBotClass(0);
        BotSpawnClass.Default.PlayerReplicationInfoClass = class'CycleBotReplicationInfo';
                NewBot = Spawn(BotSpawnClass,,,StartSpot.Location,StartSpot.Rotation);
    }

  if ( NewBot != None )
  {
    // Set the player's ID.
    NewBot.PlayerReplicationInfo.PlayerID = CurrentID++;

    NewBot.PlayerReplicationInfo.Team = BotConfig.GetBotTeam(BotN);
    BotConfig.CHIndividualize(NewBot, BotN, NumBots);
    NewBot.ViewRotation = StartSpot.Rotation;
    // broadcast a welcome message.
    BroadcastMessage( NewBot.PlayerReplicationInfo.PlayerName$EnteredMessage,
 false );

    ModifyBehaviour(NewBot);
    AddDefaultInventory( NewBot );
    NumBots++;
    if ( bRequireReady && (CountDown > 0) )
      NewBot.GotoState('Dying', 'WaitingForStart');
    NewBot.AirControl = AirControl;

    if ( (Level.NetMode != NM_Standalone) && (bNetReady || bRequireReady) )
    {
      // replicate skins
      for ( P=Level.PawnList; P!=None; P=P.NextPawn )
        if ( P.bIsPlayer && (P.PlayerReplicationInfo != None) &&
 P.PlayerReplicationInfo.bWaitingPlayer && P.IsA('PlayerPawn') )
        {
          if ( NewBot.bIsMultiSkinned )
            PlayerPawn(P).ClientReplicateSkins(NewBot.MultiSkins[0],
 NewBot.MultiSkins[1], NewBot.MultiSkins[2], NewBot.MultiSkins[3]);
          else
            PlayerPawn(P).ClientReplicateSkins(NewBot.Skin);
        }
    }
  }

  return NewBot;
}
*/
//=========================

defaultproperties
{
      bPause=False
      MinPlayers=1
      FragLimit=0
      bChangeLevels=False
      StartUpMessage="Transport to Tank grid complete!"
      TourneyMessage="Greeting Program!"
      WaitingMessage1="Waiting for other transport signals."
      MaxCommanders=0
      InitialBots=1
      bNoMonsters=True
      GamePassword="mrredwood"
      HUDType=Class'UTron.LightCycleHUD'
      MapListType=Class'UTron.DOTMaplist'
      MapPrefix="DOT"
      BeaconName="DOT"
      GameName="Tank Battle Arena"
      MaxPlayers=4
      ServerLogName="UTronServer.log"
      bLocalLog=True
      bWorldLog=True
}
