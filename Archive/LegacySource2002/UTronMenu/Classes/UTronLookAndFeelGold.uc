// ====================================================================
//  Class:  UTronMenu.UTronMenuLookAndFeel
//  Parent: UWindow.UWindowLookAndFeel
//
//  <Enter a description here>
// ====================================================================

class UTronLookAndFeelGold extends UWindowWin95LookAndFeel;

#exec TEXTURE IMPORT NAME=UTronyActiveFrame FILE=Textures\UTronyActiveFrame.pcx //GROUP="Icons" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyInactiveFrame FILE=Textures\UTronyInactiveFrame.pcx //GROUP="Icons" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyActiveFrameS FILE=Textures\UTronyActiveFrameS.pcx //GROUP="Icons" FLAGS=2 MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyInactiveFrameS FILE=Textures\UTronyInactiveFrameS.pcx //GROUP="Icons" FLAGS=2 MIPS=OFF

#exec TEXTURE IMPORT NAME=UTronyMisc FILE=Textures\UTronyMisc.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyButton FILE=Textures\UTronyButton.pcx //GROUP="Icons" MIPS=OFF
//#exec TEXTURE IMPORT NAME=UTronyButton FILE=Textures\UTronyButton.pcx //GROUP="Icons" MIPS=OFF

#exec TEXTURE IMPORT NAME=UTronyMenuArea FILE=Textures\UTronyMenuArea.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyClientArea FILE=Textures\UTronyClientArea.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyMenuTL FILE=Textures\UTronyMenuTL.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyMenuT FILE=Textures\UTronyMenuT.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyMenuTR FILE=Textures\UTronyMenuTR.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyMenuL FILE=Textures\UTronyMenuL.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyMenuR FILE=Textures\UTronyMenuR.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyMenuBL FILE=Textures\UTronyMenuBL.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyMenuB FILE=Textures\UTronyMenuB.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyMenuBR FILE=Textures\UTronyMenuBR.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyMenuHL FILE=Textures\UTronyMenuHL.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyMenuHM FILE=Textures\UTronyMenuHM.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyMenuHR FILE=Textures\UTronyMenuHR.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyMenuLine FILE=Textures\UTronyMenuLine.pcx //GROUP="Icons" MIPS=OFF

#exec TEXTURE IMPORT NAME=UTronyBarL FILE=Textures\UTronyBarL.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyBarTile FILE=Textures\UTronyBarTile.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyBarMax FILE=Textures\UTronyBarMax.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyBarWin FILE=Textures\UTronyBarWin.pcx //GROUP="Icons" MIPS=OFF


#exec TEXTURE IMPORT NAME=UTronyBarInL FILE=Textures\UTronyBarInL.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyBarInR FILE=Textures\UTronyBarInR.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyBarInM FILE=Textures\UTronyBarInM.pcx //GROUP="Icons" MIPS=OFF

#exec TEXTURE IMPORT NAME=UTronyBarOutL FILE=Textures\UTronyBarOutL.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyBarOutR FILE=Textures\UTronyBarOutR.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyBarOutM FILE=Textures\UTronyBarOutM.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=UTronyButton FILE=Textures\UTronyButton.pcx //GROUP="Icons" MIPS=OFF

#exec TEXTURE IMPORT NAME=ChkChecked FILE=Textures\ChkChecked.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=ChkUncheckedDisabled FILE=Textures\ChkUncheckedDisabled.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=ChkCheckedDisabled FILE=Textures\ChkCheckedDisabled.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=ChkUnchecked FILE=Textures\ChkUnchecked.pcx //GROUP="Icons" MIPS=OFF

#exec TEXTURE IMPORT NAME=BlueActiveFrame FILE=Textures\BlueActiveFrame.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=BlueInactiveFrame FILE=Textures\BlueInactiveFrame.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=BlueActiveFrameS FILE=Textures\BlueActiveFrameS.pcx //GROUP="Icons" MIPS=OFF
#exec TEXTURE IMPORT NAME=BlueInactiveFrameS FILE=Textures\BlueInactiveFrameS.pcx //GROUP="Icons" MIPS=OFF

#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax PACKAGE=UTronMedia1
//=================
var Region SBVUpT;
var Region SBVUpB;
var Region SBVUpM;
var Region SBVUpC;
var Region SBVDownT;
var Region SBVDownB;
var Region SBVDownM;
var Region SBVDownC;
var Region SBVOverT;
var Region SBVOverB;
var Region SBVOverM;
var Region SBVOverC;

var Region SBHUpL;
var Region SBHUpR;
var Region SBHUpM;
var Region SBHUpC;
var Region SBHDownL;
var Region SBHDownR;
var Region SBHDownM;
var Region SBHDownC;
var Region SBHOverL;
var Region SBHOverR;
var Region SBHOverM;
var Region SBHOverC;

//=================
var() Region	SBUpUp;
var() Region	SBUpDown;
var() Region	SBUpDisabled;

var() Region	SBDownUp;
var() Region	SBDownDown;
var() Region	SBDownDisabled;

var() Region	SBLeftUp;
var() Region	SBLeftDown;
var() Region	SBLeftDisabled;

var() Region	SBRightUp;
var() Region	SBRightDown;
var() Region	SBRightDisabled;

var() Region	SBBackground;

var() Region	FrameSBL;
var() Region	FrameSB;
var() Region	FrameSBR;

var() Region	CloseBoxUp;
var() Region	CloseBoxDown;
var() int		CloseBoxOffsetX;
var() int		CloseBoxOffsetY;


