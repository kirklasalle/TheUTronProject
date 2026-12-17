// ====================================================================
//  Class:  UTron.UTronSpectator
//  Parent: Engine.Spectator
//
//  Pawn spectator using bit mesh
// ====================================================================

#exec MESH IMPORT MESH=bit ANIVFILE=MODELS\bit_a.3d DATAFILE=MODELS\bit_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=bit X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=bit SEQ=All    STARTFRAME=0 NUMFRAMES=42
#exec MESH SEQUENCE MESH=bit SEQ=No     STARTFRAME=0 NUMFRAMES=20
#exec MESH SEQUENCE MESH=bit SEQ=Yes    STARTFRAME=21 NUMFRAMES=19

#exec TEXTURE IMPORT NAME=BIT_01 FILE=Textures\BIT_01.pcx GROUP=Skins FLAGS=2 // 1 - Default
#exec MESHMAP SETTEXTURE MESHMAP=bit NUM=0 TEXTURE=BIT_01

#exec MESHMAP NEW   MESHMAP=bit MESH=bit
#exec MESHMAP SCALE MESHMAP=bit X=0.1 Y=0.1 Z=0.2

#exec OBJ LOAD FILE=..\Sounds\UTronVoice.uax PACKAGE=UTronVoice.Bit

class UTronSpectator extends Spectator;   // tournamentgameinfo disallows spectators which aren't children of chspectator (see login function)

var Actor OldTarget;

event PostBeginPlay()
{
    Super.PostBeginPlay();
    if ( Level.NetMode != NM_Client )
        HUDType = Level.Game.HUDType;
    log(" *spec* bisplayer is " $bIsPlayer);
}

exec function Jump( optional float F )
{
    ViewClass(class'SpectatorCam', true);
    While ( (ViewTarget != None) && ViewTarget.IsA('SpectatorCam') && SpectatorCam(ViewTarget).bSkipView )
        ViewClass(class'SpectatorCam', true);
    //if ( ViewTarget.IsA('SpectatorCam') )  //testing--------------
       // bBehindView = false;
}

exec function Verbose()
{
    if ( Bot(ViewTarget) != None )
        Bot(ViewTarget).bVerbose = true;
}

function FixFOV()    //trying to give an effect of being the bit (whatever that's really like 8)
{
    if ( (ViewTarget != None) && !ViewTarget.IsA('SpectatorCam') )
    {
        FOVAngle = 110;
        DesiredFOV = 110;
        DefaultFOV = 110;
    }
   /* else
    {
        FOVAngle = Default.DefaultFOV;
        DesiredFOV = Default.DefaultFOV;
        DefaultFOV = Default.DefaultFOV;
    }*/
}

exec function NextWeapon()
{
    OldTarget = ViewTarget;
    Fire();
}

exec function PrevWeapon()
{
    if ( OldTarget != None )
        ViewTarget = OldTarget;
    else if ( (Role == ROLE_Authority) && !Level.Game.IsA('UTronIntro') )
        ViewPlayerNum(-2);
    OldTarget = None;
    if ( ViewTarget == None )
        bBehindView = false;
    else
        bBehindView = bChaseCam;
}


exec function ViewPlayerNum(optional int num)
{
    bChaseCam = true;
    bBehindView = true;
    Super.ViewPlayerNum(num);
    FixFOV();
}

exec function ViewClass( class<actor> aClass, optional bool bQuiet )
{
    Super.ViewClass(aClass, bQuiet);
    FixFOV();
}

exec function ViewSelf()
{
    Super.ViewSelf();
    FixFOV();
}

exec function CheatView( class<actor> aClass )
{
    Super.CheatView(aClass);
    FixFOV();
}

exec function Fire( optional float F )
{
    if ( (Role == ROLE_Authority) && (Level.Game == None || !Level.Game.IsA('UTronIntro')) )
    {
        ViewPlayerNum(-1);
        if ( ViewTarget == None )
            bBehindView = false;
        else
            bBehindView = bChaseCam;
    }
}

defaultproperties
{
      oldTarget=None
      HUDType=Class'UTron.UTronSpectatorHUD'
      FOVAngle=110.000000
      DrawType=DT_Mesh
      Mesh=LodMesh'UTron.Bit'
      DrawScale=1.200000
      AmbientGlow=200
      CollisionRadius=20.000000
}
