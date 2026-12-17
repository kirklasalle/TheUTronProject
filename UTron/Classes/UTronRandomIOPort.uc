// ====================================================================
//  UTron.UTronRandomIOPort
//  Server-authoritative Random I/O Gateway (v2.0).
//  Defaults to canonical local UTron maps so policy checks pass out of the box.
// ====================================================================
class UTronRandomIOPort extends UTronIOPort;

var() config string ServerPool[16];
var() config int ServerCount;

function PostBeginPlay()
{
    Super.PostBeginPlay();
    if (ServerCount <= 0)
    {
        ServerPool[0] = "DDA-UTron4-BETA1.unr?Game=UTron.UTronDDA";
        ServerPool[1] = "UTron-LC-LightCycleGrid.unr?Game=UTron.LightCycleGame";
        ServerPool[2] = "DOT-$TipTRONicIV.unr?Game=UTron.UTronDOT";
        ServerPool[3] = "UTron-Tank-IOTower-42.unr?Game=UTron.TankGame";
        ServerCount = 4;
    }
}

simulated function Touch(Actor Other)
{
    local PlayerPawn P;
    local int Pick;

    if (!bEnabled)
        return;

    P = PlayerPawn(Other);
    if (P != None && ServerCount > 0 && Role == ROLE_Authority)
    {
        Pick = Rand(Min(ServerCount, 16));
        URL = ServerPool[Pick];
        P.ClientMessage("Quantum Random I/O Routing engaged! Target: " $ URL);
    }

    Super.Touch(Other);
}

defaultproperties
{
    PortTitle="Quantum Random I/O Port"
    DestinationDescription="Random Canonical UTron Arena Gateway"
    LightHue=195
    LightBrightness=255
}
