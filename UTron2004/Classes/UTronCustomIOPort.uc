//=============================================================================
// UTronCustomIOPort
// Interactive Central Console I/O Gateway for Unreal Tournament 2004.
// Allows programs to input and jump to custom network server addresses.
//=============================================================================
class UTronCustomIOPort extends UTronIOPort
    placeable;

var() string CustomAddress;

function SetTargetAddress(string NewAddress)
{
    CustomAddress = NewAddress;
    URL = NewAddress;
}

simulated function Touch(Actor Other)
{
    if (CustomAddress != "")
    {
        URL = CustomAddress;
    }
    Super.Touch(Other);
}

defaultproperties
{
    PortTitle="Central User I/O Console"
    DestinationDescription="User-programmable custom server destination gateway."
    CustomAddress="127.0.0.1:7777"
    LightHue=35
}
