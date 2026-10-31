// ====================================================================
//  Class:  UTron.UTronLivingTileManager
//  Parent: Engine.Info
//
//  -=ViRTUAL INTERACTiVE=-
//  Robin Bussell's Living Logic Tile & Automata Manager
//  Coordinates synchronized clock ticks, neighbor scans, and cellular
//  automata logic across all 'tile' and 'lifetile' grid components.
// ====================================================================

class UTronLivingTileManager extends Info;

var int TotalTilesManaged;
var int ActiveClockTicks;
var bool bTilesSynchronized;

event PostBeginPlay()
{
    Super.PostBeginPlay();
    SynchronizeGridTiles();
}

function SynchronizeGridTiles()
{
    local tile T;
    local lifetile LT;

    TotalTilesManaged = 0;
    foreach AllActors(class'tile', T)
    {
        TotalTilesManaged++;
        T.neighbourscan();
    }

    foreach AllActors(class'lifetile', LT)
    {
        TotalTilesManaged++;
    }

    bTilesSynchronized = True;
    Log("[UTronLivingTileManager] Synchronized " $ string(TotalTilesManaged) $ " living grid logic tiles.");
}

defaultproperties
{
    bAlwaysRelevant=True
    bTilesSynchronized=False
}

