class UTronHelpMenu extends UWindowPulldownMenu;

var UWindowPulldownMenuItem Context, EpicURL, UTronURL;
var UWindowPulldownMenuItem About;

var localized string ContextName;
var localized string ContextHelp;

var localized string EpicGamesURLName;
var localized string EpicGamesURLHelp;

var localized string UTronURLName;
var localized string UTronURLHelp;

var localized string AboutName;
var localized string AboutHelp;


function Created()
{
	Super.Created();

	Context = AddMenuItem(ContextName, None);
	AddMenuItem("-", None);
	UTronURL = AddMenuItem(UTronURLName, None);
	EpicURL = AddMenuItem(EpicGamesURLName, None);
	About = AddMenuItem(AboutName, None);
}


function ExecuteItem(UWindowPulldownMenuItem I) 
{
	local UTronMenuBar MenuBar;

	MenuBar = UTronMenuBar(GetMenuBar());

	switch(I)
	{
	case Context:
		Context.bChecked = !Context.bChecked;
		MenuBar.ShowHelp = !MenuBar.ShowHelp;
		if (Context.bChecked)
		{
			if(UMenuRootWindow(Root) != None)
				if(UMenuRootWindow(Root).StatusBar != None)
					UMenuRootWindow(Root).StatusBar.ShowWindow();
		} else {
			if(UMenuRootWindow(Root) != None)
				if(UMenuRootWindow(Root).StatusBar != None)
					UMenuRootWindow(Root).StatusBar.HideWindow();
		}
		MenuBar.SaveConfig();
		break;
	case EpicURL:
		GetPlayerOwner().ConsoleCommand("start http://www.unrealtournament2003.com/");
		break;
	case UTronURL:
		GetPlayerOwner().ConsoleCommand("start http://www.UTron.org");
		break;
	case About:
		
			GetPlayerOwner().ClientTravel( "UTronCredits.unr", TRAVEL_Absolute, False );
			Root.Console.CloseUWindow();
				break;
	}

	Super.ExecuteItem(I);
}


function Select(UWindowPulldownMenuItem I)
{
	switch(I)
	{
	case Context:
		UTronMenuBar(GetMenuBar()).SetHelp(ContextHelp);
		break;
	case EpicURL:
		UTronMenuBar(GetMenuBar()).SetHelp(EpicGamesURLHelp);
		break;
	case UTronURL:
		UTronMenuBar(GetMenuBar()).SetHelp(UTronURLHelp);
		break;
	case About:
		UTronMenuBar(GetMenuBar()).SetHelp(AboutHelp);
		break;
	}

	Super.Select(I);
}

defaultproperties
{
      Context=None
      EpicURL=None
      UTronURL=None
      About=None
      ContextName="Context &Help"
      ContextHelp="Enable and disable this context help area at the bottom of the screen."
      EpicGamesURLName="About UT2003 Games"
      EpicGamesURLHelp="Click to open the Unreal Tournament 2003 webpage!"
      UTronURLName="About &UTron"
      UTronURLHelp="Click to open the UTron webpage!"
      AboutName="UTron &Credits"
      AboutHelp="Display credits."
}
