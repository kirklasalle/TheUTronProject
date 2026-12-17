// ====================================================================
//  UTron.IdentityDisc
//  Working Identity Disc pickup granting DeadlyDisc or DiscAmmo (v2.0).
// ====================================================================
class IdentityDisc extends TournamentPickup;

auto state Pickup
{
    function Touch(Actor Other)
    {
        local Pawn P;
        local Weapon Existing;
        local DeadlyDisc NewDisc;

        P = Pawn(Other);
        if (P == None || !P.bIsPlayer || P.Health <= 0)
            return;

        Existing = Weapon(P.FindInventoryType(class'UTron.DeadlyDisc'));
        if (Existing == None)
        {
            NewDisc = Spawn(class'UTron.DeadlyDisc');
            if (NewDisc != None)
            {
                NewDisc.GiveTo(P);
                NewDisc.GiveAmmo(P);
                NewDisc.SetSwitchPriority(P);
            }
        }
        else if (Existing.AmmoType != None)
        {
            Existing.AmmoType.AddAmmo(1);
        }

        PlaySound(PickupSound);
        P.ClientMessage(PickupMessage, 'Pickup');
        SetRespawn();
    }
}

defaultproperties
{
    PickupMessage="Identity Disc synchronized."
    RespawnTime=15.000000
    PickupViewMesh=LodMesh'UTron.DiscPickup'
    Mesh=LodMesh'UTron.DiscPickup'
    PickupSound=Sound'UnrealShare.Pickups.WeaponPickup'
    AmbientGlow=200
    bUnlit=True
    CollisionRadius=24.000000
    CollisionHeight=16.000000
}
