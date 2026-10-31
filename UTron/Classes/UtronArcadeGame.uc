// ====================================================================
//  Class:  UTron.UTronArcadeGame
//  Parent: Botpack.DeathMatchPlus
//
// Originally coded by Robin Bussell 'Malaclypse'
//
// gametype that handles pawns being killed by ingame actors
// and provides arcade like '3 lives and you're out'  functionality.
// call scorepoints on this gametype when awarding points to ensure
// extra lives are granted.
//-----------------------------------------------------------

class UTronArcadeGame extends TeamGamePlus//DeathMatchPlus
		Config(UTronProject);


//#exec AUDIO IMPORT FILE="vadersnd\deedeedit.wav" NAME="Newlife" GROUP=vaders


//var pawn ScapeGoat;
var() config int StartLives;
var() config int PointsPerNewLife;
var() config int maxcombatants;
var() config int ambientpowerup; //amount of powercycles per second that pawns gain from just hanging around
var() config bool bNRGcheck;
var() config int safetymargin;  // normal operations will not sap energy below this level,
var() config int maxNRG;


var int stage;
var int shots;
var int WaitingTimer;
var config int WaitTimeout;

var config bool bBehindView;
var bool bBehindViewAll, bHighDetailGhosts;

var playerpawn localplayer;

//Arcade messages
var localized string AltStartupMessage;
var localized string YourTurnMessage;
var localized string WaitingTimeoutMessage1;
var localized string WaitingTimeoutMessage2;
var localized string TimedOutMessage;
var localized string OutOfLivesMessage;
var localized string NextPLayerMessage;
var localized string PlayAgainMessage;

var localized string LeftMessage;
var localized string EnteredMessage;

var pawn waiter;
var HiScoreReplicationInfo HRI;
var GPMaster GPM; // for games that use GP AI
var() bool bUsesGPAI; // and a flag for it


function bool HandleEnergyChange(int delta, pawn subject, bool bSafe)
{
  local int newNRG; //isn't that what they call 'disco' these days? :)
  local int nowNRG;
  local float speedfraction;
 /*
  check game flag and return if not nrgcheck
 */
 if(!bNRGCheck) return (true);

 nowNRG=subject.health;
 newNRG=nowNRG + delta;

 if(bsafe && newnrg < safetymargin) return(false);

 if(newnrg<=0 && (delta <0))
   {
      subject.TakeDamage(delta,none,vect(0,0,0),vect(0,0,0),'none'); // use our own damage type maybe?
      return(subject.Health >0 );
   }

  subject.Health = clamp(nowNRG,0,maxNRG);  //subject.Health = clamp(nowhealth,0,maxNRG);
  // now slow down subject when energy is low

  if(subject.Health < safetymargin)
    {
     speedfraction = float(subject.Health) / 25;//safteymargin;
     subject.GroundSpeed = subject.default.GroundSpeed * speedfraction;
    }
     else subject.GroundSpeed = subject.default.GroundSpeed ;

  return(true);

}




function bool CheckReplacement(Actor Other, out byte bSuperRelevant)

{
     if(Other.IsA('ImpactHammer') || Other.IsA('Enforcer') || Other.Isa('Shockrifle')
      || Other.Isa('PulseGun') || Other.Isa('Ripper') || Other.Isa('Minigun2')
      || Other.Isa('UT_Eightball') || Other.IsA('Translocator'))
              return false;
     //return true;
}

event prebeginplay()
{

    super.prebeginplay();
    bBehindViewAll=False;
    Spawn(class'BloodNotify');
    // log("########################################################################spawning damagescore mutator");
    Spawn(class'UTron.UTronDamageScore');

    //search for embedded HRI in map or spawn a normal arcade one if not found
    foreach allactors(class'UTron.HiScoreReplicationInfo',HRI) break;
    log("  *game* after iterator, HRI = "$HRI);
    if(HRI == none) HRI=spawn(class'UTron.HiScoreReplicationInfo');
    if(HRI!=none) log( "  *Game*  spawned HRI"@HRI);

    // Hack to change bot PRI to our own custom class which holds a lives count
  // for each player

  //search for embedded GPmaster in map or spawn a normal arcade one if not found
   if(bUsesGPAI)
   {
    foreach allactors(class'UTron.GPMaster',GPM) break;
    log("  *game* after iterator, GPM = "$GPM);
    if(GPM == none) GPM=spawn(class'UTron.GPmaster');
    if(GPM!=none) log( "  *Game*  spawned GPM"@GPM);
   }
  class'Bot'.Default.PlayerReplicationInfoClass = class'UTronArcadePRI';
  class'Pawn'.Default.PlayerReplicationInfoClass = class'BotUTronArcadePRI';
}

