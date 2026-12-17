class UTronMenuCustomizeScrollClient extends UWindowScrollingDialogClient;

function Created()
{
	// UGLY HACK BELOW :-(
	if(GetPlayerOwner().IsA('UTronTournamentPlayer') || GetPlayerOwner().IsA('UTronSpectator'))//('CHSpectator'))
		ClientClass = class<UWindowDialogClientWindow>(DynamicLoadObject("UTronMenu.UTronCustomizeClientWindow", class'Class'));
	else
		ClientClass = class'UTronCustomizeClientWindow';
		
	FixedAreaClass = None;
	Super.Created();
}

defaultproperties
{
}
