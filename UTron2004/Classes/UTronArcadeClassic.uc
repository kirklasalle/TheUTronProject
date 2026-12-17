//=============================================================================
// UTronArcadeClassic (UT2004)
// Clean-Core v2.0 1982 Arcade Simulation: 90-Degree Light Cycles & Recognizers.
// Spawns UTronLightCycle vehicles near PlayerStarts and plays MCP intro audio!
//=============================================================================
class UTronArcadeClassic extends xDeathMatch;

event PostBeginPlay()
{
    local NavigationPoint Nav;
    local UTronLightCycle ExistingCycle;
    local int SpawnedCount;

    Super.PostBeginPlay();

    foreach AllActors(class'UTronLightCycle', ExistingCycle)
        SpawnedCount++;

    if (SpawnedCount == 0)
    {
        for (Nav = Level.NavigationPointList; Nav != None && SpawnedCount < 6; Nav = Nav.NextNavigationPoint)
        {
            if (PlayerStart(Nav) != None)
            {
                Spawn(class'UTronLightCycle',,, Nav.Location + vector(Nav.Rotation) * 180.0 + vect(0,0,24), Nav.Rotation);
                SpawnedCount++;
            }
        }
    }
}

function StartMatch()
{
    Super.StartMatch();
    PlaySound(Sound'UTron2004.MCPGameGrid', SLOT_Talk, 2.0,, 2000.0);
}

defaultproperties
{
    bAllowVehicles=True
    DefaultPlayerClassName="XGame.xPawn"
    ScoreBoardType="XInterface.ScoreBoardDeathMatch"
    HUDType="XInterface.HudCDeathMatch"
    MapPrefix="ONS"
    BeaconName="ARC"
    GameName="UTron Arcade: Classic"
    Description="1982 Arcade Simulation: 90-degree orthogonal Light Cycles, Recognizers, and planar Light Walls. Battle on the Game Grid to derez the MCP enforcers."
    MutatorClass="UTron2004.UTronMutator"
}
