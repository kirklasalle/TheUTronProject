// ====================================================================
//  UTron.UTronDOT
//  Clean-Core v2.0 Discs of UTron Arcade Gametype (Canonical Map: DOT-$TipTRONicIV).
// ====================================================================
class UTronDOT extends UTronArcadeGame
    config(UTronProject);

#exec AUDIO IMPORT FILE="Sounds\ARCADESFXSpawn.wav" NAME="Newlife" GROUP=vaders

var() int PointsPerKill;
var int TotalKills, NumGhosts;

event PreBeginPlay()
{
    local Mutator RepMut;

    Super.PreBeginPlay();
    RepMut = Spawn(class'UTron.UTronWeaponReplaceMutator');
    if (RepMut != None && BaseMutator != None)
        BaseMutator.AddMutator(RepMut);
}

function StartMatch()
{
    PlaySound(Sound'UTronMedia1.ARCADESarkGameStart', SLOT_Misc, 13.0, True);
    Super.StartMatch();
}

function AddDefaultInventory(Pawn PlayerPawn)
{
    local Weapon NewWeapon;
    local Inventory Inv, NextInv;

    if (PlayerPawn == None || PlayerPawn.IsA('Spectator')
        || PlayerPawn.PlayerRestartState == 'PlayerSpectating'
        || (bRequireReady && CountDown > 0))
    {
        return;
    }

    for (Inv = PlayerPawn.Inventory; Inv != None; Inv = NextInv)
    {
        NextInv = Inv.Inventory;
        if (Inv.IsA('ImpactHammer') || Inv.IsA('Enforcer') || Inv.IsA('Translocator'))
        {
            PlayerPawn.DeleteInventory(Inv);
            Inv.Destroy();
        }
    }

    GiveWeapon(PlayerPawn, "UTron.DeadlyDisc");
    GiveWeapon(PlayerPawn, "UTron.JaiLai");

    NewWeapon = Weapon(PlayerPawn.FindInventoryType(class'UTron.DeadlyDisc'));
    if (NewWeapon != None)
    {
        PlayerPawn.Weapon = NewWeapon;
        PlayerPawn.PendingWeapon = None;
        NewWeapon.Instigator = PlayerPawn;
        NewWeapon.BringUp();
        if (PlayerPawn(PlayerPawn) != None)
            PlayerPawn(PlayerPawn).ChangedWeapon();
    }
}

function Killed(Pawn Killer, Pawn Other, name DamageType)
{
    if (Killer != None && Killer != Other)
    {
        TotalKills++;
        scorepoints(Killer, PointsPerKill);
    }
    Super.Killed(Killer, Other, DamageType);
}

function bool RestartPlayer(Pawn aPlayer)
{
    local bool bSuccess;

    bSuccess = Super.RestartPlayer(aPlayer);
    if (bSuccess && aPlayer != None && !aPlayer.IsA('Spectator')
        && aPlayer.PlayerRestartState != 'PlayerSpectating')
    {
        aPlayer.Health = aPlayer.Default.Health;
        aPlayer.bHidden = False;
        AddDefaultInventory(aPlayer);
    }
    return bSuccess;
}

defaultproperties
{
    PointsPerKill=250
    PointsPerNewLife=2500
    StartLives=3
    bScoreTeamKills=False
    bHighDetailGhosts=False
    maxcombatants=4
    WaitTimeout=10
    FriendlyFireScale=1.000000
    MaxTeams=4
    GoalTeamScore=10.000000
    FragLimit=0
    TimeLimit=10
    bUseTranslocator=False
    TourneyMessage="Greetings Program!"
    MaxCommanders=0
    bNoMonsters=True
    ScoreBoardType=Class'UTron.UTronDOTScoreBoard'
    HUDType=Class'UTron.UTronHUD'
    BotMenuType="UTronMenu.UTronBotConfigSClient"
    RulesMenuType="UTronMenu.UTronRulesCWindow"
    MapListType=Class'UTron.DOTMaplist'
    MapPrefix="DOT"
    BeaconName="DOT"
    GameName="Discs of UTron Arcade"
}
