// ====================================================================
//  Class:  UTron.UTronArenaSelect
//  Parent: UTMenu.SpeechWindow
//
//  <Enter a description here>
// ====================================================================

class UTronArenaSelect extends SpeechWindow;

function Notify(UWindowWindow B, byte E)
{
	local int W, H;
	local float XWidth, YHeight, XMod, YMod, XPos, YPos, YOffset, BottomTop;
	local color TextColor;
	local int i;

	W = Root.WinWidth / 4;
	H = W;

	if(W > 256 || H > 256)
	{
		W = 256;
		H = 256;
	}

	XMod = 4*W;
	YMod = 3*H;

	switch (E)
	{
		case DE_Click:
			GetPlayerOwner().PlaySound(sound'SpeechWindowClick', SLOT_Interact);
			switch (B)
			{
				
				case OptionButtons[0]:
					UTronDDAPRI(GetPlayerOwner().PlayerReplicationInfo).myDDARole=DDA_Disc;
					Break;
				case OptionButtons[1]:
					UTronDDAPRI(GetPlayerOwner().PlayerReplicationInfo).myDDARole=DDA_JaiLai;
					Break;
				case OptionButtons[2]:
					UTronDDAPRI(GetPlayerOwner().PlayerReplicationInfo).myDDARole=DDA_Tank;
					Break;
				case OptionButtons[3]:
					UTronDDAPRI(GetPlayerOwner().PlayerReplicationInfo).myDDARole=DDA_LightCycle;
					Break;
			}
			Close();
	}
}

defaultproperties
{
      Options(0)="DeadlyDisc Arena"
      Options(1)="JaiLai Arena"
      Options(2)="Tanks"
      Options(3)="LightCycle"
      NumOptions=4
      WindowTitle="Select Arena"
}
