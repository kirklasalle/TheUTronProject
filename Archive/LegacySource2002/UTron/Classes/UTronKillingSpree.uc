// ====================================================================
//  Class:  UTron.UTronKillingSpree
//  Parent: Botpack.KillingSpreeMessage
//
//  <Enter a description here>
// ====================================================================



#exec OBJ LOAD FILE=..\Sounds\UTronVoice.uax PACKAGE=UTronVoice



class UTronKillingSpree extends UTronCriticalEventLowPlus;


var(Messages)	localized string EndSpreeNote, EndSelfSpree, EndFemaleSpree, MultiKillString;
var(Messages)	localized string SpreeNote[10];
var(Messages)	sound SpreeSound[10];
var(Messages)	localized string EndSpreeNoteTrailer;
 
static function string GetString(
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1, 
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject
	)
{
	if (RelatedPRI_2 == None)
	{
		if (RelatedPRI_1 == None)
			return "";

		if (RelatedPRI_1.PlayerName != "")
			return RelatedPRI_1.PlayerName@Default.SpreeNote[Switch];
	} 
	else 
	{
		if (RelatedPRI_1 == None)
		{
			if (RelatedPRI_2.PlayerName != "")
			{
				if ( RelatedPRI_2.bIsFemale )
					return RelatedPRI_2.PlayerName@Default.EndFemaleSpree;
				else
					return RelatedPRI_2.PlayerName@Default.EndSelfSpree;
			}
		} 
		else 
		{
			return RelatedPRI_1.PlayerName$Default.EndSpreeNote@RelatedPRI_2.PlayerName@Default.EndSpreeNoteTrailer;
		}
	}
	return "";
}

defaultproperties
{
      EndSpreeNote="'s derezzing spree was truncated by"
      EndSelfSpree="was looking good till he formatted himself!"
      EndFemaleSpree="was looking good till she formatted herself!"
      MultiKillString=""
      spreenote(0)="is on a derezzing spree!"
      spreenote(1)="has a powersurge complex!"
      spreenote(2)="is he the MCP!"
      spreenote(3)="is a Master Program!"
      spreenote(4)="IS A USER!"
      spreenote(5)=""
      spreenote(6)=""
      spreenote(7)=""
      spreenote(8)=""
      spreenote(9)=""
      SpreeSound(0)=Sound'UTronVoice.MCP.MCPWarriorOnMesa'
      SpreeSound(1)=Sound'UTronVoice.MCP.MCPStop'
      SpreeSound(2)=Sound'UTronVoice.MCP.MCPCannotAllow'
      SpreeSound(3)=Sound'UTronVoice.MCP.MCPChances'
      SpreeSound(4)=Sound'UTronVoice.MCP.MCPWhatMadeOf'
      SpreeSound(5)=None
      SpreeSound(6)=None
      SpreeSound(7)=None
      SpreeSound(8)=None
      SpreeSound(9)=None
      EndSpreeNoteTrailer=""
      bBeep=False
}