const SIZEBORDER = 3;
const BRSIZEBORDER = 15;

/* Framed Window Drawing Functions */
function FW_DrawWindowFrame(UWindowFramedWindow W, Canvas C)
{
	local Texture T;
	local Region R, Temp;

	C.DrawColor.r = 255;
	C.DrawColor.g = 255;
	C.DrawColor.b = 255;

	T = W.GetLookAndFeelTexture();

	R = FrameTL;
	W.DrawStretchedTextureSegment( C, 0, 0, R.W, R.H, R.X, R.Y, R.W, R.H, T );

	R = FrameT;
	W.DrawStretchedTextureSegment( C, FrameTL.W, 0, 
									W.WinWidth - FrameTL.W
									- FrameTR.W,
									R.H, R.X, R.Y, R.W, R.H, T );

	R = FrameTR;
	W.DrawStretchedTextureSegment( C, W.WinWidth - R.W, 0, R.W, R.H, R.X, R.Y, R.W, R.H, T );
	

	if(W.bStatusBar)
		Temp = FrameSBL;
	else
		Temp = FrameBL;
	
	R = FrameL;
	W.DrawStretchedTextureSegment( C, 0, FrameTL.H,
									R.W,  
									W.WinHeight - FrameTL.H
									- Temp.H,
									R.X, R.Y, R.W, R.H, T );

	R = FrameR;
	W.DrawStretchedTextureSegment( C, W.WinWidth - R.W, FrameTL.H,
									R.W,  
									W.WinHeight - FrameTL.H
									- Temp.H,
									R.X, R.Y, R.W, R.H, T );

	if(W.bStatusBar)
		R = FrameSBL;
	else
		R = FrameBL;
	W.DrawStretchedTextureSegment( C, 0, W.WinHeight - R.H, R.W, R.H, R.X, R.Y, R.W, R.H, T );

	if(W.bStatusBar)
	{
		R = FrameSB;
		W.DrawStretchedTextureSegment( C, FrameBL.W, W.WinHeight - R.H, 
										W.WinWidth - FrameSBL.W
										- FrameSBR.W,
										R.H, R.X, R.Y, R.W, R.H, T );
	}
	else
	{
		R = FrameB;
		W.DrawStretchedTextureSegment( C, FrameBL.W, W.WinHeight - R.H, 
										W.WinWidth - FrameBL.W
										- FrameBR.W,
										R.H, R.X, R.Y, R.W, R.H, T );
	}

	if(W.bStatusBar)
		R = FrameSBR;
	else
		R = FrameBR;
	W.DrawStretchedTextureSegment( C, W.WinWidth - R.W, W.WinHeight - R.H, R.W, R.H, R.X, R.Y, 
									R.W, R.H, T );


	if(W.ParentWindow.ActiveWindow == W)
	{
		C.DrawColor = FrameActiveTitleColor;
		C.Font = W.Root.Fonts[W.F_Bold];
	}
	else
	{
		C.DrawColor = FrameInactiveTitleColor;
		C.Font = W.Root.Fonts[W.F_Normal];
	}


	W.ClipTextWidth(C, FrameTitleX, FrameTitleY, 
					W.WindowTitle, W.WinWidth - 22);

	if(W.bStatusBar) 
	{
		C.Font = W.Root.Fonts[W.F_Normal];
		C.DrawColor.r = 0;
		C.DrawColor.g = 0;
		C.DrawColor.b = 0;

		W.ClipTextWidth(C, 6, W.WinHeight - 13, W.StatusBarText, W.WinWidth - 22);

		C.DrawColor.r = 255;
		C.DrawColor.g = 255;
		C.DrawColor.b = 255;
	}
}

function FW_SetupFrameButtons(UWindowFramedWindow W, Canvas C)
{
	local Texture T;

	T = W.GetLookAndFeelTexture();

	W.CloseBox.WinLeft = W.WinWidth - CloseBoxOffsetX - CloseBoxUp.W;
	W.CloseBox.WinTop = CloseBoxOffsetY;

	W.CloseBox.SetSize(CloseBoxUp.W, CloseBoxUp.H);
	W.CloseBox.bUseRegion = True;

	W.CloseBox.UpTexture = T;
	W.CloseBox.DownTexture = T;
	W.CloseBox.OverTexture = T;
	W.CloseBox.DisabledTexture = T;

	W.CloseBox.UpRegion = CloseBoxUp;
	W.CloseBox.DownRegion = CloseBoxDown;
	W.CloseBox.OverRegion = CloseBoxUp;
	W.CloseBox.DisabledRegion = CloseBoxUp;
}

function Region FW_GetClientArea(UWindowFramedWindow W)
{
	local Region R;

	R.X = FrameL.W;
	R.Y	= FrameT.H;
	R.W = W.WinWidth - (FrameL.W + FrameR.W);
	if(W.bStatusBar) 
		R.H = W.WinHeight - (FrameT.H + FrameSB.H);
	else
		R.H = W.WinHeight - (FrameT.H + FrameB.H);

	return R;
}


