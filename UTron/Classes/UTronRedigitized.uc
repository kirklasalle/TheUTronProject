// ====================================================================
//  Class:  UTron.UTronRedigitized
//  Parent: UTron.UTronGameInfo
//
//  -=ViRTUAL INTERACTiVE=-
//  UTron Redigitized - Total Conversion RPG Open World Server HUB
//
//  Complete realization of the envisioned UTron Open World:
//  - Server HUB Concept: Seamless teleportation between interconnected sectors
//  - Robin's Living Tile System: Dynamic reactive circuitry, logic tiles & puzzles
//  - Conversational AI & AIML Bridge: Interactive NPCs & Central Scrutiniser
//  - Canonical Storyline Quest: The Portable Digitizer escape to the Real World
//  - Open-World / Open-Source Modding: Modular quest tables for external authors
// ====================================================================

class UTronRedigitized extends UTronGameInfo
    config(UTronProject);

var UTronQuestManager QuestManager;
var UTronAIMLBridge AIMLBridge;
var config string ActiveSectorName;

event PreBeginPlay()
{
    Super.PreBeginPlay();

    // 1. Initialize Canonical Storyline & Extensible Quest Manager
    QuestManager = Spawn(class'UTron.UTronQuestManager');
    if (QuestManager != None)
        Log("[UTronRedigitized] Storyline Quest Engine online.");

    // 2. Initialize Conversational AI Bridge (Central Scrutiniser & Grid NPCs)
    AIMLBridge = Spawn(class'UTron.UTronAIMLBridge');
    if (AIMLBridge != None)
        Log("[UTronRedigitized] AI/ML Narrative & Dialogue Bridge online.");

    // 3. Initialize Living Tile Logic & Environmental Systems
    Spawn(class'UTron.UTronLivingTileManager');

    // 4. Initialize Multi-Server I/O Port Network
    Spawn(class'UTron.UTronCustomIOPort');

    Log("=================================================");
    Log("  UTron Redigitized (RPG Open World HUB) Initialized");
    Log("  Active Sector: " $ ActiveSectorName);
    Log("  Main Storyline: Escape through I/O Pipeline to Real World");
    Log("=================================================");
}

event playerpawn Login
(
    string Portal,
    string Options,
    out string Error,
    class<playerpawn> SpawnClass
)
{
    local PlayerPawn NewPlayer;

    NewPlayer = Super.Login(Portal, Options, Error, SpawnClass);
    if (NewPlayer != None)
    {
        NewPlayer.ClientMessage("=== UTron Redigitized: " $ ActiveSectorName $ " ===");
        NewPlayer.ClientMessage("Story Quest: Discover the Portable Digitizer & reach the I/O Pipeline.");
        NewPlayer.ClientMessage("Talk to Programs, interact with Living Tiles, and beware MCP Patrols.");
    }
    return NewPlayer;
}

function AddDefaultInventory(pawn PlayerPawn)
{
    local Weapon NewWeapon;
    local Inventory Inv, NextInv;

    if (PlayerPawn.IsA('Spectator') || (bRequireReady && (CountDown > 0)))
        return;

    // Strip generic weapons
    for (Inv = PlayerPawn.Inventory; Inv != None; Inv = NextInv)
    {
        NextInv = Inv.Inventory;
        if (Inv.IsA('ImpactHammer') || Inv.IsA('Enforcer') || Inv.IsA('Translocator'))
        {
            PlayerPawn.DeleteInventory(Inv);
            Inv.Destroy();
        }
    }

    // Equip signature Deadly Disc and defensive gear
    GiveWeapon(PlayerPawn, "UTron.DeadlyDisc");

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
    ActiveSectorName="Sector 4 Metropolis Grid"
    DefaultWeapon=Class'UTron.DeadlyDisc'
    HUDType=Class'UTron.UTronHUD'
    ScoreBoardType=Class'UTron.UTronTournamentScoreBoard'
    MapPrefix="DC"
    BeaconName="REDIG"
    GameName="UTron Redigitized"
    bAlwaysForceRespawn=True
    bPauseable=False
    bDeathMatch=False
    bNoMonsters=False
}

