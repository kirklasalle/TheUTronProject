//=============================================================================
// UTronJaiLaiAltFire
// AltFire mode for the Jai-Lai Cesta: activates the magnetic reception scoop
// to catch incoming high-speed balls and deflect frontal kinetic fire.
//=============================================================================
class UTronJaiLaiAltFire extends WeaponFire;

var Sound HumSound;

simulated function ModeTick(float dt)
{
    Super.ModeTick(dt);

    // Active scoop consumes slight energy or maintains ready state
    if (bIsFiring && Instigator != None)
    {
        if (Level.NetMode != NM_DedicatedServer && FRand() < 0.25)
        {
            Spawn(class'XEffects.ShockImpactFlare',,, Instigator.Location + vector(Instigator.Rotation) * 50.0);
        }
    }
}

defaultproperties
{
    FireAnim="AltFire"
    FireAnimRate=1.000000
    FireSound=Sound'WeaponSounds.ShockRifle.ShockRifleAltFire'
    FireRate=0.200000
    AmmoClass=class'UTronJaiLaiAmmo'
    AmmoPerFire=0
    BotRefireRate=0.500000
    bModeExclusive=False
}
