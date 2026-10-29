// ====================================================================
//  Class:  UTron.UTronRandomIOPort
//  Parent: UTron.UTronIOPort
//
//  -=ViRTUAL INTERACTiVE=-
//  UTron Quantum Random I/O Port Gateway
//  Selects a random active game server from the community server pool
//  and teleports the stepping program dynamically.
// ====================================================================

class UTronRandomIOPort extends UTronIOPort;

var() string ServerPool[16];
var() int ServerCount;

function PostBeginPlay()
{
    Super.PostBeginPlay();
    if (ServerCount == 0)
    {
        // Seed default community grid servers
        ServerPool[0] = "unreal://utron.gamegrid.net:7777/UTron-DDA-Disctutor.unr";
        ServerPool[1] = "unreal://utron.gamegrid.net:7778/Cycle-MapBeta3.unr";
        ServerPool[2] = "unreal://utron.gamegrid.net:7779/DM-Discs_Of_Tron.unr";
        ServerPool[3] = "unreal://utron.gamegrid.net:7780/DDA-UTron4-BETA1.unr";
        ServerCount = 4;
    }
}

simulated function Touch(actor Other)
{
    local int Pick;
    local PlayerPawn P;

    if (ServerCount > 0)
    {
        Pick = Rand(ServerCount);
        URL = ServerPool[Pick];
        PortTitle = "Quantum Random Portal (Server #" $ (Pick + 1) $ ")";
    }

    P = PlayerPawn(Other);
    if (P != None)
    {
        P.ClientMessage("Quantum Random I/O Routing engaged! Target: " $ URL);
    }

    Super.Touch(Other);
}

defaultproperties
{
    PortTitle="Quantum Random I/O Port"
    DestinationDescription="Random Live Community Game Server"
    ScaleGlow=3.500000
    DrawScale=2.500000
}
