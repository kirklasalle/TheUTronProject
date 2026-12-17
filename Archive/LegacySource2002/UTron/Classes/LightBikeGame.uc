//-----------------------------------------------------------
//
//-----------------------------------------------------------
class LightBikeGame extends UtronArcadeGame;
// player gets no equip by default
function AddDefaultInventory( pawn PlayerPawn ) { }


event playerpawn Login
(
    string Portal,
    string Options,
    out string Error,
    class<playerpawn> SpawnClass
)
{
    local playerpawn NewPlayer;
    local Pawn P;
    local UtronArcadePRI UAPRI;


    // pinched below striaght from the snipermod tutorial at chimeric.. thanks guys!
     // Hack to change player PRI to our own custom class
    SpawnClass.Default.PlayerReplicationInfoClass = class'UTron.UTronArcadePRI';

    if (class<CyclePawn>(SpawnClass)==none)
		SpawnClass=class'CyclePawn';

    NewPlayer = Super.Login(Portal, Options, Error, SpawnClass);
    // store time when player logged in as spectator so we can decide who's been waiting the longest in line
    if(newplayer != none)
      {
        // if maximum number of players are playing already must join as spectator
       if ( NumPlayers + Numbots > maxcombatants) newplayer.PlayerReStartState='playerspectating'; // FIXME!! replace '2' with suitable variable
        log(" *game* newplayer! is " $newplayer $" bisplayer set to " $newplayer.bIsPlayer);
        if(newplayer.PlayerReplicationInfo.IsA('UtronArcadePRI') )
          {
            log( " *game* initialising uapri for player " $newplayer $"name = " $newplayer.playerreplicationinfo.playername );
            UAPRI=UTronArcadePRI(newplayer.playerreplicationinfo);
            if(newplayer.PlayerReStartState=='playerspectating') UAPRI.WaitingStartTime=level.TimeSeconds;
          }
       }
    if(newplayer != none && newplayer.IsA('utronTournamentPlayer'))  UTronTournamentPlayer(newplayer).HRI=HRI	;
    else log( " * utronarcade* newplayer == none!" );
  //  if(newplayer.IsA('CyclePawn')) cyclepawn(newplayer).trailtime =0.05;
    return NewPlayer;
}


function bool RestartPlayer( pawn aPlayer )
{
  local bool foundstart;
  local vector NewLocation;
  local utronarcadepri UAPRI;
  if(utronarcadepri(aPlayer.playerreplicationinfo) != none)  UAPRI=utronarcadepri(aPlayer.playerreplicationinfo);
  if(UAPRI.Lives <=0) cyclepawn(aplayer).trailtime =0.05;
  foundstart=super.restartplayer(aplayer);
  if (aPlayer.IsA('CyclePawn')) {
		CyclePawn(aPlayer).DistanceTravelledSinceLastTurn=-100;
		NewLocation.X=int(aPlayer.Location.X/50)*50;
		NewLocation.Y=int(aPlayer.Location.Y/50)*50;
		SetLocation(NewLocation);
		CyclePawn(aPlayer).bDontDropWallThisTick=true;
		CyclePawn(aPlayer).DistanceTravelledSinceLastTurn=0;
	}
  log( " *snake* setting hud properties, myhud = "$playerpawn(aplayer).myHuD);
    if(playerpawn(aplayer).myHUD.isa('UtronHUD'))
      {
        utronhud(playerpawn(aplayer).myHUD).bHideAimer = true;
        utronhud(playerpawn(aplayer).myHUD).bHideStash = true;
      }
  return(foundstart);
}



function GPCycleBot SpawnBikeBot(out NavigationPoint StartSpot)
{
	local GPCyclebot NewBot;
	local int BotN;
	local Pawn P;


	// Find a start spot.
	StartSpot = FindPlayerStart(None, 255);
	if( StartSpot == None )
	{
		log("Could not find starting spot for Bot");
		return None;
	}

	// Try to spawn the bot.
	NewBot = Spawn(class'gpcyclebot',,,StartSpot.Location,StartSpot.Rotation);

	if ( NewBot == None )
		log("Couldn't spawn player at "$StartSpot);

	if ( NewBot != None )
	{
		// Set the player's ID.
		NewBot.PlayerReplicationInfo.PlayerID = CurrentID++;

		NewBot.PlayerReplicationInfo.Team = BotConfig.GetBotTeam(BotN);
//		BotConfig.CHIndividualize(NewBot, BotN, NumBots);
//		NewBot.ViewRotation = StartSpot.Rotation;
		// broadcast a welcome message.
		NumBots++;
	}

	return NewBot;
}


function bool AddBot()
{
	local GPCyclebot NewBot;
	local NavigationPoint StartSpot;

	NewBot = SpawnBikeBot(StartSpot);
	if ( NewBot == None )
	{
		log("Failed to spawn bot.");
		return false;
	}

	StartSpot.PlayTeleportEffect(NewBot, true);

	NewBot.PlayerReplicationInfo.bIsABot = True;

    newbot.changebrain();


	return true;
}

defaultproperties
{
      StartLives=30
      bUsesGPAI=True
      FragLimit=30
      StartUpMessage="Transport to LightCycle grid complete!"
      TourneyMessage="Greeting Program!"
      WaitingMessage1="Waiting for other transport signals."
      MaxCommanders=0
      bNoMonsters=True
      ScoreBoardType=Class'UTron.Cyclescoreboard'
      HUDType=Class'UTron.LightCycleHUD'
      MapListType=Class'UTron.DMLCMaplist'
      GameName="Light Bike Game"
}
