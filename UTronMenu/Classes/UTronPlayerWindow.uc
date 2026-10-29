class UTronPlayerWindow extends UTronMenuPlayerWindow;

function BeginPlay() 
{
	Super.BeginPlay();

	ClientClass = class'UTronPlayerClientWindow';
}

defaultproperties
{
}
