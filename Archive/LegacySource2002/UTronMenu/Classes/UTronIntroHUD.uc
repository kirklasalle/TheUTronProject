//=============================================================================
// UTronIntroHUD
//=============================================================================

class UTronIntroHUD extends CHNullHud;


#exec TEXTURE IMPORT NAME=UTNLogo11 FILE=..\UTronMenu\Textures\UTNLogo11.pcx MIPS=OFF FLAGS=2 
#exec TEXTURE IMPORT NAME=UTNLogo22 FILE=..\UTronMenu\Textures\UTNLogo22.pcx MIPS=OFF FLAGS=2 
#exec TEXTURE IMPORT NAME=UTNLogo33 FILE=..\UTronMenu\Textures\UTNLogo33.pcx MIPS=OFF FLAGS=2 


var	float		LogoFadeTime, OldScale;
var	float		Scale, Scale256, Scale128, XO, YO;

function PostRender( canvas Canvas )
{
	local	color	currentcolor;
	
	Scale = Canvas.ClipX / 1024;

	if (Scale != OldScale)
	{
		OldScale = Scale;
		Scale256 = 256 * Scale;
		Scale128 = 128 * Scale;
		XO = Canvas.ClipX / 2;
		YO = Canvas.ClipY / 2 - Scale128;
	}

	currentcolor = Canvas.DrawColor;
	Canvas.Style = ERenderStyle.STY_Translucent;
	Canvas.DrawColor = WhiteColor * LogoFadeTime;
	Canvas.SetPos(0, 0);

	Canvas.SetPos(XO - Scale128 - Scale256, YO);
	Canvas.DrawTile(Texture'UTNLogo11', Scale256, Scale256, 0, 0, 256, 256);
	Canvas.SetPos(XO - Scale128, YO);
	Canvas.DrawTile(Texture'UTNLogo22', Scale256, Scale256, 0, 0, 256, 256);
	Canvas.SetPos(XO + Scale128, YO);
	Canvas.DrawTile(Texture'UTNLogo33', Scale256, Scale256, 0, 0, 256, 256);

	Canvas.DrawColor = currentcolor;

	Super.PostRender(Canvas);
}

function Tick(float Delta)
{
	if (LogoFadeTime < 1.0)
	{
		LogoFadeTime += Delta / 4;
		if (LogoFadeTime > 1.0)
			LogoFadeTime = 1.0;
	}

	if (ESCFadeTime < 1.0 && Level.TimeSeconds > 3)
	{
		ESCFadeTime += Delta / 4;
		if (ESCFadeTime > 1.0)
			ESCFadeTime = 1.0;
	}
}

defaultproperties
{
      LogoFadeTime=0.000000
      OldScale=0.000000
      Scale=0.000000
      Scale256=0.000000
      Scale128=0.000000
      XO=0.000000
      YO=0.000000
}
