// ====================================================================
//  UTron.RecognizerBot
//  Clean-Core v2.0 Autonomous Recognizer Aerial Sentinel.
//  Fixes reversed d.bDeleteMe null check, self-targeting, & do..until hang.
// ====================================================================
class RecognizerBot extends UTronScriptedPawn;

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

function PreSetMovement()
{
    bCanJump = True;
    bCanWalk = False;
    bCanSwim = False;
    bCanFly = True;
    bCanOpenDoors = False;
    bCanDoSpecial = False;
}

function SetMovementPhysics()
{
    SetPhysics(PHYS_Flying);
}

singular function Falling()
{
    SetPhysics(PHYS_Flying);
}

function Timer()
{
    local Pawn Candidate, BestTarget;
    local float BestDist, Dist;
    local rotator Dir;
    local vector Start, X, Y, Z;

    if (d == None || d.bDeleteMe)
    {
        BestDist = detectradius;
        foreach RadiusActors(class'Pawn', Candidate, detectradius)
        {
            if (Candidate != Self && Candidate.Health > 0 && !Candidate.IsA('Spectator')
                && !Candidate.IsA('RecognizerBot') && !Candidate.IsA('Gridbug'))
            {
                Dist = VSize(Candidate.Location - Location);
                if (Dist < BestDist)
                {
                    BestDist = Dist;
                    BestTarget = Candidate;
                }
            }
        }

        b = BestTarget;
        if (b != None)
            Dir = rotator(b.Location - Location);
        else
        {
            Dir = rotator(VRand());
            Dir.Pitch = int(FRand() * 256.0);
        }

        GetAxes(Dir, X, Y, Z);
        Start = Location + (32.0 * X) + (-48.0 * Z);
        d = Spawn(class'UTron.DiscFlying', Self, , Start, Dir);
        if (HasAnim('stomp'))
            PlayAnim('stomp');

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
    detectradius=1536.000000
    discback=True
    Aggressiveness=0.750000
    GroundSpeed=200.000000
    AirSpeed=360.000000
    AccelRate=600.000000
    Visibility=244
    SightRadius=1500.000000
    PeripheralVision=-0.500000
    Health=600
    SelectionMesh="UTron.RecognizerSelect"
    HitSound1=Sound'UTronMedia1.SFX.SFXbump'
    AmbientSound=Sound'UTronMedia1.Recognizer.RECOAmb'
    DrawType=DT_Mesh
    Mesh=LodMesh'UTron.Recognizer'
    MultiSkins(0)=Texture'UTron.Skins.JRecognizer_Red'
    MultiSkins(1)=Texture'UTron.Skins.JRecognizer_Black'
    DrawScale=4.000000
    AmbientGlow=120
    CollisionRadius=120.000000
    CollisionHeight=160.000000
}
