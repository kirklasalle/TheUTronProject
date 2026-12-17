//-----------------------------------------------------------
// a recreation of classic 'snake' game using lightcycles
// can be played solo or against opponent
// Adapted by Robin Bussel 'Malaclyps'
//-----------------------------------------------------------
class CycleSnake extends UtronArcadeGame;

// player gets no equip by default
function AddDefaultInventory( pawn PlayerPawn ) { }


event prebeginplay()
{

    super.prebeginplay();
    bBehindViewAll=False;
    Spawn(class'BloodNotify');
   // log("########################################################################spawning damagescore mutator");
   // Spawn(class'UTron.UTronDamageScore');
   // Spawn(Class'UTron.EMSMutator');
   // Spawn(Class'UTron.caLitPlayers');

    //search for embedded HRI in map or spawn a normal arcade one if not found
    foreach allactors(class'UTron.HiScoreReplicationInfo',HRI) break;
    log("  *game* after iterator, HRI = "$HRI);
    if(HRI == none) HRI=spawn(class'UTron.HiScoreReplicationInfo');
    if(HRI!=none) log( "  *Game*  spawned HRI"@HRI);
    // Hack to change bot PRI to our own custom class which holds a lives count
  // for each player
  class'Bot'.Default.PlayerReplicationInfoClass = class'UTronArcadePRI';
  class'Pawn'.Default.PlayerReplicationInfoClass = class'BotUTronArcadePRI';
}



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
    if(newplayer.IsA('CyclePawn')) cyclepawn(newplayer).trailtime =0.05;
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


// insert code to spawn CPU lightcycles here, when the class is coded, obv ;)
function bool AddBot() {
	return true;
}

function ScoreKill(pawn Killer, pawn Other)
{
    local DIGEffect effect;
    local TranslocOutEffect effect2;
    local int i;
    local DerezBody body;
    local UTronArcadePRI UAPRI;

    if(utronarcadepri(other.playerreplicationinfo) != none)  UAPRI=utronarcadepri(other.playerreplicationinfo);

   Other.DieCount++;
   log(" *********************** lost a life  " $uapri $" lives = "  $uapri.lives $" owner = "$uapri.owner);

   if ( killer != none /*&& killer !=scapegoat*/)
    {
        killer.killCount++;
         if ( killer.PlayerReplicationInfo != None )
            killer.PlayerReplicationInfo.Score += 0;//changed from 1 to 0 to keep from scoring 101, 202, 303, etc

    }

    BaseMutator.ScoreKill(Killer, Other);


}
//==================================================================

defaultproperties
{
}
