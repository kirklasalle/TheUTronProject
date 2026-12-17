//=============================================================================
// UTronJaiLaiPickup
// World weapon pickup for the Jai-Lai Cesta (using 3D curved JaiLaiM mesh).
//=============================================================================
class UTronJaiLaiPickup extends UTWeaponPickup;

defaultproperties
{
    InventoryType=class'UTronJaiLaiCesta'
    PickupMessage="You found the Jai-Lai Cesta."
    PickupSound=Sound'UTron2004.ARCADESFXSpawn'
    PickupForce="ShockRiflePickup"
    DrawType=DT_Mesh
    Mesh=LodMesh'UTron2004.JaiLaiM'
    DrawScale=1.100000
    AmbientGlow=240
    bUnlit=True
    CollisionHeight=16.000000
    CollisionRadius=22.000000
}