//================================
function PreCacheReferences()
{
    //never called - here to force precaching of meshes
    spawn(class'Tron');
    spawn(class'Flynn');
    spawn(class'Sark');
    spawn(class'Guard');
    spawn(class'Recognizer');
    spawn(class'Gridbug');
}

//====================================================
function AddDefaultInventory( pawn PlayerPawn )
{
     local Weapon NewWeapon;
     local Inventory Inv, NextInv;
     local Bot B;

     if ( PlayerPawn.IsA('UTronSpectator') || (bRequireReady && (CountDown > 0)) )
          return;

     // Clear generic weapons
     for (Inv = PlayerPawn.Inventory; Inv != None; Inv = NextInv)
     {
         NextInv = Inv.Inventory;
         if (Inv.IsA('ImpactHammer') || Inv.IsA('Enforcer') || Inv.IsA('Translocator'))
         {
             PlayerPawn.DeleteInventory(Inv);
             Inv.Destroy();
         }
     }

     // Spawn Deadly Disc
     GiveWeapon(PlayerPawn, "UTron.DeadlyDisc");
     NewWeapon = Weapon(PlayerPawn.FindInventoryType(class'UTron.DeadlyDisc'));
     if (NewWeapon != None)
     {
         PlayerPawn.Weapon = NewWeapon;
         PlayerPawn.PendingWeapon = None;
         NewWeapon.Instigator = PlayerPawn;
         NewWeapon.BringUp();
         if (PlayerPawn.IsA('PlayerPawn'))
             PlayerPawn(PlayerPawn).ChangedWeapon();
     }


/*		//no translocator in UTron - may do something later
     if ( bUseTranslocator && (!bRatedGame || bRatedTranslocator) )
     {
          // Spawn Translocator.

          if( PlayerPawn.FindInventoryType(class'Translocator')==None )
          {
               newWeapon = Spawn(class'Translocator');
               if( newWeapon != none )

               {
                    newWeapon.Instigator = PlayerPawn;
                    newWeapon.BecomeItem();
                    PlayerPawn.AddInventory(newWeapon);
                    newWeapon.GiveAmmo(PlayerPawn);
                    newWeapon.SetSwitchPriority(PlayerPawn);
                    newWeapon.WeaponSet(PlayerPawn);
               }
          }

     }
*/


     B = Bot(PlayerPawn);
     if ( B != none )
          B.bHasImpactHammer = (B.FindInventoryType(class'DeadlyDisc') != None);
}
//====================================================


event InitGame( string Options, out string Error )
{
// this will be replaced by code to set startlives and points per life
// from ini files once menu is up and running, for now we subvert fraglimit
    local string InOpt;

    Super.InitGame(Options, Error);
    if ( FragLimit == 0 )
        StartLives = 3;
    else
        StartLives = Fraglimit;
    Pointspernewlife = 500;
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
    return NewPlayer;
}

event PostLogin( playerpawn NewPlayer )
{
    bBehindViewAll=false;
    //if( NewPlayer.Player != none && Viewport(NewPlayer.Player) != None)
    if( NewPlayer.Player != none || Viewport(NewPlayer.Player) != none || Viewport(NewPlayer.Player) == None)
        LocalPlayer = newPlayer;
    super.PostLogin(NewPlayer);
    if(newplayer.PlayerReStartState=='PlayerSpectating') gamename=AltStartupMessage;
    else
      GameName = default.GameName;
}

