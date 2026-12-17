// ====================================================================
//  UTron.LightCycleGame
//  Clean-Core v2.0 90-Degree Orthogonal Light Cycle Arena Gametype.
//  Features working UTronCycleBot CPU riders (CRIT-04) & valid audio cues.
// ====================================================================
class LightCycleGame extends TeamGamePlus
    config(UTronProject);

#exec TEXTURE IMPORT NAME=WallBlueTexture FILE=Textures\BlueTexture.pcx GROUP=Skins LODSET=2
#exec TEXTURE IMPORT NAME=WallRedTexture FILE=Textures\RedTexture.pcx GROUP=Skins LODSET=2
#exec TEXTURE IMPORT NAME=WallGreenTexture FILE=Textures\GreenTexture.pcx GROUP=Skins LODSET=2
#exec TEXTURE IMPORT NAME=WallYellowTexture FILE=Textures\YellowTexture.pcx GROUP=Skins LODSET=2

var bool bPause;
var() config bool bAllowWallToggle;
var Texture WallTexture[4], TeamCycleSkins[4];

event PreBeginPlay()
{
    Super.PreBeginPlay();
    EnsureMultiRiderStarts();
}

function EnsureMultiRiderStarts()
{
    local PlayerStart PS, BasePS, NewPS;
    local int Count, i;
    local vector Offsets[7], Candidate;

    foreach AllActors(class'Engine.PlayerStart', PS)
    {
        if (BasePS == None)
            BasePS = PS;
        Count++;
    }
    if (BasePS == None || Count >= 4)
        return;

    Offsets[0] = vect(400, 0, 0);
    Offsets[1] = vect(-400, 0, 0);
    Offsets[2] = vect(0, 400, 0);
    Offsets[3] = vect(0, -400, 0);
    Offsets[4] = vect(400, 400, 0);
    Offsets[5] = vect(-400, 400, 0);
    Offsets[6] = vect(400, -400, 0);

    for (i = 0; i < 7 && Count < 8; i++)
    {
        Candidate = BasePS.Location + Offsets[i];
        if (FastTrace(Candidate, BasePS.Location))
        {
            NewPS = Spawn(class'Engine.PlayerStart', , , Candidate, BasePS.Rotation);
            if (NewPS != None)
            {
                NewPS.TeamNumber = byte(Count % Max(1, MaxTeams));
                Count++;
            }
        }
    }
    Log("[LightCycleGame] Auto-expanded PlayerStarts to " $ string(Count) $ " bays.");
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
    local string InClass, InTeam;

    InClass = ParseOption(Options, "Class");
    InTeam = ParseOption(Options, "Team");

    if (!ClassIsChildOf(SpawnClass, class'Spectator') && class<CyclePawn>(SpawnClass) == None)
        SpawnClass = class'CyclePawn';

    NewPlayer = Super.Login(Portal, Options, Error, SpawnClass);

    if (CyclePawn(NewPlayer) != None)
    {
        CyclePawn(NewPlayer).OriginalPlayerClass = InClass;
        if (InTeam != "")
            CyclePawn(NewPlayer).OriginalPlayerTeam = byte(InTeam);
        else if (InClass ~= "UTron.Guard" || InClass ~= "UTron.Sark" || InClass ~= "Guard" || InClass ~= "Sark")
            CyclePawn(NewPlayer).OriginalPlayerTeam = 0;
        else
            CyclePawn(NewPlayer).OriginalPlayerTeam = 1;
        CyclePawn(NewPlayer).setTeamSkin();
    }

    return NewPlayer;
}

function PlayTeleportEffect(Actor Incoming, bool bOut, bool bSound)
{
    local PawnTeleportEffect PTE;
    local Sound SpawnSnd, EngineSnd;

    if (bRequireReady && Countdown > 0)
        return;

    if (Incoming != None && Incoming.bIsPawn && Incoming.Mesh != None && bSound)
    {
        PTE = Spawn(class'PawnTeleportEffect', Incoming, , Incoming.Location, Incoming.Rotation);
        if (PTE != None)
        {
            PTE.Initialize(Pawn(Incoming), bOut);
            SpawnSnd = Sound(DynamicLoadObject("UTronMedia1.SFX.SFXspawn", class'Sound'));
            if (SpawnSnd != None)
                PTE.PlaySound(SpawnSnd, SLOT_None, 10.0);
        }
        EngineSnd = Sound(DynamicLoadObject("UTronMedia1.Cycle.CYCLEstart", class'Sound'));
        if (EngineSnd != None)
            Incoming.PlaySound(EngineSnd, SLOT_Interact, 10.0);
    }
}

function AddDefaultInventory(Pawn PlayerPawn)
{
}

