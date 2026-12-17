// ====================================================================
//  UTron.TankGun
//  High-velocity ricocheting Tron Tank Plasma Cannon (v2.0).
// ====================================================================
class TankGun extends UT_FlakCannon;

function Projectile ProjectileFire(class<Projectile> ProjClass, float ProjSpeed, bool bWarn)
{
    return Super.ProjectileFire(class'Botpack.Razor2Alt', 2200.0, bWarn);
}

function Fire(float Value)
{
    if (AmmoType == None)
        GiveAmmo(Pawn(Owner));
    if (AmmoType != None && AmmoType.UseAmmo(1))
    {
        GotoState('NormalFire');
        bCanClientFire = True;
        bPointing = True;
        ClientFire(Value);
        ProjectileFire(class'Botpack.Razor2Alt', 2200.0, True);
    }
}

defaultproperties
{
    ItemName="Tank Plasma Cannon"
    PickupMessage="Battle Tank Plasma Turret online."
    PickupAmmoCount=50
}
