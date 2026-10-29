//=============================================================================
// UTronDamTypeJaiLai
// Damage type for high-velocity kinetic Jai-Lai energy orb impacts.
//=============================================================================
class UTronDamTypeJaiLai extends WeaponDamageType
    abstract;

defaultproperties
{
    DeathString="%o was pulverized by %k's Jai-Lai kinetic orb."
    MaleSuicide="%o was derezzed by his own ricocheting Jai-Lai orb."
    FemaleSuicide="%o was derezzed by her own ricocheting Jai-Lai orb."
    bDetonatesGoop=True
    KDamageImpulse=85000.000000
    VehicleDamageScaling=1.500000
    VehicleMomentumScaling=1.200000
}