function FrameHitTest FW_HitTest(UWindowFramedWindow W, float X, float Y)
{
	if((X >= 3) && (X <= W.WinWidth-3) && (Y >= 3) && (Y <= 14))
		return HT_TitleBar;
	if((X < BRSIZEBORDER && Y < SIZEBORDER) || (X < SIZEBORDER && Y < BRSIZEBORDER)) 
		return HT_NW;
	if((X > W.WinWidth - SIZEBORDER && Y < BRSIZEBORDER) || (X > W.WinWidth - BRSIZEBORDER && Y < SIZEBORDER))
		return HT_NE;
	if((X < BRSIZEBORDER && Y > W.WinHeight - SIZEBORDER)|| (X < SIZEBORDER && Y > W.WinHeight - BRSIZEBORDER)) 
		return HT_SW;
	if((X > W.WinWidth - BRSIZEBORDER) && (Y > W.WinHeight - BRSIZEBORDER))
		return HT_SE;
	if(Y < SIZEBORDER)
		return HT_N;
	if(Y > W.WinHeight - SIZEBORDER)
		return HT_S;
	if(X < SIZEBORDER)
		return HT_W;
	if(X > W.WinWidth - SIZEBORDER)	
		return HT_E;

	return HT_None;	
}

/* Client Area Drawing Functions */
function DrawClientArea(UWindowClientWindow W, Canvas C)
{
	if ( W.GetParent(class'UWindowPageControl') != None )
	/*	 C.DrawColor = RGBColor(248, 248, 248);
	else
		//C.DrawColor = RGBColor(236, 233, 216);
	//W.DrawStretchedTexture(C, 0, 0, W.WinWidth, W.WinHeight, Texture'UTronMenu.WhiteTexture');
	
	//C.DrawColor = RGBColor(255, 255, 255);
	*/
	W.DrawClippedTexture(C, 0, 0, Texture'UTronMenu.UTronyMenuTL');
	W.DrawStretchedTexture(C, 2, 0, W.WinWidth-4, 2, Texture'UTronMenu.UTronyMenuT');
	W.DrawClippedTexture(C, W.WinWidth-2, 0, Texture'UTronMenu.UTronyMenuTR');

	W.DrawClippedTexture(C, 0, W.WinHeight-2, Texture'UTronMenu.UTronyMenuBL');
	W.DrawStretchedTexture(C, 2, W.WinHeight-2, W.WinWidth-4, 2, Texture'UTronMenu.UTronyMenuB');
	W.DrawClippedTexture(C, W.WinWidth-2, W.WinHeight-2, Texture'UTronMenu.UTronyMenuBR');

	W.DrawStretchedTexture(C, 0, 2, 2, W.WinHeight-4, Texture'UTronMenu.UTronyMenuL');
	W.DrawStretchedTexture(C, W.WinWidth-2, 2, 2, W.WinHeight-4, Texture'UTronMenu.UTronyMenuR');

	W.DrawStretchedTexture(C, 2, 2, W.WinWidth-4, W.WinHeight-4, Texture'UTronMenu.UTronyClientArea');
}


/* Combo Drawing Functions */

function Combo_SetupSizes(UWindowComboControl W, Canvas C)
{
	local float TW, TH;

	C.Font = W.Root.Fonts[W.Font];
	W.TextSize(C, W.Text, TW, TH);
	
	W.WinHeight = 12 + MiscBevelT[2].H + MiscBevelB[2].H;
	
	switch(W.Align)
	{
	case TA_Left:
		W.EditAreaDrawX = W.WinWidth - W.EditBoxWidth;
		W.TextX = 0;
		break;
	case TA_Right:
		W.EditAreaDrawX = 0;	
		W.TextX = W.WinWidth - TW;
		break;
	case TA_Center:
		W.EditAreaDrawX = (W.WinWidth - W.EditBoxWidth) / 2;
		W.TextX = (W.WinWidth - TW) / 2;
		break;
	}

	W.EditAreaDrawY = (W.WinHeight - 2) / 2;
	W.TextY = (W.WinHeight - TH) / 2;

	W.EditBox.WinLeft = W.EditAreaDrawX + MiscBevelL[2].W;
	W.EditBox.WinTop = MiscBevelT[2].H;
	W.Button.WinWidth = ComboBtnUp.W;

	if(W.bButtons)
	{
		W.EditBox.WinWidth = W.EditBoxWidth - MiscBevelL[2].W - MiscBevelR[2].W - ComboBtnUp.W - SBLeftUp.W - SBRightUp.W;
		W.EditBox.WinHeight = W.WinHeight - MiscBevelT[2].H - MiscBevelB[2].H;
		W.Button.WinLeft = W.WinWidth - ComboBtnUp.W - MiscBevelR[2].W - SBLeftUp.W - SBRightUp.W;
		W.Button.WinTop = W.EditBox.WinTop;

		W.LeftButton.WinLeft = W.WinWidth - MiscBevelR[2].W - SBLeftUp.W - SBRightUp.W;
		W.LeftButton.WinTop = W.EditBox.WinTop;
		W.RightButton.WinLeft = W.WinWidth - MiscBevelR[2].W - SBRightUp.W;
		W.RightButton.WinTop = W.EditBox.WinTop;

		W.LeftButton.WinWidth = SBLeftUp.W;
		W.LeftButton.WinHeight = SBLeftUp.H;
		W.RightButton.WinWidth = SBRightUp.W;
		W.RightButton.WinHeight = SBRightUp.H;
	}
	else
	{
		W.EditBox.WinWidth = W.EditBoxWidth - MiscBevelL[2].W - MiscBevelR[2].W - ComboBtnUp.W;
		W.EditBox.WinHeight = W.WinHeight - MiscBevelT[2].H - MiscBevelB[2].H;
		W.Button.WinLeft = W.WinWidth - ComboBtnUp.W - MiscBevelR[2].W;
		W.Button.WinTop = W.EditBox.WinTop;
	}
	W.Button.WinHeight = W.EditBox.WinHeight;
}

