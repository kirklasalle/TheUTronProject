// ====================================================================
//  Class:  UTron.UTronTournamentGameInfo
//  Parent: Botpack.TournamentGameInfo
//
//			-=ViRTUAL INTERACTiVE=-
//  This is a uscript class created for the UTron Project. Some code
//  has been added to or donated by community coders and integrated
//  by the UTron team coders - KennyLives, Malaclyps, LedZep
//
//  Special Thanks to -
//  Mr. Self Destruct, Dalai, POSTaL, SPencer(mb10), PlanetUnreal and
//  it's hosted sites. also, community sites Chimeric, BeyondUnreal,
//  Numerous forums and more...
//
//  Thank you for all the help
//
// ====================================================================
//  UTronTournamentGameInfo - Base Game info for UTron game types
// ====================================================================
//  This GameInfo Class is almost completely derived from Blood Crusade
//  Thanks Mr. Self Destruct and those on the BC team - Read and learn
// ====================================================================

class UTronTournamentGameInfo extends TeamGamePlus;//TournamentGameInfo;

event prebeginplay()
{

    super.prebeginplay();

    	Spawn(class'BloodNotify');
	    //Spawn(Class'UTron.caLitPlayers');
}

function PreCacheReferences()
{
	//never called - here to force precaching of meshes
	spawn(class'Tron');
    	spawn(class'Flynn');
    	spawn(class'Sark');
    	//spawn(class'Guard');
    	spawn(class'Recognizer');
    	spawn(class'Gridbug');

}


// Override Login() to spawn UTronTournamentPlayer class
event playerpawn Login
(
  string Portal,
  string Options,
  out string Error,
  class<playerpawn> SpawnClass
)
{
  // Make sure it's a UTronTournamentPlayer
  SpawnClass = Class'UTron.UTronTournamentPlayer';

  // Then login as normal
  return Super.Login(Portal, Options, Error, SpawnClass);
}

// Spawn a UTronBot instead of a Bot
function Bot SpawnBot(out NavigationPoint StartSpot)
{
  local UTronBot NewBot;
  local int BotN;
  local Pawn P;
  local BotReplicationInfo UTronBotPRI;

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

  // Try to spawn the bot.
  NewBot = Spawn(class'UTron.UTronBot',,,StartSpot.Location,StartSpot.Rotation);

  if ( NewBot == None )
    log("Couldn't spawn player at "$StartSpot);

  if ( (bHumansOnly || Level.bHumansOnly) && !NewBot.bIsHuman )
  {
    log("can't add non-human bot to this game");
    NewBot.Destroy();
    NewBot = None;
  }

  if ( NewBot == None )
    NewBot = Spawn(class'UTron.UTronBot',,,StartSpot.Location,StartSpot.Rotation);

  if ( NewBot != None )
  {
    // Set the player's ID.
    NewBot.PlayerReplicationInfo.PlayerID = CurrentID++;

    NewBot.PlayerReplicationInfo.Team = BotConfig.GetBotTeam(BotN);
    UTronBotPRI = UTronBotPRI(NewBot.PlayerReplicationInfo);
    // Randomly set the bot's class
    //if (BotPRI != None)
    //  BotPRI.BCClass = Rand(4) + 1;
    BotConfig.CHIndividualize(NewBot, BotN, NumBots);
    NewBot.ViewRotation = StartSpot.Rotation;
    // broadcast a welcome message.
    BroadcastMessage( NewBot.PlayerReplicationInfo.PlayerName$EnteredMessage, false );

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
        if ( P.bIsPlayer && (P.PlayerReplicationInfo != None) && P.PlayerReplicationInfo.bWaitingPlayer && P.IsA('PlayerPawn') )
        {
          if ( NewBot.bIsMultiSkinned )
            PlayerPawn(P).ClientReplicateSkins(NewBot.MultiSkins[0], NewBot.MultiSkins[1], NewBot.MultiSkins[2], NewBot.MultiSkins[3]);
          else
            PlayerPawn(P).ClientReplicateSkins(NewBot.Skin);
        }
    }
  }

  return NewBot;
}


