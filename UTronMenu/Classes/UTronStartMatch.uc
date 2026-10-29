class UTronStartMatch expands UMenuStartMatchScrollClient;

function Created()
{
	ClientClass = class'UTronStartMatchCW';
	FixedAreaClass = None;
	Super(UWindowScrollingDialogClient).Created();
}

defaultproperties
{
}
