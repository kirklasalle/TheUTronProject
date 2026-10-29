// ====================================================================
//  Class:  UTron.UTronIOPort
//  Parent: Engine.Teleporter
//
//  -=ViRTUAL INTERACTiVE=-
//  UTron Interactive I/O Port Gateway
//  Transports programs across the Game Grid and connects to remote
//  designated game servers via Level.Game.SendPlayer.
// ====================================================================

class UTronIOPort extends Teleporter;

var() string PortTitle;
var() string DestinationDescription;
var() bool bShowBeamFX;
var() sound TeleportSound;
var() sound AmbientHum;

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

simulated function Touch(actor Other)
{
    local PlayerPawn P;

    if (!bEnabled)
        return;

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
    URL="unreal://127.0.0.1:7777/UTron-DDA-Disctutor.unr"
    TeleportSound=Sound'Botpack.Translocator.Translocate'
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
