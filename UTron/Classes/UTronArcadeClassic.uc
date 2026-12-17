// ====================================================================
//  UTron.UTronArcadeClassic
//  Clean-Core v2.0 4-Discipline Arcade Ruleset & I/O Tower Hub Mode.
// ====================================================================
class UTronArcadeClassic extends UTronArcadeGame
    config(UTronProject);

var() int StageScore[4];
var int CurrentStage;
var string StageNames[4];

event PostBeginPlay()
{
    local string MapUpper;
    local Mutator RepMut;
    local UTronMCPCoreBoss ExistingMCP;
    local NavigationPoint Nav;
    local Teleporter T;
    local string DestURLs[4];
    local int PortalIdx;
    local PlayerStart FirstPS;
    local UTronIOPort ReturnPort;

    Super.PostBeginPlay();

    RepMut = Spawn(class'UTron.UTronWeaponReplaceMutator');
    if (RepMut != None && BaseMutator != None)
        BaseMutator.AddMutator(RepMut);

    DestURLs[0] = "UTron-Tank-IOTower-42?Game=UTron.TankGame";
    DestURLs[1] = "UTron-LC-LightCycleGrid?Game=UTron.LightCycleGame";
    DestURLs[2] = "DOT-gridbug?Game=UTron.UTronArcadeClassic";
    DestURLs[3] = "UTron-AST-UTron-Beta-CommandCenter?Game=UTron.UTronArcadeClassic";

    MapUpper = Caps(Left(string(Self), InStr(string(Self), ".")));
    if (InStr(MapUpper, "IO-CENTER") >= 0)
    {
        CurrentStage = 0;
        foreach AllActors(class'Engine.Teleporter', T)
        {
            if (InStr(Caps(T.URL), "MESASIMULATION") >= 0)
                T.URL = DestURLs[0];
            else if (InStr(Caps(T.URL), "MULTIDISKARENA") >= 0)
                T.URL = DestURLs[1];
            else if (InStr(Caps(T.URL), "UTRON6") >= 0)
                T.URL = DestURLs[2];
            else if (InStr(Caps(T.URL), "UTRON5") >= 0)
                T.URL = DestURLs[3];
            else if (T.IsA('VisibleTeleporter') && T.URL == "" && PortalIdx < 4)
            {
                T.URL = DestURLs[PortalIdx];
                PortalIdx++;
            }
        }
        Log("[UTronArcadeClassic] Wired 4 I/O Tower discipline portals in UTron-IO-Center2-Beta1.");
    }
    else if (InStr(MapUpper, "TANK") >= 0)
        CurrentStage = 1;
    else if (InStr(MapUpper, "GRIDBUG") >= 0)
        CurrentStage = 2;
    else if (InStr(MapUpper, "COMMAND") >= 0 || InStr(MapUpper, "MCP") >= 0)
        CurrentStage = 3;
    else
        CurrentStage = 0;

    // Provide an I/O Tower Return Gateway on discipline sub-maps
    if (InStr(MapUpper, "IO-CENTER") < 0)
    {
        foreach AllActors(class'Engine.PlayerStart', FirstPS)
            break;
        if (FirstPS != None)
        {
            ReturnPort = Spawn(class'UTron.UTronIOPort', , , FirstPS.Location - vector(FirstPS.Rotation) * 180.0);
            if (ReturnPort != None)
            {
                ReturnPort.PortTitle = "I/O Tower Hub Uplink";
                ReturnPort.DestinationDescription = "Return to Central I/O Tower";
                ReturnPort.URL = "UTron-IO-Center2-Beta1#To-IO?Game=UTron.UTronArcadeClassic";
            }
        }
    }

    stage = CurrentStage + 1;

    // Ensure Stage 3 (MCP Barrier) always features a live Master Control Program Boss
    if (CurrentStage == 3)
    {
        foreach AllActors(class'UTron.UTronMCPCoreBoss', ExistingMCP)
            break;
        if (ExistingMCP == None)
        {
            foreach AllActors(class'Engine.NavigationPoint', Nav)
            {
                if (Nav.IsA('FortStandard') || Nav.IsA('PathNode'))
                {
                    Spawn(class'UTron.UTronMCPCoreBoss', , , Nav.Location + vect(0, 0, 80));
                    break;
                }
            }
        }
    }

    Log("[UTronArcadeClassic] Active Discipline [" $ string(CurrentStage) $ "]: " $ StageNames[CurrentStage]);
}

function StartMatch()
{
    local Sound IntroSnd;

    IntroSnd = Sound(DynamicLoadObject("UTronVoice.MCP.MCPGameGrid", class'Sound'));
    if (IntroSnd != None)
        PlaySound(IntroSnd, SLOT_Misc, 14.0, True);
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
    if (CurrentStage == 1)
        GiveWeapon(PlayerPawn, "UTron.TankGun");
    else if (CurrentStage == 2 || CurrentStage == 3)
        GiveWeapon(PlayerPawn, "UTron.MPLP");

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

function scorepoints(Pawn Killer, int Points)
{
    if (CurrentStage >= 0 && CurrentStage < 4 && Points > 0)
        StageScore[CurrentStage] += Points;
    Super.scorepoints(Killer, Points);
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
    StageNames(0)="Light Cycle Arena"
    StageNames(1)="Tank Battle Grid"
    StageNames(2)="Gridbug Hive"
    StageNames(3)="MCP Core Boss Level"
    StartLives=3
    PointsPerNewLife=10000
    maxcombatants=4
    FragLimit=0
    TimeLimit=0
    bChangeLevels=True
    ScoreBoardType=Class'UTron.ArcadeHiScoreBoard'
    HUDType=Class'UTron.UTronHUD'
    MapListType=Class'UTron.ArcadeMaplist'
    MapPrefix="UTron"
    BeaconName="ARC"
    GameName="UTron Arcade Classic"
}
