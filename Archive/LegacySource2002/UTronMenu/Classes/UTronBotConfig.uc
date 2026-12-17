// ====================================================================
//  Class:  UTronMenu.UTronBotConfig
//  Parent: UTMenu.UTBotConfigClient
//
//  <Enter a description here>
// ====================================================================

class UTronBotConfig extends UTBotConfigClient
	config(UTronUser);

function Created()
{
	Super.Created();
	BalanceTeamsCheck.HideWindow();	

}
/*
function Paint(Canvas C, float X, float Y)
{
	Super.Paint(C, X, Y);
	DrawStretchedTexture(C, 0, 0, WinWidth, WinHeight, Texture'SomeCoolUTronTexture');
}
*/
function NumBotsChanged()
{
	if (int(NumBotsEdit.GetValue()) > 32)
		NumBotsEdit.SetValue("32");

	if(BotmatchParent.bNetworkGame)
		class<UTronDOT>(BotmatchParent.GameClass).default.MinPlayers = int(NumBotsEdit.GetValue());
	else
		class<UTronDOT>(BotmatchParent.GameClass).default.InitialBots = int(NumBotsEdit.GetValue());
	BotmatchParent.GameClass.static.StaticSaveConfig();
}

function LoadCurrentValues()
{
	Super.LoadCurrentValues();
	if(BotmatchParent.bNetworkGame)
		NumBotsEdit.SetValue(string(class'UTronDOT'.Default.MinPlayers));
	else
		NumBotsEdit.SetValue(string(class'UTronDOT'.Default.InitialBots));
}

function BaseChanged()
{
	Super.BaseChanged();
	class<UTronDOT>(BotmatchParent.GameClass).static.StaticSaveConfig();
	
}

defaultproperties
{
      BalanceTeamsText="Load Balancing"
      BalanceTeamsHelp="If this setting is checked, Programs (bots) will automatically change teams to ensure there is a balanced number of members on each team."
      DumbDownHelp="Enable enhanced team artificial intelligence features for the Programs (bots) in this game."
      MinPlayersText="Min. Total Programs"
      MinPlayersHelp="Porgrams (bots) will fill out the game to ensure there are always this many players.  Set this number to 0 to disable programs (bots)."
      Skills(2)="Beta"
      Skills(3)="Final release"
      Skills(4)="Licensed"
      Skills(5)="Hacker"
      Skills(6)="Guru"
      Skills(7)="Userlike"
      SkillTaunts(1)="They know how to email, doh"
      SkillTaunts(2)="Go ahead and test them."
      SkillTaunts(3)="This is your last chance"
      SkillTaunts(4)="Fully featured programs, better run!"
      SkillTaunts(6)="You're not L337 enough."
}
