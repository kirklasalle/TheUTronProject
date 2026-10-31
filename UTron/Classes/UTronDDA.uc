// ====================================================================
//  Class:  UTron.UTronDDA
//  Parent: Botpack.TeamGamePlus
//
//			-=ViRTUAL INTERACTiVE=- 
//  This is a uscript class created for the UTron Project. Some code 
//  has been added to or donated by community coders and integrated 
//  by the UTron team coders - KennyLives, Malaclyps, LedZep 
//
//  Special Thanks to -
//  Mr. Self Destruct, Dalai, POSTaL, SPencer(mb10), PlanetUnreal and  
//  it's hosted sites, Chimeric, BeyondUnreal, Numerous forums and more...
//  
//  Thank you for all the help
//  
// ====================================================================
//  UTronDDA - Arena Gametype, with switching PRI scoring
// ====================================================================

class UTronDDA extends TeamGamePlus//UTronTournamentGameInfo
		config(UTronProject);


#exec OBJ LOAD FILE=..\Sounds\UTronAIvoice.uax PACKAGE=UTronAIvoice
#exec OBJ LOAD FILE=..\Sounds\UTronvoice.uax PACKAGE=UTronVoice
#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax PACKAGE=UTronMedia

var PlayerReplicationInfo UTronDDAPRI;
	
	
	
function bool CheckReplacement(Actor Other, out byte bSuperRelevant)

{
     if(Other.IsA('ImpactHammer') || Other.IsA('Enforcer') || Other.Isa('Shockrifle')
      || Other.Isa('PulseGun') || Other.Isa('Ripper') || Other.Isa('Minigun2')
      || Other.Isa('UT_Eightball') || Other.IsA('Translocator'))
              return false;
     //return Super.CheckReplacement( Other, bSuperRelevant );
}


// player gets no equip by default
function AddDefaultInventory(pawn PlayerPawn)
{
    local Weapon NewWeapon;
    local Inventory Inv, NextInv;

    if (PlayerPawn.IsA('Spectator') || (bRequireReady && (CountDown > 0)))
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

    // Give signature Deadly Disc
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
}

event prebeginplay()
{
	super.prebeginplay();
	Spawn(class'BloodNotify');
	Spawn(Class'UTron.EMSMutator');
	Spawn(Class'UTron.caLitPlayers');
	Spawn(Class'UTron.RadarHUDMutator');

  class'Bot'.Default.PlayerReplicationInfoClass = class'UTronPRI';
  class'Pawn'.Default.PlayerReplicationInfoClass = class'UTronBotPRI';
}


function PreCacheReferences()
{
	//never called - here to force precaching of meshes
	spawn(class'Tron');
    	spawn(class'Flynn');
    	spawn(class'Sark');
    	spawn(class'Guard');
    	spawn(class'Recognizer');
    	spawn(class'Gridbug');
	
		
	spawn(class'TMale1');
	spawn(class'TMale2');
	spawn(class'TFemale1');
	spawn(class'TFemale2');
	
}

function PlayTeleportEffect( actor Incoming, bool bOut, bool bSound)
{
 	local UTronSpawnEffect PTE;

	if ( bRequireReady && (Countdown > 0) )
		return;

	if ( Incoming.bIsPawn && (Incoming.Mesh != None) )
	{
		if ( bSound )
		{
 			PTE = Spawn(class'UTronSpawnEffect',Incoming,, Incoming.Location, Incoming.Rotation);
 			PTE.Initialize(Pawn(Incoming), bOut);
			PTE.PlaySound(sound'UTronMedia1.SFX.SFXspawn',, 10.0);
		}
	}
}


event PostLogin( playerpawn NewPlayer )
{
	local bool bDDAPlayer;
	Super.PostLogin(NewPlayer);
	
	if (NewPlayer.IsA('UTronTournamentPlayer'))
    		//Spawn(class'UTron.UTronArenaSelect', NewPlayer);
		bDDAPlayer = BringRoleWindow(NewPlayer);
}


function bool RestartPlayer( pawn aPlayer )	
{
	local Bot B;
	local bool bSuccess;
	
	if (aPlayer == None)
		return false;

	aPlayer.DamageScaling = aPlayer.Default.DamageScaling;
	B = Bot(aPlayer);
	if ( (B != None) 
		&& (Level.NetMode != NM_Standalone) 
		&& TooManyBots() )
	{
		aPlayer.Destroy();
		return false;
	}
	bSuccess = Super.RestartPlayer(aPlayer);
	if (bSuccess && aPlayer != None)
	{
		aPlayer.Health = aPlayer.Default.Health;
		aPlayer.bHidden = False;
		AddDefaultInventory(aPlayer);
	}
	return bSuccess;
}