function bool RestartPlayer( pawn aPlayer )
{
    local NavigationPoint startSpot;
    local bool foundStart;
    local Pawn P;
    local playerpawn PP;
    local UTronArcadePRI UAPRI;

    // most of this is from LMS, we however let a player restart if there is a free player slot,
    // otherwise reset their waiting time and make them a ghost, then find the player who's
    // been waiting longest and let them play

    log("************************* restarting player " $aplayer.playerreplicationinfo.playername);
    log(" *game*  player restart state is " $aplayer.playerrestartstate);
    if(aPlayer.IsA('PlayerPawn'))

        bBehindViewAll=False;       // Place this wherever...

    if(utronarcadepri(aPlayer.playerreplicationinfo) != none)  UAPRI=utronarcadepri(aPlayer.playerreplicationinfo);
    log(" *game* UAPRI = "$UAPRI);
    if( bRestartLevel && Level.NetMode!=NM_DedicatedServer && Level.NetMode!=NM_ListenServer )
        return true;

    if ( UAPRI.Lives <=0 )
    {
        log(" *game* out of lives! ");
        BroadcastLocalizedMessage(class'UTronDOTOutMessage', 0, aPlayer.PlayerReplicationInfo);
        if(aplayer.IsA('playerpawn'))    // send "you're out" message to player
        {
          PP=Playerpawn(aplayer);
          PP.clearprogressmessages();
          PP.SetProgresstime(20);
          PP.SetProgressMessage(OutOfLivesMessage,0);
        }
      /* don't think this is needed for our gametype
        For ( P=Level.PawnList; P!=None; P=P.NextPawn )
            if ( P.bIsPlayer && (P.PlayerReplicationInfo.Score >= 1) )
                P.PlayerReplicationInfo.Score += 0.00001;
      */


        if ( aPlayer.IsA('Bot') && TooManyBotshere() )
        {
            Log(" *game* ************* too many bots, letting in a real player ");
            LetInNextPlayer();
            if(waiter != none)
            {
              log(" *game* kicking out bot " $aplayer.playerreplicationinfo.playername);
              aPlayer.PlayerReplicationInfo.bIsSpectator = true;
              aPlayer.PlayerReplicationInfo.bWaitingPlayer = true;
              //aPlayer.GotoState('GameEnded');
             aplayer.Destroy();
             return( false); // bots don't respawn when ghosts
            }
        }

     HRI.checkforhiscore(aplayer);
     UAPRI.lastscore=0;
     UAPRI.score=0;
     UAPRI.deaths=0;
    // need to check if there are other waiting players here and set lives to startlives if not.
     log(" *game* numplayers = " $numplayers $" maxplayers = " $maxplayers $" numspectators = " $numspectators);
        if(numplayers + numbots >maxcombatants)  //that '2'  needs to be a var that represents number of combatants at one time allowed
          {
             log(" ********* numplayers >= maxplayers  ");

             LetInNextPlayer();
             if(Waiter == none)
               {
                UAPRI.Lives=StartLives;
                UAPRI.WaitingStartTime = 0;
               }
             else
               {
                 UAPRI.lives=0;
                 UAPRI.WaitingStartTime=level.TimeSeconds;
               }

          } else UAPRI.lives=startlives;

    }

    startSpot = FindPlayerStart(None, 255);
    log( "*game* checking startspot, startspot =  " $startspot);
    if( startSpot == none )
        return false;

    foundStart = aPlayer.SetLocation(startSpot.Location);
    log(" *game*  foundstart = " $foundstart);
    if( foundStart )
    {
        aPlayer.SetRotation(startSpot.Rotation);
        aPlayer.ViewRotation = aPlayer.Rotation;
        aPlayer.Acceleration = vect(0,0,0);
        aPlayer.Velocity = vect(0,0,0);
        aPlayer.Health = aPlayer.Default.Health;
        aPlayer.ClientSetRotation( startSpot.Rotation );
        aPlayer.bHidden = false;
        aPlayer.SoundDampening = aPlayer.Default.SoundDampening;
        log(" *game* finished setting properties");

        if ( UAPRI.lives < 1 )
        {
            // This guy is a ghost.  Add a visual effect.
            if ( bHighDetailGhosts )
            {
                aPlayer.Style = STY_Translucent;
                aPlayer.ScaleGlow = 0.5;
            }
            else
                aPlayer.bHidden = true;
            aPlayer.PlayerRestartState = 'PlayerSpectating';
            PP.SetProgressMessage(NextPlayerMessage,1);
            log(" *game* restarting player as spectator " $UAPRI.playername);
        }
        else
        {
            log("PP.SetProgressMessage(PlayagainMessage,1);");
            PP.SetProgressMessage(PlayagainMessage,1);
            log("startSpot.PlayTeleportEffect(aPlayer, true);");
            startSpot.PlayTeleportEffect(aPlayer, true);
            log(" aPlayer.SetCollision( true, true, true );");
            aPlayer.SetCollision( true, true, true );
            log("AddDefaultInventory(aPlayer);");
            AddDefaultInventory(aPlayer);
        }
    }
    log(" *game* just about to return foundstart="$foundstart);
    return (foundstart);
}


//===================================================
// not sure what gameaddthreat is used for yet, leaving in for now
function float GameThreatAdd(Bot aBot, Pawn Other)
{
    if ( !Other.bIsPlayer )
        return 0;
    else
        return 0.1 * Other.PlayerReplicationInfo.Score;
}
//===================================================


function bool TooManyBotshere()
{
    // this is a replacement for normal toomanybots function, called only
    // when a dead bot is attempting restart
    return (NumBots + NumPlayers + NumSpectators > MinPlayers);
}

function bool toomanybots()
{
return(false);
// override of function defined in deathmatchplus, defined so that
// this game logic can decide whether bots respawn after death.
// code in bot.uc calls this one so just return false to let
// restart logic here get called  (enough comments! ed)
}

