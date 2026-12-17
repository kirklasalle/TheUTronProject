class UTronIndivBotSetupSC extends UWindowScrollingDialogClient;

function Created()
{
	ClientClass = class'UTronIndivBotSetupClient';
	FixedAreaClass = None;
	Super.Created();
}

defaultproperties
{
}
