//class UTronMenuVideoClientWindow extends UMenuPageWindow;
class UTronMenuVideoClientWindow extends UMenuVideoClientWindow;

// Driver
var bool bInitialized;
var UWindowLabelControl DriverLabel;
var UWindowLabelControl DriverDesc;
var UWindowSmallButton DriverButton;
var localized string DriverText;
var localized string DriverHelp;
var localized string DriverButtonText;
var localized string DriverButtonHelp;

// Resolution
var UWindowComboControl ResolutionCombo;
var localized string ResolutionText;
var localized string ResolutionHelp;

var string OldSettings;

// Color Depth
var UWindowComboControl ColorDepthCombo;
var localized string ColorDepthText;
var localized string ColorDepthHelp;
var localized string BitsText;

// Texture Detail
var UWindowComboControl TextureDetailCombo;
var localized string TextureDetailText;
var localized string TextureDetailHelp;
var localized string Details[3];
var int OldTextureDetail;

// Skin Detail
var UWindowComboControl SkinDetailCombo;
var localized string SkinDetailText;
var localized string SkinDetailHelp;
var int OldSkinDetail;

// Brightness
var UWindowHSliderControl BrightnessSlider;
var localized string BrightnessText;
var localized string BrightnessHelp;

// GUI Scale
var UWindowComboControl ScaleCombo;
var localized string ScaleText;
var localized string ScaleHelp;

var localized string ScaleSizes[2];

// Mouse Speed
var UWindowHSliderControl MouseSlider;
var localized string MouseText;
var localized string MouseHelp;

// GUI Skin
var UWindowComboControl GuiSkinCombo;
var localized string GuiSkinText;
var localized string GuiSkinHelp;

// Background
var UWindowComboControl BackgroundCombo;
var localized string BackgroundText;
var localized string BackgroundHelp;
var bool Initialized;
var string bgrs[256];
var int Maxbgr;

var float ControlOffset;

var UWindowMessageBox ConfirmSettings, ConfirmDriver, ConfirmWorldTextureDetail, ConfirmSkinTextureDetail;
var localized string ConfirmSettingsTitle;
var localized string ConfirmSettingsText;
var localized string ConfirmSettingsCancelTitle;
var localized string ConfirmSettingsCancelText;
var localized string ConfirmTextureDetailTitle;
var localized string ConfirmTextureDetailText;
var localized string ConfirmDriverTitle;
var localized string ConfirmDriverText;

// Show Decals
var UWindowCheckbox ShowDecalsCheck;
var localized string ShowDecalsText;
var localized string ShowDecalsHelp;

// Min Desired Frame Rate
var UWindowEditControl MinFramerateEdit;
var localized string MinFramerateText;
var localized string MinFramerateHelp;

// Dynamic Lights
var UWindowCheckbox DynamicLightsCheck;
var localized string DynamicLightsText;
var localized string DynamicLightsHelp;

