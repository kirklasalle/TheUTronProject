class UTronDevInventory extends Mutator;

function bool GrantItem(Pawn Other, class<Inventory> ItemClass)
{
    local Inventory Item;
    local Weapon W;

    Item = Other.FindInventoryType(ItemClass);
    if (Item == None)
    {
        Item = Spawn(ItemClass);
        if (Item == None)
        {
            Log("[UTron Dev Inventory] Failed to spawn " $ string(ItemClass));
            if (PlayerPawn(Other) != None)
                PlayerPawn(Other).ClientMessage("Dev inventory grant failed: " $ string(ItemClass));
            return False;
        }
        Item.GiveTo(Other);
        if (Other.FindInventoryType(ItemClass) != Item)
        {
            Log("[UTron Dev Inventory] Failed to attach " $ string(ItemClass));
            if (PlayerPawn(Other) != None)
                PlayerPawn(Other).ClientMessage("Dev inventory attachment failed: " $ string(ItemClass));
            Item.Destroy();
            return False;
        }
    }

    W = Weapon(Item);
    if (W != None)
    {
        W.GiveAmmo(Other);
        if (W.AmmoType == None && W.AmmoName != None)
        {
            Log("[UTron Dev Inventory] Failed to grant ammo for " $ string(ItemClass));
            if (PlayerPawn(Other) != None)
                PlayerPawn(Other).ClientMessage("Dev inventory ammo failed: " $ string(ItemClass));
            return False;
        }
        if (W.AmmoType != None)
            W.AmmoType.AmmoAmount = W.AmmoType.MaxAmmo;
        if (PlayerPawn(Other) != None)
            W.SetHand(PlayerPawn(Other).Handedness);
        W.SetSwitchPriority(Other);
    }
    return True;
}

function GrantLoadout(Pawn Other)
{
    local Weapon Disc;
    local bool bExistingItemsGranted;

    if (Role < ROLE_Authority || Other == None || Other.Health <= 0 || Other.IsA('Spectator'))
        return;

    if (Level.Game.IsA('UTronHubGame') || (Other.IsA('CyclePawn') && !Other.IsInState('PlayerWalking')))
    {
        if (PlayerPawn(Other) != None)
            PlayerPawn(Other).ClientMessage("Dev inventory requires an on-foot combat test context.");
        return;
    }

    bExistingItemsGranted = GrantItem(Other, class'UTron.DeadlyDisc');
    bExistingItemsGranted = GrantItem(Other, class'UTron.JaiLai') && bExistingItemsGranted;
    bExistingItemsGranted = GrantItem(Other, class'UTron.MPLP') && bExistingItemsGranted;
    bExistingItemsGranted = GrantItem(Other, class'UTron.EMP') && bExistingItemsGranted;
    bExistingItemsGranted = GrantItem(Other, class'UTron.GuardStaff') && bExistingItemsGranted;
    bExistingItemsGranted = GrantItem(Other, class'UTron.EnergyORB') && bExistingItemsGranted;
    bExistingItemsGranted = GrantItem(Other, class'UTron.PowerCycle') && bExistingItemsGranted;
    bExistingItemsGranted = GrantItem(Other, class'UTron.DMP') && bExistingItemsGranted;
    bExistingItemsGranted = GrantItem(Other, class'UTron.EMS') && bExistingItemsGranted;
    bExistingItemsGranted = GrantItem(Other, class'UTron.NMP') && bExistingItemsGranted;
    bExistingItemsGranted = GrantItem(Other, class'UTron.Mux') && bExistingItemsGranted;
    bExistingItemsGranted = GrantItem(Other, class'UTron.GridSnap') && bExistingItemsGranted;
    bExistingItemsGranted = GrantItem(Other, class'UTron.OmniBlock') && bExistingItemsGranted;
    bExistingItemsGranted = GrantItem(Other, class'UTron.overclocker') && bExistingItemsGranted;
    bExistingItemsGranted = GrantItem(Other, class'UTron.MPLPbooster') && bExistingItemsGranted;
    bExistingItemsGranted = GrantItem(Other, class'UTron.MPLPGuardmode') && bExistingItemsGranted;
    bExistingItemsGranted = GrantItem(Other, class'UTron.Flightator') && bExistingItemsGranted;
    if (CyclePawn(Other) != None)
        bExistingItemsGranted = GrantItem(Other, class'CycleBaton') && bExistingItemsGranted;

    Disc = Weapon(Other.FindInventoryType(class'UTron.DeadlyDisc'));
    if (Disc != None)
    {
        Other.Weapon = Disc;
        Other.PendingWeapon = None;
        Disc.BringUp();
        if (PlayerPawn(Other) != None)
            PlayerPawn(Other).ChangedWeapon();
    }
    if (bExistingItemsGranted)
        Log("[UTron Dev Inventory] Existing items attached; Cycle Baton available to CyclePawn. Pickup HUD/effects and Diffuser tool still require integration.");
    else
    {
        Log("[UTron Dev Inventory] Incomplete grant; inspect item failure logs.");
        if (PlayerPawn(Other) != None)
            PlayerPawn(Other).ClientMessage("DEV LOADOUT INCOMPLETE: inspect item failure logs.");
    }
    if (PlayerPawn(Other) != None)
        PlayerPawn(Other).ClientMessage("DEV LOADOUT: Diffuser and pickup integration pending. Not a qualified gameplay session.");
}

function ModifyPlayer(Pawn Other)
{
    Super.ModifyPlayer(Other);
    GrantLoadout(Other);
}

function Mutate(string MutateString, PlayerPawn Sender)
{
    if (MutateString ~= "UTronDevInventory")
    {
        if (Sender != None && (Level.NetMode == NM_Standalone || Sender.bAdmin || !Level.Game.bNoCheating))
            GrantLoadout(Sender);
        else if (Sender != None)
            Sender.ClientMessage("UTronDevInventory requires administrator privilege on public servers.");
    }
    Super.Mutate(MutateString, Sender);
}
