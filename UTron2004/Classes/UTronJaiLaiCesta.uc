//=============================================================================
// UTronJaiLaiCesta
// The Signature Jai-Lai Cesta arm launcher weapon.
// Allows programs to fling high-speed energy spheres with extreme kinetic
// velocity and curved parabolic spin, or activate the magnetic reception scoop
// to catch incoming hostile orbs and volley them back with magnified force.
//=============================================================================
class UTronJaiLaiCesta extends Weapon
    config(User);

var bool bHasChamberedBall;
var float SuperchargeMultiplier;
var Sound CatchSuccessSound;

function bool AttemptBallCatch(UTronJaiLaiBall Ball)
{
    local float DotProduct;

    // Check if player is holding AltFire (Catch / Reception Mode)
    if (FireMode[1].bIsFiring && Instigator != None)
    {
        // Must be facing roughly towards the incoming ball
        DotProduct = vector(Instigator.Rotation) Dot Normal(Ball.Location - Instigator.Location);
        if (DotProduct > 0.3)
        {
            // Successful catch!
            bHasChamberedBall = true;
            SuperchargeMultiplier = FMin(3.0, Ball.KineticCharge * 1.25);
            AddAmmo(1, 0);

            if (CatchSuccessSound != None)
            {
                Instigator.PlaySound(CatchSuccessSound, SLOT_Misc, 1.5,, 500.0);
            }
            else
            {
                Instigator.PlaySound(Sound'WeaponSounds.ShockRifle.ShockRifleAltFire', SLOT_Misc, 1.5,, 500.0);
            }

            // Spawn catch dissipation ring
            if (Level.NetMode != NM_DedicatedServer)
            {
                Spawn(class'XEffects.ShockImpactRing',,, Instigator.Location + vector(Instigator.Rotation) * 40.0, Instigator.Rotation);
            }

            Ball.Destroy();
            return true;
        }
    }
    return false;
}

function AdjustPlayerDamage(out int Damage, Pawn InstigatedBy, Vector HitLocation, out Vector Momentum, class<DamageType> DamageType)
{
    // Deflect damage while scoop shield is active
    if (FireMode[1].bIsFiring && Instigator != None)
    {
        if (vector(Instigator.Rotation) Dot Normal(HitLocation - Instigator.Location) > 0.2)
        {
            Damage *= 0.20; // 80% damage deflection
            Instigator.PlaySound(Sound'WeaponSounds.ShockRifle.ShockRifleAltFire', SLOT_Misc, 0.9,, 400.0);
        }
    }
}

defaultproperties
{
    ItemName="Jai-Lai Cesta"
    Description="The traditional high-velocity sport weapon of the Digital Grid. Fling kinetic plasma orbs with curved spin vectors and extreme wall-banking restitution, or engage the magnetic scoop to catch incoming orbs and return them with escalating kinetic force."
    FireModeClass(0)=class'UTronJaiLaiFire'
    FireModeClass(1)=class'UTronJaiLaiAltFire'
    AttachmentClass=class'UTronJaiLaiAttachment'
    PickupClass=class'UTronJaiLaiPickup'
    InventoryGroup=3
    GroupOffset=1
    Priority=12
    Mesh=Mesh'Weapons.LinkGun_1st'
    DrawScale=0.550000
    DisplayFOV=70.000000
    PlayerViewOffset=(X=22.000000,Y=10.000000,Z=-8.000000)
    SmallViewOffset=(X=26.000000,Y=12.000000,Z=-10.000000)
    SelectSound=Sound'PickupSounds.ShockRiflePickup'
    AIRating=0.850000
    CurrentRating=0.850000
    bCanThrow=False
    CustomCrosshair=13
    CustomCrossHairColor=(R=255,G=180,B=0,A=255)
    CustomCrossHairTextureName="Crosshairs.Hud.Crosshair_Circle1"
}
