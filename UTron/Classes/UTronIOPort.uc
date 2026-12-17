// ====================================================================
//  Class:  UTron.UTronIOPort
//  Parent: Engine.Teleporter
//
//  -=ViRTUAL INTERACTiVE=-
//  UTron Interactive I/O Port Gateway
//  Transports programs across the Game Grid and connects to remote
//  designated game servers via Level.Game.SendPlayer.
// ====================================================================

class UTronIOPort extends Teleporter
    config(UTronProject);

#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax PACKAGE=UTronMedia1

var() string PortTitle;
var() string DestinationDescription;
var() bool bShowBeamFX;
var() sound TeleportSound;
var() sound AmbientHum;
var() config bool bAllowExternalTravel;
var() config string AllowedHosts[16];

replication
{
    reliable if (Role == ROLE_Authority)
        PortTitle, DestinationDescription;
}

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    if (AmbientHum != None)
    {
        AmbientSound = AmbientHum;
        SoundRadius = 64;
        SoundVolume = 180;
    }
}

simulated function bool IsAllowedDestination(string DestURL)
{
    local int I, Pos;
    local string Base, HostPart;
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
        Base = Left(DestURL, Pos);
    else
        Base = DestURL;

    if (Base == "" || Left(Base, 1) == "#")
        return True;

    if (Left(Base, 9) ~= "unreal://")
    {
        bExplicitRemote = True;
        Base = Mid(Base, 9);
    }

    if (InStr(Base, "://") != -1 || InStr(Base, "\\") != -1)
        return False;

    if (!bExplicitRemote && InStr(Base, ":") == -1 && InStr(Base, "/") == -1)
    {
        if (InStr(Base, ".") == -1)
            return True;
        if ((Right(Base, 4) ~= ".unr") && InStr(Base, "..") == -1)
            return True;
    }

    HostPart = Base;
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

simulated function Touch(actor Other)
{
    local PlayerPawn P;

    if (!bEnabled)
        return;

    if (URL != "" && !IsAllowedDestination(URL))
    {
        Log("[UTronIOPort] Blocked unapproved travel URL: " $ URL);
        P = PlayerPawn(Other);
        if (P != None)
            P.ClientMessage("I/O Port destination blocked by server travel policy.");
        return;
    }

    P = PlayerPawn(Other);
    if (P != None && URL != "")
    {
        P.ClientMessage("Connecting to I/O Port: " $ PortTitle $ " -> " $ URL);
        if (TeleportSound != None)
            PlaySound(TeleportSound, SLOT_Misc, 2.0);

        // Spawn cyber teleport / derez disintegration visual
        Spawn(class'UTronSpawnEffect',,, Location);
    }

    Super.Touch(Other);
}

defaultproperties
{
    PortTitle="Designated I/O Gateway"
    DestinationDescription="Standard Grid Arena Gateway"
    bShowBeamFX=True
    bAllowExternalTravel=False
    URL="unreal://127.0.0.1:7777/UTron-DDA-Disctutor.unr"
    TeleportSound=Sound'UTronMedia1.ARCADESFXSpawn'
    AmbientHum=Sound'Botpack.PulseGun.PulseBolt'
    DrawType=DT_Mesh
    Mesh=LodMesh'UTron.Ring'
    DrawScale=2.000000
    bUnlit=True
    ScaleGlow=2.500000
    CollisionRadius=60.000000
    CollisionHeight=60.000000
    bCollideActors=True
}
