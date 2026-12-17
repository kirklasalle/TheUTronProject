// ====================================================================
//  UTron.UTronSpectator
//  Spectator pawn rendered as a hovering Bit with bounded camera cycling (SEC-03).
// ====================================================================
class UTronSpectator extends CHSpectator;

event PostBeginPlay()
{
    Super.PostBeginPlay();
    if (Level.NetMode != NM_Client && Level.Game != None)
        HUDType = Level.Game.HUDType;
}

exec function Jump(optional float F)
{
    local int Tries;

    ViewClass(class'SpectatorCam', true);
    while (Tries < 16 && ViewTarget != None && ViewTarget.IsA('SpectatorCam')
        && SpectatorCam(ViewTarget).bSkipView)
    {
        ViewClass(class'SpectatorCam', true);
        Tries++;
    }
}

exec function Verbose()
{
    if (bAdmin && Bot(ViewTarget) != None)
        Bot(ViewTarget).bVerbose = true;
}

function FixFOV()
{
    if (ViewTarget != None && !ViewTarget.IsA('SpectatorCam'))
    {
        FOVAngle = 110;
        DesiredFOV = 110;
        DefaultFOV = 110;
    }
}

exec function NextWeapon()
{
    OldTarget = ViewTarget;
    Fire();
}

exec function PrevWeapon()
{
    if (OldTarget != None)
        ViewTarget = OldTarget;
    else if (Role == ROLE_Authority && (Level.Game == None || !Level.Game.IsA('UTronIntro')))
        ViewPlayerNum(-2);
    OldTarget = None;
    bBehindView = (ViewTarget != None) && bChaseCam;
}

exec function ViewPlayerNum(optional int num)
{
    bChaseCam = true;
    bBehindView = true;
    Super.ViewPlayerNum(num);
    FixFOV();
}

exec function ViewClass(class<actor> aClass, optional bool bQuiet)
{
    Super.ViewClass(aClass, bQuiet);
    FixFOV();
}

exec function ViewSelf()
{
    Super.ViewSelf();
    FixFOV();
}

exec function Fire(optional float F)
{
    if (Role == ROLE_Authority && (Level.Game == None || !Level.Game.IsA('UTronIntro')))
    {
        ViewPlayerNum(-1);
        bBehindView = (ViewTarget != None) && bChaseCam;
    }
}

defaultproperties
{
    HUDType=Class'UTron.UTronSpectatorHUD'
    FOVAngle=110.000000
    DrawType=DT_Mesh
    Mesh=LodMesh'UTron.bit'
    DrawScale=1.200000
    AmbientGlow=200
    CollisionRadius=20.000000
}
