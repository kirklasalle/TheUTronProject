//=============================================================================
// UTronJaiLaiFire
// Primary fire for the Jai-Lai Cesta: whips and flings high-velocity energy balls.
//=============================================================================
class UTronJaiLaiFire extends ProjectileFire;

function Projectile SpawnProjectile(Vector Start, Rotator Dir)
{
    local UTronJaiLaiBall Ball;
    local vector AimOffset;

    Ball = UTronJaiLaiBall(Super.SpawnProjectile(Start, Dir));
    if (Ball != None)
    {
        // Add lateral spin vector based on player movement strafe
        AimOffset = vect(0,0,0);
        if (Instigator != None && Instigator.Controller != None)
        {
            if (PlayerController(Instigator.Controller) != None)
            {
                AimOffset.Y = PlayerController(Instigator.Controller).aStrafe * 0.2;
            }
        }
        Ball.SpinVector = AimOffset;
    }
    return Ball;
}

defaultproperties
{
    ProjPerFire=1
    ProjSpawnOffset=(X=25.000000,Y=12.000000,Z=-6.000000)
    FireAnim="Fire"
    FireAnimRate=1.200000
    FireSound=Sound'WeaponSounds.ShockRifle.ShockRifleFire'
    FireRate=0.650000
    AmmoClass=class'UTronJaiLaiAmmo'
    AmmoPerFire=1
    ShakeRotMag=(X=60.000000,Y=20.000000,Z=20.000000)
    ShakeRotRate=(X=1000.000000,Y=1000.000000,Z=1000.000000)
    ShakeRotTime=2.000000
    ProjectileClass=class'UTronJaiLaiBall'
    BotRefireRate=0.700000
    bSplashDamage=True
    bRecommendSplashDamage=True
}