function Created()
{
	local bool bLowSoundQuality, bFoundSavedbgr;
	local int MusicVolume, SoundVolume;
	local int ControlWidth, ControlLeft, ControlRight;
	local int CenterWidth, CenterPos;
	local int i, MinRate, selection;
	local string NextLook, NextDefault, NextDesc;
	local string VideoDriverClassName, ClassLeft, ClassRight, VideoDriverDesc;
	//===========
	// Backgrounds Pull down menu stuff
	local string Nextbgr;
	local class<TeamChanger> TempClass;
	local string Tempbgr[256];
	local string temptitles[256];
	
	Super.Created();

	ControlWidth = WinWidth/2.5;
	ControlLeft = (WinWidth/2 - ControlWidth)/2;
	ControlRight = WinWidth/2 + ControlLeft;

	CenterWidth = (WinWidth/4)*3;
	CenterPos = (WinWidth - CenterWidth)/2;
	
	VideoDriverClassName = GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.GameRenderDevice Class");
	i = InStr(VideoDriverClassName, "'");
	// Get class name from class'...'
	if(i != -1)
	{
		VideoDriverClassName = Mid(VideoDriverClassName, i+1);
		i = InStr(VideoDriverClassName, "'");
		VideoDriverClassName = Left(VideoDriverClassName, i);
		ClassLeft = Left(VideoDriverClassName, InStr(VideoDriverClassName, "."));
		ClassRight = Mid(VideoDriverClassName, InStr(VideoDriverClassName, ".") + 1);
		VideoDriverDesc = Localize(ClassRight, "ClassCaption", ClassLeft);
	}
	else
		VideoDriverDesc = "VideoDriverClassName";

	// Driver
	DriverLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', ControlLeft, ControlOffset, ControlWidth, 1));
	DriverLabel.SetText(DriverText);
	DriverLabel.SetHelpText(DriverHelp);
	DriverLabel.SetFont(F_Normal);

	DriverDesc = UWindowLabelControl(CreateControl(class'UWindowLabelControl', ControlRight, ControlOffset, ControlWidth, 1));
	DriverDesc.SetText(VideoDriverDesc);
	DriverDesc.SetHelpText(DriverHelp);
	DriverDesc.SetFont(F_Normal);
	ControlOffset += 17;

	DriverButton = UWindowSmallButton(CreateControl(class'UWindowSmallButton', ControlRight, ControlOffset, 48, 16));
	DriverButton.SetText(DriverButtonText);
	DriverButton.SetFont(F_Normal);
	DriverButton.SetHelpText(DriverButtonHelp);
	ControlOffset += 25;


	// Resolution
	ResolutionCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', CenterPos, ControlOffset, CenterWidth, 1));
	ResolutionCombo.SetText(ResolutionText);
	ResolutionCombo.SetHelpText(ResolutionHelp);
	ResolutionCombo.SetFont(F_Normal);
	ResolutionCombo.SetEditable(False);
	ControlOffset += 25;

	ColorDepthCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', CenterPos, ControlOffset, CenterWidth, 1));
	ColorDepthCombo.SetText(ColorDepthText);
	ColorDepthCombo.SetHelpText(ColorDepthHelp);
	ColorDepthCombo.SetFont(F_Normal);
	ColorDepthCombo.SetEditable(False);
	ControlOffset += 25;

	// Texture Detail
	TextureDetailCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', CenterPos, ControlOffset, CenterWidth, 1));
	TextureDetailCombo.SetText(TextureDetailText);
	TextureDetailCombo.SetHelpText(TextureDetailHelp);
	TextureDetailCombo.SetFont(F_Normal);
	TextureDetailCombo.SetEditable(False);
	ControlOffset += 25;

	// The display names are localized.  These strings match the enums in UnCamMgr.cpp.
	TextureDetailCombo.AddItem(Details[0], "High");
	TextureDetailCombo.AddItem(Details[1], "Medium");
	TextureDetailCombo.AddItem(Details[2], "Low");

	// Skin Detail
	SkinDetailCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', CenterPos, ControlOffset, CenterWidth, 1));
	SkinDetailCombo.SetText(SkinDetailText);
	SkinDetailCombo.SetHelpText(SkinDetailHelp);
	SkinDetailCombo.SetFont(F_Normal);
	SkinDetailCombo.SetEditable(False);
	SkinDetailCombo.AddItem(Details[0], "High");
	SkinDetailCombo.AddItem(Details[1], "Medium");
	SkinDetailCombo.AddItem(Details[2], "Low");
	ControlOffset += 25;

	// Brightness
	BrightnessSlider = UWindowHSliderControl(CreateControl(class'UWindowHSliderControl', CenterPos, ControlOffset, CenterWidth, 1));
	BrightnessSlider.bNoSlidingNotify = True;
	BrightnessSlider.SetRange(2, 10, 1);
	BrightnessSlider.SetText(BrightnessText);
	BrightnessSlider.SetHelpText(BrightnessHelp);
	BrightnessSlider.SetFont(F_Normal);
	ControlOffset += 25;

	// GUI Mouse speed
	MouseSlider = UWindowHSliderControl(CreateControl(class'UWindowHSliderControl', CenterPos, ControlOffset, CenterWidth, 1));
	MouseSlider.bNoSlidingNotify = True;
	MouseSlider.SetRange(40, 500, 5);
	MouseSlider.SetText(MouseText);
	MouseSlider.SetHelpText(MouseHelp);
	MouseSlider.SetFont(F_Normal);
	ControlOffset += 25;

	// GUI Scale
	ScaleCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', CenterPos, ControlOffset, CenterWidth, 1));
	ScaleCombo.SetText(ScaleText);
	ScaleCombo.SetHelpText(ScaleHelp);
	ScaleCombo.SetFont(F_Normal);
	ScaleCombo.SetEditable(False);
	ScaleCombo.AddItem(ScaleSizes[0], "10");
	ScaleCombo.AddItem(ScaleSizes[1], "20");
	ControlOffset += 25;
	
	//GUI Skin
	GuiSkinCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', CenterPos, ControlOffset, CenterWidth, 1));
	GuiSkinCombo.SetText(GuiSkinText);
	GuiSkinCombo.SetHelpText(GuiSkinHelp);
	GuiSkinCombo.SetFont(F_Normal);
	GuiSkinCombo.SetEditable(False);
	
	ControlOffset += 25;
	i=0;
	GetPlayerOwner().GetNextIntDesc("UWindowLookAndFeel", 0, NextLook, NextDesc);
	while( (NextLook != "") && (i < 32) )
	{
		GuiSkinCombo.AddItem(NextDesc, NextLook);
		i++;
		GetPlayerOwner().GetNextIntDesc("UWindowLookAndFeel", i, NextLook, NextDesc);
	}
	GuiSkinCombo.Sort();
	
	//Backgrounds Pull Down Menu
	i = 0;
	BackgroundCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', CenterPos, ControlOffset, CenterWidth, 1));
	BackgroundCombo.SetText(BackgroundText);
	BackgroundCombo.SetHelpText(BackgroundHelp);
	BackgroundCombo.SetFont(F_Normal);
	BackgroundCombo.SetEditable(False);
	
	ControlOffset += 25;
	
	//Load the list of UTronChanger backgrounds installed
	GetPlayerOwner().GetNextIntDesc("TeamChanger", 0, nextbgr, NextDesc);
	while (Nextbgr != "")
		{
			Tempbgr[i] = Nextbgr;
			Temptitles[i] = nextdesc;
			i++;
			GetPlayerOwner().GetNextIntDesc("TeamChanger", i, Nextbgr, NextDesc);
		}

	// Fill the control
	for (i=0; i<256; i++)
	{
		if (Tempbgr[i] != "")
		{
			bgrs[Maxbgr] = Tempbgr[i];
	
			if ( !bFoundSavedbgr && (bgrs[Maxbgr] ~= class'UTronRootWindow'.default.TeamChanger) )
			{
				bFoundSavedbgr = true;
				Selection = Maxbgr;
			}
			TempClass = Class<TeamChanger>(DynamicLoadObject(bgrs[Maxbgr], class'Class'));
			BackgroundCombo.AddItem(temptitles[i]);
			Maxbgr++;
		}
	}

	BackgroundCombo.SetSelectedIndex(Selection);
	Initialized = True;
	BackgroundCombo.Sort();
	
	// Min Desired Framerate
	MinFramerateEdit = UWindowEditControl(CreateControl(class'UWindowEditControl', CenterPos, ControlOffset, CenterWidth, 1));
	MinFramerateEdit.SetText(MinFramerateText);
	MinFramerateEdit.SetHelpText(MinFramerateHelp);
	MinFramerateEdit.SetFont(F_Normal);
	MinFramerateEdit.SetNumericOnly(True);
	MinFramerateEdit.SetMaxLength(3);
	MinFramerateEdit.Align = TA_Left;
	MinRate = int(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager MinDesiredFrameRate"));
	MinFramerateEdit.SetValue(string(MinRate));
	ControlOffset += 25;

	// Show Decals
	ShowDecalsCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', CenterPos, ControlOffset, CenterWidth, 1));
	ShowDecalsCheck.bChecked = bool(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager Decals"));
	ShowDecalsCheck.SetText(ShowDecalsText);
	ShowDecalsCheck.SetHelpText(ShowDecalsHelp);
	ShowDecalsCheck.SetFont(F_Normal);
	ShowDecalsCheck.Align = TA_Left;
	ControlOffset += 25;

	// Dynamic Lights
	DynamicLightsCheck = UWindowCheckbox(CreateControl(class'UWindowCheckbox', CenterPos, ControlOffset, CenterWidth, 1));
	DynamicLightsCheck.bChecked = bool(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager NoDynamicLights"));
	DynamicLightsCheck.bChecked = !DynamicLightsCheck.bChecked;
	DynamicLightsCheck.SetText(DynamicLightsText);
	DynamicLightsCheck.SetHelpText(DynamicLightsHelp);
	DynamicLightsCheck.SetFont(F_Normal);
	DynamicLightsCheck.Align = TA_Left;
	ControlOffset += 25;

	LoadAvailableSettings();
}

function AfterCreate()
{
	Super.AfterCreate();

	DesiredWidth = 220;
	DesiredHeight = ControlOffset;
}

function LoadAvailableSettings()
{
	local float Brightness;
	local int P;
	local string CurrentDepth;
	local string ParseString;
	
	bInitialized = False;

	// Load available video drivers and current video driver here.

	ResolutionCombo.Clear();
	ParseString = GetPlayerOwner().ConsoleCommand("GetRes");
	P = InStr(ParseString, " ");
	while (P != -1) 
	{
		ResolutionCombo.AddItem(Left(ParseString, P));
		ParseString = Mid(ParseString, P+1);
		P = InStr(ParseString, " ");
	}
	ResolutionCombo.AddItem(ParseString);
	ResolutionCombo.SetValue(GetPlayerOwner().ConsoleCommand("GetCurrentRes"));

	ColorDepthCombo.Clear();
	ParseString = GetPlayerOwner().ConsoleCommand("GetColorDepths");
	P = InStr(ParseString, " ");
	while (P != -1) 
	{
		ColorDepthCombo.AddItem(Left(ParseString, P)@BitsText, Left(ParseString, P));
		ParseString = Mid(ParseString, P+1);
		P = InStr(ParseString, " ");
	}
	ColorDepthCombo.AddItem(ParseString@BitsText, ParseString);
	CurrentDepth = GetPlayerOwner().ConsoleCommand("GetCurrentColorDepth");
	ColorDepthCombo.SetValue(CurrentDepth@BitsText, CurrentDepth);

	GuiSkinCombo.SetSelectedIndex(Max(GuiSkinCombo.FindItemIndex2(Root.LookAndFeelClass, True), 0));
	//=============================================
	BackgroundCombo.SetSelectedIndex(Max(BackgroundCombo.FindItemIndex2(Root.LookAndFeelClass, True), 0));
	//=============================================
	OldTextureDetail = Max(0, TextureDetailCombo.FindItemIndex2(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager TextureDetail")));
	TextureDetailCombo.SetSelectedIndex(OldTextureDetail);
	OldSkinDetail = Max(0, SkinDetailCombo.FindItemIndex2(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager SkinDetail")));
	SkinDetailCombo.SetSelectedIndex(OldSkinDetail);
	Brightness = int(float(GetPlayerOwner().ConsoleCommand("get ini:Engine.Engine.ViewportManager Brightness")) * 10);
	BrightnessSlider.SetValue(Brightness);
	MouseSlider.SetValue(Root.Console.MouseScale * 100);
	ScaleCombo.SetSelectedIndex(Max(ScaleCombo.FindItemIndex2(string(int(Root.GUIScale*10))), 0));

	bInitialized = True;
}

function ResolutionChanged(float W, float H)
{
	Super.ResolutionChanged(H, H);
	if(GetPlayerOwner().ConsoleCommand("GetCurrentRes") != ResolutionCombo.GetValue())
		LoadAvailableSettings();
}

function BeforePaint(Canvas C, float X, float Y)
{
	local int ControlWidth, ControlLeft, ControlRight;
	local int CenterWidth, CenterPos;

	Super.BeforePaint(C, X, Y);

	ControlWidth = WinWidth/2.5;
	ControlLeft = (WinWidth/2 - ControlWidth)/2;
	ControlRight = WinWidth/2 + ControlLeft;

	CenterWidth = (WinWidth/4)*3;
	CenterPos = (WinWidth - CenterWidth)/2;

	DriverLabel.SetSize(CenterWidth-100, 1);
	DriverLabel.WinLeft = CenterPos;

	DriverDesc.SetSize(200, 1);
	DriverDesc.WinLeft = CenterPos + CenterWidth - 100;

	DriverButton.AutoWidth(C);
	DriverButton.WinLeft = CenterPos + CenterWidth - 100;

	ResolutionCombo.SetSize(CenterWidth, 1);
	ResolutionCombo.WinLeft = CenterPos;
	ResolutionCombo.EditBoxWidth = 100;

	ColorDepthCombo.SetSize(CenterWidth, 1);
	ColorDepthCombo.WinLeft = CenterPos;
	ColorDepthCombo.EditBoxWidth = 100;

	TextureDetailCombo.SetSize(CenterWidth, 1);
	TextureDetailCombo.WinLeft = CenterPos;
	TextureDetailCombo.EditBoxWidth = 100;

	SkinDetailCombo.SetSize(CenterWidth, 1);
	SkinDetailCombo.WinLeft = CenterPos;
	SkinDetailCombo.EditBoxWidth = 100;

	BrightnessSlider.SetSize(CenterWidth, 1);
	BrightnessSlider.SliderWidth = 100;
	BrightnessSlider.WinLeft = CenterPos;

	ScaleCombo.SetSize(CenterWidth, 1);
	ScaleCombo.WinLeft = CenterPos;
	ScaleCombo.EditBoxWidth = 100;

	MouseSlider.SetSize(CenterWidth, 1);
	MouseSlider.SliderWidth = 100;
	MouseSlider.WinLeft = CenterPos;

	GuiSkinCombo.SetSize(CenterWidth, 1);
	GuiSkinCombo.WinLeft = CenterPos;
	GuiSkinCombo.EditBoxWidth = 100;
	
	//Backgrounds
	BackgroundCombo.SetSize(CenterWidth, 1);
	BackgroundCombo.WinLeft = CenterPos;
	BackgroundCombo.EditBoxWidth = 100;

	ShowDecalsCheck.SetSize(CenterWidth-100+16, 1);
	ShowDecalsCheck.WinLeft = CenterPos;

	DynamicLightsCheck.SetSize(CenterWidth-100+16, 1);
	DynamicLightsCheck.WinLeft = CenterPos;

	MinFramerateEdit.SetSize(CenterWidth-100+30, 1);
	MinFramerateEdit.WinLeft = CenterPos;
	MinFramerateEdit.EditBoxWidth = 30;
}

function Notify(UWindowDialogControl C, byte E)
{
	Super.Notify(C, E);

	switch(E)
	{
	case DE_Click:
		switch(C)
		{
		case DriverButton:
			DriverChange();
			break;
		}
		break;
	case DE_Change:
		switch(C)
		{
		case ResolutionCombo:
		case ColorDepthCombo:
			SettingsChanged();
			break;
		case TextureDetailCombo:
			TextureDetailChanged();
			break;
		case SkinDetailCombo:
			SkinDetailChanged();
			break;
		case BrightnessSlider:
			BrightnessChanged();
			break;
		case ScaleCombo:
			ScaleChanged();
			break;
		case MouseSlider:
			MouseChanged();
			break;
		case ShowDecalsCheck:
			DecalsChanged();
			break;
		case DynamicLightsCheck:
			DynamicChanged();
			break;
		case MinFramerateEdit:
			MinFramerateChanged();
			break;
		//=================
		case BackgroundCombo:
			UTronBackgrndschanged();
			break;
		//=================
		}
		break;
	}
}

/*
 * Message Crackers
 */
//==============================
//called when the background is changed
function UTronBackgrndschanged()
{
local int Currentbgr;
	if (!Initialized)
		return;
		Currentbgr = BackgroundCombo.GetSelectedIndex();
		if (UTronrootwindow(root)!=none)		// Fixes the ut.log script warning
			UTronRootWindow(root).TeamChanger = bgrs[currentbgr];
			class'UTronRootWindow'.default.TeamChanger = bgrs[currentbgr];
			class'UTronRootWindow'.static.staticsaveconfig();  //save it!
}


//==============================

function DriverChange()
{
	ConfirmDriver = MessageBox(ConfirmDriverTitle, ConfirmDriverText, MB_YesNo, MR_No);
}

function SettingsChanged()
{
	local string NewSettings;

	if(bInitialized)
	{
		OldSettings = GetPlayerOwner().ConsoleCommand("GetCurrentRes")$"x"$GetPlayerOwner().ConsoleCommand("GetCurrentColorDepth");
		NewSettings = ResolutionCombo.GetValue()$"x"$ColorDepthCombo.GetValue2();

		if(NewSettings != OldSettings)
		{
			GetPlayerOwner().ConsoleCommand("SetRes "$NewSettings);
			LoadAvailableSettings();
			ConfirmSettings = MessageBox(ConfirmSettingsTitle, ConfirmSettingsText, MB_YesNo, MR_No, MR_None, 10);
		}
	}
}

function MessageBoxDone(UWindowMessageBox W, MessageBoxResult Result)
{
	if(W == ConfirmSettings)
	{
		ConfirmSettings = None;
		if(Result != MR_Yes)
		{
			GetPlayerOwner().ConsoleCommand("SetRes "$OldSettings);
			LoadAvailableSettings();			
			MessageBox(ConfirmSettingsCancelTitle, ConfirmSettingsCancelText, MB_OK, MR_OK, MR_OK);
		}
	}
	else
	if(W == ConfirmDriver)
	{
		ConfirmDriver = None;
		if(Result == MR_Yes)
		{
			GetParent(class'UWindowFramedWindow').Close();
			Root.Console.CloseUWindow();
			GetPlayerOwner().ConsoleCommand("RELAUNCH UTronProject.exe INI=UTronProject.ini USER=UTronUser.ini -changevideo");//======testing
		}
	}
	if(W == ConfirmSkinTextureDetail)
	{
		if(Result == MR_Yes)
			OldSkinDetail = SkinDetailCombo.GetSelectedIndex();
		else
			SkinDetailCombo.SetSelectedIndex(OldSkinDetail);
	}
	if(W == ConfirmWorldTextureDetail)
	{
		if(Result == MR_Yes)
			OldTextureDetail = TextureDetailCombo.GetSelectedIndex();
		else
			TextureDetailCombo.SetSelectedIndex(OldTextureDetail);
	}
}

function TextureDetailChanged()
{
	if(bInitialized)
	{
		TextureDetailSet();
		if( TextureDetailCombo.GetSelectedIndex() < OldTextureDetail )
			ConfirmWorldTextureDetail = MessageBox(ConfirmTextureDetailTitle, ConfirmTextureDetailText, MB_YesNo, MR_No, MR_None);	
		else
			OldTextureDetail = TextureDetailCombo.GetSelectedIndex();
	}
}

function TextureDetailSet()
{
	GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager TextureDetail "$TextureDetailCombo.GetValue2());
}

function SkinDetailChanged()
{
	local int D;
	if(bInitialized)
	{
		SkinDetailSet();
		if( SkinDetailCombo.GetSelectedIndex() < OldSkinDetail )
			ConfirmSkinTextureDetail = MessageBox(ConfirmTextureDetailTitle, ConfirmTextureDetailText, MB_YesNo, MR_No, MR_None);	
		else
			OldSkinDetail = SkinDetailCombo.GetSelectedIndex();
	}
}

function SkinDetailSet()
{
	GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager SkinDetail "$SkinDetailCombo.GetValue2());
}

function BrightnessChanged()
{
	if(bInitialized)
	{
		GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager Brightness "$(BrightnessSlider.Value / 10));
		GetPlayerOwner().ConsoleCommand("FLUSH");
	}
}

function ScaleChanged()
{
	if(bInitialized)
	{
		Root.SetScale(float(ScaleCombo.GetValue2())/10);
		Root.SaveConfig();
	}
}

function MouseChanged()
{
	if(bInitialized)
	{
		Root.Console.MouseScale = (MouseSlider.Value / 100);
		Root.Console.SaveConfig();
	}
}

function DecalsChanged()
{
	GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager Decals "$ShowDecalsCheck.bChecked);
}

function DynamicChanged()
{
	GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager NoDynamicLights "$!DynamicLightsCheck.bChecked);
}

function MinFramerateChanged()
{
	GetPlayerOwner().ConsoleCommand("set ini:Engine.Engine.ViewportManager MinDesiredFrameRate "$MinFramerateEdit.EditBox.Value);
}

function SaveConfigs()
{
	GetPlayerOwner().SaveConfig();
	Root.Console.SaveConfig();
	Super.SaveConfigs();
	if(GuiSkinCombo.GetValue2() != Root.LookAndFeelClass)
		Root.ChangeLookAndFeel(GuiSkinCombo.GetValue2());
		Root.console.rootwindow = "UTronMenu.TeamChanger";
	if
	 (root.console.rootwindow == "UTronMenu.UTronRootWindow")
		root.console.rootwindow = "UTronMenu.UTronRootWindow";
		root.console.resetuwindow();  //So there won't have to be a restart.
}






/*

function MessageBoxDone(UWindowMessageBox W, MessageBoxResult Result)
{
	if(W == ConfirmSettings)
	{
		ConfirmSettings = None;
		if(Result != MR_Yes)
		{
			GetPlayerOwner().ConsoleCommand("SetRes "$OldSettings);
			LoadAvailableSettings();			
			MessageBox(ConfirmSettingsCancelTitle, ConfirmSettingsCancelText, MB_OK, MR_OK, MR_OK);
		}
	}
	else
	if(W == ConfirmDriver)
	{
		ConfirmDriver = None;
		if(Result == MR_Yes)
		{
			GetParent(class'UWindowFramedWindow').Close();
			Root.Console.CloseUWindow();
			GetPlayerOwner().ConsoleCommand("RELAUNCH UTronProject.exe -changevideo INI=UTronProject.ini USERINI=UTronUser.ini");
		}
	}
	if(W == ConfirmSkinTextureDetail)
	{
		if(Result == MR_Yes)
			OldSkinDetail = SkinDetailCombo.GetSelectedIndex();
		else
			SkinDetailCombo.SetSelectedIndex(OldSkinDetail);
	}
	if(W == ConfirmWorldTextureDetail)
	{
		if(Result == MR_Yes)
			OldTextureDetail = TextureDetailCombo.GetSelectedIndex();
		else
			TextureDetailCombo.SetSelectedIndex(OldTextureDetail);
	}
}
*/

defaultproperties
{
      bInitialized=False
      DriverLabel=None
      DriverDesc=None
      DriverButton=None
      DriverText="Video Driver"
      DriverHelp="This is the current video driver.  Use the Change button to change video drivers."
      DriverButtonText="Change"
      DriverButtonHelp="Press this button to change your video driver."
      ResolutionCombo=None
      ResolutionText="Resolution"
      ResolutionHelp="Select a new screen resolution."
      OldSettings=""
      ColorDepthCombo=None
      ColorDepthText="Color Depth"
      ColorDepthHelp="Select a new color depth."
      BitsText="bit"
      TextureDetailCombo=None
      TextureDetailText="World Texture Detail"
      TextureDetailHelp="Change the texture detail of world geometry.  Use a lower texture detail to improve game performance."
      Details(0)="High"
      Details(1)="Medium"
      Details(2)="Low"
      OldTextureDetail=0
      SkinDetailCombo=None
      SkinDetailText="Skin Detail"
      SkinDetailHelp="Change the detail of player skins.  Use a lower skin detail to improve game performance."
      OldSkinDetail=0
      BrightnessSlider=None
      BrightnessText="Brightness"
      BrightnessHelp="Adjust display brightness."
      ScaleCombo=None
      ScaleText="Font Size"
      ScaleHelp="Adjust the size of elements in the User Interface."
      ScaleSizes(0)="Normal"
      ScaleSizes(1)="Double"
      MouseSlider=None
      MouseText="GUI Mouse Speed"
      MouseHelp="Adjust the speed of the mouse in the User Interface."
      GuiSkinCombo=None
      GuiSkinText="GUI Team Skin"
      GuiSkinHelp="Change the look of the User Interface to a custom team skin."
      BackgroundCombo=None
      BackgroundText="Desktop Team Skin"
      BackgroundHelp="Change the desktop to a custom team skin!"
      Initialized=False
      bgrs(0)=""
      bgrs(1)=""
      bgrs(2)=""
      bgrs(3)=""
      bgrs(4)=""
      bgrs(5)=""
      bgrs(6)=""
      bgrs(7)=""
      bgrs(8)=""
      bgrs(9)=""
      bgrs(10)=""
      bgrs(11)=""
      bgrs(12)=""
      bgrs(13)=""
      bgrs(14)=""
      bgrs(15)=""
      bgrs(16)=""
      bgrs(17)=""
      bgrs(18)=""
      bgrs(19)=""
      bgrs(20)=""
      bgrs(21)=""
      bgrs(22)=""
      bgrs(23)=""
      bgrs(24)=""
      bgrs(25)=""
      bgrs(26)=""
      bgrs(27)=""
      bgrs(28)=""
      bgrs(29)=""
      bgrs(30)=""
      bgrs(31)=""
      bgrs(32)=""
      bgrs(33)=""
      bgrs(34)=""
      bgrs(35)=""
      bgrs(36)=""
      bgrs(37)=""
      bgrs(38)=""
      bgrs(39)=""
      bgrs(40)=""
      bgrs(41)=""
      bgrs(42)=""
      bgrs(43)=""
      bgrs(44)=""
      bgrs(45)=""
      bgrs(46)=""
      bgrs(47)=""
      bgrs(48)=""
      bgrs(49)=""
      bgrs(50)=""
      bgrs(51)=""
      bgrs(52)=""
      bgrs(53)=""
      bgrs(54)=""
      bgrs(55)=""
      bgrs(56)=""
      bgrs(57)=""
      bgrs(58)=""
      bgrs(59)=""
      bgrs(60)=""
      bgrs(61)=""
      bgrs(62)=""
      bgrs(63)=""
      bgrs(64)=""
      bgrs(65)=""
      bgrs(66)=""
      bgrs(67)=""
      bgrs(68)=""
      bgrs(69)=""
      bgrs(70)=""
      bgrs(71)=""
      bgrs(72)=""
      bgrs(73)=""
      bgrs(74)=""
      bgrs(75)=""
      bgrs(76)=""
      bgrs(77)=""
      bgrs(78)=""
      bgrs(79)=""
      bgrs(80)=""
      bgrs(81)=""
      bgrs(82)=""
      bgrs(83)=""
      bgrs(84)=""
      bgrs(85)=""
      bgrs(86)=""
      bgrs(87)=""
      bgrs(88)=""
      bgrs(89)=""
      bgrs(90)=""
      bgrs(91)=""
      bgrs(92)=""
      bgrs(93)=""
      bgrs(94)=""
      bgrs(95)=""
      bgrs(96)=""
      bgrs(97)=""
      bgrs(98)=""
      bgrs(99)=""
      bgrs(100)=""
      bgrs(101)=""
      bgrs(102)=""
      bgrs(103)=""
      bgrs(104)=""
      bgrs(105)=""
      bgrs(106)=""
      bgrs(107)=""
      bgrs(108)=""
      bgrs(109)=""
      bgrs(110)=""
      bgrs(111)=""
      bgrs(112)=""
      bgrs(113)=""
      bgrs(114)=""
      bgrs(115)=""
      bgrs(116)=""
      bgrs(117)=""
      bgrs(118)=""
      bgrs(119)=""
      bgrs(120)=""
      bgrs(121)=""
      bgrs(122)=""
      bgrs(123)=""
      bgrs(124)=""
      bgrs(125)=""
      bgrs(126)=""
      bgrs(127)=""
      bgrs(128)=""
      bgrs(129)=""
      bgrs(130)=""
      bgrs(131)=""
      bgrs(132)=""
      bgrs(133)=""
      bgrs(134)=""
      bgrs(135)=""
      bgrs(136)=""
      bgrs(137)=""
      bgrs(138)=""
      bgrs(139)=""
      bgrs(140)=""
      bgrs(141)=""
      bgrs(142)=""
      bgrs(143)=""
      bgrs(144)=""
      bgrs(145)=""
      bgrs(146)=""
      bgrs(147)=""
      bgrs(148)=""
      bgrs(149)=""
      bgrs(150)=""
      bgrs(151)=""
      bgrs(152)=""
      bgrs(153)=""
      bgrs(154)=""
      bgrs(155)=""
      bgrs(156)=""
      bgrs(157)=""
      bgrs(158)=""
      bgrs(159)=""
      bgrs(160)=""
      bgrs(161)=""
      bgrs(162)=""
      bgrs(163)=""
      bgrs(164)=""
      bgrs(165)=""
      bgrs(166)=""
      bgrs(167)=""
      bgrs(168)=""
      bgrs(169)=""
      bgrs(170)=""
      bgrs(171)=""
      bgrs(172)=""
      bgrs(173)=""
      bgrs(174)=""
      bgrs(175)=""
      bgrs(176)=""
      bgrs(177)=""
      bgrs(178)=""
      bgrs(179)=""
      bgrs(180)=""
      bgrs(181)=""
      bgrs(182)=""
      bgrs(183)=""
      bgrs(184)=""
      bgrs(185)=""
      bgrs(186)=""
      bgrs(187)=""
      bgrs(188)=""
      bgrs(189)=""
      bgrs(190)=""
      bgrs(191)=""
      bgrs(192)=""
      bgrs(193)=""
      bgrs(194)=""
      bgrs(195)=""
      bgrs(196)=""
      bgrs(197)=""
      bgrs(198)=""
      bgrs(199)=""
      bgrs(200)=""
      bgrs(201)=""
      bgrs(202)=""
      bgrs(203)=""
      bgrs(204)=""
      bgrs(205)=""
      bgrs(206)=""
      bgrs(207)=""
      bgrs(208)=""
      bgrs(209)=""
      bgrs(210)=""
      bgrs(211)=""
      bgrs(212)=""
      bgrs(213)=""
      bgrs(214)=""
      bgrs(215)=""
      bgrs(216)=""
      bgrs(217)=""
      bgrs(218)=""
      bgrs(219)=""
      bgrs(220)=""
      bgrs(221)=""
      bgrs(222)=""
      bgrs(223)=""
      bgrs(224)=""
      bgrs(225)=""
      bgrs(226)=""
      bgrs(227)=""
      bgrs(228)=""
      bgrs(229)=""
      bgrs(230)=""
      bgrs(231)=""
      bgrs(232)=""
      bgrs(233)=""
      bgrs(234)=""
      bgrs(235)=""
      bgrs(236)=""
      bgrs(237)=""
      bgrs(238)=""
      bgrs(239)=""
      bgrs(240)=""
      bgrs(241)=""
      bgrs(242)=""
      bgrs(243)=""
      bgrs(244)=""
      bgrs(245)=""
      bgrs(246)=""
      bgrs(247)=""
      bgrs(248)=""
      bgrs(249)=""
      bgrs(250)=""
      bgrs(251)=""
      bgrs(252)=""
      bgrs(253)=""
      bgrs(254)=""
      bgrs(255)=""
      Maxbgr=0
      ControlOffset=20.000000
      ConfirmSettings=None
      ConfirmDriver=None
      ConfirmWorldTextureDetail=None
      ConfirmSkinTextureDetail=None
      ConfirmSettingsTitle="Confirm Video Settings Change"
      ConfirmSettingsText="Are you sure you wish to keep these new video settings?"
      ConfirmSettingsCancelTitle="Video Settings Change"
      ConfirmSettingsCancelText="Your previous video settings have been restored."
      ConfirmTextureDetailTitle="Confirm Texture Detail"
      ConfirmTextureDetailText="Increasing texture detail above its default value may degrade performance on some machines."
      ConfirmDriverTitle="Change Video Driver"
      ConfirmDriverText="This option will restart Unreal now, and enable you to change your video driver.  Do you want to do this?"
      ShowDecalsCheck=None
      ShowDecalsText="Show Decals"
      ShowDecalsHelp="If checked, impact and gore decals will be used in game."
      MinFramerateEdit=None
      MinFramerateText="Min Desired Framerate"
      MinFramerateHelp="If your framerate falls below this value, Unreal Tournament will reduce special effects to increase your framerate."
      DynamicLightsCheck=None
      DynamicLightsText="Use Dynamic Lighting"
      DynamicLightsHelp="If checked, dynamic lighting will be used in game."
}
