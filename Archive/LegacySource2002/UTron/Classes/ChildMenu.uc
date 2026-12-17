// Base sub-menu class

class ChildMenu extends SpeechWindow;

var int OptionOffset;
var int MinOptions;

// Draw it in the right place
function Created()
{
  local int i, j;
  local int W, H;
  local float XMod, YMod;
  local color TextColor;

  W = Root.WinWidth / 4;
  H = W;

  if(W > 256 || H > 256)
  {
    W = 256;
    H = 256;
  }

  XMod = 4*W;
  YMod = 3*H;

  CurrentType = SpeechWindow(ParentWindow).CurrentType;

  Super.Created();

  TopButton.OverTexture = texture'OrdersTopArrow';
  TopButton.UpTexture = texture'OrdersTopArrow';
  TopButton.DownTexture = texture'OrdersTopArrow';
  TopButton.WinLeft = 0;
  BottomButton.OverTexture = texture'OrdersBtmArrow';
  BottomButton.UpTexture = texture'OrdersBtmArrow';
  BottomButton.DownTexture = texture'OrdersBtmArrow';
  BottomButton.WinLeft = 0;

  MinOptions = Min(8, NumOptions);

  WinTop = (196.0/768.0 * YMod) + (32.0/768.0 * YMod)*(CurrentType-1);
  WinLeft = 256.0/1024.0 * XMod;
  WinWidth = 256.0/1024.0 * XMod;
  WinHeight = (32.0/768.0 * YMod)*(MinOptions+2);

  SetButtonTextures(0, True, False);
}

// Draw it in the right place
function BeforePaint(Canvas C, float X, float Y)
{
  local int W, H;
  local float XWidth, YHeight, XMod, YMod, XPos, YPos, YOffset, BottomTop, XL, YL;
  local color TextColor;
  local int i;

  Super.BeforePaint(C, X, Y);

  W = Root.WinWidth / 4;
  H = W;

  if(W > 256 || H > 256)
  {
    W = 256;
    H = 256;
  }

  XMod = 4*W;
  YMod = 3*H;

  WinTop = (196.0/768.0 * YMod) + (32.0/768.0 * YMod)*(CurrentType-1);
  WinLeft = 256.0/1024.0 * XMod;
  WinWidth = 256.0/1024.0 * XMod;
  WinHeight = (32.0/768.0 * YMod)*(NumOptions+2);

  XWidth = 256.0/1024.0 * XMod;
  YHeight = 32.0/768.0 * YMod;

  TopButton.SetSize(XWidth, YHeight);
  TopButton.WinTop = 0;
  TopButton.MyFont = class'UTLadderStub'.Static.GetStubClass().Static.GetBigFont(Root);
  if (OptionOffset > 0)
    TopButton.bDisabled = False;
  else
    TopButton.bDisabled = True;

  for(i=0; i<NumOptions; i++)
  {
    OptionButtons[i].SetSize(XWidth, YHeight);
    OptionButtons[i].WinLeft = 0;
    OptionButtons[i].WinTop = (32.0/768.0*YMod)*(i+1);
  }

  BottomButton.SetSize(XWidth, YHeight);
  BottomButton.WinTop = (32.0/768.0*YMod)*(NumOptions+1);
  BottomButton.MyFont = class'UTLadderStub'.Static.GetStubClass().Static.GetBigFont(Root);
  BottomButton.bDisabled = True;
}

function Paint(Canvas C, float X, float Y)
{
  local int i;

  Super.Paint(C, X, Y);

  // Text
  for(i=0; i<NumOptions; i++)
    OptionButtons[i].FadeFactor = FadeFactor/100;
}

// Hide any child windows
function HideWindow()
{
  Super.HideWindow();

  if (SpeechChild != None)
    SpeechChild.HideWindow();
}

defaultproperties
{
      OptionOffset=0
      MinOptions=0
      Options(0)=""
      NumOptions=0
      TopTexture=Texture'UTMenu.Skins.OrdersTop2'
      WindowTitle=""
}