function Combo_Draw(UWindowComboControl W, Canvas C)
{
	W.DrawMiscBevel(C, W.EditAreaDrawX, 0, W.EditBoxWidth, W.WinHeight, Misc, 2);

	if(W.Text != "")
	{
		C.DrawColor = W.TextColor;
		W.ClipText(C, W.TextX, W.TextY, W.Text);
		C.DrawColor.R = 255;
		C.DrawColor.G = 255;
		C.DrawColor.B = 255;
	}
}

function ComboList_DrawBackground(UWindowComboList W, Canvas C)
{
	W.DrawClippedTexture(C, 0, 0, Texture'UTronMenu.UTronyMenuTL');
	W.DrawStretchedTexture(C, 4, 0, W.WinWidth-8, 4, Texture'UTronMenu.UTronyMenuT');
	W.DrawClippedTexture(C, W.WinWidth-4, 0, Texture'UTronMenu.UTronyMenuTR');

	W.DrawClippedTexture(C, 0, W.WinHeight-4, Texture'UTronMenu.UTronyMenuBL');
	W.DrawStretchedTexture(C, 4, W.WinHeight-4, W.WinWidth-8, 4, Texture'UTronMenu.UTronyMenuB');
	W.DrawClippedTexture(C, W.WinWidth-4, W.WinHeight-4, Texture'UTronMenu.UTronyMenuBR');

	W.DrawStretchedTexture(C, 0, 4, 4, W.WinHeight-8, Texture'UTronMenu.UTronyMenuL');
	W.DrawStretchedTexture(C, W.WinWidth-4, 4, 4, W.WinHeight-8, Texture'UTronMenu.UTronyMenuR');

	W.DrawStretchedTexture(C, 4, 4, W.WinWidth-8, W.WinHeight-8, Texture'UTronMenu.UTronyMenuArea');
}

function ComboList_DrawItem(UWindowComboList Combo, Canvas C, float X, float Y, float W, float H, string Text, bool bSelected)
{
	C.DrawColor.R = 255;
	C.DrawColor.G = 255;
	C.DrawColor.B = 255;

	if(bSelected)
	{
		Combo.DrawClippedTexture(C, X, Y, Texture'UTronMenu.UTronyMenuHL');
		Combo.DrawStretchedTexture(C, X + 4, Y, W - 8, 16, Texture'UTronMenu.UTronyMenuHM');
		Combo.DrawClippedTexture(C, X + W - 4, Y, Texture'UTronMenu.UTronyMenuHR');
		C.DrawColor.R = 0;
		C.DrawColor.G = 0;
		C.DrawColor.B = 0;
	}
	else
	{
		C.DrawColor.R = 0;
		C.DrawColor.G = 0;
		C.DrawColor.B = 0;
	}

	Combo.ClipText(C, X + Combo.TextBorder + 2, Y + 3, Text);
}

function Checkbox_SetupSizes(UWindowCheckbox W, Canvas C)
{
	local float TW, TH;

	W.TextSize(C, W.Text, TW, TH);
	W.WinHeight = Max(TH+1, 16);
	
	switch(W.Align)
	{
	case TA_Left:
		W.ImageX = W.WinWidth - 16;
		W.TextX = 0;
		break;
	case TA_Right:
		W.ImageX = 0;	
		W.TextX = W.WinWidth - TW;
		break;
	case TA_Center:
		W.ImageX = (W.WinWidth - 16) / 2;
		W.TextX = (W.WinWidth - TW) / 2;
		break;
	}

	W.ImageY = (W.WinHeight - 16) / 2;
	W.TextY = (W.WinHeight - TH) / 2;

	if(W.bChecked) 
	{
		W.UpTexture = Texture'UTronMenu.ChkChecked';
		W.DownTexture = Texture'UTronMenu.ChkChecked';
		W.OverTexture = Texture'UTronMenu.ChkChecked';
		W.DisabledTexture = Texture'UTronMenu.ChkCheckedDisabled';
	}
	else 
	{
		W.UpTexture = Texture'UTronMenu.ChkUnchecked';
		W.DownTexture = Texture'UTronMenu.ChkUnchecked';
		W.OverTexture = Texture'UTronMenu.ChkUnchecked';
		W.DisabledTexture = Texture'UTronMenu.ChkUncheckedDisabled';
	}
}

function Combo_GetButtonBitmaps(UWindowComboButton W)
{
	local Texture T;

	T = W.GetLookAndFeelTexture();
	
	W.bUseRegion = True;

	W.UpTexture = T;
	W.DownTexture = T;
	W.OverTexture = T;
	W.DisabledTexture = T;

	W.UpRegion = ComboBtnUp;
	W.DownRegion = ComboBtnDown;
	W.OverRegion = ComboBtnUp;
	W.DisabledRegion = ComboBtnDisabled;
}

function Combo_SetupLeftButton(UWindowComboLeftButton W)
{
	local Texture T;

	T = W.GetLookAndFeelTexture();

	W.bUseRegion = True;

	W.UpTexture = T;
	W.DownTexture = T;
	W.OverTexture = T;
	W.DisabledTexture = T;

	W.UpRegion = SBLeftUp;
	W.DownRegion = SBLeftDown;
	W.OverRegion = SBLeftUp;
	W.DisabledRegion = SBLeftDisabled;
}

function Combo_SetupRightButton(UWindowComboRightButton W)
{
	local Texture T;

	T = W.GetLookAndFeelTexture();

	W.bUseRegion = True;

	W.UpTexture = T;
	W.DownTexture = T;
	W.OverTexture = T;
	W.DisabledTexture = T;

	W.UpRegion = SBRightUp;
	W.DownRegion = SBRightDown;
	W.OverRegion = SBRightUp;
	W.DisabledRegion = SBRightDisabled;
}



