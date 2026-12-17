// ====================================================================
//  UTron.UTronRedigitized
//  Clean-Core v2.0 Single-Player / Co-Op RPG Storyline & Open-World Hub.
//  Auto-starts REDIG_01..05 campaign, hooks live TcpLink AIML chat,
//  seeds sector objective triggers if absent, and uses UTronFFAScoreBoard.
// ====================================================================
class UTronRedigitized extends UTronGameInfo
    config(UTronProject);

var UTronQuestManager QuestManager;
var UTronAIMLBridge AIMLBridge;
var config string ActiveSectorName;

event PreBeginPlay()
{
    Super.PreBeginPlay();

    QuestManager = Spawn(class'UTron.UTronQuestManager');
    AIMLBridge = Spawn(class'UTron.UTronAIMLBridge');
    Spawn(class'UTron.UTronLivingTileManager');

    EnsureSectorPortalsAndStarts();
    EnsureCampaignTriggersInSector();

    Log("[UTronRedigitized] RPG Open-World Hub initialized (" $ ActiveSectorName $ ").");
}

function EnsureSectorPortalsAndStarts()
{
    local Teleporter T;
    local PlayerStart PS, BasePS, NewPS;
    local NavigationPoint Nav;
    local int StartCount;

    // Repair legacy DM-UTron-IO-Center2-Beta1/To-Io typo in UTron-BootSector-1 (MAP-06)
    foreach AllActors(class'Engine.Teleporter', T)
    {
        if (InStr(Caps(T.URL), "DM-UTRON-IO-CENTER2-BETA1") >= 0)
            T.URL = "UTron-IO-Center2-Beta1#To-IO?Game=UTron.UTronArcadeClassic";
    }

    // Expand single-PlayerStart hub maps (e.g. DC-UTron-Cyberic-SECTOR4b) for Co-Op play (MAP-06)
    foreach AllActors(class'Engine.PlayerStart', PS)
    {
        if (BasePS == None)
            BasePS = PS;
        StartCount++;
    }
    if (BasePS != None && StartCount < 4)
    {
        foreach AllActors(class'Engine.NavigationPoint', Nav)
        {
            if (Nav.IsA('PathNode') && VSize(Nav.Location - BasePS.Location) > 160.0
                && VSize(Nav.Location - BasePS.Location) < 1800.0)
            {
                NewPS = Spawn(class'Engine.PlayerStart', , , Nav.Location + vect(0, 0, 16), BasePS.Rotation);
                if (NewPS != None)
                {
                    StartCount++;
                    if (StartCount >= 8)
                        break;
                }
            }
        }
    }
}

function EnsureCampaignTriggersInSector()
{
    local UTronQuestTrigger Existing;
    local NavigationPoint Nav;
    local name StageTags[5];
    local int Count;

    foreach AllActors(class'UTron.UTronQuestTrigger', Existing)
        return;

    StageTags[0] = 'Sector4_Lab';
    StageTags[1] = 'Vehicle_Depot';
    StageTags[2] = 'Outer_Highway';
    StageTags[3] = 'IOPipeline_Entrance';
    StageTags[4] = 'MCP_CoreEscape';

    // Distribute campaign waypoints across sector navigation landmarks so any RPG map is playable end-to-end
    foreach AllActors(class'Engine.NavigationPoint', Nav)
    {
        if (Nav.IsA('ControlPoint') || Nav.IsA('Teleporter') || (Nav.IsA('PathNode') && (Rand(12) == 0)))
        {
            Existing = Spawn(class'UTron.UTronQuestTrigger', , StageTags[Count], Nav.Location);
            if (Existing != None)
            {
                Existing.ObjectiveTag = StageTags[Count];
                if (Count == 1)
                    Spawn(class'UTron.UTronDigitronCar', , , Nav.Location + vect(80, 0, 10));
                Count++;
                if (Count >= 5)
                    break;
            }
        }
    }
}

event PlayerPawn Login
(
    string Portal,
    string Options,
    out string Error,
    class<PlayerPawn> SpawnClass
)
{
    local PlayerPawn NewPlayer;

    NewPlayer = Super.Login(Portal, Options, Error, SpawnClass);
    if (NewPlayer != None)
    {
        NewPlayer.ClientMessage("=== UTron Redigitized: " $ ActiveSectorName $ " ===");
        NewPlayer.ClientMessage("Type 'mutate quest' to view objectives or chat to query the I/O Tower AI.");
        if (QuestManager != None)
            QuestManager.ResumeOrStartCampaign(NewPlayer);
    }
    return NewPlayer;
}

defaultproperties
{
    ActiveSectorName="Sector 4 Metropolis Grid"
    DefaultWeapon=Class'UTron.DeadlyDisc'
    HUDType=Class'UTron.UTronHUD'
    ScoreBoardType=Class'UTron.UTronFFAScoreBoard'
    MapListType=Class'UTron.RedigitizedMaplist'
    MapPrefix="DC"
    BeaconName="REDIG"
    GameName="UTron Redigitized"
    bAlwaysForceRespawn=True
    bPauseable=True
    bDeathMatch=False
    bNoMonsters=False
    FragLimit=0
    TimeLimit=0
}