// Override PlayTeleportEffect() to use our UTronSpawnEffect
function PlayTeleportEffect( actor Incoming, bool bOut, bool bSound)
{
  local UTronSpawnEffect PTE;

  if ( Incoming.bIsPawn && (Incoming.Mesh != None) )
  {
    if ( bSound )
    {
      PTE = Spawn(class'UTronSpawnEffect',,, Incoming.Location, Incoming.Rotation);
      PTE.Initialize(Pawn(Incoming), bOut);
      if ( Incoming.IsA('PlayerPawn') )
        PlayerPawn(Incoming).SetFOVAngle(170);
      //Incoming.PlaySound(sound'Teleport1',, 10.0);
      Incoming.PlaySound(sound'UTronMedia.SFXspawn',, 10.0);
    }
  }
}

// Override AddDefaultInventory to allow for class system
function AddDefaultInventory( pawn PlayerPawn )
{
  if (PlayerPawn.IsA('Spectator') || (bRequireReady && (CountDown > 0)))
    return;

  // Give 'em their inventory
  GiveDefaultInventory(PlayerPawn);
}

// Override RestartPlayer() to allow for class system
function bool RestartPlayer( pawn aPlayer )
{
  local NavigationPoint startSpot;
  local bool foundStart;

  if( bRestartLevel && Level.NetMode!=NM_DedicatedServer && Level.NetMode!=NM_ListenServer )
    return true;

  startSpot = FindPlayerStart(aPlayer, 255);
  if(startSpot == None)
  {
    log(" Player start not found!!!");
    return false;
  }
  foundStart = aPlayer.SetLocation(startSpot.Location);
  if(foundStart)
  {
    startSpot.PlayTeleportEffect(aPlayer, true);
    aPlayer.SetRotation(startSpot.Rotation);
    aPlayer.ViewRotation = aPlayer.Rotation;
    aPlayer.Acceleration = vect(0,0,0);
    aPlayer.Velocity = vect(0,0,0);
    aPlayer.SetCollision( true, true, true );
    aPlayer.ClientSetLocation( startSpot.Location, startSpot.Rotation );
    aPlayer.bHidden = false;
    aPlayer.DamageScaling = aPlayer.Default.DamageScaling;
    aPlayer.SoundDampening = aPlayer.Default.SoundDampening;
    aPlayer.JumpZ = aPlayer.Default.JumpZ * PlayerJumpZScaling();
    // Setup player class
    SetupClass(aPlayer);
    AddDefaultInventory(aPlayer);
  }
  else
    log(startspot$" Player start not useable!!!");

  if (aPlayer.IsA('TournamentPlayer'))
    TournamentPlayer(aPlayer).StartSpot = LastStartSpot;
  return foundStart;
}

// Give a pawn the correct inventory

