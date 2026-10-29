//=============================================================================
// UTronIOPort
// Interactive I/O Port Gateway teleporter for Unreal Tournament 2004.
// Bridges programs from Social Hub cities to remote game servers or arena sectors.
//=============================================================================
class UTronIOPort extends Teleporter
    placeable;

var() string PortTitle;
var() string DestinationDescription;
var() Sound TeleportSound;

simulated function Touch(Actor Other)
{
    local xPawn P;
    local PlayerController PC;

    if (!bEnabled)
        return;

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
