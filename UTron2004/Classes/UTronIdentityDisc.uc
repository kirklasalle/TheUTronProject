class UTronIdentityDisc extends Weapon
    config(user);

var Projectile ActiveDisc;
var bool bDiscOut;

function OnDiscThrown(Projectile P)
{
    ActiveDisc = P;
    bDiscOut = true;
}

function OnDiscReturned()
{
    ActiveDisc = None;
    bDiscOut = false;
    AddAmmo(1, 0);
}

function AdjustPlayerDamage(out int Damage, Pawn InstigatedBy, Vector HitLocation, out Vector Momentum, class<DamageType> DamageType)
{
    // If player is blocking with AltFire (Shield Mode), deflect/reduce frontal damage
    if (FireMode[1].bIsFiring)
    {
        if (vector(Instigator.Rotation) Dot Normal(HitLocation - Instigator.Location) < 0.2)
        {
            Damage *= 0.15; // 85% damage deflection by Identity Shield
            Instigator.PlaySound(Sound'WeaponSounds.ShockRifle.ShockRifleAltFire', SLOT_Misc, 1.0,, 400.0);
        }
    }
}

simulated function RenderOverlays(Canvas Canvas)
{
    Super.RenderOverlays(Canvas);
}

defaultproperties
{
    ItemName="Identity Disc"
    Description="The standard multi-purpose weapon and identity medium of Programs in the Tron universe. Can be thrown to ricochet off surfaces and returned, or held in secondary fire to deflect incoming energy attacks."
    FireModeClass(0)=class'UTronIdentityDiscFire'
    FireModeClass(1)=class'UTronIdentityDiscAltFire'
    AttachmentClass=class'UTronIdentityDiscAttachment'
    PickupClass=class'UTronIdentityDiscPickup'
    InventoryGroup=1
    GroupOffset=2
    Priority=8
    Mesh=Mesh'Weapons.LinkGun_1st'
    DrawScale=0.500000
    DisplayFOV=70.000000
    PlayerViewOffset=(X=20.000000,Y=10.000000,Z=-8.000000)
    SmallViewOffset=(X=24.000000,Y=12.000000,Z=-10.000000)
    SelectSound=Sound'PickupSounds.ShockRiflePickup'
    AIRating=0.750000
    CurrentRating=0.750000
    bCanThrow=False
    CustomCrosshair=11
    CustomCrossHairColor=(R=0,G=220,B=255,A=255)
    CustomCrossHairTextureName="Crosshairs.Hud.Crosshair_Cross1"
}
