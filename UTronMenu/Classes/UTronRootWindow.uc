// ====================================================================
//  Class:  UTronMenu.UTronMenuRootWindow
//  Parent: UWindow.UWindowRootWindow
// UTronMenuRootWindow - root window subclass for UTron Menu System
//===================================================================== 

class UTronRootWindow extends UMenuRootWindow;  //UWindowRootWindow
		
/*// Cursors
#exec TEXTURE IMPORT NAME=MouseCursor FILE=Textures\MouseCursor.pcx GROUP="Icons" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=MouseMove FILE=Textures\MouseMove.pcx GROUP="Icons" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=MouseDiag1 FILE=Textures\MouseDiag1.pcx GROUP="Icons" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=MouseDiag2 FILE=Textures\MouseDiag2.pcx GROUP="Icons" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=MouseNS FILE=Textures\MouseNS.pcx GROUP="Icons" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=MouseWE FILE=Textures\MouseWE.pcx GROUP="Icons" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=MouseHand FILE=Textures\MouseHand.pcx GROUP="Icons" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=MouseHSplit FILE=Textures\MouseHSplit.pcx GROUP="Icons" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=MouseVSplit FILE=Textures\MouseVSplit.pcx GROUP="Icons" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=MouseWait FILE=Textures\MouseWait.pcx GROUP="Icons" FLAGS=2 MIPS=OFF		
*/
		
var	UTronMenuBar MenuBar;
var	UTronStatusBar StatusBar;


var Font BetaFont;
//var bool bShowUTron;			
var config string TeamChanger;	
var bool bCursorSet;

function Created() 
{
	Super.Created();

	StatusBar = UTronStatusBar(CreateWindow(class'UTronMenu.UTronStatusBar', 50, 0, 500, 16));//0, 0, 50, 16)); 
	//StatusBar.HideWindow();
	ResolutionChanged(WinWidth, WinHeight);

	MenuBar = UTronMenuBar(CreateWindow(class'UTronMenu.UTronMenuBar', 50, 0, 500, 16));//50, 0, 500, 16));
	ResolutionChanged(WinWidth, WinHeight);
	
	BetaFont = Font(DynamicLoadObject("UWindowFonts.UTFont40", class'Font'));
	//BetaFont = Font(DynamicLoadObject("UTronFonts.", class'Font'));
	Resized();
}

function Paint(Canvas C, float MouseX, float MouseY)
{
	local int XOffset, YOffset;
	local float W, H;
	local class<TeamChanger> BG;
	
/*	//==============================
	if (!bCursorSet)
	{
		Root.NormalCursor.tex = Texture'UTronMenu.MouseCursor';
		Root.MoveCursor.tex = Texture'UTronMenu.MouseMove';
		Root.DiagCursor1.tex = Texture'UTronMenu.MouseDiag1';
		Root.HandCursor.tex = Texture'UTronMenu.MouseHand';
		Root.HSplitCursor.tex = Texture'UTronMenu.MouseHSplit';
		Root.VSplitCursor.tex = Texture'UTronMenu.MouseVSplit';
		Root.DiagCursor2.tex = Texture'UTronMenu.MouseDiag2';
		Root.NSCursor.tex = Texture'UTronMenu.MouseNS';
		Root.WECursor.tex = Texture'UTronMenu.MouseWE';
		Root.WaitCursor.tex = Texture'UTronMenu.MouseWait';
		Root.Cursor = NormalCursor;
		bCursorSet=true;
	}
*/	//================================
	
	if(Console.bNoDrawWorld)
	{
		DrawStretchedTexture(C, 0, 0, WinWidth, WinHeight, Texture'MenuBlack'); //UMenu.Icons.MenuBlack

		if (Console.bBlackOut)
			return;
		BG=class<TeamChanger>(Dynamicloadobject(TeamChanger, class'class'));


		W = WinWidth / 4;
		H = W;

		if(H > WinHeight / 3)
		{
			H = WinHeight / 3;
			W = H;
		}

		XOffset = (WinWidth - (4 * (W-1))) / 2;
		YOffset = (WinHeight - (3 * (H-1))) / 2;

		C.bNoSmooth = False;
		//Bottom
		DrawStretchedTexture(C, XOffset + (3 * (W-1)), YOffset + (2 * (H-1)), W, H, Bg.default.T43);
    		DrawStretchedTexture(C, XOffset + (2 * (W-1)), YOffset + (2 * (H-1)), W, H, Bg.default.T33);
		DrawStretchedTexture(C, XOffset + (1 * (W-1)), YOffset + (2 * (H-1)), W, H, Bg.default.T23);
    		DrawStretchedTexture(C, XOffset + (0 * (W-1)), YOffset + (2 * (H-1)), W, H, Bg.default.T13);
		//Middle
		DrawStretchedTexture(C, XOffset + (3 * (W-1)), YOffset + (1 * (H-1)), W, H, Bg.default.T42);
    		DrawStretchedTexture(C, XOffset + (2 * (W-1)), YOffset + (1 * (H-1)), W, H, Bg.default.T32);
    		DrawStretchedTexture(C, XOffset + (1 * (W-1)), YOffset + (1 * (H-1)), W, H, Bg.default.T22);
    		DrawStretchedTexture(C, XOffset + (0 * (W-1)), YOffset + (1 * (H-1)), W, H, Bg.default.T12);
		//Top
		DrawStretchedTexture(C, XOffset + (3 * (W-1)), YOffset + (0 * (H-1)), W, H, Bg.default.T41);
    		DrawStretchedTexture(C, XOffset + (2 * (W-1)), YOffset + (0 * (H-1)), W, H, Bg.default.T31);
    		DrawStretchedTexture(C, XOffset + (1 * (W-1)), YOffset + (0 * (H-1)), W, H, Bg.default.T21);
    		DrawStretchedTexture(C, XOffset + (0 * (W-1)), YOffset + (0 * (H-1)), W, H, Bg.default.T11);

		//C.bNoSmooth = True;
	}
}

function Resized()
{
	
	Super.Resized();
	MenuBar.WinLeft = 0;;
	MenuBar.WinTop = 0;
	MenuBar.WinWidth = WinWidth;;
	MenuBar.WinHeight = 16;
	ResolutionChanged(WinWidth,WinHeight);//one line to resize the menu bar to scale, man it took forever to find this ;-)
	
	StatusBar.WinLeft = 0;
	StatusBar.WinTop = WinHeight;// - StatusBar.WinHeight;
	StatusBar.WinWidth = WinWidth;
	StatusBar.WinHeight = 16;
	ResolutionChanged(WinWidth,WinHeight);//one line to resize the menu bar to scale, man it took forever to find this ;-)
	
}

function DoQuitGame()
{
	MenuBar.SaveConfig();
	if ( GetLevel().Game != None )
	{
		GetLevel().Game.SaveConfig();
		GetLevel().Game.GameReplicationInfo.SaveConfig();
	}
	Super.DoQuitGame();
}

function CloseActiveWindow()
{
	if(ActiveWindow!=none)
		ActiveWindow.escClose();
	else
		Console.CloseUWindow();
}

defaultproperties
{
      MenuBar=None
      StatusBar=None
      BetaFont=None
      TeamChanger=""
      bCursorSet=False
      LookAndFeelClass="UTronMenu.UTronLookAndFeelAlpha"
}
