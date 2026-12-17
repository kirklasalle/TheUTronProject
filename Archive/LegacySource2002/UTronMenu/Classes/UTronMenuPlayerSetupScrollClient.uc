class UTronMenuPlayerSetupScrollClient extends UWindowScrollingDialogClient;

function Created()
{
	ClientClass = class'UTronMenuPlayerSetupClient';
	FixedAreaClass = None;
	Super.Created();
}

defaultproperties
{
}
