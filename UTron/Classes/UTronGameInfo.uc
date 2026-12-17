// ====================================================================
//  UTron.UTronGameInfo
//  Clean-Core v2.0 FFA Deadly Disc Combat Base Gametype.
// ====================================================================
class UTronGameInfo extends DeathMatchPlus
    config(UTronProject);

#exec OBJ LOAD FILE=..\Sounds\UTronAIvoice.uax PACKAGE=UTronAIvoice
#exec OBJ LOAD FILE=..\Sounds\UTronVoice.uax PACKAGE=UTronVoice
#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax PACKAGE=UTronMedia1

event PreBeginPlay()
{
    local Mutator RepMut, ChatMut;

    Super.PreBeginPlay();
    Spawn(class'BloodNotify');
    Spawn(class'UTron.caLitPlayers');

    RepMut = Spawn(class'UTron.UTronWeaponReplaceMutator');
    if (RepMut != None && BaseMutator != None)
        BaseMutator.AddMutator(RepMut);

    ChatMut = Spawn(class'UTron.UTronChatMutator');
    if (ChatMut != None)
    {
        if (BaseMutator != None)
            BaseMutator.AddMutator(ChatMut);
        RegisterMessageMutator(ChatMut);
    }
}

function AddDefaultInventory(Pawn PlayerPawn)
{
    local Weapon NewWeapon;
    local Inventory Inv, NextInv;

    if (PlayerPawn == None || PlayerPawn.IsA('Spectator'))
        return;

    for (Inv = PlayerPawn.Inventory; Inv != None; Inv = NextInv)
    {
        NextInv = Inv.Inventory;
        if (Inv.IsA('ImpactHammer') || Inv.IsA('Enforcer') || Inv.IsA('Translocator'))
        {
            PlayerPawn.DeleteInventory(Inv);
            Inv.Destroy();
        }
    }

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
        if (PlayerPawn(PlayerPawn) != None)
            PlayerPawn(PlayerPawn).ChangedWeapon();
    }

    if (BaseMutator != None)
        BaseMutator.ModifyPlayer(PlayerPawn);
}

function bool RestartPlayer(Pawn aPlayer)
{
    local bool bSuccess;

    bSuccess = Super.RestartPlayer(aPlayer);
    if (bSuccess && aPlayer != None && !aPlayer.IsA('Spectator'))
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
    ScoreBoardType=Class'UTron.UTronFFAScoreBoard'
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
    StartUpMessage="Welcome to the Grid. May the Users protect you."
}