function Editbox_SetupSizes(UWindowEditControl W, Canvas C)
{
	local float TW, TH;
	local int B;

	B = EditBoxBevel;
		
	C.Font = W.Root.Fonts[W.Font];
	W.TextSize(C, W.Text, TW, TH);
	
	W.WinHeight = 12 + MiscBevelT[B].H + MiscBevelB[B].H;
	
	switch(W.Align)
	{
	case TA_Left:
		W.EditAreaDrawX = W.WinWidth - W.EditBoxWidth;
		W.TextX = 0;
		break;
	case TA_Right:
		W.EditAreaDrawX = 0;	
		W.TextX = W.WinWidth - TW;
		break;
	case TA_Center:
		W.EditAreaDrawX = (W.WinWidth - W.EditBoxWidth) / 2;
		W.TextX = (W.WinWidth - TW) / 2;
		break;
	}

	W.EditAreaDrawY = (W.WinHeight - 2) / 2;
	W.TextY = (W.WinHeight - TH) / 2;

	W.EditBox.WinLeft = W.EditAreaDrawX + MiscBevelL[B].W;
	W.EditBox.WinTop = MiscBevelT[B].H;
	W.EditBox.WinWidth = W.EditBoxWidth - MiscBevelL[B].W - MiscBevelR[B].W;
	W.EditBox.WinHeight = W.WinHeight - MiscBevelT[B].H - MiscBevelB[B].H;
}

function Editbox_Draw(UWindowEditControl W, Canvas C)
{
	W.DrawMiscBevel(C, W.EditAreaDrawX, 0, W.EditBoxWidth, W.WinHeight, Misc, EditBoxBevel);

	if(W.Text != "")
	{
		C.DrawColor = W.TextColor;
		W.ClipText(C, W.TextX, W.TextY, W.Text);
		C.DrawColor.R = 255;
		C.DrawColor.G = 255;
		C.DrawColor.B = 255;
	}
}

function ControlFrame_SetupSizes(UWindowControlFrame W, Canvas C)
{
	local int B;

	B = EditBoxBevel;
		
	W.Framed.WinLeft = MiscBevelL[B].W;
	W.Framed.WinTop = MiscBevelT[B].H;
	W.Framed.SetSize(W.WinWidth - MiscBevelL[B].W - MiscBevelR[B].W, W.WinHeight - MiscBevelT[B].H - MiscBevelB[B].H);
}

function ControlFrame_Draw(UWindowControlFrame W, Canvas C)
{
	C.DrawColor.R = 255;
	C.DrawColor.G = 255;
	C.DrawColor.B = 255;
	
	W.DrawStretchedTexture(C, 0, 0, W.WinWidth, W.WinHeight, Texture'UTronMenu.WhiteTexture');
	W.DrawMiscBevel(C, 0, 0, W.WinWidth, W.WinHeight, Misc, EditBoxBevel);
}

function Tab_DrawTab(UWindowTabControlTabArea Tab, Canvas C, bool bActiveTab, bool bLeftmostTab, float X, float Y, float W, float H, string Text, bool bShowText)
{
	local Region R;
	local Texture T;
	local float TW, TH;

	C.DrawColor.R = 255;
	C.DrawColor.G = 255;
	C.DrawColor.B = 255;

	T = Tab.GetLookAndFeelTexture();
	
	if(bActiveTab)
	{
		R = TabSelectedL;
		Tab.DrawStretchedTextureSegment( C, X, Y, R.W, R.H, R.X, R.Y, R.W, R.H, T );

		R = TabSelectedM;
		Tab.DrawStretchedTextureSegment( C, X+TabSelectedL.W, Y, 
										W - TabSelectedL.W
										- TabSelectedR.W,
										R.H, R.X, R.Y, R.W, R.H, T );

		R = TabSelectedR;
		Tab.DrawStretchedTextureSegment( C, X + W - R.W, Y, R.W, R.H, R.X, R.Y, R.W, R.H, T );

		C.Font = Tab.Root.Fonts[Tab.F_Bold];
		C.DrawColor.R = 0;
		C.DrawColor.G = 0;
		C.DrawColor.B = 0;

		if(bShowText)
		{
			Tab.TextSize(C, Text, TW, TH);
			Tab.ClipText(C, X + (W-TW)/2, Y + 3, Text, True);
		}
	}
	else
	{
		R = TabUnselectedL;
		Tab.DrawStretchedTextureSegment( C, X, Y, R.W, R.H, R.X, R.Y, R.W, R.H, T );

		R = TabUnselectedM;
		Tab.DrawStretchedTextureSegment( C, X+TabUnselectedL.W, Y, 
										W - TabUnselectedL.W
										- TabUnselectedR.W,
										R.H, R.X, R.Y, R.W, R.H, T );

		R = TabUnselectedR;
		Tab.DrawStretchedTextureSegment( C, X + W - R.W, Y, R.W, R.H, R.X, R.Y, R.W, R.H, T );

		C.Font = Tab.Root.Fonts[Tab.F_Normal];
		C.DrawColor.R = 0;
		C.DrawColor.G = 0;
		C.DrawColor.B = 0;

		if(bShowText)
		{
			Tab.TextSize(C, Text, TW, TH);
			Tab.ClipText(C, X + (W-TW)/2, Y + 4, Text, True);
		}
	}
}

