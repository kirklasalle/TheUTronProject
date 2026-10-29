//=============================================================================
// UTronDigitizedSportsCar
// The high-performance digitized sports car featured in the motion picture
// "Tron Re-Digitized". Born from a portable handheld digitizer that translated
// real-world exotic automotive engineering into the Digital Frontier.
// Features Karma 4-wheel physics, cyan neon underglow, hyper-acceleration,
// and aerodynamic digital downforce.
//=============================================================================
class UTronDigitizedSportsCar extends ONSRV
    config(User);

var float NitroBoostTimer;
var bool bNitroActive;

simulated function Tick(float DeltaTime)
{
    Super.Tick(DeltaTime);

    // Digitized Nitro Boost Activation
    if (Driver != None && Throttle > 0.8)
    {
        if (!bNitroActive)
        {
            bNitroActive = true;
            PlaySound(Sound'WeaponSounds.ShockRifle.ShockRifleAltFire', SLOT_Misc, 1.3,, 600.0);
        }
    }
    else
    {
        bNitroActive = false;
    }
}

defaultproperties
{
    VehicleNameString="UTron Digitized Sports Car"
    VehiclePositionString="in a Digitized Sports Car"
    VehicleDescription="Exotic cyber performance sports car from 'Tron Re-Digitized'. Translated into the Digital Frontier via a portable digitizer, this high-downforce machine features hyper-velocity handling, glowing neon skirts, and dual kinetic blasters."
    Health=650
    HealthMax=650
    DriverDamageMult=0.000000
    AmbientGlow=255
    bUnlit=True
    bDynamicLight=True
    LightBrightness=255.000000
    LightHue=145
    LightSaturation=30
    LightRadius=18.000000
    TPCamDistance=450.000000
    TPCamLookat=(X=0.000000,Y=0.000000,Z=40.000000)
    TPCamWorldOffset=(X=0.000000,Y=0.000000,Z=80.000000)
}
