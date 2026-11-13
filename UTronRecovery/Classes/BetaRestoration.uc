class BetaRestoration extends Mutator;

simulated function PreBeginPlay()
{
    Super.PreBeginPlay();
    Log("[UTron Beta Restoration] Enabled recovered beta disc visuals and DOT loadout.");
    SetTimer(0.5, True);
}

simulated function BindDisc(DeadlyDisc W)
{
    W.PlayerViewMesh = LodMesh'BetaDisc';
    W.Mesh = LodMesh'BetaDisc';
    W.PickupViewMesh = LodMesh'BetaDiscPickup';
    W.ThirdPersonMesh = LodMesh'BetaDiscPickup';
    W.ProjectileClass = class'RestoredDiscFlying';
}

function RepairDisc(DeadlyDisc W)
{
    local Pawn P;
    local bool NeedsSelection;

    NeedsSelection = W.PlayerViewMesh != LodMesh'BetaDisc' || W.Mesh == None;
    BindDisc(W);
    P = Pawn(W.Owner);
    if (NeedsSelection && P != None && P.Health > 0 && P.Weapon == W)
    {
        P.PendingWeapon = None;
        W.BringUp();
        if (PlayerPawn(P) != None)
            PlayerPawn(P).ChangedWeapon();
    }
}

function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
    if (DeadlyDisc(Other) != None)
        BindDisc(DeadlyDisc(Other));
    return True;
}

function Weapon GrantWeapon(Pawn P, class<Weapon> WeaponClass)
{
    local Weapon W;

    W = Weapon(P.FindInventoryType(WeaponClass));
    if (W != None)
        return W;
    W = Spawn(WeaponClass);
    if (W == None)
    {
        Log("[UTron Beta Restoration] ERROR: could not spawn " $ WeaponClass $ " for " $ P);
        P.ClientMessage("UTron restoration: weapon spawn failed; inspect log.");
        return None;
    }
    W.GiveTo(P);
    W.GiveAmmo(P);
    W.SetSwitchPriority(P);
    if (PlayerPawn(P) != None)
        W.SetHand(PlayerPawn(P).Handedness);
    if (W.Owner != P || P.FindInventoryType(WeaponClass) != W
        || (W.AmmoName != None && W.AmmoType == None))
    {
        Log("[UTron Beta Restoration] ERROR: incomplete weapon attachment/ammo for " $ P);
        P.ClientMessage("UTron restoration: inventory initialization failed; inspect log.");
        W.Destroy();
        return None;
    }
    Log("[UTron Beta Restoration] Granted " $ WeaponClass $ " to " $ P);
    if (WeaponClass == class'UTron.JaiLai'
        && (!W.HasAnim('Attack1') || !W.HasAnim('Catch1')))
    {
        Log("[UTron Beta Restoration] WARNING: installed Jai-Lai attack/catch animations are missing.");
        P.ClientMessage("Jai-Lai added; its attack/catch animation assets still need restoration.");
    }
    return W;
}

function RestorePlayer(Pawn P)
{
    local Weapon W;

    if (Role != ROLE_Authority || P.Health <= 0 || P.bDeleteMe
        || P.IsA('Spectator') || P.PlayerReplicationInfo == None
        || Level.Game.IsA('UTronHubGame') || !Level.Game.IsA('UTronArcadeGame')
        || (P.IsA('CyclePawn') && !P.IsInState('PlayerWalking')))
        return;
    W = GrantWeapon(P, class'UTron.DeadlyDisc');
    if (W != None)
    {
        RepairDisc(DeadlyDisc(W));
        if (P.Weapon == None)
        {
            P.Weapon = W;
            P.PendingWeapon = None;
            W.BringUp();
            if (PlayerPawn(P) != None)
                PlayerPawn(P).ChangedWeapon();
        }
    }
    if (Level.Game.IsA('UTronDOT'))
        GrantWeapon(P, class'UTron.JaiLai');
}

function ModifyPlayer(Pawn P)
{
    Super.ModifyPlayer(P);
    RestorePlayer(P);
}

simulated function Timer()
{
    local Pawn P;
    local DeadlyDisc W;

    if (Role < ROLE_Authority)
    {
        foreach AllActors(class'UTron.DeadlyDisc', W)
            BindDisc(W);
        return;
    }
    foreach AllActors(class'UTron.DeadlyDisc', W)
        RepairDisc(W);
    // Legacy UTron game overrides bypass ModifyPlayer; cover initial spawn and respawn.
    for (P = Level.PawnList; P != None; P = P.NextPawn)
        RestorePlayer(P);
}

simulated event PostNetBeginPlay()
{
    Super.PostNetBeginPlay();
    SetTimer(0.5, True);
}

defaultproperties
{
    bAddToPackageMap=True
    bAlwaysRelevant=True
    RemoteRole=ROLE_SimulatedProxy
}
