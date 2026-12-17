// ====================================================================
//  UTron.Recogtutor
//  Map-placed Disc-Firing Target Tutor (Map ABI class, null-safe & bounded).
// ====================================================================
class Recogtutor extends Actor;

#exec OBJ LOAD FILE=..\Textures\UTrondiscs.utx PACKAGE=UTrondiscs

var() float maxinterval, mininterval;
var() float detectradius;
var DiscFlying d;
var bool discback;
var Pawn b;

function PostBeginPlay()
{
    Super.PostBeginPlay();
    SetTimer(FRand() * maxinterval + mininterval, False);
}

function Tick(float DeltaTime)
{
    local rotator Dir;

    if (b != None && !b.bDeleteMe && b.Health > 0)
    {
        Dir = rotator(b.Location - Location);
        Dir.Pitch = 0;
        Dir.Roll = 0;
        Dir.Yaw = (Dir.Yaw - 16384) & 65535;
        if (VSize(b.Location - Location) > detectradius)
            b = None;
        SetRotation(Dir);
    }
    else
    {
        b = None;
    }
}

function Timer()
{
    local Pawn Candidate, Best;
    local float BestDist, Dist;
    local rotator Dir;
    local vector Start, X, Y, Z;

    if (d == None || d.bDeleteMe)
    {
        BestDist = detectradius;
        foreach RadiusActors(class'Pawn', Candidate, detectradius)
        {
            if (Candidate.Health > 0 && !Candidate.IsA('Spectator'))
            {
                Dist = VSize(Candidate.Location - Location);
                if (Dist < BestDist)
                {
                    BestDist = Dist;
                    Best = Candidate;
                }
            }
        }

        b = Best;
        if (b != None)
            Dir = rotator(b.Location - Location);
        else
        {
            Dir = rotator(VRand());
            Dir.Pitch = int(FRand() * 256.0);
        }

        GetAxes(Dir, X, Y, Z);
        Start = Location + (5.0 * X) + (5.0 * Y) + (-48.0 * Z);
        d = Spawn(class'UTron.DiscFlying', Self, , Start, Dir);
        if (d != None)
        {
            if (b != None && FRand() < 0.5)
            {
                d.seektarget = b;
                d.maxdv = (FRand() * 70.0) + 10.0;
                d.MultiSkins[1] = Texture'UTrondiscs.Base.RedDisc_01';
            }
            else
            {
                d.outward_time = 5.0;
            }
        }

        Dir.Pitch = 0;
        Dir.Roll = 0;
        Dir.Yaw = (Dir.Yaw - 16384) & 65535;
        SetRotation(Dir);
    }

    SetTimer(FRand() * maxinterval + mininterval, False);
}

defaultproperties
{
    maxinterval=1.000000
    mininterval=3.000000
    detectradius=1024.000000
    discback=True
    CollisionRadius=80.000000
    CollisionHeight=80.000000
    bCollideActors=True
    bBlockActors=True
    bBlockPlayers=True
    bProjTarget=True
}