function pawn LetInNextPlayer()
{
 local int i;
 local UTRonArcadePRI UAPRI, oldest;
 log(" *game*  letinnextplayer called " );
 waiter=none;
 for(i=0;i<32 && GameReplicationInfo.PRIArray[i]!= none ;i++)
   {
 //    log(" *game* priarray dump: " $GameReplicationInfo.PRIArray[i] $" name = " $GameReplicationInfo.PRIArray[i].playername);
     if(GameReplicationInfo.PRIArray[i].isa('UTronArcadePRI'))
       {
         UAPRI=UTronArcadePRI(GameReplicationInfo.priarray[i]);
         if(UAPRI !=none)
         {
           log(" UAPRI "$i$"  is  "$UAPRI $" Owner = " $UAPRI.playername );
           log(" waitstarttime is " $UAPRI.waitingstarttime);
           if(UAPRI.bIsSpectator && UAPRI.WaitingStartTime !=0 )
           {
             if(oldest == none )
              {
               log("assigning oldest = " $uapri.playername);
               oldest = UAPRI;
              }
             if(UAPRI.WaitingStartTime > 0 && ( UAPRI.WaitingStartTime< oldest.WaitingStartTime)) oldest = UAPRI;
           }
         }
       }
   }
 if(oldest !=none)
   {
     waiter=pawn(oldest.owner);
     log(" *game* waiter is " $oldest.playername);
     oldest.lives=StartLives;
     oldest.score=0;
     oldest.waitingstarttime=0;
     waiter.PlayerReStartState=waiter.default.playerrestartstate;
     waiter.gotostate('dying');
     PlayerPawn(waiter).ClearProgressMessages();
     PlayerPawn(waiter).SetProgressTime(10);
     WaitingTimer=WaitTimeout;
   }

 return(pawn(oldest.owner));

}

function Timer()
{
    local Pawn P;
    local UtronArcadePRI UAPRI;

    super.Timer();
    For ( P=Level.PawnList; P!=None; P=P.NextPawn )
       {
        if ( P.IsInState('FeigningDeath') )
            P.GibbedBy(P);
        if(!p.IsInState('Spectating'))
        {
          // add in ambient power once per second
          if(p.Health < P.default.Health) p.Health += ambientpowerup;
          else if(p.Health < p.default.Health * 1.25 && vsize(p.velocity) ~=0) p.Health +=(AmbientPowerup / 5);
        }
       }

   if(waiter != none)
    {
      log(" *game* timer has waiter .. which is "$waiter.playerreplicationinfo.playername$" time= " $waitingtimer);
      if(!playerpawn(waiter).isinstate('dying'))
        {
         log(" *game* waiter is ready to play ");
        // waiter.PlayerReStartState=waiter.default.PlayerRestartState;
        // waiter.PlayerReStartState = 'PlayerWalking';
         //playerpawn(waiter).gotostate('dying'); // check if this is really needed now
         playerpawn(waiter).ClearProgressMessages();
         waiter=none;
        }
      else
        {
        WaitingTimer --;
        if(WaitingTimer <0)  // timeout player and let another in
        {
          if(utronarcadepri(waiter.PlayerReplicationInfo) !=none)
            {
              log(" *game*  waiting player timed out, sending to spectator mode " $waiter.playerreplicationinfo.playername);
              utronarcadepri(waiter.PlayerReplicationInfo).WaitingStartTime=level.timeseconds;
              playerpawn(waiter).setprogresstime(10);
              PlayerPawn(waiter).SetProgressMessage(TimedOutMessage, 0);
              Playerpawn(waiter).gotostate('playerspectating');
              LetInNextPlayer();
              return;
            }
        }
        else
          {

              playerpawn(waiter).setprogresstime(3);
              Playerpawn(waiter).setprogressmessage(YourTurnMessage,0);
              PlayerPawn(waiter).SetProgressMessage(WaitingTimeoutMessage1$waitingtimer, 1);
              PlayerPawn(waiter).SetProgressMessage(WaitingTimeoutMessage2, 2);
          }
        }
    }
}

function bool NeedPlayers()
{
    return (NumPlayers + NumBots < MinPlayers);
}


