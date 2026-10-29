class UTronMenuBar extends UWindowMenuBar;
		

#exec TEXTURE IMPORT NAME=MenuBar FILE=Textures\MenuBar.PCX FLAGS=2		
		
// Removed Stats, and Mods
var UWindowPulldownMenu Game, Multiplayer, Options, Tool, Help;
//var UTronModMenu Mods;
//var UTronOptionsMenu Options;
var UWindowMenuBarItem GameItem, MultiplayerItem, OptionsItem, ToolItem, HelpItem; //, ModItem;
var UWindowMenuBarItem OldHelpItem;
var UMenuHelpWindow HelpWindow;
var config bool			ShowHelp;
var UWindowMenuBarItem OldSelected;
var string VersionText, UTronVersionText;
var bool bShowMenu;

var localized string GameName;
var localized string GameHelp;
var localized string MultiplayerName;
var localized string MultiplayerHelp;
var localized string OptionsName;
var localized string OptionsHelp;
//var localized string StatsName;
//var localized string StatsHelp;
var localized string ToolName;
var localized string ToolHelp;

var localized string HelpName;
var localized string HelpHelp;
var localized string VersionName;
//var localized string ModName;
//var localized string ModHelp;
//var UMenuModMenuList ModItems;
var config string GameUMenuDefault;
var config string MultiplayerUMenuDefault;
var config string OptionsUMenuDefault;


var	config	int	Build;
//var config string ModMenuClass;

function Created()
{
	local Class<UWindowPulldownMenu> GameUMenuType;
	local Class<UWindowPulldownMenu> MultiplayerUMenuType;
	local Class<UWindowPulldownMenu> OptionsUMenuType;
	
	local string GameUMenuName;
	local string MultiplayerUMenuName;
	local string OptionsUMenuName;
	
	local canvas c;
	
	Super.Created();
	Super(UWindowMenuBar).Created();

	bAlwaysOnTop = true;
//======================================	
//UGLY HACK FROM Strike Force Menu Code...  
//But at least I learned something  new >>> www.StikeForceCenter.com
// Hardcoded, always load these menus!!!
     GameItem = AddItem(GameName);
     Game = GameItem.CreateMenu(class'UTronGameMenu');
     
     //UTron Multiplayer Menu
     MultiplayerItem = AddItem(MultiplayerName);
     Multiplayer = MultiplayerItem.CreateMenu(class'UTronMultiplayerMenu');

	//UTron Options Menu
	OptionsItem = AddItem(OptionsName);
        Options = OptionsItem.CreateMenu(class'UTronOptionsMenu');
/*
	OptionsItem = AddItem(OptionsName);
	if(GetLevel().Game != None)
		OptionsUMenuName = GetLevel().Game.Default.GameOptionsMenuType;
	else
		OptionsUMenuName = OptionsUMenuDefault;
	OptionsUMenuType = Class<UWindowPulldownMenu>(DynamicLoadObject(OptionsUMenuName, class'Class'));
	Options = UTronOptionMenu(OptionsItem.CreateMenu(OptionsUMenuType));
	
	
*/
//======================================


	
	//UTron Tools Menu");
	ToolItem = AddItem(ToolName);
	Tool = ToolItem.CreateMenu(class'UTronToolsMenu');
	
/*	//UTron Mods Menu");
	if ( LoadMods() )
	{
		ModItem = AddItem(ModName);
		Mods = UTronModMenu(ModItem.CreateMenu(class<UMenuModMenu>(DynamicLoadObject("UTronMenu.UTronModMenu", class'class'))));
		Mods.SetupMods(ModItems);
	}
*/	
	//UTron Help Menu");
	HelpItem = AddItem(HelpName);
	Help = HelpItem.CreateMenu(class'UTronHelpMenu');

	UTronHelpMenu(Help).Context.bChecked = ShowHelp;
	if (ShowHelp)
	{
		if(UTronRootWindow(Root) != None)
			if(UTronRootWindow(Root).StatusBar != None)
				UTronRootWindow(Root).StatusBar.ShowWindow();
	}

	bShowMenu = True;
	Spacing = 24;
	C.Font = Root.Fonts[F_Normal];
	C.DrawColor.R = 255;
	C.DrawColor.G = 255;
	C.DrawColor.B = 255;
	
}

function SetHelp(string NewHelpText)
{
	
	if(UTronRootWindow(Root) != None)
		if(UTronRootWindow(Root).StatusBar != None)
			UTronRootWindow(Root).StatusBar.SetHelp(NewHelpText);
	
	
}


function CloseUp()
{
	OldSelected = None;
	Super.CloseUp();
	ShowHelpItem(OldHelpItem);
}

function HideWindow()
{
	if(UTronRootWindow(Root) != None)
		if(UTronRootWindow(Root).StatusBar != None)
			UTronRootWindow(Root).StatusBar.HideWindow();
	Super.HideWindow();
}


function ShowWindow()
{
	if (ShowHelp)
	{
		if(UTronRootWindow(Root) != None)
			if(UTronRootWindow(Root).StatusBar != None)
				UTronRootWindow(Root).StatusBar.ShowWindow();
	}
	Super.ShowWindow();
}


