//Hack to force UTron only games in the category.
//Hack  was hacked from Tac Ops... thanks guys...
//I learn something new everyday  www.tactical-ops.com


class UTronStartGameCW expands UMenuStartMatchClientWindow;

var UWindowCheckbox ChangeLevelsCheck;
var localized string ChangeLevelsText;
var localized string ChangeLevelsHelp;

// Category
var UWindowComboControl CategoryCombo;
var localized string CategoryText;
var localized string CategoryHelp;
var localized string GeneralText;
var config string LastCategory;

function Created()
{
	local int i, j, Selection, BestCategory, CategoryCount, Pos;
	local class<GameInfo> TempClass;
	local string TempGame, NextGame, Package;
	local string TempGames[256];
	local string NextEntry, NextCategory;
	local string Categories[256];
	local bool bFoundSavedGameClass, bAlreadyHave;

	local int ControlWidth, ControlLeft, ControlRight;
	local int CenterWidth, CenterPos;

	Super(UMenuDialogClientWindow).Created();

	DesiredWidth = 270;
	DesiredHeight = 100;

	ControlWidth = WinWidth/2.5;
	ControlLeft = (WinWidth/2 - ControlWidth)/2;
	ControlRight = WinWidth/2 + ControlLeft;

	CenterWidth = (WinWidth/4)*3;
	CenterPos = (WinWidth - CenterWidth)/2;

	BotmatchParent = UMenuBotmatchClientWindow(GetParent(class'UMenuBotmatchClientWindow'));
	if (BotmatchParent == None)
		Log("Error: UMenuStartMatchClientWindow without UMenuBotmatchClientWindow parent.");

	// Category
	CategoryCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', CenterPos, 20, CenterWidth, 1));
	CategoryCombo.SetButtons(True);
	CategoryCombo.SetText(CategoryText);
	CategoryCombo.SetHelpText(CategoryHelp);
	CategoryCombo.SetFont(F_Normal);
	CategoryCombo.SetEditable(False);
	CategoryCombo.AddItem(GeneralText);

	for(i=0; i<256; i++)
	{
		if (Len(Categories[i]) > 0)
		{
			CategoryCombo.AddItem(Categories[i]);
			CategoryCount++;
			if (Categories[i] ~= LastCategory)
				BestCategory = CategoryCount;
		}
	}
	CategoryCombo.SetSelectedIndex(BestCategory);

	// Game Type
	GameCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', CenterPos, 45, CenterWidth, 1));
	GameCombo.SetButtons(True);
	GameCombo.SetText(GameText);
	GameCombo.SetHelpText(GameHelp);
	GameCombo.SetFont(F_Normal);
	GameCombo.SetEditable(False);

	// Compile a list of all gametypes.
	i=0;
	TempClass = class'TournamentGameInfo';
	GetPlayerOwner().GetNextIntDesc("TournamentGameInfo", 0, NextGame, NextCategory);
	while (NextGame != "")
	{
		Pos = InStr(NextGame, ".");
		Package = Left(NextGame, Pos);
		

		//if ( (Package ~= "UTronTeamGamePlus" || Package ~= "UTron") )
		if ( (Package ~= "UTronDeathMatchePlus" || Package ~= "UTron") )
			TempGames[i] = NextGame;
		else
			TempGames[i] = "";

		i++;
		if(i == 256)
		{
			Log("More than 256 gameinfos listed in int files");
			break;
		}
	
		GetPlayerOwner().GetNextIntDesc("TournamentGameInfo", i, NextGame, NextCategory);
	}

	// Fill the control.
	for (i=0; i<256; i++)
	{
		if (TempGames[i] != "")
		{
			Games[MaxGames] = TempGames[i];
			if ( !bFoundSavedGameClass && (Games[MaxGames] ~= BotmatchParent.GameType) )
			{
				bFoundSavedGameClass = true;
				Selection = MaxGames;
			}
			TempClass = Class<GameInfo>(DynamicLoadObject(Games[MaxGames], class'Class'));
			GameCombo.AddItem(TempClass.Default.GameName);
			MaxGames++;
		}
	}

	GameCombo.SetSelectedIndex(Selection);	
	BotmatchParent.GameType = Games[Selection];
	BotmatchParent.GameClass = Class<GameInfo>(DynamicLoadObject(BotmatchParent.GameType, class'Class'));

	// Map
	MapCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', CenterPos, 70, CenterWidth, 1));
	MapCombo.SetButtons(True);
	MapCombo.SetText(MapText);
	MapCombo.SetHelpText(MapHelp);
	MapCombo.SetFont(F_Normal);
	MapCombo.SetEditable(False);

	IterateMaps(BotmatchParent.Map);

	// Map List Button
	MapListButton = UWindowSmallButton(CreateControl(class'UWindowSmallButton', CenterPos, 95, 48, 16));
	MapListButton.SetText(MapListText);
	MapListButton.SetFont(F_Normal);
	MapListButton.SetHelpText(MapListHelp);

	// Mutator Button
	MutatorButton = UWindowSmallButton(CreateControl(class'UWindowSmallButton', CenterPos, 120, 48, 16));
	MutatorButton.SetText(MutatorText);
	MutatorButton.SetFont(F_Normal);
	MutatorButton.SetHelpText(MutatorHelp);

	ControlWidth = WinWidth/2.5;
	ControlLeft = (WinWidth/2 - ControlWidth)/2;
	ControlRight = WinWidth/2 + ControlLeft;

	CenterWidth = (WinWidth/4)*3;
	CenterPos = (WinWidth - CenterWidth)/2;

	ChangeLevelsCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', CenterPos, 145, ControlWidth, 1));
	ChangeLevelsCheck.SetText(ChangeLevelsText);
	ChangeLevelsCheck.SetHelpText(ChangeLevelsHelp);
	ChangeLevelsCheck.SetFont(F_Normal);
	ChangeLevelsCheck.Align = TA_Right;

	SetChangeLevels();

	Initialized = true;
}