function PlayTeleportEffect( actor Incoming, bool bOut, bool bSound)
{
    local UTronSpawnEffect PTE;
    local vector PauseHere;
    local Pawn playerpawn;

    if ( bRequireReady && (Countdown > 0) )
        return;

    if ( Incoming.bIsPawn && (Incoming.Mesh != None) )
    {
        if ( bSound )
        {
            PTE = Spawn(class'UTronSpawnEffect',Incoming,, Incoming.Location, Incoming.Rotation);
            PTE.Initialize(Pawn(Incoming), bOut);
            GotoState ('PauseMovement');//need to pause movement until effect finishes
	    //if( FRand() < 10.0 )
            PTE.PlaySound(sound'UTronMedia.SFXspawn',, 10.0);
            //else
            //PTE.PlaySound(sound'UTronMedia.ARCADESFXspawn',, 10.0);
	    playerpawn = Pawn(Owner);

    		PauseHere = Owner.Location;
    		PauseHere = vect(0, 0, 0);
    		playerPawn.Acceleration = PauseHere;
    		playerPawn.Velocity = PauseHere;
    		playerPawn.bAnimFinished = true;
    		playerPawn.bAnimLoop = false;
    		playerPawn.AnimRate = 0.0;
    		playerPawn.SetRotation(rotator(PauseHere));
    		playerPawn.SetLocation(PauseHere);
    		SetTimer(3.0,true);
    		GotoState('');
        }
    }
}

function StartMatch()
{
    local Pawn P;
    local TimedTrigger T;

  // P not assigned yet...  P.bBehindview=true;

    bBehindViewAll=False;   // Place this wherever...

    if (LocalLog != none)
        LocalLog.LogGameStart();
    if (WorldLog != none)
        WorldLog.LogGameStart();

    ForEach AllActors(class'TimedTrigger', T)
        T.SetTimer(T.DelaySeconds, T.bRepeating);
    if ( Level.NetMode != NM_Standalone )
        RemainingBots = 0;
    GameReplicationInfo.RemainingMinute = RemainingTime;
    bStartMatch = true;

    // start players first (in their current startspots)
    for ( P = Level.PawnList; P!=None; P=P.nextPawn )
        if ( P.bIsPlayer && P.IsA('PlayerPawn') )
        {
            if ( bGameEnded ) return; // telefrag ended the game with ridiculous frag limit
            else if ( !P.IsA('CHSpectator')  )
            {
                P.PlayerRestartState = P.Default.PlayerRestartState;
                P.GotoState(P.Default.PlayerRestartState);
                if ( !P.IsA('UTronCommander') )
                    RestartPlayer(P);
            }
            SendStartMessage(PlayerPawn(P));
//	    TODO- TESTING replace with MCP 'Greetings'  //play sound for start game ?
//          PlaySound(Sound'UTronVoice.MCP.MCPWarriorOnMesa',SLOT_Misc, 13.0, true,,);

            PlayerPawn(p).bBehindView=true;//testing
        }


    for ( P = Level.PawnList; P!=None; P=P.nextPawn )
        if ( P.bIsPlayer && !P.IsA('PlayerPawn') )
        {
            P.RestartPlayer();
            if ( P.IsA('Bot') )
                Bot(P).StartMatch();
        }
    bStartMatch = false;
}


function NotifySpree(Pawn Other, int num)
{
    local Pawn P;

    if ( num == 2 )
        num = 0;
    else if ( num == 5 )
        num = 1;
    else if ( num == 10 )
        num = 2;
    else if ( num == 15 )
        num = 3;
    else if ( num == 20 )
        num = 4;
    else
        return;

    for ( P=Level.PawnList; P!=None; P=P.NextPawn )
        if ( P.IsA('TournamentPlayer') )
            P.ReceiveLocalizedMessage( class'UTronKillingSpree', Num, Other.PlayerReplicationInfo );
}

function EndSpree(Pawn Killer, Pawn Other)
{
    local Pawn P;

    if ( !Other.bIsPlayer )
        return;
    for ( P=Level.PawnList; P!=None; P=P.NextPawn )
        if ( P.IsA('TournamentPlayer') )
        {
            if ( (Killer == none) || !Killer.bIsPlayer )
                TournamentPlayer(P).EndSpree(None, Other.PlayerReplicationInfo);
            else
                TournamentPlayer(P).EndSpree(Killer.PlayerReplicationInfo, Other.PlayerReplicationInfo);
        }
}

