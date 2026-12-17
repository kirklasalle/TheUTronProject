// ====================================================================
//  UTron.TankGame
//  Clean-Core v2.0 Battle Tank Labyrinth Gametype.
//  Fixes Self.SetLocation bug, SpawnClass check, & CPU UTronTankBot spawning.
// ====================================================================
class TankGame extends TeamGamePlus
    config(UTronProject);

var bool bPause;

event PostBeginPlay()
{
    local PlayerStart FirstPS;
    local UTronIOPort ReturnPort;

    Super.PostBeginPlay();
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

event PlayerPawn Login
(
    string Portal,
    string Options,
    out string Error,
    class<PlayerPawn> SpawnClass
)
{
    if (!ClassIsChildOf(SpawnClass, class'Spectator') && class<TankMesh>(SpawnClass) == None)
        SpawnClass = class'TankMesh';

    return Super.Login(Portal, Options, Error, SpawnClass);
}

function AddDefaultInventory(Pawn PlayerPawn)
{
    local Weapon W;

    if (PlayerPawn == None || PlayerPawn.IsA('Spectator') || (bRequireReady && CountDown > 0))
        return;

    GiveWeapon(PlayerPawn, "UTron.TankGun");
    GiveWeapon(PlayerPawn, "UTron.DeadlyDisc");

    W = Weapon(PlayerPawn.FindInventoryType(class'UTron.TankGun'));
    if (W != None)
    {
        PlayerPawn.Weapon = W;
        PlayerPawn.PendingWeapon = None;
        W.Instigator = PlayerPawn;
        W.BringUp();
        if (PlayerPawn(PlayerPawn) != None)
            PlayerPawn(PlayerPawn).ChangedWeapon();
    }
}

function bool AddBot()
{
    local NavigationPoint StartSpot;
    local UTronTankBot NewTankBot;
    local byte BotTeam;

    BotTeam = byte(NumBots % Max(1, MaxTeams));
    StartSpot = FindPlayerStart(None, BotTeam);
    if (StartSpot == None)
        return False;

    NewTankBot = Spawn(class'UTron.UTronTankBot', , , StartSpot.Location, StartSpot.Rotation);
    if (NewTankBot == None)
        return False;

    NumBots++;
    if (NewTankBot.PlayerReplicationInfo != None)
    {
        NewTankBot.PlayerReplicationInfo.PlayerID = CurrentID++;
        NewTankBot.PlayerReplicationInfo.Team = BotTeam;
        NewTankBot.PlayerReplicationInfo.PlayerName = "MCP_Tank_" $ string(NumBots);
    }
    AddDefaultInventory(NewTankBot);
    return True;
}

function bool RestartPlayer(Pawn aPlayer)
{
    local bool bFoundStart;

    bFoundStart = Super.RestartPlayer(aPlayer);
    if (bFoundStart && aPlayer != None && !aPlayer.IsA('Spectator'))
    {
        aPlayer.Health = aPlayer.Default.Health;
        if (TankMesh(aPlayer) != None)
            TankMesh(aPlayer).ApplyTankTeamSkin();
        AddDefaultInventory(aPlayer);
    }
    return bFoundStart;
}

defaultproperties
{
    bPause=False
    MaxTeams=4
    GoalTeamScore=20.000000
    MinPlayers=2
    FragLimit=0
    TimeLimit=12
    bChangeLevels=True
    StartUpMessage="Transport to Battle Tank Grid complete!"
    TourneyMessage="Greetings Program!"
    WaitingMessage1="Waiting for other transport signals."
    MaxCommanders=0
    InitialBots=3
    bNoMonsters=False
    HUDType=Class'UTron.UTronTeamHUD'
    ScoreBoardType=Class'UTron.UTronTeamScoreBoard'
    MapListType=Class'UTron.ArcadeMaplist'
    MapPrefix="UTron-Tank"
    BeaconName="TNK"
    GameName="Tank Battle Arena"
    MaxPlayers=8
    ServerLogName="UTronServer.log"
    bLocalLog=True
    bWorldLog=True
}
