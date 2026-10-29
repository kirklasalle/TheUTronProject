class UTronGameMenu extends UWindowPulldownMenu;

//#exec OBJ LOAD FILE=..\Sounds\UTronVoice.uax PACKAGE=UTronVoice // <- Doo not UN-comment; will cause the compiler to crash
#exec OBJ LOAD FILE=..\Sounds\UTronAIvoice.uax PACKAGE=UTronAIvoice
#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax PACKAGE=UTronMedia1

// For now I just pulled out the UT ladder Newgame selection
// and changed the Quit text for some UTron pimpage

//don't need to run New game just yet
//var UWindowPulldownMenuItem NewGame, LoadGame, Botmatch, Quit, ReturnToGame;
var UWindowPulldownMenuItem Botmatch, Quit, ReturnToGame;

//var localized string NewGameName;
//var localized string NewGameHelp;
//var localized string LoadGameName;
//var localized string LoadGameHelp;
var localized string BotmatchName;
var localized string BotmatchHelp;
var localized string ReturnToGameName;
var localized string ReturnToGameHelp;
var localized string QuitName;
var localized string QuitHelp;
var localized string QuitTitle;
var localized string QuitText;
//var localized string DemoQuitText;

var UWindowMessageBox ConfirmQuit;

function Created()
{
	Super.Created();

	// Add menu items.
	//NewGame = AddMenuItem(NewGameName, None);
	Botmatch = AddMenuItem(BotmatchName, None);
	AddMenuItem("-", None);
	//LoadGame = AddMenuItem(LoadGameName, None);
	ReturnToGame = AddMenuItem(ReturnToGameName, None);
	AddMenuItem("-", None);
	Quit = AddMenuItem(QuitName, None);

}

function ShowWindow()
{
	Super.ShowWindow();
	ReturnToGame.bDisabled = GetLevel().Game != None && GetLevel().Game.IsA('UTronIntro');
}


function MessageBoxDone(UWindowMessageBox W, MessageBoxResult Result)
{
	switch(W)
	{

	case ConfirmQuit:
		switch(Result)
		{	case MR_Yes:
			Root.QuitGame();
			break;
		case MR_No:
			break;

		}
	}

}

function ExecuteItem(UWindowPulldownMenuItem I)
{
	local string StartMap;
	//local int EmptySlot, j;

	switch(I)
	{
	/*
	case NewGame:
		GetPlayerOwner().ClientTravel( "UT-Logo-Map.unr?Game=Botpack.LadderNewGame", TRAVEL_Absolute, True );
		break;
	case LoadGame:
		GetPlayerOwner().ClientTravel( "UT-Logo-Map.unr?Game=Botpack.LadderLoadGame", TRAVEL_Absolute, True );
		break;
	*/
	case Botmatch:
		// Create botmatch dialog.
		Root.CreateWindow(class'UTronMenu.UTronBotmatchWindow', 100, 100, 200, 200, Self, True);
		if(FRand()< 0.1)
		GetPlayerOwner().PlaySound(sound'UTronVoice.MCP.MCPWhatMadeOf');
		else if(FRand()< 0.2)
		GetPlayerOwner().PlaySound(sound'UTronVoice.MCP.MCPOutsideSystems');
		else if(FRand()< 0.3)
		GetPlayerOwner().PlaySound(sound'UTronVoice.MCP.MCPChances');
		else if(FRand()< 0.4)
		GetPlayerOwner().PlaySound(sound'UTronVoice.MCP.MCPPentagon');
		else if(FRand()< 0.5)
		GetPlayerOwner().PlaySound(sound'UTronVoice.MCP.MCPProgramsAppropriated');
		else if(FRand()< 0.6)
		GetPlayerOwner().PlaySound(sound'UTronVoice.MCP.MCPKeepProgsOut');
		else if(FRand()< 0.7)
		GetPlayerOwner().PlaySound(sound'UTronVoice.MCP.MCPGetFile');
		else if(FRand()< 0.8)
		GetPlayerOwner().PlaySound(sound'UTronVoice.MCP.MCPPocketCalc');
		else if(FRand()< 0.9)
		GetPlayerOwner().PlaySound(sound'UTronVoice.MCP.MCPNewRecruit');
		else //if(FRand()< 0.8)
		GetPlayerOwner().PlaySound(sound'UTronVoice.MCP.MCPstopplease');
		break;

	case Quit:
		ConfirmQuit = MessageBox(QuitTitle, QuitText, MB_YesNo, MR_No, MR_Yes);
		if(FRand()< 0.1)
		GetPlayerOwner().PlaySound(sound'UTronAIvoice.AIevacuationorder');
		else if(FRand()< 0.2)
		GetPlayerOwner().PlaySound(sound'UTronAIvoice.AIMakingamistake');
		else if(FRand()< 0.3)
		GetPlayerOwner().PlaySound(sound'UTronAIvoice.AIwishtocontinue');
		else if(FRand()< 0.4)
		GetPlayerOwner().PlaySound(sound'UTronAIvoice.AIAuthrecieved');
		else if(FRand()< 0.5)
		GetPlayerOwner().PlaySound(sound'UTronAIvoice.AIdeepandinsightful');
		else if(FRand()< 0.6)
		GetPlayerOwner().PlaySound(sound'UTronAIvoice.AIdontpanic');
		else if(FRand()< 0.7)
		GetPlayerOwner().PlaySound(sound'UTronAIvoice.AIniceday');
		else if(FRand()< 0.8)
		GetPlayerOwner().PlaySound(sound'UTronAIvoice.AIconfirmed');
		else if(FRand()< 0.9)
		GetPlayerOwner().PlaySound(sound'UTronAIvoice.AIMenupanicbtn');
		else //if(FRand()< 0.7)
		GetPlayerOwner().PlaySound(sound'UTronAIvoice.AIMenuGMexit');

		break;

	case ReturnToGame:
		Root.Console.CloseUWindow();
		break;
	}
	Super.ExecuteItem(I);
}

function Select(UWindowPulldownMenuItem I)
{
	switch(I)
	{
	/*
	case NewGame:
		UMenuMenuBar(GetMenuBar()).SetHelp(NewGameHelp);
		return;

	case LoadGame:
		UMenuMenuBar(GetMenuBar()).SetHelp(LoadGameHelp);
		return;
	*/
	case Botmatch:
		UTronMenuBar(GetMenuBar()).SetHelp(BotmatchHelp);
		break;
	case Quit:
		UTronMenuBar(GetMenuBar()).SetHelp(QuitHelp);
		break;

	case ReturnToGame:
		UTronMenuBar(GetMenuBar()).SetHelp(ReturnToGameHelp);
		break;

	}

	Super.Select(I);
}

defaultproperties
{
      Botmatch=None
      Quit=None
      ReturnToGame=None
      BotmatchName="Start Practice S&imulation"
      BotmatchHelp="Select to begin a simulation grid against bots."
      ReturnToGameName="Return to &Current Game"
      ReturnToGameHelp="Leave the menus and return to your current game.  Pressing the ESC key also returns you to the current game."
      QuitName="&Quit"
      QuitHelp="Select to save preferences and exit UTron."
      QuitTitle="Confirm Quit"
      QuitText="Thank you for playing        UTronProject (Beta1)  Visit our website for the latest release, and from everyone on the UTron Project... See you on the gamegrid!"
      ConfirmQuit=None
}