//=====================================
function Killed(pawn killer, pawn Other, name damageType)
{
    local int NextTaunt, i;
    local bool bAutoTaunt, bEndOverTime;
    local Pawn P, Best;
    local utronarcadepri UAPRI;

    if(other.PlayerReplicationInfo.isa('UTronArcadePRI'))
      {
       UAPRI=UTronArcadePRI(other.PlayerReplicationInfo);
       UAPRI.Lives--;
       other.diecount++;
       UAPRI.deaths = UAPRI.deaths + 1;
      }
    if ( (damageType == 'Decapitated') && (Killer != Other) && (Killer != None) )
    {
        if (Level.Game.LocalLog != None)
            Level.Game.LocalLog.LogSpecialEvent("headshot", Killer.PlayerReplicationInfo.PlayerID, Other.PlayerReplicationInfo.PlayerID);
        if (Level.Game.WorldLog != None)
            Level.Game.WorldLog.LogSpecialEvent("headshot", Killer.PlayerReplicationInfo.PlayerID, Other.PlayerReplicationInfo.PlayerID);
        Killer.ReceiveLocalizedMessage( class'DecapaTronMessage' );
    }


    if ( Other.Spree > 4 )
        EndSpree(Killer, Other);
    Other.Spree = 0;

    if ( (killer == None) || (Other == None) )
        return;
    if ( !bFirstBlood )
        if ( Killer.bIsPlayer && (Killer != Other) )
            if (!Self.IsA('TrainingDM'))
            //if (!Self.IsA('UTronArcadeGame'))
            {
                bFirstBlood = True;
                BroadcastLocalizedMessage( class'FirstDerezMessage', 0, Killer.PlayerReplicationInfo );
            }

    if ( !bTeamGame )
    {
        if ( bOverTime )
        {
            bEndOverTime = true;
            //check for clear winner now, find individual winner
            for ( P=Level.PawnList; P!=None; P=P.nextPawn )
                if ( P.bIsPlayer && ((Best == None) || (P.PlayerReplicationInfo.Score > Best.PlayerReplicationInfo.Score)) )
                    Best = P;

            // check for tie
            for ( P=Level.PawnList; P!=None; P=P.nextPawn )
                if ( P.bIsPlayer && (Best != P) && (P.PlayerReplicationInfo.Score == Best.PlayerReplicationInfo.Score) )
                    bEndOverTime = false;

            if ( bEndOverTime )
            {

                    EndGame("timelimit");
            }
        }
    }

    if ( BotConfig.bAdjustSkill && (killer.IsA('PlayerPawn') || Other.IsA('PlayerPawn')) )
    {
        if ( killer.IsA('Bot') )
            BotConfig.AdjustSkill(Bot(killer),true);
        if ( Other.IsA('Bot') )
            BotConfig.AdjustSkill(Bot(Other),false);
    }

    if ( Other.bIsPlayer && (Killer != None) && Killer.bIsPlayer && (Killer != Other)
        && (!bTeamGame || (Other.PlayerReplicationInfo.Team != Killer.PlayerReplicationInfo.Team)) )
    {
        Killer.Spree++;
        if ( Killer.Spree > 4 )
            NotifySpree(Killer, Killer.Spree);
    }

    bAutoTaunt = ((TournamentPlayer(Killer) != None) && TournamentPlayer(Killer).bAutoTaunt);
    if ( ((Bot(Killer) != None) || bAutoTaunt)
        && (Killer != Other) && (DamageType != 'gibbed') && (Killer.Health > 0)
        && (Level.TimeSeconds - LastTauntTime > 3) )
    {
        LastTauntTime = Level.TimeSeconds;
        NextTaunt = Rand(class<ChallengeVoicePack>(Killer.PlayerReplicationInfo.VoiceType).Default.NumTaunts);
        for ( i=0; i<4; i++ )
        {
            if ( NextTaunt == LastTaunt[i] )
                NextTaunt = Rand(class<ChallengeVoicePack>(Killer.PlayerReplicationInfo.VoiceType).Default.NumTaunts);

            if ( i > 0 )
                LastTaunt[i-1] = LastTaunt[i];
        }
        LastTaunt[3] = NextTaunt;
        killer.SendGlobalMessage(None, 'AUTOTAUNT', NextTaunt, 5);
    }
    if ( bRatedGame )
        RateVs(Other, Killer);
    ScoreKill(Killer, Other);
}
//=====================================

function ChangeName(Pawn Other, string S, bool bNameChange)
{
    local pawn APlayer;

    if ( S == "" )
        return;

    if (Other.PlayerReplicationInfo.PlayerName~=S)
        return;

    APlayer = Level.PawnList;

    while ( APlayer != None )
    {
        if ( APlayer.bIsPlayer && (APlayer.PlayerReplicationInfo.PlayerName~=S) )
        {
            Other.ClientMessage(S$NoNameChange);
            return;
        }
        APlayer = APlayer.NextPawn;
    }

    Other.PlayerReplicationInfo.OldName = Other.PlayerReplicationInfo.PlayerName;
    Other.PlayerReplicationInfo.PlayerName = S;
    if ( bNameChange )
        BroadcastLocalizedMessage( class'UTronDeathMatchMessage', 2, Other.PlayerReplicationInfo );

    if (LocalLog != None)
        LocalLog.LogNameChange(Other);
    if (WorldLog != None)
        WorldLog.LogNameChange(Other);
}


