// ====================================================================
//  UTron.UTronDDA
//  Clean-Core v2.0 4-Faction Deadly Disc Arena Gametype.
//  Remediates CRIT-01 (working team/player scoring, derez FX, & clean match end)
//  and MAP-05 (automatic UTronWeaponReplaceMutator on community maps).
// ====================================================================
class UTronDDA extends TeamGamePlus
    config(UTronProject);

#exec OBJ LOAD FILE=..\Sounds\UTronAIvoice.uax PACKAGE=UTronAIvoice
#exec OBJ LOAD FILE=..\Sounds\UTronVoice.uax PACKAGE=UTronVoice
#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax PACKAGE=UTronMedia1

event PreBeginPlay()
{
    local Mutator RepMut;

    Super.PreBeginPlay();
    bRequireReady = False;
    bSpawnInTeamArea = False;
    Spawn(class'BloodNotify');
    Spawn(class'UTron.caLitPlayers');

    RepMut = Spawn(class'UTron.UTronWeaponReplaceMutator');
    if (RepMut != None && BaseMutator != None)
        BaseMutator.AddMutator(RepMut);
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

function PlayTeleportEffect(Actor Incoming, bool bOut, bool bSound)
{
    local UTronSpawnEffect PTE;

    if (bRequireReady && Countdown > 0)
        return;

    if (Incoming != None && Incoming.bIsPawn && Incoming.Mesh != None && bSound)
    {
        PTE = Spawn(class'UTronSpawnEffect', Incoming, , Incoming.Location, Incoming.Rotation);
        if (PTE != None)
        {
            PTE.Initialize(Pawn(Incoming), bOut);
            PTE.PlaySound(Sound'UTronMedia1.SFX.SFXspawn', , 10.0);
        }
    }
}

function bool RestartPlayer(Pawn aPlayer)
{
    local Bot B;
    local bool bSuccess;

    if (aPlayer == None)
        return False;

    aPlayer.DamageScaling = aPlayer.Default.DamageScaling;
    B = Bot(aPlayer);
    if (B != None && Level.NetMode != NM_Standalone && TooManyBots())
    {
        aPlayer.Destroy();
        return False;
    }

    bSuccess = Super.RestartPlayer(aPlayer);
    if (bSuccess && aPlayer != None && !aPlayer.IsA('Spectator'))
    {
        aPlayer.Health = aPlayer.Default.Health;
        aPlayer.bHidden = False;
        AddDefaultInventory(aPlayer);
    }
    return bSuccess;
}

function SpawnDerezFX(Pawn Other)
{
    local DIGEffect Effect;
    local TranslocOutEffect Effect2;
    local DerezBody Body;
    local int i;

    if (Other == None || Other.Mesh == None)
        return;

    Body = Spawn(class'DerezBody', , , Other.Location, Other.Rotation);
    if (Body != None)
    {
        Body.Mesh = Other.Mesh;
        Body.AnimSequence = Other.AnimSequence;
        Body.AnimFrame = Other.AnimFrame;
        Body.AnimRate = 0;
        Body.DrawType = Other.DrawType;
        for (i = 0; i < 4; i++)
            Body.MultiSkins[i] = Other.MultiSkins[i];
        Body.bMeshCurvy = Other.bMeshCurvy;
        Body.bMeshEnviroMap = Other.bMeshEnviroMap;
        Body.Skin = Other.Skin;
        Body.Texture = Other.Texture;
        Body.Fatness = Other.Fatness;
        Body.DrawScale = Other.DrawScale;
    }

    Effect = Spawn(class'DIGEffect', , , Other.Location, Other.Rotation);
    if (Effect != None)
    {
        Effect.Mesh = Other.Mesh;
        Effect.AnimFrame = Other.AnimFrame;
        Effect.AnimSequence = Other.AnimSequence;
    }

    Effect2 = Spawn(class'TranslocOutEffect', , , Other.Location, Other.Rotation);
    if (Effect2 != None)
    {
        Effect2.Mesh = Other.Mesh;
        Effect2.AnimFrame = Other.AnimFrame;
        Effect2.AnimSequence = Other.AnimSequence;
    }
}

function ScoreKill(Pawn Killer, Pawn Other)
{
    Super.ScoreKill(Killer, Other);
    SpawnDerezFX(Other);
}

function Killed(Pawn Killer, Pawn Other, name DamageType)
{
    if (!bFirstBlood && Killer != None && Other != None && Killer.bIsPlayer && Killer != Other)
    {
        bFirstBlood = True;
        BroadcastLocalizedMessage(class'FirstDerezMessage', 0, Killer.PlayerReplicationInfo);
    }
    Super.Killed(Killer, Other, DamageType);
}

function NotifySpree(Pawn Other, int Num)
{
    local Pawn P;
    local int Idx;

    if (Num == 5) Idx = 0;
    else if (Num == 10) Idx = 1;
    else if (Num == 15) Idx = 2;
    else if (Num == 20) Idx = 3;
    else if (Num == 25) Idx = 4;
    else return;

    for (P = Level.PawnList; P != None; P = P.NextPawn)
    {
        if (TournamentPlayer(P) != None && Other != None)
            P.ReceiveLocalizedMessage(class'UTronKillingSpree', Idx, Other.PlayerReplicationInfo);
    }
}

defaultproperties
{
    bRequireReady=False
    bSpawnInTeamArea=False
    MaxTeams=4
    TeamColor(0)="Warrior Elite"
    TeamColor(1)="Video Warrior"
    TeamColor(2)="ViRUS"
    TeamColor(3)="Hacker"
    GoalTeamScore=30.000000
    TimeLimit=15
    MinPlayers=2
    FragLimit=0
    bChangeLevels=True
    StartUpMessage="Who do you serve: the Programs or the Users?"
    TourneyMessage="Greetings Program!"
    WaitingMessage1="Waiting for boot signals."
    WaitingMessage2="(Use your fire button to boot ready!)"
    CountDownMessage=" cycles until play starts!"
    SingleWaitingMessage="Boot up (Press Fire) to start."
    GameGoal="Derezzes win the match."
    InitialBots=3
    BotConfigType=Class'UTron.UTronBotInfo'
    DeathMessage(0)="derezzed"
    DeathMessage(2)="surged"
    DeathMessage(31)="truncated"
    HeadLossMessage(0)="lost headsector"
    HeadLossMessage(1)="had a bad headsector"
    DeathTerm="derezzed"
    SuicideMessage=" had a sudden general protection fault."
    MaleSuicideMessage=" derezzed his own program."
    FemaleSuicideMessage=" derezzed her own program."
    DefaultWeapon=Class'UTron.DeadlyDisc'
    ScoreBoardType=Class'UTron.UTronTeamScoreBoard'
    BotMenuType="UTronMenu.UTronBotConfigSClient"
    GameUMenuType="UTronMenu.UTronGameMenu"
    MultiplayerUMenuType="UTronMenu.UTronMultiplayerMenu"
    GameOptionsMenuType="UTronMenu.UTronOptionsMenu"
    RulesMenuType="UTronMenu.UTronRulesCWindow"
    HUDType=Class'UTron.UTronTeamHUD'
    MapListType=Class'UTron.DDAMaplist'
    MapPrefix="DDA"
    BeaconName="DDA"
    GameName="Deadly Disc Arena"
    MaxPlayers=16
    MaxCommanders=0
    DeathMessageClass=Class'UTron.UTronDeathMessagePlus'
    DMMessageClass=Class'UTron.UTronDeathMatchMessage'
    ServerLogName="UTronServer.log"
    bLocalLog=True
    bWorldLog=True
}