function GiveDefaultInventory(pawn P)
{
  local UTronPRI TempUTronPRI;
  local UTronBotPRI TempUTronBotPRI;
  local int Team, UTronClass;
  local inventory Inv;

  // Extract the team number & class number
  TempUTronPRI = UTronPRI(P.PlayerReplicationInfo);
  TempUTronBotPRI = UtronBotPRI(P.PlayerReplicationInfo);
  if (TempUTronPRI == None)
  {
    if (TempUTronBotPRI == None)
    {
      GiveWeapon(P, "UTron.DeadlyDisc");
      return;
    }
    else
    {
      Team = TempUTronBotPRI.Team;
      UTronClass = TempUTronBotPRI.UTronClass;
    }
  }
  else
  {
    Team = TempUTronPRI.Team;
    UTronClass = TempUTronPRI.UTronClass;
  }
  // Armour
 // inv = Spawn(class'UTron.EMS');
  if (inv != None)
  {
    inv.bHeldItem = true;
    inv.RespawnTime = 0.0;
    inv.GiveTo(P);
  }
  // Red Team - Warrior Elite
  if (Team == 0)
  {
    switch(UTronClass)
    {
      // Sark
      case 0:
        inv.Charge = 250;
	GiveWeapon(P, "UTron.DeadlyDisc");
	break;
      // Guard
      case 1:
        inv.Charge = 400;
        GiveWeapon(P, "UTron.GuardStaff");

	break;
      // Tron
      case 2:
        inv.Charge = 200;
	GiveWeapon(P, "UTron.DeadlyDisc");
	break;
      // Flynn
      case 3:
        inv.Charge = 20;
        GiveWeapon(P, "UTron.DeadlyDisc");
	break;
     // Recognizer
      case 4:
        inv.Charge = 600;
	//GiveWeapon(P, "UTron.DeadlyDisc");
        GiveWeapon(P, "Botpack.SUperShockRifle");
	break;
    }
  }
  // Blue Team - Video Warriors
  else if (Team == 1)
  {
    switch(UTronClass)
    {
      // Sark
      case 0:
        inv.Charge = 250;
	GiveWeapon(P, "UTron.GuardStaff");
        break;
      // Guard
      case 1:
        inv.Charge = 400;
        GiveWeapon(P, "UTron.DeadlyDisc");

        break;
      // Tron
      case 2:
        inv.Charge = 200;
	GiveWeapon(P, "UTron.DeadlyDisc");
	break;
      // Flynn
      case 3:
        inv.Charge = 20;
        GiveWeapon(P, "UTron.DeadlyDisc");
	break;
     // Recognizer
      case 4:
        inv.Charge = 600;
        //GiveWeapon(P, "Botpack.SUperShockRifle");
	GiveWeapon(P, "UTron.DeadlyDisc");
	break;
    }
  }

// Green Team - ViRii
  else if (Team == 2)
  {
    switch(UTronClass)
    {
      // ViRii Male
      case 0:
        inv.Charge = 150;
	//GiveWeapon(P, "Botpack.UT_Biorifle");
	//GiveWeapon(P, "UTron.EMP");
	GiveWeapon(P, "UTron.DeadlyDisc");
        break;
      // ViRii Female
      case 1:
        inv.Charge = 150;
        //GiveWeapon(P, "Botpack.UT_Biorifle");
	//GiveWeapon(P, "UTron.EMP");
	GiveWeapon(P, "UTron.DeadlyDisc");
        break;

    }
  }

// Gold Team  - Hackers
  else if (Team == 3)
  {
    switch(UTronClass)
    {
      // Hacker Male
      case 0:
        inv.Charge = 150;
	//GiveWeapon(P, "UTron.NPO");
	GiveWeapon(P, "UTron.DeadlyDisc");
        break;
      // Hacker Female
      case 1:
        inv.Charge = 150;
        //GiveWeapon(P, "UTron.NPO");
	GiveWeapon(P, "UTron.DeadlyDisc");
        break;
	// None
      case 2:
        inv.Charge = 150;
        //GiveWeapon(P, "UTron.NPO");
	GiveWeapon(P, "UTron.DeadlyDisc");
        break;
	// None
      case 3:
        inv.Charge = 150;
        //GiveWeapon(P, "UTron.NPO");
	GiveWeapon(P, "UTron.DeadlyDisc");
        break;
    }
  }
}


