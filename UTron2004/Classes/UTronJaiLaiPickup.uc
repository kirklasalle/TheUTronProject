//=============================================================================
// UTronJaiLaiPickup
// World weapon pickup for the Jai-Lai Cesta.
//=============================================================================
class UTronJaiLaiPickup extends UTWeaponPickup;

defaultproperties
{
    InventoryType=class'UTronJaiLaiCesta'
    PickupMessage="You found the Jai-Lai Cesta."
    PickupSound=Sound'PickupSounds.ShockRiflePickup'
    PickupForce="ShockRiflePickup"
    DrawType=DT_StaticMesh
    StaticMesh=StaticMesh'NewWeaponPickups.ShockPickupSM'
    DrawScale=0.500000
    CollisionHeight=16.000000
    CollisionRadius=22.000000
}
