class UTronDamTypeDisc extends WeaponDamageType
    abstract;

defaultproperties
{
    WeaponClass=class'UTronIdentityDisc'
    DeathString="%o was derezzed by %k's Identity Disc."
    FemaleSuicide="%o managed to derez herself with her own Disc."
    MaleSuicide="%o managed to derez himself with his own Disc."
    bDetonatesGoop=True
    bKUseOwnDeathVel=True
    KDeathVel=600.000000
    KDeathUpKick=80.000000
    VehicleDamageScaling=1.500000
    bDelayedDamage=True
}
