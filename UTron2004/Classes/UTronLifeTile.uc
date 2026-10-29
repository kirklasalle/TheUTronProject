//=============================================================================
// UTronLifeTile
// Unreal Tournament 2004 Port of Robin Bussell's Living Grid Automata Cell.
// Acts as a single cell within an N x M Conway's Game of Life matrix.
// Shifts dynamically between Alive, Dead, WaitAlive, WaitDead, and Spinout states.
// When players walk on or shoot an active tile, it destabilizes or alters state.
//=============================================================================
class UTronLifeTile extends Actor
    placeable;

var int LatentDamage;
var int NeighborCount;
var bool bOldState;
var bool bInvulnerable;
var bool bLocatedNeighbors;
var UTronLifeTile Neighbors[8];
var int NumNeighbors;
var() float SearchRadius;
var() float AliveBrightness;
var() float DeadBrightness;
var() float DamageThreshold;
var rotator SpinRate;

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    LatentDamage = 0;
}

function int CountLiveNeighbors()
{
    local int Lives, i;
    local UTronLifeTile Nearby;

    if (!bLocatedNeighbors)
    {
        i = 0;
        foreach RadiusActors(class'UTronLifeTile', Nearby, SearchRadius)
        {
            if (Nearby != self && i < 8)
            {
                Neighbors[i] = Nearby;
                i++;
            }
        }
        bLocatedNeighbors = true;
        NumNeighbors = i;
    }

    Lives = 0;
    for (i = 0; i < NumNeighbors; i++)
    {
        if (Neighbors[i] != None && Neighbors[i].IsInState('Alive'))
        {
            Lives++;
        }
    }
    return Lives;
}

function TakeDamage(int Damage, Pawn EventInstigator, vector HitLocation, vector Momentum, class<DamageType> DamageType)
{
    Super.TakeDamage(Damage, EventInstigator, HitLocation, Momentum, DamageType);

    if (!bInvulnerable && Damage >= DamageThreshold)
    {
        GotoState('Dead');
    }
}

auto state Dead
{
    function Trigger(Actor Other, Pawn EventInstigator)
    {
        NeighborCount = CountLiveNeighbors();
        // Conway Reproduction Rule: exactly 3 live neighbors -> births new live cell
        if (NeighborCount == 3)
        {
            GotoState('WaitAlive');
        }
        else
        {
            GotoState('WaitDead');
        }
    }

Begin:
    AmbientGlow = byte(DeadBrightness);
    bOldState = false;
}

state Alive
{
    function Trigger(Actor Other, Pawn EventInstigator)
    {
        NeighborCount = CountLiveNeighbors();
        // Conway Survival Rule: 2 or 3 live neighbors -> survives; else dies from under/over-population
        if (NeighborCount < 2 || NeighborCount > 3)
        {
            GotoState('WaitDead');
        }
        else
        {
            GotoState('WaitAlive');
        }
    }

    function Touch(Actor Other)
    {
        // Shifting tile physics: walking on alive tile can trigger spinout or destabilization
        if (xPawn(Other) != None && FRand() < 0.15)
        {
            GotoState('Spinout');
        }
    }

Begin:
    AmbientGlow = byte(AliveBrightness);
    bOldState = true;
}

state WaitAlive
{
    function Trigger(Actor Other, Pawn EventInstigator)
    {
        GotoState('Alive');
    }
}

state WaitDead
{
    function Trigger(Actor Other, Pawn EventInstigator)
    {
        GotoState('Dead');
    }
}

state Spinout
{
    function Tick(float DeltaTime)
    {
        local rotator R;
        R = Rotation;
        R.Yaw += int(32768.0 * DeltaTime);
        SetRotation(R);
    }

Begin:
    Sleep(1.2);
    GotoState('Dead');
}

defaultproperties
{
    DrawType=DT_StaticMesh
    StaticMesh=StaticMesh'XGame_rc.BallMesh'
    DrawScale=1.000000
    SearchRadius=320.000000
    AliveBrightness=255.000000
    DeadBrightness=30.000000
    DamageThreshold=20.000000
    bCollideActors=True
    bBlockActors=True
    bBlockPlayers=True
    bWorldGeometry=True
    bStatic=False
    bNoDelete=True
    bUnlit=True
}