function scorepoints(pawn killer, int points)
{
  if(killer !=none)
  {
    killer.playerreplicationinfo.score += points;
    if(UTronArcadePRI(killer.PlayerReplicationInfo).lastscore%pointspernewlife > killer.playerreplicationinfo.score%PointsPernewLife)
     {
      UTronArcadePRI(killer.PlayerReplicationInfo).lives ++;
      TournamentPlayer(killer).clientplaysound(Sound'Botpack.Pickups.UTHealth',true,true);
       // make sound configurable ?
       //UTronMedia1.SFX.SFXGeneric02 or UTronMedia1.Arcade.ARCADESFXSpawn for new life sound

       // display a message or something here....
       Pawn(Owner).ClientMessage("New Life Earned!",'CriticalEvent');
     }
     UTronArcadePRI(killer.PlayerReplicationInfo).lastscore = killer.playerreplicationinfo.score;
  }

}
//==================================================================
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

    if( (killer == Other) )  // suicide
        Other.PlayerReplicationInfo.Score -= 15;   // maybe more points should be deducted here?

   else if ( killer != none /*&& killer !=scapegoat*/)
    {
        killer.killCount++;
         if ( killer.PlayerReplicationInfo != None )
            killer.PlayerReplicationInfo.Score += 0;//changed from 1 to 0 to keep from scoring 101, 202, 303, etc

    }

    BaseMutator.ScoreKill(Killer, Other);


    //====================================
    PlaySound(sound 'UTronMedia1.ARCADEDerez', SLOT_Misc,0.6,,1000);
    body = Spawn(class'DerezBody',,,Other.Location,Other.Rotation);
    body.Mesh = Other.Mesh;
    body.AnimSequence = Other.AnimSequence;
    body.AnimFrame = Other.AnimFrame;
    body.AnimRate = 0;
    body.DrawType = Other.DrawType;

    for ( i=0; i<4; i++ )
        body.Multiskins[i] = Other.MultiSkins[i];
    body.bMeshCurvy = Other.bMeshCurvy;
    body.bMeshEnviroMap = Other.bMeshEnviroMap;
    body.Mesh = Other.Mesh;
    body.Skin = Other.Skin;
    body.Texture = Other.Texture;
    body.Fatness = Other.Fatness;
    body.DrawScale = Other.DrawScale;

    //=========================================
    //Digi spark effect for derez
    effect = Spawn(class'DIGEffect',,,Other.Location,Other.Rotation);
    effect.Mesh = Other.Mesh;
    effect.AnimFrame = Other.AnimFrame;
    effect.AnimSequence = Other.AnimSequence;

    //=========================================
    //Enhanced Digi spark with the red translocator "out" effect
    //will eventualy replace with team color enhancment
    effect2 = Spawn(class'TranslocOutEffect',,,Other.Location,Other.Rotation);
    effect2.Mesh = Other.Mesh;
    effect2.AnimFrame = Other.AnimFrame;
    effect2.AnimSequence = Other.AnimSequence;

    Other.bHidden = true;
    Other.Velocity = vect(0,0,0);
    Other.SetPhysics(PHYS_NONE);
    Other.SetCollision(false,false,false);  // Why is this needed?
}
//==================================================================

// Here to fix 3rd person restart
function tick(float DeltaTime)
{
    local pawn p;

    if(!bBehindViewAll)
    {
        for(P = Level.Pawnlist; P != None; P = P.NextPawn)
            if(P.IsA('PlayerPawn'))
               /* if(PlayerPawn(P).bBehindView==False)
                    PlayerPawn(P).bBehindView=True; */
                 Playerpawn(P).Behindview(true);
        bBehindViewAll=True;
    }
    Super.Tick(DeltaTime);
}


function Logout( pawn Exiting )
{
  log( " *game* pawn is logging out "$exiting);
  HRI.checkforhiscore(Exiting);
  if(waiter == none) Letinnextplayer();
  super.Logout(exiting);
}


//
// End of game.
//
function EndGame( string Reason )
{
    local pawn P;
    local actor A;
    local Mutator M;

    // don't end game if not really ready
    // mutator can set bOverTime if doesn't want game to end

    log("endgame called, reasone = "$reason);
    if ( !BaseMutator.HandleEndGame() && !SetEndCams(Reason) )
    {
        bOverTime = true;
        return;
    }

    bGameEnded = true;
    // put scores in highscore table
     for(p=level.PawnList;p!=none;p=p.nextPawn)
       HRI.checkforhiscore(P);

    foreach AllActors(class'Actor', A, 'EndGame')
        A.trigger(self, none);

    if (LocalLog != none)
    {
        LocalLog.LogGameEnd(Reason);
        LocalLog.StopLog();
        if (bBatchLocal)
            localLog.ExecuteSilentLogBatcher();
        LocalLog.Destroy();
        LocalLog = None;
    }
    if (WorldLog != None)
    {
        WorldLog.LogGameEnd(Reason);
        WorldLog.StopLog();
        WorldLog.ExecuteWorldLogBatcher();
        WorldLog.Destroy();
        WorldLog = None;
    }
}


