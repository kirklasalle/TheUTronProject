//=============================================================================
// UTIntro.
//=============================================================================
class UTronIntro extends UTIntro;


event playerpawn Login
(
    string Portal,
    string Options,
    out string Error,
    class<playerpawn> SpawnClass
)
{
    local PlayerPawn NewPlayer;
    local SpectatorCam Cam;

    // Don't allow player to be a spectator
    //if( !SpawnClass.Default.bCollideActors )
    SpawnClass = class<PlayerPawn>(DynamicLoadObject("UTron.Bit", class'Class'));

    bRatedGame = true;
    NewPlayer = Super(TournamentGameInfo).Login(Portal, Options, Error, SpawnClass);
    bRatedGame = false;
    NewPlayer.bHidden = True;

    foreach AllActors(class'SpectatorCam', Cam)
        NewPlayer.ViewTarget = Cam;

    return NewPlayer;
}

defaultproperties
{
      GameUMenuType="UTronMenu.UTronGameMenu"
      MultiplayerUMenuType="UTronMenu.UTronMultiplayerMenu"
      HUDType=Class'UTron.UTronIntroHUD'
}