function bool BringRoleWindow(pawn aPlayer)
{
	local UTronArenaSelect UAS;
	local UMenuRootWindow ParentWindow;
	
	if(UTronTournamentPlayer(aPlayer) == None || UTronDDAPRI(aPlayer.PlayerReplicationInfo) == None)
		Return False;

	ParentWindow = UMenuRootWindow(WindowConsole(PlayerPawn(aPlayer).Player.Console).Root);

	UAS = UTronArenaSelect(ParentWindow.CreateWindow(Class'UTronArenaSelect', 100, 100, 200, 200));
	WindowConsole(PlayerPawn(aPlayer).Player.Console).Root.SetMousePos(15,15);
	//if (ChallengeHUD(PlayerPawn(aPlayer).myHUD) != None)
	// 	ChallengeHUD(PlayerPawn(aPlayer).myHUD).bHideCenterMessages = True;	// should we keep centermessages?
	WindowConsole(PlayerPawn(aPlayer).Player.Console).bQuickKeyEnable = True;
	WindowConsole(PlayerPawn(aPlayer).Player.Console).LaunchUWindow();
	UAS.FadeIn();
    
/* 	 
	 Kirk do your window code here
	 what you are going to change is our UTronTournamentPlayer's PRI which is of UTronDDAPRI class
	 in it you have a myDDARole which is an enumeration with the following values: 
	 DDA_Disc,
	 DDA_LightCycle,
	 DDA_Tank,
	 DDA_JaiLai,
	 DDA_Wait,
	 DDA_None,
	 You should change those values according to what the player picks
*/	
}

function playerpawn Login
(
	string Portal,
	string Options,
	out string Error,
	class<playerpawn> SpawnClass
)
{
	local PlayerPawn newPlayer;
	local NavigationPoint StartSpot;
	
	newPlayer = Super.Login(Portal, Options, Error, SpawnClass);
	if ( newPlayer == None)
	//-------------------------
		return None;

	if ( bSpawnInTeamArea )
	{
		StartSpot = FindWaitingRoom();	// Send to waiting room on Login  //Maybe an index.unr until arenselect
		
		if ( StartSpot != None )
		{
			NewPlayer.SetLocation(StartSpot.Location);
			NewPlayer.SetRotation(StartSpot.Rotation);
			NewPlayer.ViewRotation = StartSpot.Rotation;
			NewPlayer.ClientSetRotation(NewPlayer.Rotation);
			StartSpot.PlayTeleportEffect( NewPlayer, true );
			log("*****FOUND********StartSPot = FindWaitingRoom*************FOUND************");
		}
		else 
		log("*****NOT FOUND********StartSPot = FindWaitingRoom**********NOT FOUND***************");
	}
	PlayerTeamNum = NewPlayer.PlayerReplicationInfo.Team;

	return newPlayer;
}

function NavigationPoint FindWaitingRoom()
{
	local int i, num;
	local PlayerStart Dest;
	local NavigationPoint N;
	
	local bool bDDAPlayer;
	local Pawn player;
	
	
	
	Num = int(FRand() * 4);	// used to pick a random startspot
	for ( N = Level.NavigationPointList; N != None; N = N.nextNavigationPoint )
	{
		Dest = PlayerStart(N);
		if (Dest != None && Dest.bEnabled && Dest.Region.Zone.IsA('WaitingZone'))
		{
			if(i == Num)
				Break;
			i++;
		}
	}
	Return Dest;
	bDDAPlayer = BringRoleWindow(player);
	
	//super.NavigatoinPoint();
}
/*
function NavigationPoint FindPlayerStart( Pawn Player, optional byte InTeam, optional string incomingName )
{
	local PlayerStart Dest;
	local int i, num;
	local NavigationPoint N;
	local name uz;
	
	if(UTronDDAPRI(Player.PlayerReplicationInfo) == None)
		Return None;
	
	Switch (UTronDDAPRI(Player.PlayerReplicationInfo).myDDARole)
	{
		case DDA_Disc:
			uz='DiscZone';
			break;
		case DDA_LightCycle:
			uz='CycleZone';
			break;
		case DDA_Tank:
			uz='TankZone';
			break;
		case DDA_JaiLai:
			uz='JaiLaiZone';
			break;
		case DDA_Wait:
			uz='WaitingZone';
			break;
		case DDA_None:
			uz='WaitingZone';
			break;
	}
	
	Num = int(FRand() * 4);
	for ( N = Level.NavigationPointList; N != None; N = N.nextNavigationPoint )
	{
		Dest = PlayerStart(N);
		if ( (Dest != None) && Dest.bEnabled && Dest.Region.Zone.IsA(uz) )
		{
			if(i == Num)
				Break;
			i++;
		}
	}
	if(Dest==None)
		Return Super.FindPlayerStart(Player, InTeam, incomingName);
	else
		Return Dest;
}
*/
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
}

