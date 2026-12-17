//-----------------------------------------------------------
// UTron.Central_Scrutiniser
// Control actor to create and synchronise Recognizer invader arrays
//-----------------------------------------------------------
class Central_Scrutiniser extends Info;

var recogvader invaders[100]; // 10x10 invader array
var() vector Bottom_Left, Top_Right;
var BonusSaucer Saucer;
var() float saucertime;       // seconds before bonus saucer arrives
var float saucertimer;
var() int vadersize;
var() float steprate;
var() float firerate;
var() int basehealth;         // base health per two-sheet tier
var() float vaderMoveSmooth;  // fraction of vadersize moved per step
var vector stepmove;
var int vaderindex;
var() int xmin;
var int xmax, ymin, ymax, zmin, zmax;
var bool allstepped, turnx, turny, turnz, bDebug, bMoving;
var int xdir, ydir, zdir, vadercount, maxvaders, sheetcount, liveones;
var float x_factor;
var int toggler;
var float lastbeat;

event Trigger(Actor Other, Pawn EventInstigator)
{
    local recogvader vader;
    local int i, rows;
    local vector vaderloc;
    local Pawn p;

    if (bDebug)
        Log("Central_Scrutiniser instigator: " $ EventInstigator);

    if (Top_Right.X != Bottom_Left.X)
    {
        Log("[Central_Scrutiniser] Invader corners not coplanar; aborting spawn.");
        return;
    }
    vaderloc.X = Top_Right.X;

    if (vadersize <= 0)
        vadersize = 128;

    i = 0;
    foreach AllActors(class'recogvader', vader)
        i++;

    if (i == 0 || (i == 1 && Saucer != None))
    {
        for (p = Level.PawnList; p != None; p = p.NextPawn)
        {
            if (TournamentPlayer(p) != None)
                TournamentPlayer(p).ClientPlaySound(Sound'Botpack.PulseGun.PulseFire', True, True);
        }

        vadercount = 0;
        i = 0;
        for (vaderloc.Z = Bottom_Left.Z; vaderloc.Z < Top_Right.Z; vaderloc.Z += vadersize)
        {
            rows++;
            for (vaderloc.Y = Bottom_Left.Y; vaderloc.Y < Top_Right.Y; vaderloc.Y += vadersize)
            {
                if (i > 99)
                {
                    Log("[Central_Scrutiniser] Invader array limit (100) reached.");
                    break;
                }
                vader = Spawn(class'recogvader', , , vaderloc);
                if (vader != None)
                {
                    invaders[i] = vader;
                    vader.index = i;
                    vader.boss = Self;
                    vader.Health = Max(1, basehealth) * ((sheetcount / 2) + 1);
                    vadercount++;
                }
                else if (bDebug)
                {
                    Log("[Central_Scrutiniser] Invader spawn failed at " $ vaderloc);
                }
                i++;
            }
            if (bDebug)
                Log("[Central_Scrutiniser] Row " $ rows $ " complete, count=" $ i);
        }
        maxvaders = vadercount;
        if (steprate > 0.0)
            SetTimer(steprate, True);
    }
}

event Timer()
{
    local vector newplace;
    local recogvader vader;

    saucertimer += TimerRate;
    if (saucertime > 0.0 && saucertimer >= saucertime)
    {
        summonsaucer();
        saucertimer = 0.0;
        saucertime = Default.saucertime + Rand(int(saucertime * 2));
    }

    if (Target == None || FRand() < 0.07)
        selecttarget();

    if (Saucer != None)
    {
        if (((Saucer.Location == Saucer.Destination) || (Saucer.Location == Saucer.OldLocation)) && FRand() < 0.05)
        {
            newplace = VRand() * ((Top_Right.X - xmin) / 2.0);
            newplace.Z = Top_Right.Z;
            Saucer.shift(newplace);
        }
        if (Target != None && FRand() < 0.03)
            Saucer.shoot(Target, sheetcount + 1);
    }

    // Skip past any derezzed invaders
    while (vaderindex < maxvaders && invaders[vaderindex] == None)
        vaderindex++;

    if (vaderindex >= maxvaders)
    {
        compute_next_step();
        playbeat();
        vaderindex = 0;
        if (liveones == 0 && Saucer == None)
            SetTimer(0.0, False);
        liveones = 0;
        return;
    }

    vader = invaders[vaderindex];
    newplace = vader.Location + stepmove;
    vader.shift(newplace);
    newplace = newplace + stepmove;

    turny = turny || (newplace.Y < ymin || newplace.Y > ymax);
    turnz = turnz || (newplace.Z < zmin || newplace.Z > zmax);
    turnx = turnx || (newplace.X < xmin || newplace.X > xmax);

    if (Target != None && FRand() < firerate * (sheetcount + 1) && !vader.IsInState('Spinout'))
        vader.shoot(Target, sheetcount);

    liveones++;
    vaderindex++;
}

