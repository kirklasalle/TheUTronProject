// ====================================================================
//  UTron.UTronCustomIOPort
//  Policy-validated Custom I/O Gateway configured via 'mutate ioport <url>'.
// ====================================================================
class UTronCustomIOPort extends UTronIOPort;

var() config string DefaultUserAddress;

function bool SetCustomDestination(string NewURL)
{
    if (!IsAllowedDestination(NewURL))
        return False;

    URL = NewURL;
    DefaultUserAddress = NewURL;
    SaveConfig();
    return True;
}

simulated function Touch(Actor Other)
{
    local PlayerPawn P;

    if (!bEnabled)
        return;

    P = PlayerPawn(Other);
    if (P != None)
    {
        if (URL == "" && DefaultUserAddress != "")
            URL = DefaultUserAddress;

        if (URL == "")
        {
            P.ClientMessage("Central I/O Terminal: No target address specified.");
            P.ClientMessage("Use console command 'mutate ioport <map_or_address>' to set destination.");
            return;
        }

        P.ClientMessage("Central I/O Terminal: Routing to " $ URL);
    }

    Super.Touch(Other);
}

defaultproperties
{
    PortTitle="Central Custom I/O Console"
    DestinationDescription="User-Designated Sector Gateway"
    DefaultUserAddress="UTron-IO-Center2-Beta1.unr?Game=UTron.UTronArcadeClassic"
    ScaleGlow=4.000000
    DrawScale=3.000000
}