function BeforePaint(Canvas C, float X, float Y)
{
	local int ControlWidth, ControlLeft, ControlRight;
	local int CenterWidth, CenterPos;

	Super.BeforePaint(C, X, Y);

	ControlWidth = WinWidth/2.5;
	ControlLeft = (WinWidth/2 - ControlWidth)/2;
	ControlRight = WinWidth/2 + ControlLeft;

	CenterWidth = (WinWidth/4)*3;
	CenterPos = (WinWidth - CenterWidth)/2;

	CategoryCombo.SetSize(CenterWidth, 1);
	CategoryCombo.WinLeft = CenterPos;
	CategoryCombo.EditBoxWidth = 150;

	ChangeLevelsCheck.SetSize(ControlWidth, 1);		
	ChangeLevelsCheck.WinLeft = (WinWidth - ChangeLevelsCheck.WinWidth) / 2;
}

function CategoryChanged()
{
	local string CurCategory;
	local int i, Selection, Pos;
	local string NextGame, NextCategory, Package;
	local string TempGames[256];
	local class<GameInfo> TempClass;
	local bool bFoundSavedGameClass;

	if (!Initialized)
		return;

	Initialized = false;

	CurCategory = CategoryCombo.GetValue();
	LastCategory = CurCategory;
	GameCombo.Clear();

	for (i=0; i<256; i++)
		Games[i] = "";
	i=0;

	// Compile a list of all gametypes.
	TempClass = class'TournamentGameInfo';
	GetPlayerOwner().GetNextIntDesc("TournamentGameInfo", 0, NextGame, NextCategory);
	while (NextGame != "")
	{
		if ((CurCategory ~= GeneralText) && (NextCategory == ""))
			TempGames[i] = NextGame;
		else if (NextCategory ~= CurCategory)
			TempGames[i] = NextGame;

		Pos = InStr(NextGame, ".");
		Package = Left(NextGame, Pos);
		if (!(Package == "DeathMatchPlus" || Package == "UTron"))
			TempGames[i] = "";

		i++;
		if(i == 256)
		{
			Log("More than 256 gameinfos listed in int files");
			break;
		}
		GetPlayerOwner().GetNextIntDesc("TournamentGameInfo", i, NextGame, NextCategory);
	}

	// Fill the control.
	for (i=0; i<256; i++)
	{
		if (TempGames[i] != "")
		{
			Games[MaxGames] = TempGames[i];
			if ( !bFoundSavedGameClass && (Games[MaxGames] ~= BotmatchParent.GameType) )
			{
				bFoundSavedGameClass = true;
				Selection = MaxGames;
			}
			TempClass = Class<GameInfo>(DynamicLoadObject(Games[MaxGames], class'Class'));
			GameCombo.AddItem(TempClass.Default.GameName);
			MaxGames++;
		}
	}

	GameCombo.SetSelectedIndex(0);

	Initialized = true;

	GameChanged();

	SaveConfig();
}