function SB_SetupUpButton(UWindowSBUpButton W)
{
	local Texture T;

	T = W.GetLookAndFeelTexture();

	W.bUseRegion = True;

	W.UpTexture = T;
	W.DownTexture = T;
	W.OverTexture = T;
	W.DisabledTexture = T;

	W.UpRegion = SBUpUp;
	W.DownRegion = SBUpDown;
	W.OverRegion = SBUpUp;
	W.DisabledRegion = SBUpDisabled;
}

function SB_SetupDownButton(UWindowSBDownButton W)
{
	local Texture T;

	T = W.GetLookAndFeelTexture();

	W.bUseRegion = True;

	W.UpTexture = T;
	W.DownTexture = T;
	W.OverTexture = T;
	W.DisabledTexture = T;

	W.UpRegion = SBDownUp;
	W.DownRegion = SBDownDown;
	W.OverRegion = SBDownUp;
	W.DisabledRegion = SBDownDisabled;
}



function SB_SetupLeftButton(UWindowSBLeftButton W)
{
	local Texture T;

	T = W.GetLookAndFeelTexture();

	W.bUseRegion = True;

	W.UpTexture = T;
	W.DownTexture = T;
	W.OverTexture = T;
	W.DisabledTexture = T;

	W.UpRegion = SBLeftUp;
	W.DownRegion = SBLeftDown;
	W.OverRegion = SBLeftUp;
	W.DisabledRegion = SBLeftDisabled;
}

function SB_SetupRightButton(UWindowSBRightButton W)
{
	local Texture T;

	T = W.GetLookAndFeelTexture();

	W.bUseRegion = True;

	W.UpTexture = T;
	W.DownTexture = T;
	W.OverTexture = T;
	W.DisabledTexture = T;

	W.UpRegion = SBRightUp;
	W.DownRegion = SBRightDown;
	W.OverRegion = SBRightUp;
	W.DisabledRegion = SBRightDisabled;
}


function SB_VDraw(UWindowVScrollbar W, Canvas C)
{
	local Region R;
	local Texture T;

	T = W.GetLookAndFeelTexture();

	R = SBBackground;
	W.DrawStretchedTextureSegment( C, 0, 0, W.WinWidth, W.WinHeight, R.X, R.Y, R.W, R.H, T);
	
	if(!W.bDisabled)
	{
		W.DrawUpBevel( C, 0, W.ThumbStart, Size_ScrollbarWidth,	W.ThumbHeight, T);
	}
}

function SB_HDraw(UWindowHScrollbar W, Canvas C)
{
	local Region R;
	local Texture T;

	T = W.GetLookAndFeelTexture();

	R = SBBackground;
	W.DrawStretchedTextureSegment( C, 0, 0, W.WinWidth, W.WinHeight, R.X, R.Y, R.W, R.H, T);
	
	if(!W.bDisabled) 
	{
		W.DrawUpBevel( C, W.ThumbStart, 0, W.ThumbWidth, Size_ScrollbarWidth, T);
	}
}

//=================================================================================


function Tab_SetupLeftButton(UWindowTabControlLeftButton W)
{
	local Texture T;

	T = W.GetLookAndFeelTexture();


	W.WinWidth = Size_ScrollbarButtonHeight;
	W.WinHeight = Size_ScrollbarWidth;
	W.WinTop = Size_TabAreaHeight - W.WinHeight;
	W.WinLeft = W.ParentWindow.WinWidth - 2*W.WinWidth;

	W.bUseRegion = True;

	W.UpTexture = T;
	W.DownTexture = T;
	W.OverTexture = T;
	W.DisabledTexture = T;

	W.UpRegion = SBLeftUp;
	W.DownRegion = SBLeftDown;
	W.OverRegion = SBLeftUp;
	W.DisabledRegion = SBLeftDisabled;
}

function Tab_SetupRightButton(UWindowTabControlRightButton W)
{
	local Texture T;

	T = W.GetLookAndFeelTexture();

	W.WinWidth = Size_ScrollbarButtonHeight;
	W.WinHeight = Size_ScrollbarWidth;
	W.WinTop = Size_TabAreaHeight - W.WinHeight;
	W.WinLeft = W.ParentWindow.WinWidth - W.WinWidth;

	W.bUseRegion = True;

	W.UpTexture = T;
	W.DownTexture = T;
	W.OverTexture = T;
	W.DisabledTexture = T;

	W.UpRegion = SBRightUp;
	W.DownRegion = SBRightDown;
	W.OverRegion = SBRightUp;
	W.DisabledRegion = SBRightDisabled;
}

function Tab_SetTabPageSize(UWindowPageControl W, UWindowPageWindow P)
{
	P.WinLeft = 2;
	P.WinTop = W.TabArea.WinHeight-(TabSelectedM.H-TabUnselectedM.H) + 3;
	P.SetSize(W.WinWidth - 4, W.WinHeight-(W.TabArea.WinHeight-(TabSelectedM.H-TabUnselectedM.H)) - 6);
}

function Tab_DrawTabPageArea(UWindowPageControl W, Canvas C, UWindowPageWindow P)
{
	W.DrawStretchedTexture(C, 0, W.TabArea.WinHeight - (TabSelectedM.H - TabUnselectedM.H),
			1, W.WinHeight - (W.TabArea.WinHeight - (TabSelectedM.H - TabUnselectedM.H)),
			Texture'UWindow.WhiteTexture');
	W.DrawStretchedTexture(C, W.WinWidth - 1, W.TabArea.WinHeight - (TabSelectedM.H - TabUnselectedM.H),
			1, W.WinHeight, Texture'UWindow.WhiteTexture');
	W.DrawStretchedTexture(C, 0, W.TabArea.WinHeight - (TabSelectedM.H - TabUnselectedM.H), W.WinWidth,
			1, Texture'UWindow.WhiteTexture');
	W.DrawStretchedTexture(C, 0, W.WinHeight - 1,
			W.WinWidth, 1, Texture'UWindow.WhiteTexture');
	
	
	
	//W.DrawUpBevel( C, 0, W.TabArea.WinHeight-(TabSelectedM.H-TabUnselectedM.H), W.WinWidth, W.WinHeight-(W.TabArea.WinHeight-(TabSelectedM.H-TabUnselectedM.H)), W.GetLookAndFeelTexture());
}

