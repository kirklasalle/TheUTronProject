class UTronRecognizerProj extends Projectile;

defaultproperties
{
    Speed=3500.000000
    MaxSpeed=4000.000000
    Damage=110.000000
    DamageRadius=220.000000
    MomentumTransfer=80000.000000
    MyDamageType=class'UTronDamTypeRecognizer'
    ExplosionDecal=class'XEffects.ShockAltDecal'
    DrawType=DT_StaticMesh
    StaticMesh=StaticMesh'XGame_rc.BallMesh'
    DrawScale3D=(X=0.800000,Y=0.800000,Z=0.200000)
    AmbientGlow=255
    bDynamicLight=True
    LightBrightness=255.000000
    LightHue=20
    LightRadius=8.000000
}