function GameChanged()
{
	if (!Initialized)
		return;

	Super.GameChanged();
	SetChangeLevels();
}

function SetChangeLevels()
{
	local class<DeathMatchPlus> DMP;

	DMP = class<DeathMatchPlus>(BotmatchParent.GameClass);
	if(DMP == None)
	{
		ChangeLevelsCheck.HideWindow();
	}
	else
	{
		ChangeLevelsCheck.ShowWindow();
		ChangeLevelsCheck.bChecked = DMP.default.bChangeLevels;
	}
}

function Notify(UWindowDialogControl C, byte E)
{
	Super.Notify(C, E);

	switch(E)
	{
	case DE_Change:
		switch(C)
		{
		case ChangeLevelsCheck:
			ChangeLevelsChanged();
			break;
		}
		break;
	}
}

function ChangeLevelsChanged()
{
	local class<DeathMatchPlus> DMP;

	DMP = class<DeathMatchPlus>(BotmatchParent.GameClass);
	if(DMP != None)
	{
		DMP.default.bChangeLevels = ChangeLevelsCheck.bChecked;
		DMP.static.StaticSaveConfig();
	}
}

function AddMapsByPrefix(string Prefix)
{
	local string FirstMap, NextMap, DisplayName;
	local int Count;

	if (Prefix == "")
		return;

	FirstMap = GetPlayerOwner().GetMapName(Prefix, "", 0);
	if (FirstMap == "")
		return;

	NextMap = FirstMap;
	Count = 0;
	while (Count < 256)
	{
		Count++;
		if (Right(NextMap, 4) ~= ".unr")
			DisplayName = Left(NextMap, Len(NextMap) - 4);
		else
			DisplayName = NextMap;

		if (!(DisplayName ~= (Prefix$"-tutorial")))
		{
			if (MapCombo.FindItemIndex2(NextMap, True) == -1)
				MapCombo.AddItem(DisplayName, NextMap);
		}

		NextMap = GetPlayerOwner().GetMapName(Prefix, NextMap, 1);
		if (NextMap == "" || (NextMap ~= FirstMap))
			break;
	}
}

function AddExactMap(string ExactStem)
{
	local string Found, DisplayName;

	if (ExactStem == "")
		return;
	Found = GetPlayerOwner().GetMapName(ExactStem, "", 0);
	if (Found == "")
		return;
	if ((Found ~= (ExactStem $ ".unr")) || (Found ~= ExactStem))
	{
		if (Right(Found, 4) ~= ".unr")
			DisplayName = Left(Found, Len(Found) - 4);
		else
			DisplayName = Found;
		if (MapCombo.FindItemIndex2(Found, True) == -1)
			MapCombo.AddItem(DisplayName, Found);
	}
}

