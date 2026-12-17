// ====================================================================
//  UTron.UTronWeaponReplaceMutator
//  Total Conversion weapon & ammo converter for community/tribute maps (v2.0)
// ====================================================================
class UTronWeaponReplaceMutator extends Mutator;

function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
    bSuperRelevant = 0;

    if (Other == None)
        return True;

    // Preserve all native UTron items
    if (Other.IsA('UTronTournamentWeapon') || Other.IsA('UTronTournamentPickup')
        || Other.IsA('CycleBaton') || Other.IsA('DiscAmmo') || Other.IsA('TronHealth'))
    {
        return True;
    }

    // Deterministically convert stock UT99 ballistic weapons into UTron arsenal (Q3 / MAP-05)
    if (Other.IsA('SniperRifle') || Other.IsA('ShockRifle'))
    {
        ReplaceWith(Other, "UTron.MPLP");
        return False;
    }
    if (Other.IsA('UT_Eightball') || Other.IsA('WarheadLauncher'))
    {
        ReplaceWith(Other, "UTron.EMP");
        return False;
    }
    if (Other.IsA('PulseGun'))
    {
        ReplaceWith(Other, "UTron.EnergyORB");
        return False;
    }
    if (Other.IsA('Minigun2') || (Other.IsA('UT_FlakCannon') && !Other.IsA('TankGun')))
    {
        ReplaceWith(Other, "UTron.GuardStaff");
        return False;
    }
    if (Other.IsA('Ripper') || Other.IsA('Enforcer') || Other.IsA('ImpactHammer')
        || Other.IsA('Chainsaw') || Other.IsA('ut_biorifle'))
    {
        ReplaceWith(Other, "UTron.DeadlyDisc");
        return False;
    }
    if (Other.IsA('Translocator'))
    {
        return False;
    }

    return True;
}

defaultproperties
{
}