function bool AddBot()
{
    local NavigationPoint StartSpot;
    local UTronCycleBot NewCycleBot;
    local byte BotTeam;

    BotTeam = byte(NumBots % Max(1, MaxTeams));
    StartSpot = FindPlayerStart(None, BotTeam);
    if (StartSpot == None)
        return False;

    NewCycleBot = Spawn(class'UTron.UTronCycleBot', , , StartSpot.Location, StartSpot.Rotation);
    if (NewCycleBot == None)
        return False;

    NumBots++;
    if (NewCycleBot.PlayerReplicationInfo != None)
    {
        NewCycleBot.PlayerReplicationInfo.PlayerID = CurrentID++;
        NewCycleBot.PlayerReplicationInfo.Team = BotTeam;
        NewCycleBot.PlayerReplicationInfo.PlayerName = "GridRider_" $ string(NumBots);
    }
    NewCycleBot.OriginalPlayerTeam = BotTeam;
    AlignCycleOnGrid(NewCycleBot);
    NewCycleBot.GotoState('AICycleActive');
    return True;
}

function AlignCycleOnGrid(CyclePawn Rider)
{
    local vector NewLocation, ToCenter, HitLoc, HitNorm;
    local rotator NewRot;
    local Actor HitActor;

    if (Rider == None)
        return;

    NewLocation = Rider.Location;
    NewLocation.X = int(Rider.Location.X / 50.0) * 50.0;
    NewLocation.Y = int(Rider.Location.Y / 50.0) * 50.0;
    Rider.SetLocation(NewLocation);

    ToCenter = vect(0, 0, 0) - Rider.Location;
    ToCenter.Z = 0;
    NewRot.Pitch = 0;
    NewRot.Roll = 0;
    if (Abs(ToCenter.X) > Abs(ToCenter.Y))
    {
        if (ToCenter.X > 0) NewRot.Yaw = 0;
        else NewRot.Yaw = 32768;
    }
    else
    {
        if (ToCenter.Y > 0) NewRot.Yaw = 16384;
        else NewRot.Yaw = 49152;
    }

    HitActor = Rider.Trace(HitLoc, HitNorm, Rider.Location + vector(NewRot) * 600.0, Rider.Location, True);
    if (HitActor != None)
        NewRot.Yaw = (NewRot.Yaw + 32768) & 65535;

    Rider.SetRotation(NewRot);
    Rider.ViewRotation = NewRot;
    Rider.Velocity = vector(NewRot) * Rider.GroundSpeed;
    Rider.Acceleration = vect(0, 0, 0);
    Rider.bDontDropWallThisTick = True;
    Rider.DistanceTravelledSinceLastTurn = 0;
    Rider.LastWallSpot = Rider.Location - vector(NewRot) * 55.0;
    Rider.PrePivot = vect(0, 0, -14.0);
    Rider.setTeamSkin();
}

function bool RestartPlayer(Pawn aPlayer)
{
    local bool bFoundStart;

    bFoundStart = Super.RestartPlayer(aPlayer);
    if (CyclePawn(aPlayer) != None)
        AlignCycleOnGrid(CyclePawn(aPlayer));
    return bFoundStart;
}

defaultproperties
{
    bPause=False
    bAllowWallToggle=True
    WallTexture(0)=Texture'UTron.Skins.WallRedTexture'
    WallTexture(1)=Texture'UTron.Skins.WallBlueTexture'
    WallTexture(2)=Texture'UTron.Skins.WallGreenTexture'
    WallTexture(3)=Texture'UTron.Skins.WallYellowTexture'
    TeamCycleSkins(0)=Texture'UTron.Skins.JLightCycleR_01'
    TeamCycleSkins(1)=Texture'UTron.Skins.JLightCycleB_01'
    TeamCycleSkins(2)=Texture'UTron.Skins.JLightCycleG_01'
    TeamCycleSkins(3)=Texture'UTron.Skins.JLightCycleY_01'
    MaxTeams=4
    GoalTeamScore=15.000000
    MaxTeamSize=4
    MinPlayers=2
    FragLimit=0
    TimeLimit=10
    bChangeLevels=True
    StartUpMessage="Transport to Light Cycle Grid complete!"
    TourneyMessage="Greetings Program!"
    WaitingMessage1="Waiting for other transport signals."
    MaxCommanders=0
    InitialBots=2
    bNoMonsters=True
    HUDType=Class'UTron.LightCycleHUD'
    ScoreBoardType=Class'UTron.UTronTeamScoreBoard'
    MapListType=Class'UTron.DMLCMaplist'
    MapPrefix="UTron-LC"
    BeaconName="LC"
    GameName="Light Cycle Arena"
    MaxPlayers=8
    ServerLogName="UTronServer.log"
    bLocalLog=True
    bWorldLog=True
}
