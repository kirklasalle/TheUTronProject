// ====================================================================
//  Class:  UTron.UTronGameInfo
//  Parent: Botpack.DeathMatchPlus
//
//          -=ViRTUAL INTERACTiVE=-
//  Canonical UTron Deadly Disc Combat Game Mode
// ====================================================================

class UTronGameInfo extends DeathMatchPlus
    config(UTronProject);

#exec OBJ LOAD FILE=..\Sounds\UTronAIvoice.uax PACKAGE=UTronAIvoice
#exec OBJ LOAD FILE=..\Sounds\UTronvoice.uax PACKAGE=UTronVoice
#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax PACKAGE=UTronMedia

function AddDefaultInventory(pawn PlayerPawn)
{
    local Weapon NewWeapon;
    local Inventory Inv, NextInv;

    if (PlayerPawn.IsA('Spectator'))
        return;

    // Remove default standard UT weapons if present
    for (Inv = PlayerPawn.Inventory; Inv != None; Inv = NextInv)
    {
        NextInv = Inv.Inventory;
        if (Inv.IsA('ImpactHammer') || Inv.IsA('Enforcer') || Inv.IsA('Translocator'))
        {
            PlayerPawn.DeleteInventory(Inv);
            Inv.Destroy();
        }
    }

    // Ensure signature Deadly Disc is in inventory and equipped
    NewWeapon = Weapon(PlayerPawn.FindInventoryType(class'UTron.DeadlyDisc'));
    if (NewWeapon == None)
    {
        NewWeapon = Spawn(class'UTron.DeadlyDisc');
        if (NewWeapon != None)
        {
            NewWeapon.Instigator = PlayerPawn;
            NewWeapon.BecomeItem();
            PlayerPawn.AddInventory(NewWeapon);
            NewWeapon.GiveAmmo(PlayerPawn);
            NewWeapon.SetSwitchPriority(PlayerPawn);
            NewWeapon.WeaponSet(PlayerPawn);
        }
    }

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

event PreBeginPlay()
{
    Super.PreBeginPlay();
    Spawn(class'BloodNotify');
    Spawn(class'UTron.caLitPlayers');
    // Spawn(class'UTron.RadarHUDMutator'); // Disabled rogue radar HUD widget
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
    DefaultWeapon=Class'UTron.DeadlyDisc'
    HUDType=Class'UTron.UTronHUD'
    ScoreBoardType=Class'UTron.UTronTournamentScoreBoard'
    MapListType=Class'UTron.DDAMaplist'
    MapPrefix="DDA"
    BeaconName="DDA"
    GameName="Deadly Disc Combat"
    bAlwaysForceRespawn=True
    bPauseable=False
    bDeathMatch=True
    bNoMonsters=True
    FragLimit=25
    TimeLimit=15
    TourneyMessage="Greetings Program!"
    StartUpMessage="Welcome to the Grid. May the User protect you."
}
