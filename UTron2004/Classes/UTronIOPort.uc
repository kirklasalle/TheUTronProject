//=============================================================================
// UTronIOPort
// Interactive I/O Port Gateway teleporter for Unreal Tournament 2004.
// Bridges programs from Social Hub cities to remote game servers or arena sectors.
//=============================================================================
class UTronIOPort extends Teleporter
    config
    placeable;

var() string PortTitle;
var() string DestinationDescription;
var() Sound TeleportSound;
var() config bool bAllowExternalTravel;
var() config string AllowedHosts[16];

simulated function bool IsAllowedDestination(string DestURL)
{
    local int I, Pos;
    local string BasePart, HostPart;
    local bool bExplicitRemote;

    if (DestURL == "")
        return False;

    for (I = 0; I < Len(DestURL); I++)
    {
        if (Asc(Mid(DestURL, I, 1)) < 32)
            return False;
    }

    Pos = InStr(DestURL, "?");
    if (Pos != -1)
        BasePart = Left(DestURL, Pos);
    else
        BasePart = DestURL;

    if (BasePart == "" || Left(BasePart, 1) == "#")
        return True;

    if (Left(BasePart, 9) ~= "unreal://")
    {
        bExplicitRemote = True;
        BasePart = Mid(BasePart, 9);
    }

    if (InStr(BasePart, "://") != -1 || InStr(BasePart, "\\") != -1)
        return False;

    if (!bExplicitRemote && InStr(BasePart, ":") == -1 && InStr(BasePart, "/") == -1)
    {
        if (InStr(BasePart, ".") == -1)
            return True;
        if (((Right(BasePart, 4) ~= ".ut2") || (Right(BasePart, 4) ~= ".unr")) && InStr(BasePart, "..") == -1)
            return True;
    }

    HostPart = BasePart;
    Pos = InStr(HostPart, "/");
    if (Pos != -1)
        HostPart = Left(HostPart, Pos);
    Pos = InStr(HostPart, ":");
    if (Pos != -1)
        HostPart = Left(HostPart, Pos);

    if (HostPart == "")
        return False;
    if (HostPart ~= "127.0.0.1" || HostPart ~= "localhost")
        return True;
    if (bAllowExternalTravel)
        return True;

    for (I = 0; I < 16; I++)
    {
        if (AllowedHosts[I] != "" && HostPart ~= AllowedHosts[I])
            return True;
    }

    return False;
}

simulated function Touch(Actor Other)
{
    local xPawn P;
    local PlayerController PC;

    if (!bEnabled)
        return;

    if (URL != "" && !IsAllowedDestination(URL))
    {
        Log("[UTronIOPort] Blocked unapproved travel URL: " $ URL);
        if (Pawn(Other) != None)
            Pawn(Other).ClientMessage("I/O Port destination blocked by server travel policy.");
        return;
    }

    P = xPawn(Other);
    if (P != None && P.Controller != None)
    {
        PC = PlayerController(P.Controller);
        if (PC != None && URL != "")
        {
            PC.ClientMessage("Entering I/O Gateway: " $ PortTitle $ " -> " $ URL);
            if (TeleportSound != None)
            {
                PlaySound(TeleportSound, SLOT_Misc, 2.0,, 600.0);
            }
            else
            {
                PlaySound(Sound'WeaponSounds.ShockRifle.ShockRifleAltFire', SLOT_Misc, 2.0,, 600.0);
            }

            if (Level.NetMode != NM_DedicatedServer)
            {
                Spawn(class'XEffects.ShockImpactRing',,, Location, rot(16384,0,0));
            }

            PC.ClientTravel(URL, TRAVEL_Absolute, false);
            return;
        }
    }

    Super.Touch(Other);
}

defaultproperties
{
    PortTitle="Main I/O Gateway Alpha"
    DestinationDescription="Direct uplink to central Game Grid arena."
    TeleportSound=Sound'UTron2004.ARCADESFXSpawn'
    bAllowExternalTravel=False
    DrawType=DT_StaticMesh
    StaticMesh=StaticMesh'XGame_rc.BallMesh'
    DrawScale=2.000000
    CollisionHeight=40.000000
    CollisionRadius=40.000000
    bCollideActors=True
    bStatic=False
    AmbientGlow=255
    bDynamicLight=True
    LightBrightness=255.000000
    LightHue=150
    LightRadius=14.000000
}
