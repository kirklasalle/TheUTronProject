class UTronPracticeSessionCW expands UTronMenuBotmatchClientWindow;

function CreatePages()
{
	local class<UWindowPageWindow> PageClass;
	
	Pages = UMenuPageControl(CreateWindow(class'UMenuPageControl', 0, 0, WinWidth, WinHeight));
	Pages.SetMultiLine(True);
	Pages.AddPage(StartMatchTab, class'UTronStartMatch');

	PageClass = class<UWindowPageWindow>(DynamicLoadObject("UTronMenu.UTronRulesSClient", class'Class'));
	if(PageClass != None)
		Pages.AddPage(RulesTab, PageClass);

	PageClass = class<UWindowPageWindow>(DynamicLoadObject("UTronMenu.UTronSettingsSClient", class'Class'));
	if(PageClass != None)
		Pages.AddPage(SettingsTab, PageClass);

	PageClass = class<UWindowPageWindow>(DynamicLoadObject("UTronMenu.UTronBotConfigSClient", class'Class'));
	if(PageClass != None)
		Pages.AddPage(BotConfigTab, PageClass);
}

defaultproperties
{
      bKeepMutators=True
}
