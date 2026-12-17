// ====================================================================
//  Class:  UTron.UTronMultiKill
//  Parent: Botpack.MultiKillMessage
//
//  <Enter a description here>
// ====================================================================

#exec OBJ LOAD FILE=..\Sounds\UTronvoice.uax PACKAGE=UTronVoice




class UTronMultiKill extends UTronLocalMessagePlus;


var(Messages)	localized string 	DoubleKillString;
var(Messages)	localized string 	TripleKillString;
var(Messages)	localized string 	MultiKillString;
var(Messages)	localized string 	UltraKillString;
var(Messages)	localized string 	ManiacKillString;
var(Messages)	localized string 	MonsterKillString;
var(Messages)	localized string 	ViralKillString;


static function float GetOffset(int Switch, float YL, float ClipY )
{
	return (Default.YPos/768.0) * ClipY + YL;
}

static function int GetFontSize( int Switch )
{
	if ( Switch == 1 )
		return Default.FontSize;
	else
		return 2;
}

static function string GetString(
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1, 
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject 
	)
{
	switch (Switch)
	{
		case 1:
			return Default.DoubleKillString;
			break;
		case 2:
			return Default.TripleKillString;
			break;
		case 3:
			return Default.MultiKillString;
			break;
		case 4:
			return Default.UltraKillString;
			break;
		case 5:
			return Default.ManiacKillString;
			break;
		case 6:
			return Default.MonsterKillString;
			break;
		case 7:
		case 8:
		case 9:
			return Default.ViralKillString;
			break;
	}
	return "";
}

static simulated function ClientReceive( 
	PlayerPawn P,
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1, 
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject
	)
{
	Super.ClientReceive(P, Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject);

	switch (Switch)
	{
		case 1:
			P.ClientPlaySound(sound'UTronVoice.MCP.MCPWarriorOnMesa',, true);
			break;
		case 2:
			P.ClientPlaySound(sound'UTronVoice.MCP.MCPNewRecruit',, true);
			break;
		case 3:
			P.ClientPlaySound(sound'UTronVoice.MCP.MCPBigError',, true);
			break;
		case 4:
			P.ClientPlaySound(sound'UTronVoice.MCP.MCPCannotAllow',, true);
			break;
		case 5:
			P.ClientPlaySound(sound'UTronVoice.MCP.MCPIPushBack',, true);
			break;
		case 6:
			P.ClientPlaySound(sound'UTronVoice.MCP.MCPGameGrid',, true);
			break;
		case 7:
		case 8:
		case 9:
			P.ClientPlaySound(sound'UTronVoice.MCP.MCPBrutal',, true);
			break;
	}
}

defaultproperties
{
      DoubleKillString="Another Warrior is on the Mesa!"
      TripleKillString="A new recruit"
      MultiKillString="I'm WARNING YOU, you're entering a big error!"
      UltraKillString="You Realize I cannont allow this!"
      ManiacKillString="I PUSH BACK!!"
      MonsterKillString="I'm going to have to put you on the Game Grid!!"
      ViralKillString="BRUTAL and needlessly SADISTIC !!!"
      FontSize=1
      bIsSpecial=True
      bIsUnique=True
      bFadeMessage=True
      DrawColor=(G=0,B=0)
      YPos=196.000000
      bCenter=True
}
