class UTronIdentityDiscFire extends ProjectileFire;

function Projectile SpawnProjectile(Vector Start, Rotator Dir)
{
    local Projectile P;
    P = Super.SpawnProjectile(Start, Dir);
    if (P != None && Weapon != None && Weapon.IsA('UTronIdentityDisc'))
    {
        UTronIdentityDisc(Weapon).OnDiscThrown(P);
    }
    return P;
}

defaultproperties
{
    ProjPerFire=1
    ProjSpawnOffset=(X=25.000000,Y=0.000000,Z=0.000000)
    FireAnim="Throw"
    FireAnimRate=1.200000
    FireSound=Sound'WeaponSounds.ShockRifle.ShockRifleFire'
    FireRate=0.750000
    AmmoClass=class'UTronIdentityDiscAmmo'
    AmmoPerFire=1
    ShakeRotMag=(X=60.000000,Y=20.000000,Z=0.000000)
    ShakeRotRate=(X=1000.000000,Y=1000.000000,Z=0.000000)
    ShakeRotTime=2.000000
    ProjectileClass=class'UTronIdentityDiscProjectile'
    BotRefireRate=0.800000
    FlashEmitterClass=class'XEffects.ShockMuzFlash'
    bSplashDamage=False
    bRecommendSplashDamage=False
    bLeadTarget=True
    WarnTargetPct=0.600000
}
