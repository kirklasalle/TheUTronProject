class UTronPlayerSetupScrollClient extends UTronMenuPlayerSetupScrollClient;

function Created()
{
	ClientClass = class'UTronPlayerSetupClient';
	FixedAreaClass = None;

	Super(UWindowScrollingDialogClient).Created();
}

defaultproperties
{
}