function ShowHelpItem(UWindowMenuBarItem I)
{
	switch(I)
	{
	case GameItem:
		SetHelp(GameHelp);
		break;	
	case MultiplayerItem:
		SetHelp(MultiplayerHelp);
		break;	
	case OptionsItem:
		SetHelp(OptionsHelp);
		break;	
/*		
	case StatsItem:
		SetHelp(StatsHelp);
		break;
*/		
	case ToolItem:
		SetHelp(ToolHelp);
		break;
			
	case HelpItem:
		SetHelp(HelpHelp);
		break;
/*			
	case ModItem:
		SetHelp(ModHelp);
*/		
	default:
		SetHelp("");
		break;	
	}
}


function Select(UWindowMenuBarItem I)
{
	Super.Select(I);
	OldSelected = I;

	ShowHelpItem(I);
	Super.Select(I);
}


function BeforePaint(Canvas C, float X, float Y)
{
	Super.BeforePaint(C, X, Y);

	if(Over != OldHelpItem)
	{
		OldHelpItem = Over;
		ShowHelpItem(Over);
	}

	if(bShowMenu)
	{

		Selected = GameItem;
		Selected.Select();
		Select(Selected);
		bShowMenu = False;
		
		C.Font = Root.Fonts[F_Normal];
	C.DrawColor.R = 255;
	C.DrawColor.G = 255;
	C.DrawColor.B = 255;
	}
}


function DrawItem(Canvas C, UWindowList Item, float X, float Y, float W, float H)
{
	C.Font = Root.Fonts[F_Normal];
	C.DrawColor.R = 255;
	C.DrawColor.G = 255;
	C.DrawColor.B = 255;
	
	if ( UWindowMenuBarItem(Item).bHelp )
	 
		W = W - 16;
		
	UWindowMenuBarItem(Item).ItemLeft = X;
	UWindowMenuBarItem(Item).ItemWidth = W;
	
	LookAndFeel.Menu_DrawMenuBarItem(Self, UWindowMenuBarItem(Item), X, Y, W, H, C);
	
}

function DrawMenuBar(Canvas C)
{
	local float W, H;
	VersionText = UTronVersionText@VersionName@GetLevel().EngineVersion;
	DrawStretchedTexture( C, 0, 0, WinWidth, 16, Texture'MenuBar' );
	LookAndFeel.Menu_DrawMenuBar(Self, C);

	C.Font = Root.Fonts[F_Normal];
	C.DrawColor.R = 255;
	C.DrawColor.G = 255;
	C.DrawColor.B = 255;

	TextSize(C, VersionText, W, H);
	ClipText(C, WinWidth - W - 20, 3, VersionText);//5, 3, VersionText);
}

function LMouseDown(float X, float Y)
{
	if(X > WinWidth - 13) GetPlayerOwner().ConsoleCommand("togglefullscreen");
	Super.LMouseDown(X, Y);
}

function NotifyQuitUnreal()
{
	local UWindowMenuBarItem I;

	for(I = UWindowMenuBarItem(Items.Next); I != None; I = UWindowMenuBarItem(I.Next))
		if(I.Menu != None)
			I.Menu.NotifyQuitUnreal();
}


function NotifyBeforeLevelChange()
{
	local UWindowMenuBarItem I;

	for(I = UWindowMenuBarItem(Items.Next); I != None; I = UWindowMenuBarItem(I.Next))
		if(I.Menu != None)
			I.Menu.NotifyBeforeLevelChange();
}


function NotifyAfterLevelChange()
{
	local UWindowMenuBarItem I;

	for(I = UWindowMenuBarItem(Items.Next); I != None; I = UWindowMenuBarItem(I.Next))
		if(I.Menu != None)
			I.Menu.NotifyAfterLevelChange();
}


function MenuCmd(int Menu, int Item)
{
	bShowMenu = False;	
	Super.MenuCmd(Menu, Item);
}

defaultproperties
{
      Game=None
      Multiplayer=None
      Options=None
      Tool=None
      Help=None
      GameItem=None
      MultiplayerItem=None
      OptionsItem=None
      ToolItem=None
      HelpItem=None
      OldHelpItem=None
      HelpWindow=None
      ShowHelp=True
      OldSelected=None
      VersionText=""
      UTronVersionText="UTron (Beta 1),     running on UT"
      bShowMenu=False
      GameName="&GameGrid"
      GameHelp="Single player grid Simulation, or quit."
      MultiplayerName="&Multiplayer"
      MultiplayerHelp="Host or join a multiplayer grid."
      OptionsName="&Options"
      OptionsHelp="Configure settings."
      ToolName="&Tools"
      ToolHelp="Enable various system tools."
      HelpName="&Help"
      HelpHelp="Enable or disable help."
      VersionName="- Version"
      GameUMenuDefault="UTronMenu.UTronGameMenu"
      MultiplayerUMenuDefault="UTronMenu.UTronMultiplayerMenu"
      OptionsUMenuDefault="UTronMenu.UTronOptionsMenu"
      Build=0
}
