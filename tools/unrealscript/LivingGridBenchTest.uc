class LivingGridBenchTest extends Mutator;

var lifetile Grid[36];
var LifeTileClock Clock;
var GPinfo SyncDummy;
var int Phase, Checks, Failures;

function Check(bool bPassed, string Description)
{
    Checks++;
    if (!bPassed)
    {
        Failures++;
        Log("[CA BENCH] FAIL: " $ Description);
    }
}

function PostBeginPlay()
{
    Super.PostBeginPlay();
    SetTimer(0.35, True);
}

function int GridIdx(int R, int C)
{
    return R * 6 + C;
}

function bool IsAliveCell(int R, int C)
{
    local lifetile T;
    T = Grid[GridIdx(R, C)];
    return (T != None && T.IsInState('Alive'));
}

function int CountAllAlive()
{
    local int I, Total;
    for (I = 0; I < 36; I++)
        if (Grid[I] != None && Grid[I].IsInState('Alive'))
            Total++;
    return Total;
}

function ResetToDead()
{
    local int I;
    for (I = 0; I < 36; I++)
    {
        if (Grid[I] != None)
        {
            Grid[I].LatentDamage = 0;
            Grid[I].GotoState('Dead');
        }
    }
}

function StepClock()
{
    if (Clock != None)
    {
        Clock.Trigger(Self, None);
        Clock.bLoop = False;
    }
}

function Timer()
{
    local int R, C, LiveCount;
    local vector BaseLoc, Pos;
    local NavigationPoint Start;

    switch (Phase)
    {
        case 0:
            foreach AllActors(class'NavigationPoint', Start)
            {
                BaseLoc = Start.Location;
                break;
            }
            BaseLoc.Z += 40.0;

            for (R = 0; R < 6; R++)
            {
                for (C = 0; C < 6; C++)
                {
                    Pos = BaseLoc + vect(1,0,0) * (float(R) * 80.0) + vect(0,1,0) * (float(C) * 80.0);
                    Grid[GridIdx(R, C)] = Spawn(class'UTron.lifetile',,, Pos);
                    Check(Grid[GridIdx(R, C)] != None, "spawn lifetile " $ R $ "," $ C);
                    if (Grid[GridIdx(R, C)] != None)
                    {
                        Grid[GridIdx(R, C)].Tag = 'CABench';
                        Grid[GridIdx(R, C)].SearchRad = 120.0;
                    }
                }
            }

            // Compensates for LifeTileClock.Dispatch starting trigcounter at -1.
            SyncDummy = Spawn(class'UTron.GPinfo',,, BaseLoc);
            if (SyncDummy != None)
                SyncDummy.Tag = 'CABench';

            Clock = Spawn(class'UTron.LifeTileClock',,, BaseLoc);
            Check(Clock != None, "spawn LifeTileClock");
            if (Clock != None)
            {
                Clock.Event = 'CABench';
                Clock.sleeptime = 40;
                Clock.bLoop = False;
            }

            // Seed horizontal Blinker at row 2: (2,1), (2,2), (2,3)
            ResetToDead();
            Grid[GridIdx(2, 1)].GotoState('Alive');
            Grid[GridIdx(2, 2)].GotoState('Alive');
            Grid[GridIdx(2, 3)].GotoState('Alive');
            Phase = 1;
            break;

        case 1:
            Check(CountAllAlive() == 3, "blinker gen0 alive count == 3");
            Check(IsAliveCell(2, 1) && IsAliveCell(2, 2) && IsAliveCell(2, 3), "blinker gen0 horizontal");
            StepClock();
            Phase = 2;
            break;

        case 2:
            Check(CountAllAlive() == 3, "blinker gen1 alive count == 3");
            Check(IsAliveCell(1, 2) && IsAliveCell(2, 2) && IsAliveCell(3, 2), "blinker gen1 vertical");
            Check(Grid[GridIdx(5, 5)].IsInState('verydead'), "zero-neighbor corner enters verydead");
            StepClock();
            Phase = 3;
            break;

        case 3:
            Check(CountAllAlive() == 3, "blinker gen2 alive count == 3");
            Check(IsAliveCell(2, 1) && IsAliveCell(2, 2) && IsAliveCell(2, 3), "blinker gen2 restored horizontal");

            // Seed classic Glider at (0,1), (1,2), (2,0), (2,1), (2,2)
            ResetToDead();
            Grid[GridIdx(0, 1)].GotoState('Alive');
            Grid[GridIdx(1, 2)].GotoState('Alive');
            Grid[GridIdx(2, 0)].GotoState('Alive');
            Grid[GridIdx(2, 1)].GotoState('Alive');
            Grid[GridIdx(2, 2)].GotoState('Alive');
            Phase = 4;
            break;

        case 4:
            Check(CountAllAlive() == 5, "glider gen0 alive count == 5");
            StepClock();
            Phase = 5;
            break;

        case 5:
        case 6:
        case 7:
            StepClock();
            Phase++;
            break;

        case 8:
            LiveCount = CountAllAlive();
            Check(LiveCount == 5, "glider gen4 alive count == 5 (got " $ LiveCount $ ")");
            Check(IsAliveCell(1, 2) && IsAliveCell(2, 3) && IsAliveCell(3, 1)
                && IsAliveCell(3, 2) && IsAliveCell(3, 3),
                "glider gen4 translated (+1,+1)");

            for (R = 0; R < 36; R++)
                if (Grid[R] != None)
                    Grid[R].Destroy();
            if (SyncDummy != None)
                SyncDummy.Destroy();
            if (Clock != None)
                Clock.Destroy();
            Disable('Timer');

            if (Failures == 0)
                Log("[CA BENCH] RESULT: PASS; checks=" $ Checks $ "; failures=0");
            else
                Log("[CA BENCH] RESULT: FAIL; checks=" $ Checks $ "; failures=" $ Failures);
            Phase = 9;
            break;
    }
}