//=======================================
//Another dirty lil hack  -KAL
function NotifySpree(Pawn Other, int num)
{
	local Pawn P;

	if ( num == 5 )
		num = 0;
	else if ( num == 10 )
		num = 1;
	else if ( num == 15 )
		num = 2;
	else if ( num == 20 )
		num = 3;
	else if ( num == 25 )
		num = 4;
	else
		return;

	for ( P=Level.PawnList; P!=None; P=P.NextPawn )
		//if ( P.IsA('TournamentPlayer') )
		if ( P.IsA('UTronTournamentPlayer') )
			P.ReceiveLocalizedMessage( class'UTronKillingSpree', Num, Other.PlayerReplicationInfo );
}

function Killed(pawn killer, pawn Other, name damageType)
{
	

	if ( (killer == None) || (Other == None) )
		return;
	if ( !bFirstBlood )
	if ( Killer.bIsPlayer && (Killer != Other) )
	if (!Self.IsA('TrainingDM'))
	{
		bFirstBlood = True;
		BroadcastLocalizedMessage( class'FirstDerezMessage', 0, Killer.PlayerReplicationInfo );
	}

}

function bool SetEndCams(string Reason)
{

	BroadcastLocalizedMessage( class'UTronDeathMatchMessage', 0 );
	return false;
		
}

function PlayWinMessage(PlayerPawn Player, bool bWinner)
{
	//if ( Player.IsA('TournamentPlayer') )
	if ( Player.IsA('UTronTournamentPlayer') )
		TournamentPlayer(Player).PlayWinMessage(bWinner);
}

function EndSpree(Pawn Killer, Pawn Other)
{
	local Pawn P;

	if ( !Other.bIsPlayer )
		return;
	for ( P=Level.PawnList; P!=None; P=P.NextPawn )
		//if ( P.IsA('TournamentPlayer') )
		if ( P.IsA('UTronTournamentPlayer') )
		{
			if ( (Killer == None) || !Killer.bIsPlayer )
				TournamentPlayer(P).EndSpree(None, Other.PlayerReplicationInfo);
			else
				TournamentPlayer(P).EndSpree(Killer.PlayerReplicationInfo, Other.PlayerReplicationInfo);
		}
}

defaultproperties
{
      UTronDDAPRI=None
      MaxTeams=4
      TeamColor(0)="Warrior Elite"
      TeamColor(1)="Video Warrior"
      TeamColor(2)="ViRUS"
      TeamColor(3)="Hacker"
      MinPlayers=1
      FragLimit=0
      bChangeLevels=False
      StartUpMessage="Who do you serve, the programs or the users?"
      TourneyMessage="Greetings Program!"
      WaitingMessage1="Waiting for boot signals."
      WaitingMessage2="(Use your fire button to boot ready!)"
      CountDownMessage=" cycless until play starts!"
      SingleWaitingMessage="Boot up (Press Fire) to start."
      gamegoal="Derezes wins the match."
      InitialBots=1
      BotConfigType=Class'UTron.UTronBotInfo'
      DeathMessage(0)="derezzed"
      DeathMessage(2)="surged"
      DeathMessage(31)="truncateded"
      HeadLossMessage(0)="lost headsector"
      HeadLossMessage(1)="had a bad headsector"
      DeathTerm="derezzed"
      SuicideMessage=" had a sudden general protection fault."
      MaleSuicideMessage=" derezzed his own dumb self."
      FemaleSuicideMessage=" derezzed her own dumb self."
      DefaultWeapon=Class'UTron.DeadlyDisc'
      GamePassword="mrredwood"
      ScoreBoardType=Class'UTron.UTronTeamScoreBoard'
      BotMenuType="UTronMenu.UTronBotConfigSClient"
      GameUMenuType="UTronMenu.UTronGameMenu"
      MultiplayerUMenuType="UTronMenu.UTronMultiplayerMenu"
      GameOptionsMenuType="UTronMenu.UTronOptionsMenu"
      HUDType=Class'UTron.UTronTeamHUD'
      MapListType=Class'UTron.DDAMaplist'
      MapPrefix="DDA"
      BeaconName="DDA"
      GameName="Deadly Disc Arena"
      MaxPlayers=4
      DeathMessageClass=Class'UTron.UTronDeathMessagePlus'
      DMMessageClass=Class'UTron.UTronDeathMatchMessage'
      ServerLogName="UTronServer.log"
      bLocalLog=True
      bWorldLog=True
}
