//=============================================================================
// TeamChangeClient.
//
// This is the UWindow the the TeamChangeWRI will create.  It also is a pretty
// good example of how to create a custom looking window without the mess of
// dealing with the Look and Feel features of UT.
//
// This example is for demonstration purposes only.
//=============================================================================
class TeamChangeClient expands UWindowDialogClientWindow;

#exec Texture Import File=textures\base.pcx Name=TC_Base Group=TeamChange Mips=Off Flags=2
#exec Texture Import File=textures\Blue0.pcx Name=TC_Blue0 Group=TeamChange Mips=Off Flags=2
#exec Texture Import File=textures\Blue1.pcx Name=TC_Blue1 Group=TeamChange Mips=Off Flags=2
#exec Texture Import File=textures\Red0.pcx Name=TC_Red0 Group=TeamChange Mips=Off Flags=2
#exec Texture Import File=textures\Red1.pcx Name=TC_Red1 Group=TeamChange Mips=Off Flags=2
#exec AUDIO IMPORT FILE="Sounds\Pick.wav" NAME="TC_PickSnd" GROUP="TeamChange"
#exec AUDIO IMPORT FILE="Sounds\Over.wav" NAME="TC_OverSnd" GROUP="TeamChange"

// Our UWindow has only 2 controls, a Join RED button and a Join Blue Button.

var UWindowButton JoinRed;		
var UWindowButton JoinBlue;

// We need to setup a link to our WRI so we can have the server validate our Change
// team reqest.

var TeamChangeWRI MyWRI;


// AddButton - This function is a little custom job that allows you to neatly
// setup a graphical button.  It's parameters are location and size of the button
// (relative to the window) and the 3 textures used for N (Normal or Up state),
// O (Over state) and P (Pressed state).  You could expand this to handle a disabled
// state but it's not relevant here.

function UWindowButton AddButton(int x, int y, int w, int h, texture N, texture O, texture P)
{

	local UWindowButton b;
	
	b = UWindowButton(CreateControl(class'UWindowButton',x,y,w,h));
	b.UpTexture = N;
	b.DownTexture = P;
	b.OverTexture = O;
	b.DisabledTexture = N;
	
	b.ToolTipString = "";

	// Add sound effects here

	b.OverSound = sound 'TC_OverSnd';
	b.DownSound = sound 'TC_PickSnd';

	return b;

}

// SetColor - Another helper function that just converts and R/G/B tripplet
// in to a Color variable.

function Color SetColor(int r, int g, int b)
{
	local color c;
	C.R = r;
	C.G = g;
	C.B = b;
	return c;
}

// Created - It's in the created function that we build the actual
// controls that are on the window.

function Created()
{
	local int i;

	Super.Created();
	
	// Set the initial position of the window.

	WinLeft = (Root.WinWidth - WinWidth) / 2;
	WinTop = (Root.WinHeight - WinHeight) / 2;

	JoinRed =  AddButton(35,85,69,68,  texture 'TC_Red0',  texture 'TC_Red1',  texture 'TC_Red1');
	JoinBlue =  AddButton(154,85,69,68,  texture 'TC_Blue0',  texture 'TC_Blue1',  texture 'TC_Blue1');

}

// Paint - Called once per tick.  Since this window uses a 
// custom graphic, we have to draw it here each tick.

function Paint(Canvas C, float X, float Y)
{

	// Since there really isn't a frame for this window, we 
	// have to paint our custom frame each render cycle.

	C.Style = 2;  // STY_Masked
	C.SetPos(0,0);
	C.DrawIcon(texture 'TC_Base',1);
	C.Style = 1; // STY_Normal

}

// Notify - This function handles mouse clicks and key
// presses.  

function Notify(UWindowDialogControl C, byte E)
{
	Super.Notify(C,E);

	if(E == DE_Click)
	{

		switch(C)
		{
			case JoinRed:
				MyWri.MenuChangeTeam(0);	// Have the WRI ask the server to change to the RED team
				break;
			case JoinBlue:
				MyWri.MenuChangeTeam(1);	// Have the WRI ask the server to change to the BLUE team
				break;
		}
	}
}

defaultproperties
{
      JoinRed=None
      JoinBlue=None
      MyWRI=None
}
