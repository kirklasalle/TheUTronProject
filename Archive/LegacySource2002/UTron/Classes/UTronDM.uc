// ====================================================================
//  Class:  UTron.UTronDM
//  Parent: Botpack.DeathMatchPlus
//
//  <Enter a description here>
// ====================================================================

class UTronDM extends DeathMatchPlus;




function AddDefaultInventory(pawn PlayerPawn)
{
    local Weapon NewWeapon;
    local Inventory Inv, NextInv;

    if (PlayerPawn.IsA('Spectator') || (bRequireReady && (CountDown > 0)))
        return;

    // Clear generic weapons
    for (Inv = PlayerPawn.Inventory; Inv != None; Inv = NextInv)
    {
        NextInv = Inv.Inventory;
        if (Inv.IsA('ImpactHammer') || Inv.IsA('Enforcer') || Inv.IsA('Translocator'))
        {
            PlayerPawn.DeleteInventory(Inv);
            Inv.Destroy();
        }
    }

    // Give signature Deadly Disc
    GiveWeapon(PlayerPawn, "UTron.DeadlyDisc");

    NewWeapon = Weapon(PlayerPawn.FindInventoryType(class'UTron.DeadlyDisc'));
    if (NewWeapon != None)
    {
        PlayerPawn.Weapon = NewWeapon;
        PlayerPawn.PendingWeapon = None;
        NewWeapon.Instigator = PlayerPawn;
        NewWeapon.BringUp();
        if (PlayerPawn.IsA('PlayerPawn'))
            PlayerPawn(PlayerPawn).ChangedWeapon();
    }
}

function bool RestartPlayer(pawn aPlayer)
{
    local bool bSuccess;
    bSuccess = Super.RestartPlayer(aPlayer);
    if (bSuccess && aPlayer != None)
    {
        aPlayer.Health = aPlayer.Default.Health;
        aPlayer.bHidden = False;
        AddDefaultInventory(aPlayer);
    }
    return bSuccess;
}

defaultproperties
{
	BeaconName="UTronDM"
        GameName="UTron Deathmatch"
}
