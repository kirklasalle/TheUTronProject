// ====================================================================
//  Class:  UTron.UTronCustomIOPort
//  Parent: UTron.UTronIOPort
//
//  -=ViRTUAL INTERACTiVE=-
//  UTron Central User-Designated I/O Gateway
//  Allows players to configure their custom destination address
//  via console commands or interactive trigger to launch themselves.
// ====================================================================

class UTronCustomIOPort extends UTronIOPort;

var() config string DefaultUserAddress;

function SetCustomDestination(string NewURL)
{
    URL = NewURL;
    DefaultUserAddress = NewURL;
    SaveConfig();
}

simulated function Touch(actor Other)
{
    local PlayerPawn P;

    P = PlayerPawn(Other);
    if (P != None)
    {
        if (URL == "" && DefaultUserAddress != "")
            URL = DefaultUserAddress;

        if (URL == "")
        {
            P.ClientMessage("Central I/O Terminal: No target address specified.");
            P.ClientMessage("Use console command 'mutate ioport <address>' to set destination.");
            return;
        }

        P.ClientMessage("Central I/O Terminal: Teleporting to user destination " $ URL);
    }

    Super.Touch(Other);
}

defaultproperties
{
    PortTitle="Central Custom I/O Console"
    DestinationDescription="Player-Specified Remote Server Gateway"
    DefaultUserAddress="unreal://127.0.0.1:7777/UTron-DDA-Disctutor.unr"
    ScaleGlow=4.000000
    DrawScale=3.000000
}
