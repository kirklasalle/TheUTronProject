class UTronIdentityDiscAltFire extends WeaponFire;

var Actor ShieldEmitter;

simulated function ModeDoFire()
{
    Super.ModeDoFire();
    if (Instigator != None && Instigator.IsLocallyControlled())
    {
        if (ShieldEmitter == None)
        {
            ShieldEmitter = Spawn(class'XEffects.ShockProjElec', Instigator);
            if (ShieldEmitter != None)
            {
                ShieldEmitter.SetBase(Instigator);
            }
        }
    }
}

simulated function StopFiring()
{
    if (ShieldEmitter != None)
    {
        ShieldEmitter.Destroy();
        ShieldEmitter = None;
    }
    Super.StopFiring();
}

simulated function DestroyEffects()
{
    if (ShieldEmitter != None)
    {
        ShieldEmitter.Destroy();
        ShieldEmitter = None;
    }
    Super.DestroyEffects();
}

defaultproperties
{
    FireRate=0.200000
    AmmoClass=class'UTronIdentityDiscAmmo'
    AmmoPerFire=0
    FireSound=Sound'WeaponSounds.ShockRifle.ShockRifleAltFire'
    BotRefireRate=0.500000
    bModeExclusive=True
}
