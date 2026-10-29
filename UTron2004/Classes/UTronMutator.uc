class UTronMutator extends Mutator;

function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
    local int i;
    local WeaponLocker L;

    if (xPawn(Other) != None)
    {
        for (i = 0; i < 16; i++)
        {
            if (xPawn(Other).RequiredEquipment[i] == "XWeapons.ShieldGun" || xPawn(Other).RequiredEquipment[i] == "XWeapons.AssaultRifle")
            {
                xPawn(Other).RequiredEquipment[i] = "UTron2004.UTronIdentityDisc";
            }
        }
    }

    if (WeaponPickup(Other) != None)
    {
        ReplaceWith(Other, "UTron2004.UTronIdentityDiscPickup");
        return false;
    }

    if (WeaponLocker(Other) != None)
    {
        L = WeaponLocker(Other);
        for (i = 0; i < L.Weapons.Length; i++)
        {
            L.Weapons[i].WeaponClass = class'UTronIdentityDisc';
        }
        return true;
    }

    return true;
}

defaultproperties
{
    GroupName="Arena"
    FriendlyName="UTron Arena"
    Description="Transforms Unreal Tournament 2004 into the digital Game Grid! Equips all players with the Identity Disc and integrates TRON physics and rules."
}
