//=============================================================================
// UTronRandomIOPort
// Quantum random server lottery I/O Gateway for Unreal Tournament 2004.
// Dynamically selects from a pool of remote servers to transport stepping players.
//=============================================================================
class UTronRandomIOPort extends UTronIOPort
    placeable;

var() array<string> ServerPool;

simulated function Touch(Actor Other)
{
    local int Pick;

    if (ServerPool.Length > 0)
    {
        Pick = Rand(ServerPool.Length);
        URL = ServerPool[Pick];
    }
    Super.Touch(Other);
}

defaultproperties
{
    PortTitle="Quantum Random I/O Gateway"
    DestinationDescription="Random lottery transport to active match servers."
    ServerPool(0)="127.0.0.1:7777"
    ServerPool(1)="unreal.tron-grid.net:7777"
    ServerPool(2)="arena.utron.org:7777"
    LightHue=200
}
