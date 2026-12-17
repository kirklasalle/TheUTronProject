// ====================================================================
//  Class:  UTron.UTronBotInfo
//  Parent: Botpack.ChallengeBotInfo
// 
// UTronBotInfo.
//=============================================================================
class UTronBotInfo extends ChallengeBotInfo config(UTronUser);

var() config string VoiceType[32];
var() config String BotFaces[32];
var() config bool	bAdjustSkill;
var() config bool	bRandomOrder; 
var   config byte	Difficulty;

var() config string BotNames[32];
var() config int BotTeams[32];
var() config float BotSkills[32];
var() config float BotAccuracy[32];
var() config float CombatStyle[32]; 
var() config float Alertness[32];
var() config float Camping[32];
var() config float StrafingAbility[32];
var() config string FavoriteWeapon[32];
var	  byte ConfigUsed[32];
var() config string BotClasses[32];
var() config string BotSkins[32];
var() config byte BotJumpy[32];
var string AvailableClasses[32], AvailableDescriptions[32], NextBotClass;
var int NumClasses;
var localized string Skills[8];
var string DesiredName;

var int PlayerKills, PlayerDeaths;
var float AdjustedDifficulty;

function PreBeginPlay()
{
	//DON'T Call parent prebeginplay
}

function PostBeginPlay()
{
	local String NextBotClass, NextBotDesc;

	Super.PostBeginPlay();

	NumClasses = 0;
	GetNextIntDesc("Bot", 0, NextBotClass, NextBotDesc);
	while ( (NextBotClass != "") && (NumClasses < 32) )
	{
		AvailableClasses[NumClasses] = NextBotClass;
		AvailableDescriptions[NumClasses] = NextBotDesc;
		NumClasses++;
		GetNextIntDesc("Bot", NumClasses, NextBotClass, NextBotDesc);
		 
	}
}

function AdjustSkill(Bot B, bool bWinner)
{
	local float BotSkill;

	BotSkill = B.Skill;
	if ( !b.bNovice )
		BotSkill += 4;

	if ( bWinner )
	{
		PlayerKills += 1;
		AdjustedDifficulty = FMax(0, AdjustedDifficulty - 2/Min(PlayerKills, 10));
		if ( BotSkill > AdjustedDifficulty )
			B.Skill = AdjustedDifficulty;
		if ( B.Skill < 4 )
		{
			B.bNovice = true;
			if ( B.Skill > 3 )
			{
				B.Skill = 3;
				B.bThreePlus = true;
			}
		}
		else
		{
			B.Skill -= 4;
			B.bNovice = false;
		}
	}
	else
	{
		PlayerDeaths += 1;
		AdjustedDifficulty += FMin(7,2/Min(PlayerDeaths, 10));
		if ( BotSkill < AdjustedDifficulty )
			B.Skill = AdjustedDifficulty;
		if ( B.Skill < 4 )
		{
			B.bNovice = true;
			if ( B.Skill > 3 )
			{
				B.Skill = 3;
				B.bThreePlus = true;
			}
		}
		else
		{
			B.Skill -= 4;
			B.bNovice = false;
		}
	}
	if ( abs(AdjustedDifficulty - Difficulty) >= 1 )
	{
		Difficulty = AdjustedDifficulty;
		SaveConfig();
	}
}

function SetBotClass(String ClassName, int n)
{
	BotClasses[n] = ClassName;
}

function SetBotName( coerce string NewName, int n )
{
	BotNames[n] = NewName;
}

function String GetBotName(int n)
{
	return BotNames[n];
}

function int GetBotTeam(int num)
{
	return BotTeams[Num];
}

function SetBotTeam(int NewTeam, int n)
{
	BotTeams[n] = NewTeam;
}

function SetBotFace(coerce string NewFace, int n)
{
	BotFaces[n] = NewFace;
}

function String GetBotFace(int n)
{
	return BotFaces[n];
}

function CHIndividualize(bot NewBot, int n, int NumBots)
{
	n = Clamp(n,0,31);

	// Set bot's skin
	NewBot.Static.SetMultiSkin(NewBot, BotSkins[n], BotFaces[n], BotTeams[n]);

	// Set bot's name.
	if ( (BotNames[n] == "") || (ConfigUsed[n] == 1) )
		BotNames[n] = "Bot";
		
	Level.Game.ChangeName( NewBot, BotNames[n], false );
	if ( BotNames[n] != NewBot.PlayerReplicationInfo.PlayerName )
		Level.Game.ChangeName( NewBot, ("Bot"$NumBots), false);
		

	ConfigUsed[n] = 1;

	// adjust bot skill
	NewBot.InitializeSkill(Difficulty + BotSkills[n]);

	if ( (FavoriteWeapon[n] != "") && (FavoriteWeapon[n] != "None") )
		NewBot.FavoriteWeapon = class<Weapon>(DynamicLoadObject(FavoriteWeapon[n],class'Class'));
	NewBot.Accuracy = BotAccuracy[n];
	NewBot.CombatStyle = NewBot.Default.CombatStyle + 0.7 * CombatStyle[n];
	NewBot.BaseAggressiveness = 0.5 * (NewBot.Default.Aggressiveness + NewBot.CombatStyle);
	NewBot.BaseAlertness = Alertness[n];
	NewBot.CampingRate = Camping[n];
	NewBot.bJumpy = ( BotJumpy[n] != 0 );
	NewBot.StrafingAbility = StrafingAbility[n];

	if ( VoiceType[n] != "" && VoiceType[n] != "None" )
		NewBot.PlayerReplicationInfo.VoiceType = class<VoicePack>(DynamicLoadObject(VoiceType[n], class'Class'));
	
	if(NewBot.PlayerReplicationInfo.VoiceType == None)
		NewBot.PlayerReplicationInfo.VoiceType = class<VoicePack>(DynamicLoadObject(NewBot.VoiceType, class'Class'));
}

