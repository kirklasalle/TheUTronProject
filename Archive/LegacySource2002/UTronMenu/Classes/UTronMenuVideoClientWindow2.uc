// ====================================================================
//  Class:  UTronMenu.UTronMenuVideoClientWindow2
//  Parent: UMenu.UMenuVideoClientWindow
//
//  <Enter a description here>
// ====================================================================

class UTronMenuVideoClientWindow2 extends UMenuVideoClientWindow;

// Background
var UWindowComboControl BackgroundCombo;
var localized string BackgroundText;
var localized string BackgroundHelp;
var bool Initialized;
var string bgrs[256];
var int Maxbgr;

function Created()
{
//===========
	local bool bFoundSavedbgr;
	local int ControlWidth, ControlLeft, ControlRight;
	local int CenterWidth, CenterPos;
	local int i, MinRate, selection;
	local string NextLook, NextDefault, NextDesc;
	local string ClassLeft, ClassRight;
	// Backgrounds Pull down menu stuff
	local string Nextbgr;
	local class<TeamChanger> TempClass;
	local string Tempbgr[256];
	local string temptitles[256];
	
	Super.Created();
	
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
	
	LoadAvailableSettings();
}

function LoadAvailableSettings()
{
//=============================================
	BackgroundCombo.SetSelectedIndex(Max(BackgroundCombo.FindItemIndex2(Root.LookAndFeelClass, True), 0));
	//=============================================
bInitialized = True;
}
function BeforePaint(Canvas C, float X, float Y)
{
	local int ControlWidth, ControlLeft, ControlRight;
	local int CenterWidth, CenterPos;

	
	Super.BeforePaint(C, X, Y);

	//Backgrounds
	BackgroundCombo.SetSize(CenterWidth, 1);
	BackgroundCombo.WinLeft = CenterPos;
	BackgroundCombo.EditBoxWidth = 100;
}	

function Notify(UWindowDialogControl C, byte E)
{
	Super.Notify(C, E);

	switch(E)
	{
	case DE_Change:
		switch(C)
		{
		//=================
		case BackgroundCombo:
			UTronBackgrndschanged();
			break;
		//=================
		}
	}
}		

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

defaultproperties
{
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
}
