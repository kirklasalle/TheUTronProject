class UTronMenuVideoScrollClient extends UWindowScrollingDialogClient;

function Created()
{
	ClientClass = class'UTronMenuVideoClientWindow';
	//ClientClass = class'UTronMenuVideoClientWindow2';
	FixedAreaClass = None;//class'UMenuScrollWindowOKArea';
	Super.Created();
}

defaultproperties
{
}
