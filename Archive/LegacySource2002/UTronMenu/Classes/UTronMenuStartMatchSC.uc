class UTronMenuStartMatchSC expands UTronMenuStartMatchScrollClient;

function Created()
{
	ClientClass = class'UTronMenuStartMatchCW';
	FixedAreaClass = None;
	Super(UWindowScrollingDialogClient).Created();
}

defaultproperties
{
}