function bool SetEndCams(string Reason)
{
    local pawn P, Best;
    local PlayerPawn Player;

    // find individual winner
    for ( P=Level.PawnList; P!=None; P=P.nextPawn )
        if ( P.bIsPlayer && ((Best == None) || (P.PlayerReplicationInfo.Score > Best.PlayerReplicationInfo.Score)) )
            Best = P;

    // check for tie
    for ( P=Level.PawnList; P!=None; P=P.nextPawn )
        if ( P.bIsPlayer && (Best != P) && (P.PlayerReplicationInfo.Score == Best.PlayerReplicationInfo.Score) )
        {
            BroadcastLocalizedMessage( class'UTronDeathMatchMessage', 0 );
            return false;
        }

    EndTime = Level.TimeSeconds + 3.0;
    GameReplicationInfo.GameEndedComments = Best.PlayerReplicationInfo.PlayerName@GameEndedMessage;
    log( "Game ended at "$EndTime);
    log("reason was "$reason);
    for ( P=Level.PawnList; P!=None; P=P.nextPawn )
    {
        Player = PlayerPawn(P);
        if ( Player != None )
        {
            if (!bTutorialGame)
                PlayWinMessage(Player, (Player == Best));
            Player.bBehindView = true;
            if ( Player == Best )
                Player.ViewTarget = none;
            else
                Player.ViewTarget = Best;
            Player.ClientGameEnded();
           // HRI.checkforhiscore(player);
        }
        P.GotoState('GameEnded');
    }
    CalcEndStats();
    return true;
}

function PlayWinMessage(PlayerPawn Player, bool bWinner)
{
    if ( Player.IsA('UTronTournamentPlayer') )
        TournamentPlayer(Player).PlayWinMessage(bWinner);
}

defaultproperties
{
      StartLives=3
      PointsPerNewLife=500
      maxcombatants=4
      ambientpowerup=5
      bNRGcheck=False
      safetymargin=0
      maxNRG=0
      stage=1
      shots=0
      WaitingTimer=0
      WaitTimeout=5
      bBehindView=False
      bBehindViewAll=False
      bHighDetailGhosts=False
      LocalPlayer=None
      AltStartupMessage=" Game full, watch and wait your turn "
      YourTurnMessage="You're on! "
      WaitingTimeoutMessage1="Press fire within "
      WaitingTimeoutMessage2="seconds or forfeit your turn"
      TimedOutMessage=" Too late!, carry on watching"
      OutOfLivesMessage=" Out Of lives! "
      NextPLayerMessage=" Others Waiting, your turn to spectate now"
      PlayAgainMessage=" But there's a free place, play again!"
      LeftMessage=" left the grid."
      EnteredMessage=" entered the grid."
      waiter=None
      HRI=None
      GPM=None
      bUsesGPAI=False
      StartUpTeamMessage="You serve "
      TeamColor(0)="the MCP as Warrior Elite"
      TeamColor(1)="users as Video Warrior"
      TeamColor(2)="no one as Virii"
      TeamColor(3)="anarchy as Hacker"
      MinPlayers=1
      FragLimit=0
      bChangeLevels=False
      TourneyMessage="Waiting for other programs."
      WaitingMessage1="Waiting for boot signals."
      WaitingMessage2="(Use your fire button to boot ready!)"
      CountDownMessage=" cycless until play starts!"
      gamegoal="Lives and you're out"
      InitialBots=1
      BotConfigType=Class'UTron.UTronBotInfo'
      GamePassword="mrredwood"
      ScoreBoardType=Class'UTron.ArcadeHiScoreBoard'
      HUDType=Class'UTron.UTronHUD'
      MapListType=None
      MapPrefix="DOT"
      BeaconName="DOT"
      GameName="UTron Arcade Game Grid"
      NeedPassword="Sector level security password needed."
      IPBanned="Your IP address has been banned on this server, you're probably an ASS!"
      MaxPlayers=4
      DeathMessageClass=Class'UTron.UTronDeathMessagePlus'
      DMMessageClass=Class'UTron.UTronDeathMatchMessage'
      ServerLogName="UTronServer.log"
      bLocalLog=True
      bWorldLog=True
}