function String GetAvailableClasses(int n)
{
	return AvailableClasses[n];
}

function int ChooseBotInfo()
{
	local int n, start;

	if ( DesiredName != "" )
	{
		for ( n=0; n<32; n++ )
			if ( BotNames[n] ~= DesiredName )
			{
				DesiredName = "";
				return n;
			}
		DesiredName = "";
	}

	if ( bRandomOrder )
		n = Rand(32);
	else 
		n = 0;

	start = n;
	while ( (n < 32) && (ConfigUsed[n] == 1) )
		n++;

	if ( (n == 32) && bRandomOrder )
	{
		n = 0;
		while ( (n < start) && (ConfigUsed[n] == 1) )
			n++;
	}

	if ( n > 31 )
		n = 31;

	return n;
}

function class<bot> CHGetBotClass(int n)
{
	return class<bot>( DynamicLoadObject(GetBotClassName(n), class'Class') );
}

function string GetBotSkin( int num )
{
	return BotSkins[Num];
}

function SetBotSkin( coerce string NewSkin, int n )
{
	BotSkins[n] = NewSkin;
}

function String GetBotClassName(int n)
{
	if ( (n < 0) || (n > 31) )
		return AvailableClasses[Rand(NumClasses)];

	if ( BotClasses[n] == "" )
		BotClasses[n] = AvailableClasses[Rand(NumClasses)];

	return BotClasses[n];
}

function int GetBotIndex( coerce string BotName )
{
	local int i;
	local bool found;

	found = false;
	for (i=0; i<ArrayCount(BotNames)-1; i++)
		if (BotNames[i] == BotName)
		{
			found = true;
			break;
		}

	if (!found)
		i = -1;

	return i;
}

