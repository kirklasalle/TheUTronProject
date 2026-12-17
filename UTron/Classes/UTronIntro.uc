// ====================================================================
//  UTron.UTronIntro
//  Clean v2.0 Boot Intro Gametype (spawns UTron.Tron safely, zero Accessed None).
// ====================================================================
class UTronIntro extends UTIntro;

event PlayerPawn Login
(
    string Portal,
    string Options,
    out string Error,
    class<PlayerPawn> SpawnClass
)
{
    local PlayerPawn NewPlayer;
    local SpectatorCam Cam;

    SpawnClass = class'UTron.Tron';

    bRatedGame = True;
    NewPlayer = Super(TournamentGameInfo).Login(Portal, Options, Error, SpawnClass);
    bRatedGame = False;

    if (NewPlayer != None)
    {
        NewPlayer.bHidden = True;
        foreach AllActors(class'SpectatorCam', Cam)
        {
            NewPlayer.ViewTarget = Cam;
            break;
        }
    }

    return NewPlayer;
}

defaultproperties
{
    GameUMenuType="UTronMenu.UTronGameMenu"
    MultiplayerUMenuType="UTronMenu.UTronMultiplayerMenu"
    HUDType=Class'UTron.UTronIntroHUD'
}
