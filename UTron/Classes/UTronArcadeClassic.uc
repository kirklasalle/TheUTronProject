// ====================================================================
//  Class:  UTron.UTronArcadeClassic
//  Parent: UTron.UTronArcadeGame
//
//  -=ViRTUAL INTERACTiVE=-
//  UTron Arcade Classic - 4 Directional Game Choice Ruleset
//  Faithful Total Conversion reproduction of the original Tron arcade:
//  - Light Cycles: 90-degree tactical arena navigation & wall cutoffs
//  - Battle Tanks: Tactical turret combat against enemy tanks
//  - Gridbugs: Rapid deactivation & swarm survival
//  - MCP Core: Boss battle penetrating the spinning shield wall
// ====================================================================

class UTronArcadeClassic extends UTronArcadeGame
    config(UTronProject);

var() int StageScore[4];
var int CurrentStage;
var string StageNames[4];

event PostBeginPlay()
{
    Super.PostBeginPlay();
    Log("=================================================");
    Log("  UTron Arcade Classic Initialized");
    Log("  Four Disciplines: LightCycles, Tanks, Gridbug, MCP Core");
    Log("=================================================");
}

function StartMatch()
{
    // Play authentic MCP entrance audio
    PlaySound(Sound(DynamicLoadObject("UTronVoice.MCP.MCPGameGrid", class'Sound')), SLOT_Misc, 14.0, true);
    Super.StartMatch();
}

function AddDefaultInventory(pawn PlayerPawn)
{
    local Weapon NewWeapon;
    local Inventory Inv, NextInv;

    if (PlayerPawn.IsA('Spectator') || (bRequireReady && (CountDown > 0)))
        return;

    // Clear standard UT weapons
    for (Inv = PlayerPawn.Inventory; Inv != None; Inv = NextInv)
    {
        NextInv = Inv.Inventory;
        if (Inv.IsA('ImpactHammer') || Inv.IsA('Enforcer') || Inv.IsA('Translocator'))
        {
            PlayerPawn.DeleteInventory(Inv);
            Inv.Destroy();
        }
    }

    // Default weapons based on current active stage
    GiveWeapon(PlayerPawn, "UTron.DeadlyDisc");
    GiveWeapon(PlayerPawn, "UTron.TankGun");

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
      MapPrefix="DOT"
      BeaconName="ARC"
      GameName="UTron Arcade Classic"
}