function IterateMaps(string DefaultMap)
{
	local string GName;

	MapCombo.Clear();

	if (BotmatchParent.GameClass != None)
		GName = BotmatchParent.GameClass.Default.GameName;

	if (GName ~= "UTron Arcade Classic" || (BotmatchParent.GameClass != None && ClassIsChildOf(BotmatchParent.GameClass, class'UTron.UTronArcadeClassic')))
	{
		// UTron Arcade Classic: 1 I/O Tower 4-portal hub + 4 classic arcade game maps (Tanks, Light Cycles, Spiders/Gridbugs, MCP Barrier)
		AddExactMap("UTron-IO-Center2-Beta1");
		AddExactMap("UTron-Tank-IOTower-42");
		AddExactMap("UTron-LC-LightCycleGrid");
		AddExactMap("DOT-gridbug");
		AddExactMap("UTron-AST-UTron-Beta-CommandCenter");
		AddMapsByPrefix("UTA-");
	}
	else if (GName ~= "Discs of UTron Arcade" || (BotmatchParent.GameClass != None && ClassIsChildOf(BotmatchParent.GameClass, class'UTron.UTronDOT')))
	{
		// Discs of UTron Arcade: 1 canonical Discs of Tron arena
		AddExactMap("DOT-$TipTRONicIV");
	}
	else if (GName ~= "Deadly Disc Arena" || (BotmatchParent.GameClass != None && ClassIsChildOf(BotmatchParent.GameClass, class'UTron.UTronDDA')))
	{
		// Deadly Disc Arena: open/unlimited community & mapper arena roster
		AddMapsByPrefix("DDA-");
		AddMapsByPrefix("UTron-DDA-");
		AddMapsByPrefix("DM-UTron");
		AddMapsByPrefix("DM-Tron");
		AddMapsByPrefix("DM-BattleArena");
		AddMapsByPrefix("UTron-DiskArena");
		AddMapsByPrefix("UTron1-");
		AddMapsByPrefix("UTron5-");
		AddMapsByPrefix("JL-");
		AddMapsByPrefix("UTron-JL-");
	}
	else if (GName ~= "UTron Redigitized" || (BotmatchParent.GameClass != None && ClassIsChildOf(BotmatchParent.GameClass, class'UTron.UTronRedigitized')))
	{
		// UTron Redigitized: separate Single-Player / Co-Op RPG Storyline & Sector Hubs
		AddMapsByPrefix("RED-");
		AddMapsByPrefix("HUB-");
		AddMapsByPrefix("DC-");
		AddMapsByPrefix("UTron-DC-");
		AddMapsByPrefix("UTron-BootSector-");
		AddMapsByPrefix("DM-UTron-Citytest");
		AddMapsByPrefix("DM-UTron-MesaSimulation-");
		AddMapsByPrefix("DM-UTron-FirstEncounter");
	}
	else if (GName ~= "UTron Match" || (BotmatchParent.GameClass != None && BotmatchParent.GameClass == class'UTron.Tronmatch'))
	{
		// Legacy UTron Match general arena roster
		AddMapsByPrefix("UTM-");
		AddMapsByPrefix("DDA-");
		AddMapsByPrefix("UTron-DDA-");
		AddMapsByPrefix("DM-UTron");
		AddMapsByPrefix("DM-Tron");
		AddMapsByPrefix("DOM-UTron");
		AddMapsByPrefix("Dom-Tron");
		AddMapsByPrefix("UTron-DiskArena");
		AddMapsByPrefix("UTron1-");
		AddMapsByPrefix("UTron5-");
	}
	else
	{
		if (BotmatchParent.GameClass != None && BotmatchParent.GameClass.Default.MapPrefix != "")
			AddMapsByPrefix(BotmatchParent.GameClass.Default.MapPrefix);
		else
			AddMapsByPrefix("DM");
	}

	MapCombo.Sort();

	MapCombo.SetSelectedIndex(Max(MapCombo.FindItemIndex2(DefaultMap, True), 0));	
}

defaultproperties
{
      ChangeLevelsCheck=None
      ChangeLevelsText="Auto Change Levels"
      ChangeLevelsHelp="If this setting is checked, the server will change levels according to the map list for this game type."
      CategoryCombo=None
      CategoryText="Category:"
      CategoryHelp="Select a category of gametype!"
      GeneralText="UTron Game Domain"
      LastCategory=""
}