function Tab_GetTabSize(UWindowTabControlTabArea Tab, Canvas C, string Text, out float W, out float H)
{
	local float TW, TH;

	C.Font = Tab.Root.Fonts[Tab.F_Bold];

	Tab.TextSize( C, Text, TW, TH );
	W = TW + Size_TabSpacing;
	H = Size_TabAreaHeight;
}

function Menu_DrawMenuBar(UWindowMenuBar W, Canvas C)
{
	W.DrawClippedTexture(C, 0, 0, Texture'UTronMenu.UTronyBarL');
	W.DrawStretchedTexture( C, 16, 0, W.WinWidth - 32, 16, Texture'UTronMenu.UTronyBarTile');
	W.DrawClippedTexture(C, W.WinWidth - 16, 0, Texture'UTronMenu.UTronyBarWin');
}

function Menu_DrawMenuBarItem(UWindowMenuBar B, UWindowMenuBarItem I, float X, float Y, float W, float H, Canvas C)
{
	if(B.Selected == I)
	{
		B.DrawClippedTexture(C, X, 0, Texture'UTronMenu.UTronyBarInL');
		B.DrawClippedTexture(C, X+W-1, 0, Texture'UTronMenu.UTronyBarInR');
		B.DrawStretchedTexture(C, X+1, 0, W-2, 16, Texture'UTronMenu.UTronyBarInM');
	}
	else
	if (B.Over == I)
	{
		B.DrawClippedTexture(C, X, 0, Texture'UTronMenu.UTronyBarOutL');
		B.DrawClippedTexture(C, X+W-1, 0, Texture'UTronMenu.UTronyBarOutR');
		B.DrawStretchedTexture(C, X+1, 0, W-2, 16, Texture'UTronMenu.UTronyBarOutM');
	}

	C.Font = B.Root.Fonts[F_Normal];
	C.DrawColor.R = 0;
	C.DrawColor.G = 0;
	C.DrawColor.B = 0;

	B.ClipText(C, X + B.SPACING / 2, 3, I.Caption, True);
}

function Menu_DrawPulldownMenuBackground(UWindowPulldownMenu W, Canvas C)
{
	W.DrawClippedTexture(C, 0, 0, Texture'UTronMenu.UTronyMenuTL');
	W.DrawStretchedTexture(C, 4, 0, W.WinWidth-8, 4, Texture'UTronMenu.UTronyMenuT');
	W.DrawClippedTexture(C, W.WinWidth-4, 0, Texture'UTronMenu.UTronyMenuTR');

	W.DrawClippedTexture(C, 0, W.WinHeight-4, Texture'UTronMenu.UTronyMenuBL');
	W.DrawStretchedTexture(C, 4, W.WinHeight-4, W.WinWidth-8, 4, Texture'UTronMenu.UTronyMenuB');
	W.DrawClippedTexture(C, W.WinWidth-4, W.WinHeight-4, Texture'UTronMenu.UTronyMenuBR');

	W.DrawStretchedTexture(C, 0, 4, 4, W.WinHeight-8, Texture'UTronMenu.UTronyMenuL');
	W.DrawStretchedTexture(C, W.WinWidth-4, 4, 4, W.WinHeight-8, Texture'UTronMenu.UTronyMenuR');
	W.DrawStretchedTexture(C, 4, 4, W.WinWidth-8, W.WinHeight-8, Texture'UTronMenu.UTronyMenuArea');
}

function Menu_DrawPulldownMenuItem(UWindowPulldownMenu M, UWindowPulldownMenuItem Item, Canvas C, float X, float Y, float W, float H, bool bSelected)
{
	C.DrawColor.R = 255;
	C.DrawColor.G = 255;
	C.DrawColor.B = 255;

	Item.ItemTop = Y + M.WinTop;

	if(Item.Caption == "-")
	{
		C.DrawColor.R = 255;
		C.DrawColor.G = 255;
		C.DrawColor.B = 255;
		M.DrawStretchedTexture(C, X, Y+5, W, 2, Texture'UTronMenu.UTronyMenuLine');
		return;
	}

	C.Font = M.Root.Fonts[F_Normal];

	if(bSelected)
	{
		M.DrawClippedTexture(C, X, Y, Texture'UTronMenu.UTronyMenuHL');
		M.DrawStretchedTexture(C, X + 4, Y, W - 8, 16, Texture'UTronMenu.UTronyMenuHM');
		M.DrawClippedTexture(C, X + W - 4, Y, Texture'UTronMenu.UTronyMenuHR');
	}

	if(Item.bDisabled) 
	{
		// Black Shadow
		C.DrawColor.R = 96;
		C.DrawColor.G = 96;
		C.DrawColor.B = 96;
	}
	else
	{
		C.DrawColor.R = 0;
		C.DrawColor.G = 0;
		C.DrawColor.B = 0;
	}

	// DrawColor will render the tick black white or gray.
	if(Item.bChecked)
		M.DrawClippedTexture(C, X + 1, Y + 3, Texture'UTronMenu.MenuTick');

	if(Item.SubMenu != None)
		M.DrawClippedTexture(C, X + W - 9, Y + 3, Texture'UTronMenu.MenuSubArrow');

	M.ClipText(C, X + M.TextBorder + 2, Y + 3, Item.Caption, True);	
}

