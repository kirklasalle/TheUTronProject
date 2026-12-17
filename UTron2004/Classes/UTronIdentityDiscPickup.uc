class UTronIdentityDiscPickup extends UTWeaponPickup;

defaultproperties
{
    InventoryType=class'UTronIdentityDisc'
    PickupMessage="You acquired an Identity Disc."
    PickupSound=Sound'UTron2004.ARCADESFXSpawn'
    PickupForce="ShockRiflePickup"
    DrawType=DT_Mesh
    Mesh=LodMesh'UTron2004.DiscPickup'
    DrawScale=1.250000
    AmbientGlow=240
    bUnlit=True
}