defaultproperties
{
      VoiceType(0)="UTronMedia.TronVoice"
      VoiceType(1)="UTronMedia.FlynnVoice"
      VoiceType(2)="UTronMedia.TronVoice"
      VoiceType(3)="UTronMedia.FlynnVoice"
      VoiceType(4)="UTronMedia.TronVoice"
      VoiceType(5)="UTronMedia.FlynnVoice"
      VoiceType(6)="UTronMedia.TronVoice"
      VoiceType(7)="UTronMedia.FlynnVoice"
      VoiceType(8)="UTronMedia.TronVoice"
      VoiceType(9)="UTronMedia.FlynnVoice"
      VoiceType(10)="UTronMedia.TronVoice"
      VoiceType(11)="UTronMedia.FlynnVoice"
      VoiceType(12)="UTronMedia.TronVoice"
      VoiceType(13)="UTronMedia.FlynnVoice"
      VoiceType(14)="UTronMedia.TronVoice"
      VoiceType(15)="UTronMedia.FlynnVoice"
      VoiceType(16)="UTronMedia.TronVoice"
      VoiceType(17)="UTronMedia.FlynnVoice"
      VoiceType(18)="UTronMedia.TronVoice"
      VoiceType(19)="UTronMedia.FlynnVoice"
      VoiceType(20)="UTronMedia.TronVoice"
      VoiceType(21)="UTronMedia.FlynnVoice"
      VoiceType(22)="UTronMedia.TronVoice"
      VoiceType(23)="UTronMedia.FlynnVoice"
      VoiceType(24)="UTronMedia.TronVoice"
      VoiceType(25)="UTronMedia.FlynnVoice"
      VoiceType(26)="UTronMedia.TronVoice"
      VoiceType(27)="UTronMedia.FlynnVoice"
      VoiceType(28)="UTronMedia.TronVoice"
      VoiceType(29)="UTronMedia.FlynnVoice"
      VoiceType(30)="UTronMedia.TronVoice"
      VoiceType(31)="UTronMedia.FlynnVoice"
      BotFaces(0)="TronSkins.Tron1t_0"
      BotFaces(1)="FlynnSkins.Flyn1t_0"
      BotFaces(2)="TronSkins.Tron1t_0"
      BotFaces(3)="FlynnSkins.Flyn1t_0"
      BotFaces(4)="TronSkins.Tron1t_0"
      BotFaces(5)="FlynnSkins.Flyn1t_0"
      BotFaces(6)="TronSkins.Tron1t_0"
      BotFaces(7)="FlynnSkins.Flyn1t_0"
      BotFaces(8)="TronSkins.Tron1t_0"
      BotFaces(9)="FlynnSkins.Flyn1t_0"
      BotFaces(10)="TronSkins.Tron1t_0"
      BotFaces(11)="FlynnSkins.Flyn1t_0"
      BotFaces(12)="TronSkins.Tron1t_0"
      BotFaces(13)="FlynnSkins.Flyn1t_0"
      BotFaces(14)="TronSkins.Tron1t_0"
      BotFaces(15)="FlynnSkins.Flyn1t_0"
      BotFaces(16)="TronSkins.Tron1t_0"
      BotFaces(17)="FlynnSkins.Flyn1t_0"
      BotFaces(18)="TronSkins.Tron1t_0"
      BotFaces(19)="FlynnSkins.Flyn1t_0"
      BotFaces(20)="TronSkins.Tron1t_0"
      BotFaces(21)="FlynnSkins.Flyn1t_0"
      BotFaces(22)="TronSkins.Tron1t_0"
      BotFaces(23)="FlynnSkins.Flyn1t_0"
      BotFaces(24)="TronSkins.Tron1t_0"
      BotFaces(25)="FlynnSkins.Flyn1t_0"
      BotFaces(26)="TronSkins.Tron1t_0"
      BotFaces(27)="FlynnSkins.Flyn1t_0"
      BotFaces(28)="TronSkins.Tron1t_0"
      BotFaces(29)="FlynnSkins.Flyn1t_0"
      BotFaces(30)="TronSkins.Tron1t_0"
      BotFaces(31)="FlynnSkins.Flyn1t_0"
      bAdjustSkill=False
      bRandomOrder=True
      Difficulty=2
      BotNames(0)="Tron"
      BotNames(1)="Flynn"
      BotNames(2)="Tron"
      BotNames(3)="Flynn"
      BotNames(4)="Tron"
      BotNames(5)="Flynn"
      BotNames(6)="Tron"
      BotNames(7)="Flynn"
      BotNames(8)="Tron"
      BotNames(9)="Flynn"
      BotNames(10)="Tron"
      BotNames(11)="Flynn"
      BotNames(12)="Tron"
      BotNames(13)="Flynn"
      BotNames(14)="Tron"
      BotNames(15)="Flynn"
      BotNames(16)="Tron"
      BotNames(17)="Tron"
      BotNames(18)="Tron"
      BotNames(19)="Tron"
      BotNames(20)="Tron"
      BotNames(21)="Flynn"
      BotNames(22)="Tron"
      BotNames(23)="Flynn"
      BotNames(24)="Tron"
      BotNames(25)="Flynn"
      BotNames(26)="Tron"
      BotNames(27)="Flynn"
      BotNames(28)="Tron"
      BotNames(29)="Flynn"
      BotNames(30)="Tron"
      BotNames(31)="Flynn"
      BotTeams(0)=0
      BotTeams(1)=1
      BotTeams(2)=0
      BotTeams(3)=1
      BotTeams(4)=0
      BotTeams(5)=1
      BotTeams(6)=0
      BotTeams(7)=1
      BotTeams(8)=0
      BotTeams(9)=1
      BotTeams(10)=0
      BotTeams(11)=1
      BotTeams(12)=0
      BotTeams(13)=1
      BotTeams(14)=0
      BotTeams(15)=1
      BotTeams(16)=0
      BotTeams(17)=1
      BotTeams(18)=0
      BotTeams(19)=1
      BotTeams(20)=0
      BotTeams(21)=1
      BotTeams(22)=0
      BotTeams(23)=1
      BotTeams(24)=0
      BotTeams(25)=1
      BotTeams(26)=0
      BotTeams(27)=1
      BotTeams(28)=0
      BotTeams(29)=1
      BotTeams(30)=0
      BotTeams(31)=1
      BotSkills(0)=0.000000
      BotSkills(1)=0.000000
      BotSkills(2)=0.000000
      BotSkills(3)=0.000000
      BotSkills(4)=0.000000
      BotSkills(5)=0.000000
      BotSkills(6)=0.000000
      BotSkills(7)=0.000000
      BotSkills(8)=0.000000
      BotSkills(9)=0.000000
      BotSkills(10)=0.000000
      BotSkills(11)=0.000000
      BotSkills(12)=0.000000
      BotSkills(13)=0.000000
      BotSkills(14)=0.000000
      BotSkills(15)=0.000000
      BotSkills(16)=0.000000
      BotSkills(17)=0.000000
      BotSkills(18)=0.000000
      BotSkills(19)=0.000000
      BotSkills(20)=0.000000
      BotSkills(21)=0.000000
      BotSkills(22)=0.000000
      BotSkills(23)=0.000000
      BotSkills(24)=0.000000
      BotSkills(25)=0.000000
      BotSkills(26)=0.000000
      BotSkills(27)=0.000000
      BotSkills(28)=0.000000
      BotSkills(29)=0.000000
      BotSkills(30)=0.000000
      BotSkills(31)=0.000000
      BotAccuracy(0)=0.600000
      BotAccuracy(1)=0.000000
      BotAccuracy(2)=0.000000
      BotAccuracy(3)=0.000000
      BotAccuracy(4)=0.000000
      BotAccuracy(5)=0.000000
      BotAccuracy(6)=0.000000
      BotAccuracy(7)=0.000000
      BotAccuracy(8)=0.000000
      BotAccuracy(9)=0.000000
      BotAccuracy(10)=0.000000
      BotAccuracy(11)=0.000000
      BotAccuracy(12)=0.000000
      BotAccuracy(13)=0.000000
      BotAccuracy(14)=0.000000
      BotAccuracy(15)=0.000000
      BotAccuracy(16)=0.000000
      BotAccuracy(17)=0.200000
      BotAccuracy(18)=0.900000
      BotAccuracy(19)=0.600000
      BotAccuracy(20)=0.500000
      BotAccuracy(21)=0.000000
      BotAccuracy(22)=0.000000
      BotAccuracy(23)=0.000000
      BotAccuracy(24)=1.000000
      BotAccuracy(25)=0.000000
      BotAccuracy(26)=0.000000
      BotAccuracy(27)=0.500000
      BotAccuracy(28)=0.500000
      BotAccuracy(29)=0.600000
      BotAccuracy(30)=0.000000
      BotAccuracy(31)=0.000000
      CombatStyle(0)=0.000000
      CombatStyle(1)=0.000000
      CombatStyle(2)=0.000000
      CombatStyle(3)=0.000000
      CombatStyle(4)=0.000000
      CombatStyle(5)=0.000000
      CombatStyle(6)=0.000000
      CombatStyle(7)=0.000000
      CombatStyle(8)=0.000000
      CombatStyle(9)=0.000000
      CombatStyle(10)=0.000000
      CombatStyle(11)=0.000000
      CombatStyle(12)=0.000000
      CombatStyle(13)=0.000000
      CombatStyle(14)=0.000000
      CombatStyle(15)=0.000000
      CombatStyle(16)=0.500000
      CombatStyle(17)=0.000000
      CombatStyle(18)=-0.500000
      CombatStyle(19)=-0.500000
      CombatStyle(20)=-1.000000
      CombatStyle(21)=-0.500000
      CombatStyle(22)=0.500000
      CombatStyle(23)=1.000000
      CombatStyle(24)=0.000000
      CombatStyle(25)=0.000000
      CombatStyle(26)=0.500000
      CombatStyle(27)=0.000000
      CombatStyle(28)=0.000000
      CombatStyle(29)=0.000000
      CombatStyle(30)=0.500000
      CombatStyle(31)=0.000000
      Alertness(0)=0.000000
      Alertness(1)=0.000000
      Alertness(2)=0.000000
      Alertness(3)=0.000000
      Alertness(4)=0.000000
      Alertness(5)=0.000000
      Alertness(6)=0.000000
      Alertness(7)=0.000000
      Alertness(8)=0.000000
      Alertness(9)=0.000000
      Alertness(10)=0.000000
      Alertness(11)=0.000000
      Alertness(12)=0.000000
      Alertness(13)=0.000000
      Alertness(14)=0.000000
      Alertness(15)=0.000000
      Alertness(16)=0.000000
      Alertness(17)=0.000000
      Alertness(18)=-0.300000
      Alertness(19)=0.000000
      Alertness(20)=0.300000
      Alertness(21)=0.000000
      Alertness(22)=0.300000
      Alertness(23)=0.000000
      Alertness(24)=0.300000
      Alertness(25)=0.000000
      Alertness(26)=0.000000
      Alertness(27)=0.000000
      Alertness(28)=0.000000
      Alertness(29)=0.400000
      Alertness(30)=0.000000
      Alertness(31)=0.000000
      Camping(0)=0.000000
      Camping(1)=0.000000
      Camping(2)=0.000000
      Camping(3)=0.000000
      Camping(4)=0.000000
      Camping(5)=0.000000
      Camping(6)=0.000000
      Camping(7)=0.000000
      Camping(8)=0.000000
      Camping(9)=0.000000
      Camping(10)=0.000000
      Camping(11)=0.000000
      Camping(12)=0.000000
      Camping(13)=0.000000
      Camping(14)=0.000000
      Camping(15)=0.000000
      Camping(16)=0.000000
      Camping(17)=0.000000
      Camping(18)=1.000000
      Camping(19)=0.000000
      Camping(20)=0.000000
      Camping(21)=0.000000
      Camping(22)=0.000000
      Camping(23)=0.000000
      Camping(24)=0.000000
      Camping(25)=0.000000
      Camping(26)=0.000000
      Camping(27)=0.000000
      Camping(28)=0.500000
      Camping(29)=0.000000
      Camping(30)=0.000000
      Camping(31)=0.000000
      StrafingAbility(0)=0.000000
      StrafingAbility(1)=0.000000
      StrafingAbility(2)=0.000000
      StrafingAbility(3)=0.000000
      StrafingAbility(4)=0.000000
      StrafingAbility(5)=0.000000
      StrafingAbility(6)=0.000000
      StrafingAbility(7)=0.000000
      StrafingAbility(8)=0.000000
      StrafingAbility(9)=0.000000
      StrafingAbility(10)=0.000000
      StrafingAbility(11)=0.000000
      StrafingAbility(12)=0.000000
      StrafingAbility(13)=0.000000
      StrafingAbility(14)=0.000000
      StrafingAbility(15)=0.000000
      StrafingAbility(16)=0.000000
      StrafingAbility(17)=0.500000
      StrafingAbility(18)=0.000000
      StrafingAbility(19)=0.000000
      StrafingAbility(20)=0.500000
      StrafingAbility(21)=1.000000
      StrafingAbility(22)=0.500000
      StrafingAbility(23)=0.500000
      StrafingAbility(24)=0.500000
      StrafingAbility(25)=0.500000
      StrafingAbility(26)=0.500000
      StrafingAbility(27)=0.000000
      StrafingAbility(28)=0.000000
      StrafingAbility(29)=1.000000
      StrafingAbility(30)=0.000000
      StrafingAbility(31)=0.000000
      FavoriteWeapon(0)=""
      FavoriteWeapon(1)=""
      FavoriteWeapon(2)=""
      FavoriteWeapon(3)=""
      FavoriteWeapon(4)=""
      FavoriteWeapon(5)=""
      FavoriteWeapon(6)=""
      FavoriteWeapon(7)=""
      FavoriteWeapon(8)=""
      FavoriteWeapon(9)=""
      FavoriteWeapon(10)=""
      FavoriteWeapon(11)=""
      FavoriteWeapon(12)=""
      FavoriteWeapon(13)=""
      FavoriteWeapon(14)=""
      FavoriteWeapon(15)=""
      FavoriteWeapon(16)=""
      FavoriteWeapon(17)=""
      FavoriteWeapon(18)=""
      FavoriteWeapon(19)=""
      FavoriteWeapon(20)=""
      FavoriteWeapon(21)=""
      FavoriteWeapon(22)=""
      FavoriteWeapon(23)=""
      FavoriteWeapon(24)=""
      FavoriteWeapon(25)=""
      FavoriteWeapon(26)=""
      FavoriteWeapon(27)=""
      FavoriteWeapon(28)=""
      FavoriteWeapon(29)=""
      FavoriteWeapon(30)=""
      FavoriteWeapon(31)=""
      ConfigUsed(0)=0
      ConfigUsed(1)=0
      ConfigUsed(2)=0
      ConfigUsed(3)=0
      ConfigUsed(4)=0
      ConfigUsed(5)=0
      ConfigUsed(6)=0
      ConfigUsed(7)=0
      ConfigUsed(8)=0
      ConfigUsed(9)=0
      ConfigUsed(10)=0
      ConfigUsed(11)=0
      ConfigUsed(12)=0
      ConfigUsed(13)=0
      ConfigUsed(14)=0
      ConfigUsed(15)=0
      ConfigUsed(16)=0
      ConfigUsed(17)=0
      ConfigUsed(18)=0
      ConfigUsed(19)=0
      ConfigUsed(20)=0
      ConfigUsed(21)=0
      ConfigUsed(22)=0
      ConfigUsed(23)=0
      ConfigUsed(24)=0
      ConfigUsed(25)=0
      ConfigUsed(26)=0
      ConfigUsed(27)=0
      ConfigUsed(28)=0
      ConfigUsed(29)=0
      ConfigUsed(30)=0
      ConfigUsed(31)=0
      BotClasses(0)="UTron.TronBot"
      BotClasses(1)="UTron.FlynnBot"
      BotClasses(2)="UTron.TronBot"
      BotClasses(3)="UTron.FlynnBot"
      BotClasses(4)="UTron.TronBot"
      BotClasses(5)="UTron.FlynnBot"
      BotClasses(6)="UTron.TronBot"
      BotClasses(7)="UTron.FlynnBot"
      BotClasses(8)="UTron.TronBot"
      BotClasses(9)="UTron.FlynnBot"
      BotClasses(10)="UTron.TronBot"
      BotClasses(11)="UTron.FlynnBot"
      BotClasses(12)="UTron.TronBot"
      BotClasses(13)="UTron.FlynnBot"
      BotClasses(14)="UTron.TronBot"
      BotClasses(15)="UTron.FlynnBot"
      BotClasses(16)="UTron.TronBot"
      BotClasses(17)="UTron.FlynnBot"
      BotClasses(18)="UTron.TronBot"
      BotClasses(19)="UTron.FlynnBot"
      BotClasses(20)="UTron.TronBot"
      BotClasses(21)="UTron.FlynnBot"
      BotClasses(22)="UTron.TronBot"
      BotClasses(23)="UTron.FlynnBot"
      BotClasses(24)="UTron.TronBot"
      BotClasses(25)="UTron.FlynnBot"
      BotClasses(26)="UTron.TronBot"
      BotClasses(27)="UTron.FlynnBot"
      BotClasses(28)="UTron.TronBot"
      BotClasses(29)="UTron.FlynnBot"
      BotClasses(30)="UTron.TronBot"
      BotClasses(31)="UTron.FlynnBot"
      BotSkins(0)="TronSkins.tron"
      BotSkins(1)="FlynnSkins.flyn"
      BotSkins(2)="TronSkins.tron"
      BotSkins(3)="FlynnSkins.flyn"
      BotSkins(4)="TronSkins.tron"
      BotSkins(5)="FlynnSkins.flyn"
      BotSkins(6)="GuardSkins.tron"
      BotSkins(7)="FlynnSkins.flyn"
      BotSkins(8)="TronSkins.tron"
      BotSkins(9)="FlynnSkins.flyn"
      BotSkins(10)="GuardSkins.tron"
      BotSkins(11)="FlynnSkins.flyn"
      BotSkins(12)="TronSkins.tron"
      BotSkins(13)="FlynnSkins.flyn"
      BotSkins(14)="GuardSkins.tron"
      BotSkins(15)="FlynnSkins.flyn"
      BotSkins(16)="TronSkins.tron"
      BotSkins(17)="FlynnSkins.flyn"
      BotSkins(18)="GuardSkins.tron"
      BotSkins(19)="FlynnSkins.flyn"
      BotSkins(20)="TronSkins.tron"
      BotSkins(21)="FlynnSkins.flyn"
      BotSkins(22)="GuardSkins.tron"
      BotSkins(23)="FlynnSkins.flyn"
      BotSkins(24)="TronSkins.tron"
      BotSkins(25)="FlynnSkins.flyn"
      BotSkins(26)="GuardSkins.tron"
      BotSkins(27)="FlynnSkins.flyn"
      BotSkins(28)="TronSkins.tron"
      BotSkins(29)="FlynnSkins.flyn"
      BotSkins(30)="GuardSkins.tron"
      BotSkins(31)="FlynnSkins.flyn"
      BotJumpy(0)=0
      BotJumpy(1)=0
      BotJumpy(2)=0
      BotJumpy(3)=0
      BotJumpy(4)=0
      BotJumpy(5)=0
      BotJumpy(6)=0
      BotJumpy(7)=0
      BotJumpy(8)=0
      BotJumpy(9)=0
      BotJumpy(10)=0
      BotJumpy(11)=0
      BotJumpy(12)=0
      BotJumpy(13)=0
      BotJumpy(14)=0
      BotJumpy(15)=0
      BotJumpy(16)=0
      BotJumpy(17)=0
      BotJumpy(18)=0
      BotJumpy(19)=0
      BotJumpy(20)=0
      BotJumpy(21)=0
      BotJumpy(22)=0
      BotJumpy(23)=0
      BotJumpy(24)=0
      BotJumpy(25)=0
      BotJumpy(26)=0
      BotJumpy(27)=0
      BotJumpy(28)=0
      BotJumpy(29)=0
      BotJumpy(30)=0
      BotJumpy(31)=0
      AvailableClasses(0)=""
      AvailableClasses(1)=""
      AvailableClasses(2)=""
      AvailableClasses(3)=""
      AvailableClasses(4)=""
      AvailableClasses(5)=""
      AvailableClasses(6)=""
      AvailableClasses(7)=""
      AvailableClasses(8)=""
      AvailableClasses(9)=""
      AvailableClasses(10)=""
      AvailableClasses(11)=""
      AvailableClasses(12)=""
      AvailableClasses(13)=""
      AvailableClasses(14)=""
      AvailableClasses(15)=""
      AvailableClasses(16)=""
      AvailableClasses(17)=""
      AvailableClasses(18)=""
      AvailableClasses(19)=""
      AvailableClasses(20)=""
      AvailableClasses(21)=""
      AvailableClasses(22)=""
      AvailableClasses(23)=""
      AvailableClasses(24)=""
      AvailableClasses(25)=""
      AvailableClasses(26)=""
      AvailableClasses(27)=""
      AvailableClasses(28)=""
      AvailableClasses(29)=""
      AvailableClasses(30)=""
      AvailableClasses(31)=""
      AvailableDescriptions(0)=""
      AvailableDescriptions(1)=""
      AvailableDescriptions(2)=""
      AvailableDescriptions(3)=""
      AvailableDescriptions(4)=""
      AvailableDescriptions(5)=""
      AvailableDescriptions(6)=""
      AvailableDescriptions(7)=""
      AvailableDescriptions(8)=""
      AvailableDescriptions(9)=""
      AvailableDescriptions(10)=""
      AvailableDescriptions(11)=""
      AvailableDescriptions(12)=""
      AvailableDescriptions(13)=""
      AvailableDescriptions(14)=""
      AvailableDescriptions(15)=""
      AvailableDescriptions(16)=""
      AvailableDescriptions(17)=""
      AvailableDescriptions(18)=""
      AvailableDescriptions(19)=""
      AvailableDescriptions(20)=""
      AvailableDescriptions(21)=""
      AvailableDescriptions(22)=""
      AvailableDescriptions(23)=""
      AvailableDescriptions(24)=""
      AvailableDescriptions(25)=""
      AvailableDescriptions(26)=""
      AvailableDescriptions(27)=""
      AvailableDescriptions(28)=""
      AvailableDescriptions(29)=""
      AvailableDescriptions(30)=""
      AvailableDescriptions(31)=""
      NextBotClass=""
      NumClasses=0
      Skills(0)="Newbie"
      Skills(1)="Alpha"
      Skills(2)="Beta"
      Skills(3)="Licensed"
      Skills(4)="Warez"
      Skills(5)="Hacker"
      Skills(6)="Guru"
      Skills(7)="Userlike"
      DesiredName=""
      PlayerKills=0
      PlayerDeaths=0
      AdjustedDifficulty=0.000000
      VoiceType(0)="UTronMedia.TronVoice"
      VoiceType(1)="UTronMedia.FlynnVoice"
      VoiceType(2)="UTronMedia.TronVoice"
      VoiceType(3)="UTronMedia.FlynnVoice"
      VoiceType(4)="UTronMedia.TronVoice"
      VoiceType(5)="UTronMedia.FlynnVoice"
      VoiceType(6)="UTronMedia.TronVoice"
      VoiceType(7)="UTronMedia.FlynnVoice"
      VoiceType(8)="UTronMedia.TronVoice"
      VoiceType(9)="UTronMedia.FlynnVoice"
      VoiceType(10)="UTronMedia.TronVoice"
      VoiceType(11)="UTronMedia.FlynnVoice"
      VoiceType(12)="UTronMedia.TronVoice"
      VoiceType(13)="UTronMedia.FlynnVoice"
      VoiceType(14)="UTronMedia.TronVoice"
      VoiceType(15)="UTronMedia.FlynnVoice"
      VoiceType(16)="UTronMedia.TronVoice"
      VoiceType(17)="UTronMedia.FlynnVoice"
      VoiceType(18)="UTronMedia.TronVoice"
      VoiceType(19)="UTronMedia.FlynnVoice"
      VoiceType(20)="UTronMedia.TronVoice"
      VoiceType(21)="UTronMedia.FlynnVoice"
      VoiceType(22)="UTronMedia.TronVoice"
      VoiceType(23)="UTronMedia.FlynnVoice"
      VoiceType(24)="UTronMedia.TronVoice"
      VoiceType(25)="UTronMedia.FlynnVoice"
      VoiceType(26)="UTronMedia.TronVoice"
      VoiceType(27)="UTronMedia.FlynnVoice"
      VoiceType(28)="UTronMedia.TronVoice"
      VoiceType(29)="UTronMedia.FlynnVoice"
      VoiceType(30)="UTronMedia.TronVoice"
      VoiceType(31)="UTronMedia.FlynnVoice"
      BotFaces(0)="TronSkins.Tron1t_0"
      BotFaces(1)="FlynnSkins.Flyn1t_0"
      BotFaces(2)="TronSkins.Tron1t_0"
      BotFaces(3)="FlynnSkins.Flyn1t_0"
      BotFaces(4)="TronSkins.Tron1t_0"
      BotFaces(5)="FlynnSkins.Flyn1t_0"
      BotFaces(6)="TronSkins.Tron1t_0"
      BotFaces(7)="FlynnSkins.Flyn1t_0"
      BotFaces(8)="TronSkins.Tron1t_0"
      BotFaces(9)="FlynnSkins.Flyn1t_0"
      BotFaces(10)="TronSkins.Tron1t_0"
      BotFaces(11)="FlynnSkins.Flyn1t_0"
      BotFaces(12)="TronSkins.Tron1t_0"
      BotFaces(13)="FlynnSkins.Flyn1t_0"
      BotFaces(14)="TronSkins.Tron1t_0"
      BotFaces(15)="FlynnSkins.Flyn1t_0"
      BotFaces(16)="TronSkins.Tron1t_0"
      BotFaces(17)="FlynnSkins.Flyn1t_0"
      BotFaces(18)="TronSkins.Tron1t_0"
      BotFaces(19)="FlynnSkins.Flyn1t_0"
      BotFaces(20)="TronSkins.Tron1t_0"
      BotFaces(21)="FlynnSkins.Flyn1t_0"
      BotFaces(22)="TronSkins.Tron1t_0"
      BotFaces(23)="FlynnSkins.Flyn1t_0"
      BotFaces(24)="TronSkins.Tron1t_0"
      BotFaces(25)="FlynnSkins.Flyn1t_0"
      BotFaces(26)="TronSkins.Tron1t_0"
      BotFaces(27)="FlynnSkins.Flyn1t_0"
      BotFaces(28)="TronSkins.Tron1t_0"
      BotFaces(29)="FlynnSkins.Flyn1t_0"
      BotFaces(30)="TronSkins.Tron1t_0"
      BotFaces(31)="FlynnSkins.Flyn1t_0"
      Difficulty=2
      BotNames(0)="Tron"
      BotNames(1)="Flynn"
      BotNames(2)="Tron"
      BotNames(3)="Flynn"
      BotNames(4)="Tron"
      BotNames(5)="Flynn"
      BotNames(6)="Tron"
      BotNames(7)="Flynn"
      BotNames(8)="Tron"
      BotNames(9)="Flynn"
      BotNames(10)="Tron"
      BotNames(11)="Flynn"
      BotNames(12)="Tron"
      BotNames(13)="Flynn"
      BotNames(14)="Tron"
      BotNames(15)="Flynn"
      BotNames(16)="Tron"
      BotNames(17)="Tron"
      BotNames(18)="Tron"
      BotNames(19)="Tron"
      BotNames(20)="Tron"
      BotNames(21)="Flynn"
      BotNames(22)="Tron"
      BotNames(23)="Flynn"
      BotNames(24)="Tron"
      BotNames(25)="Flynn"
      BotNames(26)="Tron"
      BotNames(27)="Flynn"
      BotNames(28)="Tron"
      BotNames(29)="Flynn"
      BotNames(30)="Tron"
      BotNames(31)="Flynn"
      BotTeams(0)=0
      BotTeams(1)=1
      BotTeams(2)=0
      BotTeams(4)=0
      BotTeams(5)=1
      BotTeams(6)=0
      BotTeams(7)=1
      BotTeams(8)=0
      BotTeams(9)=1
      BotTeams(10)=0
      BotTeams(12)=0
      BotTeams(13)=1
      BotTeams(14)=0
      BotTeams(15)=1
      BotTeams(16)=0
      BotTeams(17)=1
      BotTeams(18)=0
      BotTeams(20)=0
      BotTeams(21)=1
      BotTeams(22)=0
      BotTeams(23)=1
      BotTeams(24)=0
      BotTeams(25)=1
      BotTeams(26)=0
      BotTeams(28)=0
      BotTeams(29)=1
      BotTeams(30)=0
      BotTeams(31)=1
      BotAccuracy(0)=0.600000
      FavoriteWeapon(16)=""
      FavoriteWeapon(17)=""
      FavoriteWeapon(18)=""
      FavoriteWeapon(19)=""
      FavoriteWeapon(22)=""
      FavoriteWeapon(25)=""
      FavoriteWeapon(27)=""
      FavoriteWeapon(28)=""
      BotClasses(0)="UTron.TronBot"
      BotClasses(1)="UTron.FlynnBot"
      BotClasses(2)="UTron.TronBot"
      BotClasses(3)="UTron.FlynnBot"
      BotClasses(4)="UTron.TronBot"
      BotClasses(5)="UTron.FlynnBot"
      BotClasses(6)="UTron.TronBot"
      BotClasses(7)="UTron.FlynnBot"
      BotClasses(8)="UTron.TronBot"
      BotClasses(9)="UTron.FlynnBot"
      BotClasses(10)="UTron.TronBot"
      BotClasses(11)="UTron.FlynnBot"
      BotClasses(12)="UTron.TronBot"
      BotClasses(13)="UTron.FlynnBot"
      BotClasses(14)="UTron.TronBot"
      BotClasses(15)="UTron.FlynnBot"
      BotClasses(16)="UTron.TronBot"
      BotClasses(17)="UTron.FlynnBot"
      BotClasses(18)="UTron.TronBot"
      BotClasses(19)="UTron.FlynnBot"
      BotClasses(20)="UTron.TronBot"
      BotClasses(21)="UTron.FlynnBot"
      BotClasses(22)="UTron.TronBot"
      BotClasses(23)="UTron.FlynnBot"
      BotClasses(24)="UTron.TronBot"
      BotClasses(25)="UTron.FlynnBot"
      BotClasses(26)="UTron.TronBot"
      BotClasses(27)="UTron.FlynnBot"
      BotClasses(28)="UTron.TronBot"
      BotClasses(29)="UTron.FlynnBot"
      BotClasses(30)="UTron.TronBot"
      BotClasses(31)="UTron.FlynnBot"
      BotSkins(0)="TronSkins.tron"
      BotSkins(1)="FlynnSkins.flyn"
      BotSkins(2)="TronSkins.tron"
      BotSkins(3)="FlynnSkins.flyn"
      BotSkins(4)="TronSkins.tron"
      BotSkins(5)="FlynnSkins.flyn"
      BotSkins(6)="GuardSkins.tron"
      BotSkins(7)="FlynnSkins.flyn"
      BotSkins(8)="TronSkins.tron"
      BotSkins(9)="FlynnSkins.flyn"
      BotSkins(10)="GuardSkins.tron"
      BotSkins(11)="FlynnSkins.flyn"
      BotSkins(12)="TronSkins.tron"
      BotSkins(13)="FlynnSkins.flyn"
      BotSkins(14)="GuardSkins.tron"
      BotSkins(15)="FlynnSkins.flyn"
      BotSkins(16)="TronSkins.tron"
      BotSkins(17)="FlynnSkins.flyn"
      BotSkins(18)="GuardSkins.tron"
      BotSkins(19)="FlynnSkins.flyn"
      BotSkins(20)="TronSkins.tron"
      BotSkins(21)="FlynnSkins.flyn"
      BotSkins(22)="GuardSkins.tron"
      BotSkins(23)="FlynnSkins.flyn"
      BotSkins(24)="TronSkins.tron"
      BotSkins(25)="FlynnSkins.flyn"
      BotSkins(26)="GuardSkins.tron"
      BotSkins(27)="FlynnSkins.flyn"
      BotSkins(28)="TronSkins.tron"
      BotSkins(29)="FlynnSkins.flyn"
      BotSkins(30)="GuardSkins.tron"
      BotSkins(31)="FlynnSkins.flyn"
      BotJumpy(30)=0
      BotJumpy(31)=0
}
