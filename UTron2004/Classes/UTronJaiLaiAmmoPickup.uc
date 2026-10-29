//=============================================================================
// UTronJaiLaiAmmoPickup
// Ground pickup for Jai-Lai energy spheres.
//=============================================================================
class UTronJaiLaiAmmoPickup extends UTAmmoPickup;

defaultproperties
{
    AmmoAmount=10
    InventoryType=class'UTronJaiLaiAmmo'
    PickupMessage="Acquired Jai-Lai Energy Spheres."
    PickupSound=Sound'PickupSounds.ShockAmmoPickup'
    PickupForce="ShockAmmoPickup"
    DrawType=DT_StaticMesh
    StaticMesh=StaticMesh'NewWeaponPickups.ShockPickupSM'
    DrawScale=0.350000
    CollisionHeight=12.000000
    CollisionRadius=18.000000
}