// Set up pawn's variables for current class
function SetupClass(pawn P)
{
  local UTronPRI TempUTronPRI;
  local UTronBotPRI TempUTronBotPRI;
  local int Team, UTronClass;

  // Extract the team number & class number
  TempUTronPRI = UTronPRI(P.PlayerReplicationInfo);
  TempUTronBotPRI = UTronBotPRI(P.PlayerReplicationInfo);
  if (TempUTronPRI == None)
  {
    if (TempUTronBotPRI == None)
    {
      GiveWeapon(P, "UTron.DeadlyDisc");
      return;
    }
    else
    {
      Team = TempUTronBotPRI.Team;
      UTronClass = TempUTronBotPRI.UTronClass;
    }
  }
  else
  {
    // Delete me once per class voice packs are done
    //UTronTournamentPlayer(P).SetVoice(class'UTronMedia.UTronVoicePack');
    Team = TempUTronPRI.Team;
    UTronClass = TempUTronPRI.UTronClass;
  }
  // Red Team - Warrior Elite
  if (Team == 0)
  {
    switch(UTronClass)
    {
      // Sark
      case 0:
        P.Default.Health = 999;
        P.EyeHeight = 30.0;
        P.BaseEyeHeight = 30.0;
        P.JumpZ = 325.0;
        P.Default.JumpZ = 325.0;
        P.UnderWaterTime = P.default.UnderWaterTime;
        break;
      // Guard
      case 1:
        P.Default.Health = 999;
        P.EyeHeight = 30.0;
        P.BaseEyeHeight = 30.0;
        P.JumpZ = 300.0;
        P.Default.JumpZ = 300.0;
        P.UnderWaterTime = P.default.UnderWaterTime;
        break;
      // Tron
      case 2:
        P.Default.Health = 999;
        P.EyeHeight = 30.0;
        P.BaseEyeHeight = 30.0;
        P.JumpZ = 335.0;
        P.Default.JumpZ = 335.0;
        P.UnderWaterTime = P.default.UnderWaterTime;
        break;
      // Flynn
      case 3:
        P.Default.Health = 999;
        P.EyeHeight = 30.0;
        P.BaseEyeHeight = 30.0;
        P.JumpZ = 335.0;
        P.Default.JumpZ = 335.0;
        P.UnderWaterTime = P.default.UnderWaterTime;
        break;
	// Recognizer
      case 4:
        P.Default.Health = 999;
        P.EyeHeight = 400.0;
        P.BaseEyeHeight = 400.0;
        break;
    }
  }
  // Blue Team - Video warriors
  else if (Team == 1)
  {
    switch(UTronClass)
    {
      // Sark
      case 0:
        P.Default.Health = 999;
        P.EyeHeight = 30.0;
        P.BaseEyeHeight = 30.0;
        P.JumpZ = 325.0;
        P.Default.JumpZ = 325.0;
        P.UnderWaterTime = P.default.UnderWaterTime;
        break;
      // Guard
      case 1:
        P.Default.Health = 999;
        P.EyeHeight = 30.0;
        P.BaseEyeHeight = 30.0;
        P.JumpZ = 300.0;
        P.Default.JumpZ = 300.0;
        P.UnderWaterTime = P.default.UnderWaterTime;
        break;
      // Tron
      case 2:
        P.Default.Health = 999;
        P.EyeHeight = 30.0;
        P.BaseEyeHeight = 30.0;
        P.JumpZ = 335.0;
        P.Default.JumpZ = 335.0;
        P.UnderWaterTime = P.default.UnderWaterTime;
        break;
      // Flynn
      case 3:
        P.Default.Health = 999;
        P.EyeHeight = 30.0;
        P.BaseEyeHeight = 30.0;
        P.JumpZ = 335.0;
        P.Default.JumpZ = 335.0;
        P.UnderWaterTime = P.default.UnderWaterTime;
        break;
	// Recognizer
      case 4:
        P.Default.Health = 999;
        P.EyeHeight = 400.0;
        P.BaseEyeHeight = 400.0;
        break;
    }
  }

  // Green Team - ViRii
  else if (Team == 2)
  {
    switch(UTronClass)
    {
      // ViRii Male
      case 0:
        P.Default.Health = 500;
        P.EyeHeight = 25.0;
        P.BaseEyeHeight = 25.0;
        P.JumpZ = 325.0;
        P.Default.JumpZ = 400.0;
        P.UnderWaterTime = P.default.UnderWaterTime;
        break;
      // ViRii Female
      case 1:
        P.Default.Health = 550;
        P.EyeHeight = 20.0;
        P.BaseEyeHeight = 20.0;
        P.JumpZ = 450.0;
        P.Default.JumpZ = 450.0;
        P.UnderWaterTime = P.default.UnderWaterTime;
        break;
    }
  }

  // Gold Team - Hacker
  else if (Team == 3)
  {
    switch(UTronClass)
    {
      // Hacker Male
      case 0:
        P.Default.Health = 500;
        P.EyeHeight = 25.0;
        P.BaseEyeHeight = 25.0;
        P.JumpZ = 325.0;
        P.Default.JumpZ = 400.0;
        P.UnderWaterTime = P.default.UnderWaterTime;
        break;
      // Hacker Female
      case 1:
        P.Default.Health = 550;
        P.EyeHeight = 20.0;
        P.BaseEyeHeight = 20.0;
        P.JumpZ = 450.0;
        P.Default.JumpZ = 450.0;
        P.UnderWaterTime = P.default.UnderWaterTime;
        break;
    }
  }
  P.Health = P.Default.Health;
}
function ScoreKill(pawn Killer, pawn Other)
{
    //====================================
    //testing effect for using a ghost as part of the derez.
    //I know there has to be a better place for this
    local DIGEffect effect;
    local TranslocOutEffect effect2;
    local int i;
    local DerezBody body;
    //====================================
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

    Super.ScoreKill(killer, other);
}

defaultproperties
{
      bSpawnInTeamArea=True
      TeamColor(0)="Warrior Elite"
      TeamColor(1)="Video Warrior"
      TeamColor(2)="ViRii"
      TeamColor(3)="Hacker"
      DefaultPlayerClass=Class'UTron.UTronTournamentPlayer'
      DefaultWeapon=Class'UTron.DeadlyDisc'
      ScoreBoardType=Class'UTron.UTronTeamScoreBoard'
      HUDType=Class'UTron.UTronTeamHUD'
      MapPrefix="GG-"
      GameName="Game Grid"
      GameReplicationInfoClass=Class'UTron.UTronGRI'
}
