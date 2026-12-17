class UTronMenuCustomizeScrollClient2 extends UWindowScrollingDialogClient;

function Created()
{
	// UGLY HACK BELOW :-(
	if(GetPlayerOwner().IsA('TournamentPlayer') || GetPlayerOwner().IsA('CHSpectator'))
		ClientClass = class<UWindowDialogClientWindow>(DynamicLoadObject("UTronMenu.UTronCustomizeClientWindow2", class'Class'));
	else
		ClientClass = class'UTronMenuCustomizeClientWindow2'; //UMenuCustomizeClientWindow

	FixedAreaClass = None; 
	Super.Created();
}

defaultproperties
{
}