function selecttarget()
{
    local Pawn p;
    local int seen;

    Target = None;
    for (p = Level.PawnList; p != None; p = p.NextPawn)
    {
        if (p.Health > 0 && !p.IsA('Spectator'))
        {
            seen++;
            if (Rand(seen) == 0)
                Target = p;
        }
    }
}

function compute_next_step()
{
    if (turny && (stepmove.Z != 0.0))
    {
        stepmove.X = 0.0;
        stepmove.Z = 0.0;
        ydir = ydir * -1;
        stepmove.Y = vadersize * vaderMoveSmooth * ydir;
        turny = False;
        return;
    }

    if (turny && (stepmove.Z == 0.0))
    {
        if (turnx)
        {
            xdir = xdir * -1;
            turnx = False;
        }
        if (turnz || sheetcount > 3)
            stepmove.X = vadersize * xdir;
        else
            stepmove.X = 0.0;

        stepmove.Y = 0.0;
        if (turnz)
        {
            zdir = zdir * -1;
            turnz = False;
        }
        stepmove.Z = vadersize * vaderMoveSmooth * zdir;
    }
}

function playbeat()
{
    local Pawn p;
    local Sound beat;

    beat = Sound'Botpack.PulseGun.PulseBolt';
    toggler = (toggler + 1) % 4;

    for (p = Level.PawnList; p != None; p = p.NextPawn)
    {
        if (TournamentPlayer(p) != None)
            TournamentPlayer(p).ClientPlaySound(beat, False, True);
    }
}

function markdead(int index)
{
    local tile a;
    local recogvader vader;

    if (index < 0 || index >= 100)
        return;

    vadercount--;
    vader = invaders[index];
    invaders[index] = None;

    switch (vadercount)
    {
        case int(maxvaders * 0.75):
            vaderMoveSmooth = vaderMoveSmooth * 1.25;
            firerate = firerate * 2.0;
            break;
        case int(maxvaders * 0.5):
            vaderMoveSmooth = vaderMoveSmooth * 1.25;
            firerate = firerate * 1.5;
            break;
        case int(maxvaders * 0.25):
            vaderMoveSmooth = vaderMoveSmooth * 1.25;
            firerate = firerate * 1.5;
            break;
        case 0:
        case -1:
            sheetcount++;
            if (UTronArcadeGame(Level.Game) != None)
                UTronArcadeGame(Level.Game).stage = sheetcount;
            vaderMoveSmooth = Default.vaderMoveSmooth;
            firerate = Default.firerate;
            foreach AllActors(class'tile', a)
            {
                if (vader != None)
                    vader.shoot(a, sheetcount);
                break;
            }
            break;
    }
}

function summonsaucer()
{
    local vector saucerloc, saucerdest;

    if (Saucer == None && vadercount >= 8)
    {
        saucerloc = Top_Right;
        Saucer = Spawn(class'BonusSaucer', Self, , saucerloc);
        if (Saucer == None)
        {
            Log("[Central_Scrutiniser] BonusSaucer spawn failed.");
            return;
        }
        saucerdest = VRand() * (Top_Right.X - xmin);
        saucerdest.Z = Top_Right.Z;
        Saucer.shift(saucerdest);
    }
}

function PreBeginPlay()
{
    if (vadersize <= 0)
        vadersize = 128;
    ymin = Bottom_Left.Y - vadersize;
    ymax = Top_Right.Y + vadersize;
    zmin = Bottom_Left.Z - vadersize;
    zmax = Top_Right.Z + vadersize;
    xmax = Bottom_Left.X;
    stepmove = vect(0, 0, 0);
    stepmove.Y = vadersize * vaderMoveSmooth;
    ydir = 1;
    zdir = -2;
    xdir = -2;
    turny = False;
    turnz = False;
    Spawn(class'ProjSpawnNotify');
}

defaultproperties
{
    saucertime=45.000000
    vadersize=128
    steprate=0.030000
    firerate=0.030000
    basehealth=10
    vaderMoveSmooth=0.170000
    bDirectional=True
}
