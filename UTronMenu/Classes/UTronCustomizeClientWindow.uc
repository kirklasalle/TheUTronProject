class UTronCustomizeClientWindow expands UTronMenuCustomizeClientWindow//UMenuCustomizeClientWindow// UTCustomizeClientWindow;
Config (UTronUser);

var int VoiceKeyNumber;
var int ConsoleKeyNumber;
 // still debating the use of extrakeybindings
function Created()
{
	local int i, j;
	local int NumBindingClasses;
	local string NextBindingClass;
	local class<UTronExtraKeyBindings> BindingClass;

	for( i=0;i<ArrayCount(AliasNames);i++ )
	{
		if(AliasNames[i] == "")
			break;
	}

	NextBindingClass = GetPlayerOwner().GetNextInt("UTronMenu.UTronExtraKeyBindings", 0);
	if(NextBindingClass != "")
	{
		while( (NextBindingClass != "") && (NumBindingClasses < 50) && (i < ArrayCount(AliasNames)) )
		{
			BindingClass = class<UTronExtraKeyBindings>(DynamicLoadObject(NextBindingClass, class'Class'));
			for( j=0;j<ArrayCount(BindingClass.default.AliasNames);j++ )
			{
				if( BindingClass.default.AliasNames[j] == "" )
					break;

				if( j == 0 )
					LabelList[i] = BindingClass.default.SectionName$","$BindingClass.default.LabelList[j];
				else
					LabelList[i] = BindingClass.default.LabelList[j];
				AliasNames[i] = BindingClass.default.AliasNames[j];		
				i++;
				if( i >= ArrayCount(AliasNames) )
					break;								
			}
			NumBindingClasses++;
			NextBindingClass = GetPlayerOwner().GetNextInt("UTronMenu.UTronExtraKeyBindings", NumBindingClasses);
		}
	}
	
	Super.Created();
}


function WindowShown()
{
	Super.WindowShown();
	Root.bAllowConsole = False;
}

function WindowHidden()
{
	Super.WindowHidden();
	Root.bAllowConsole = True;
}

function LoadExistingKeys()
{
	Super.LoadExistingKeys();

	if(Root.Console.IsA('UTronConsole'))
		BoundKey1[VoiceKeyNumber] = UTronConsole(Root.Console).SpeechKey;

	BoundKey1[ConsoleKeyNumber] = Root.Console.ConsoleKey;
}

function SetKey(int KeyNo, string KeyName)
{
	if(Selection == VoiceKeyNumber)
	{
		if(KeyNo != 1 && KeyNo != 27 && Root.Console.IsA('UTronConsole'))
		{
			UTConsole(Root.Console).SpeechKey = KeyNo;
			Root.Console.SaveConfig();

			BoundKey1[Selection] = KeyNo;
			BoundKey2[Selection] = 0;
		}
	}
	else
	if(Selection == ConsoleKeyNumber)
	{
		if(KeyNo != 1 && KeyNo != 27) // LeftMouse, Escape
		{
			Root.Console.ConsoleKey = KeyNo;
			Root.Console.SaveConfig();

			BoundKey1[Selection] = KeyNo;
			BoundKey2[Selection] = 0;
		}
	}
	else
	{
		if(KeyNo == Root.Console.ConsoleKey)
		{
			Root.Console.ConsoleKey = 0;
			Root.Console.SaveConfig();
			BoundKey1[ConsoleKeyNumber] = 0;	
		}
		if(Root.Console.IsA('UTronConsole') && KeyNo == UTConsole(Root.Console).SpeechKey)
		{
			UTConsole(Root.Console).SpeechKey = 0;
			Root.Console.SaveConfig();
			BoundKey1[VoiceKeyNumber] = 0;	
		}
		Super.SetKey(KeyNo, KeyName);
	}
}

/*
//SectionName="UTron Controls"
	LabelList(2)="Weapons, DeadlyDisc"
    	LabelList(3)="JaiLai"
    	LabelList(4)="MPLP"
    	LabelList(5)="Guard Staff"
    	LabelList(6)="EMP"
    	LabelList(7)="NPO"
    	LabelList(8)="FOO"
    	LabelList(9)="None"
	AliasNames(2)="getweapon DeadlyDisc"
    	AliasNames(3)="getweapon JaiLai"
    	AliasNames(4)="getweapon MPLP"
    	AliasNames(5)="getweapon Staff"
    	AliasNames(6)="getweapon EMP"
    	AliasNames(7)="getweapon NPO"
    	AliasNames(8)="getweapon FOO"
    	AliasNames(9)="getweapon FOO"	
	*/

defaultproperties
{
      VoiceKeyNumber=20
      ConsoleKeyNumber=20
      LabelList(0)="Player View control, First person"
      LabelList(1)="Third person"
      LabelList(2)="Disc Sub-routines (pickups or upgrades),Dock 1"
      LabelList(3)="Dock 2"
      LabelList(4)="Dock 3"
      LabelList(5)="Undock 1"
      LabelList(6)="UnDock 2"
      LabelList(7)="UnDock 3"
      LabelList(8)="UnDock All"
      LabelList(9)="Stash scroll left"
      LabelList(10)="Stash scroll right"
      AliasNames(0)="behindview 1"
      AliasNames(1)="behindview 0"
      AliasNames(2)="Dockit 0"
      AliasNames(3)="Dockit 1"
      AliasNames(4)="Dockit 2"
      AliasNames(5)="UnDockit 0"
      AliasNames(6)="UnDockit 1"
      AliasNames(7)="UnDockit 2"
      AliasNames(8)="UnDockAll"
      AliasNames(9)="ScrollStash 1"
      AliasNames(10)="ScrollStash -1"
}