function Button_DrawSmallButton(UWindowSmallButton B, Canvas C)
{
	local float Y;

	if(B.bDisabled)
		Y = 34;
	else
	if(B.bMouseDown)
		Y = 17;
	else
		Y = 0;

	B.DrawStretchedTextureSegment(C, 0, 0, 3, 16, 0, Y, 3, 16, Texture'UTronMenu.UTronyButton');
	B.DrawStretchedTextureSegment(C, B.WinWidth - 3, 0, 3, 16, 45, Y, 3, 16, Texture'UTronMenu.UTronyButton');
	B.DrawStretchedTextureSegment(C, 3, 0, B.WinWidth-6, 16, 3, Y, 42, 16, Texture'UTronMenu.UTronyButton');
}

simulated function PlayMenuSound(UWindowWindow W, MenuSound S)
{
	switch(S)
	{
	case MS_MenuPullDown:
		W.GetPlayerOwner().PlaySound(sound'UTronMedia1.SFX.SFXbloop');
		break;
	case MS_MenuCloseUp:
		break;
	case MS_MenuItem:
		W.GetPlayerOwner().PlaySound(sound'UTronMedia1.SFX.SFXBlip');
		break;
	case MS_WindowOpen:
		W.GetPlayerOwner().PlaySound(sound'UTronMedia1.SFX.SFXGeneric05');
		break;
	case MS_WindowClose:
		W.GetPlayerOwner().PlaySound(sound'UTronMedia1.SFX.SFXGeneric06');
		break;
	case MS_ChangeTab:
		W.GetPlayerOwner().PlaySound(sound'UTronMedia1.SFX.SFXBloopbleep');
		break;
		
	}
}

defaultproperties
{
      SBVUpT=(X=0,Y=0,W=0,H=0)
      SBVUpB=(X=0,Y=0,W=0,H=0)
      SBVUpM=(X=0,Y=0,W=0,H=0)
      SBVUpC=(X=0,Y=0,W=0,H=0)
      SBVDownT=(X=0,Y=0,W=0,H=0)
      SBVDownB=(X=0,Y=0,W=0,H=0)
      SBVDownM=(X=0,Y=0,W=0,H=0)
      SBVDownC=(X=0,Y=0,W=0,H=0)
      SBVOverT=(X=0,Y=0,W=0,H=0)
      SBVOverB=(X=0,Y=0,W=0,H=0)
      SBVOverM=(X=0,Y=0,W=0,H=0)
      SBVOverC=(X=0,Y=0,W=0,H=0)
      SBHUpL=(X=0,Y=0,W=0,H=0)
      SBHUpR=(X=0,Y=0,W=0,H=0)
      SBHUpM=(X=0,Y=0,W=0,H=0)
      SBHUpC=(X=0,Y=0,W=0,H=0)
      SBHDownL=(X=0,Y=0,W=0,H=0)
      SBHDownR=(X=0,Y=0,W=0,H=0)
      SBHDownM=(X=0,Y=0,W=0,H=0)
      SBHDownC=(X=0,Y=0,W=0,H=0)
      SBHOverL=(X=0,Y=0,W=0,H=0)
      SBHOverR=(X=0,Y=0,W=0,H=0)
      SBHOverM=(X=0,Y=0,W=0,H=0)
      SBHOverC=(X=0,Y=0,W=0,H=0)
      SBUpUp=(X=0,Y=0,W=0,H=0)
      SBUpDown=(X=0,Y=0,W=0,H=0)
      SBUpDisabled=(X=0,Y=0,W=0,H=0)
      SBDownUp=(X=0,Y=0,W=0,H=0)
      SBDownDown=(X=0,Y=0,W=0,H=0)
      SBDownDisabled=(X=0,Y=0,W=0,H=0)
      SBLeftUp=(X=0,Y=0,W=0,H=0)
      SBLeftDown=(X=0,Y=0,W=0,H=0)
      SBLeftDisabled=(X=0,Y=0,W=0,H=0)
      SBRightUp=(X=0,Y=0,W=0,H=0)
      SBRightDown=(X=0,Y=0,W=0,H=0)
      SBRightDisabled=(X=0,Y=0,W=0,H=0)
      SBBackground=(X=0,Y=0,W=0,H=0)
      FrameSBL=(X=0,Y=0,W=0,H=0)
      FrameSB=(X=0,Y=0,W=0,H=0)
      FrameSBR=(X=0,Y=0,W=0,H=0)
      CloseBoxUp=(X=0,Y=0,W=0,H=0)
      CloseBoxDown=(X=0,Y=0,W=0,H=0)
      CloseBoxOffsetX=2
      CloseBoxOffsetY=2
      Active=Texture'UTronMenu.UTrongActiveFrame'
      Inactive=Texture'UTronMenu.UTrongInactiveFrame'
      ActiveS=Texture'UTronMenu.UTrongActiveFrameS'
      InactiveS=Texture'UTronMenu.UTrongInactiveFrameS'
      Misc=Texture'UTronMenu.UTrongMisc'
      HeadingInActiveTitleColor=(R=255,G=255,B=255)
      FrameTitleY=2
      Pulldown_ItemHeight=16.000000
      Pulldown_VBorder=4.000000
}
