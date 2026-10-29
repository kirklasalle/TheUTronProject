class UTronIdentityDiscProjectile extends Projectile;

var int Bounces;
var int MaxBounces;
var bool bReturning;
var float ReturnSpeed;
var Actor TrailEmitter;
var Sound RicochetSound;
var Sound RecallSound;
var Sound CatchSound;

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    Velocity = Vector(Rotation) * Speed;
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
    Bounces++;
    Velocity = 0.95 * (Velocity - 2.0 * HitNormal * (Velocity Dot HitNormal));
    SetRotation(rotator(Velocity));

    if (RicochetSound != None)
    {
        PlaySound(RicochetSound, SLOT_Misc, 1.5,, 600.0);
    }
    else
    {
        PlaySound(Sound'WeaponSounds.ShockRifle.ShockRifleAltFire', SLOT_Misc, 0.8,, 500.0);
    }

    if (Bounces >= MaxBounces && !bReturning)
    {
        EngageReturn();
    }
}

simulated function EngageReturn()
{
    bReturning = true;
    bCollideWorld = false;
    if (RecallSound != None)
    {
        PlaySound(RecallSound, SLOT_Misc, 1.2,, 500.0);
    }
}

simulated function Tick(float DeltaTime)
{
    local vector Dir;
    local float Dist;

    if (bReturning)
    {
        if (Instigator != None && Instigator.Health > 0)
        {
            Dir = (Instigator.Location + vect(0,0,20)) - Location;
            Dist = VSize(Dir);
            if (Dist < 80.0)
            {
                CatchDisc();
                return;
            }
            Velocity = Normal(Dir) * ReturnSpeed;
            SetRotation(rotator(Velocity));
        }
        else
        {
            Explode(Location, vect(0,0,1));
        }
    }
}

simulated function CatchDisc()
{
    if (Instigator != None && Instigator.Weapon != None && Instigator.Weapon.IsA('UTronIdentityDisc'))
    {
        UTronIdentityDisc(Instigator.Weapon).OnDiscReturned();
    }
    if (CatchSound != None)
    {
        PlaySound(CatchSound, SLOT_Misc, 1.0,, 400.0);
    }
    Destroy();
}

simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
    local float AppliedDamage;

    if (Other == Instigator)
    {
        if (bReturning || Bounces > 0)
        {
            CatchDisc();
        }
        return;
    }

    if (Other != None && Other.bCanBeDamaged)
    {
        AppliedDamage = Damage;
        if (HitLocation.Z > Other.Location.Z + 0.6 * Other.CollisionHeight)
        {
            AppliedDamage *= 2.0; // DecapaTron Headshot multiplier
        }

        Other.TakeDamage(AppliedDamage, Instigator, HitLocation, MomentumTransfer * Normal(Velocity), MyDamageType);
        Spawn(class'XEffects.ShockExplosionCore',,, HitLocation);

        if (!bReturning)
        {
            EngageReturn();
        }
    }
}

simulated function Explode(vector HitLocation, vector HitNormal)
{
    Spawn(class'XEffects.ShockExplosionCore',,, HitLocation);
    Destroy();
}

defaultproperties
{
    Speed=2400.000000
    MaxSpeed=3000.000000
    Damage=75.000000
    DamageRadius=0.000000
    MomentumTransfer=50000.000000
    MyDamageType=class'UTronDamTypeDisc'
    MaxBounces=5
    ReturnSpeed=2200.000000
    LifeSpan=8.000000
    DrawType=DT_StaticMesh
    StaticMesh=StaticMesh'XGame_rc.BallMesh'
    DrawScale3D=(X=0.600000,Y=0.600000,Z=0.080000)
    AmbientGlow=255
    bDynamicLight=True
    LightType=LT_Steady
    LightEffect=LE_QuadraticNonIncidence
    LightBrightness=255.000000
    LightHue=140
    LightSaturation=30
    LightRadius=6.000000
    bCollideActors=True
    bCollideWorld=True
    bBounce=True
}
