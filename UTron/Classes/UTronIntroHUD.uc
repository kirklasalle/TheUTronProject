// ====================================================================
//  UTron.UTronIntroHUD
//  Clean v2.0 Intro Logo HUD (plays SFXLogo once, zero per-frame audio flood).
// ====================================================================
class UTronIntroHUD extends CHNullHud;

#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax PACKAGE=UTronMedia1
#exec TEXTURE IMPORT NAME=UTNLogo11 FILE=..\UTronMenu\Textures\UTNLogo11.pcx MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT NAME=UTNLogo22 FILE=..\UTronMenu\Textures\UTNLogo22.pcx MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT NAME=UTNLogo33 FILE=..\UTronMenu\Textures\UTNLogo33.pcx MIPS=OFF FLAGS=2

var float LogoFadeTime, OldScale;
var float Scale, Scale256, Scale128, XO, YO;
var bool bPlayedLogoSound;

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    bPlayedLogoSound = False;
}

simulated function PreRender(Canvas C)
{
    Super(HUD).PreRender(C);
}

simulated function PostRender(Canvas Canvas)
{
    local color CurrentColor;

    if (!bPlayedLogoSound)
    {
        bPlayedLogoSound = True;
        if (PlayerOwner != None)
            PlayerOwner.PlaySound(Sound'UTronMedia1.SFX.SFXLogo', SLOT_Interface, 2.0);
    }

    Scale = Canvas.ClipX / 1024.0;
    if (Scale != OldScale)
    {
        OldScale = Scale;
        Scale256 = 256.0 * Scale;
        Scale128 = 128.0 * Scale;
        XO = Canvas.ClipX * 0.5;
        YO = Canvas.ClipY * 0.5 - Scale128;
    }

    CurrentColor = Canvas.DrawColor;
    Canvas.Style = ERenderStyle.STY_Translucent;
    Canvas.DrawColor = HUDColor * LogoFadeTime;
    Canvas.SetPos(XO - Scale128 - Scale256, YO);
    Canvas.DrawTile(Texture'UTNLogo11', Scale256, Scale256, 0, 0, 256, 256);
    Canvas.SetPos(XO - Scale128, YO);
    Canvas.DrawTile(Texture'UTNLogo22', Scale256, Scale256, 0, 0, 256, 256);
    Canvas.SetPos(XO + Scale128, YO);
    Canvas.DrawTile(Texture'UTNLogo33', Scale256, Scale256, 0, 0, 256, 256);
    Canvas.DrawColor = CurrentColor;

    Super.PostRender(Canvas);
}

simulated function Tick(float Delta)
{
    if (LogoFadeTime < 1.0)
        LogoFadeTime = FMin(1.0, LogoFadeTime + Delta * 0.25);

    if (ESCFadeTime < 1.0 && Level.TimeSeconds > 3.0)
        ESCFadeTime = FMin(1.0, ESCFadeTime + Delta * 0.25);
}

simulated function bool DisplayMessages(Canvas C)
{
    if (PlayerPawn(Owner) != None && PlayerPawn(Owner).Player != None
        && PlayerPawn(Owner).Player.Console != None && PlayerPawn(Owner).Player.Console.bTyping)
    {
        DrawTypingPrompt(C, PlayerPawn(Owner).Player.Console);
    }
    return True;
}

defaultproperties
{
    ESCMessage="Press ESC to enter the UTron Game Grid."
}
