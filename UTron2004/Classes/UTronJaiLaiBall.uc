//=============================================================================
// UTronJaiLaiBall
// High-velocity kinetic Jai-Lai energy sphere with realistic 3D ricochet
// physics, spin curves, coefficient of restitution, and kinetic charge escalation.
//=============================================================================
class UTronJaiLaiBall extends Projectile;

var int Bounces;
var int MaxBounces;
var float Elasticity;           // Coefficient of restitution (e = 0.92)
var vector SpinVector;          // Magnus spin vector for aerodynamic curve
var float KineticCharge;        // Multiplier that escalates with each bounce
var Actor TrailEmitter;
var Sound RicochetSound;
var Sound WhooshSound;
var Sound CatchSound;

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    Velocity = Vector(Rotation) * Speed;
    KineticCharge = 1.0;

    if (Level.NetMode != NM_DedicatedServer)
    {
        TrailEmitter = Spawn(class'XEffects.ShockProjElec', self);
        if (TrailEmitter != None)
        {
            TrailEmitter.SetBase(self);
        }
    }
}

simulated function Destroyed()
{
    if (TrailEmitter != None)
    {
        TrailEmitter.Destroy();
    }
    Super.Destroyed();
}

simulated function HitWall(vector HitNormal, Actor Wall)
{
    local float SpeedMag;
    local vector NewDir;

    Bounces++;
    KineticCharge += 0.15; // Kinetic escalation: ball charges more energy on every bounce

    // Parabolic Elastic Wall Reflection with Restitution
    // V_new = e * (V - 2(V dot N) * N)
    NewDir = Velocity - 2.0 * HitNormal * (Velocity Dot HitNormal);
    SpeedMag = VSize(Velocity) * Elasticity * (1.0 + (KineticCharge - 1.0) * 0.1);

    // Apply Magnus lateral spin curve to bounce reflection
    NewDir = Normal(NewDir + (SpinVector Cross HitNormal) * 0.15);
    Velocity = NewDir * SpeedMag;
    SetRotation(rotator(Velocity));

    // Play impact ricochet sound
    if (RicochetSound != None)
    {
        PlaySound(RicochetSound, SLOT_Misc, 1.4,, 650.0);
    }
    else
    {
        PlaySound(Sound'WeaponSounds.ShockRifle.ShockRifleAltFire', SLOT_Misc, 1.2,, 550.0);
    }

    // Spawn kinetic particle spark at wall impact
    if (Level.NetMode != NM_DedicatedServer)
    {
        Spawn(class'XEffects.ShockImpactFlare',,, Location + HitNormal * 8.0, rotator(HitNormal));
    }

    // Explode if maximum bounces exceeded
    if (Bounces >= MaxBounces)
    {
        Explode(Location, HitNormal);
    }
}

simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
    local int AppliedDamage;

    if (Other != None && Other != Instigator && !Other.bDeleteMe)
    {
        // Check if other player caught the ball with Jai-Lai Cesta AltFire
        if (xPawn(Other) != None && xPawn(Other).Weapon != None && xPawn(Other).Weapon.IsA('UTronJaiLaiCesta'))
        {
            if (UTronJaiLaiCesta(xPawn(Other).Weapon).AttemptBallCatch(self))
            {
                // Ball successfully caught and chambered by receiver!
                return;
            }
        }

        // Direct strike: deal kinetic damage scaled by bounce charges
        AppliedDamage = int(Damage * KineticCharge);
        Other.TakeDamage(AppliedDamage, Instigator, HitLocation, MomentumTransfer * Normal(Velocity), MyDamageType);
        Explode(HitLocation, Vector(Rotation) * -1.0);
    }
}

simulated function Explode(vector HitLocation, vector HitNormal)
{
    if (Level.NetMode != NM_DedicatedServer)
    {
        Spawn(class'XEffects.ShockExplosionCore',,, HitLocation);
        Spawn(class'XEffects.ShockImpactRing',,, HitLocation, rotator(HitNormal));
    }
    PlaySound(Sound'WeaponSounds.ShockRifle.ShockRifleExplosion', SLOT_Misc, 1.5,, 700.0);
    Destroy();
}

defaultproperties
{
    Speed=2200.000000
    MaxSpeed=4500.000000
    Damage=65.000000
    MomentumTransfer=70000.000000
    MyDamageType=class'UTronDamTypeJaiLai'
    MaxBounces=12
    Elasticity=0.920000
    bCollideWorld=True
    bBounce=True
    Physics=PHYS_Falling
    RicochetSound=Sound'UTron2004.DiscBounce'
    CatchSound=Sound'UTron2004.DSCdeflect'
    LifeSpan=12.000000
    DrawType=DT_StaticMesh
    StaticMesh=StaticMesh'XGame_rc.BallMesh'
    DrawScale=0.750000
    AmbientGlow=255
    bUnlit=True
    bDynamicLight=True
    LightBrightness=255.000000
    LightHue=35
    LightSaturation=40
    LightRadius=10.000000
    SoundRadius=100.000000
    SoundVolume=255
}
