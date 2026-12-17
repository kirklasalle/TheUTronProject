// ====================================================================
//  Class:  UTron.UTronTimeMessage
//  Parent: UTron.UTronCriticalEventPlus
//
//  <Enter a description here>
// ====================================================================
class UTronTimeMessage extends CriticalEventPlus;//TimeMessage;//UTronCriticalEventPlus;

#exec OBJ LOAD FILE=..\Sounds\UTronvoice.uax PACKAGE=UTronVoice
#exec OBJ LOAD FILE=..\Sounds\UTronAIvoice.uax PACKAGE=UTronAIVoice

var localized string TimeMessage[18];
var Sound TimeSound[18];

static function string GetString(
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1, 
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject
	)
{
	return Default.TimeMessage[Switch];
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

	if ( P.ViewTarget != None )
		P.ViewTarget.PlaySound(Default.TimeSound[Switch],,4.0);
	else
		P.PlaySound(Default.TimeSound[Switch],,4.0);
}

defaultproperties
{
      TimeMessage(0)="5 minutes left in the game!"
      TimeMessage(1)=""
      TimeMessage(2)="3 minutes left in the game!"
      TimeMessage(3)="2 minutes left in the game!"
      TimeMessage(4)="1 minute left in the game!"
      TimeMessage(5)="Alert, Alert 30 seconds left!"
      TimeMessage(6)="10 seconds left! Countdown initiated"
      TimeMessage(7)="9..."
      TimeMessage(8)="8..."
      TimeMessage(9)="7..."
      TimeMessage(10)="6..."
      TimeMessage(11)="5 seconds and counting..."
      TimeMessage(12)="4..."
      TimeMessage(13)="3..."
      TimeMessage(14)="2..."
      TimeMessage(15)="1..."
      TimeMessage(16)=""
      TimeMessage(17)=""
      TimeSound(0)=Sound'UTronAIvoice.All.AIevacuationorder'
      TimeSound(1)=None
      TimeSound(2)=None
      TimeSound(3)=Sound'UTronAIvoice.All.AIdontpanic'
      TimeSound(4)=None
      TimeSound(5)=Sound'UTronAIvoice.All.AIalertalert'
      TimeSound(6)=Sound'UTronAIvoice.All.AIcountdowninit'
      TimeSound(7)=None
      TimeSound(8)=None
      TimeSound(9)=None
      TimeSound(10)=None
      TimeSound(11)=None
      TimeSound(12)=Sound'UTronVoice.1234.Four'
      TimeSound(13)=Sound'UTronVoice.1234.Three'
      TimeSound(14)=Sound'UTronVoice.1234.Two'
      TimeSound(15)=Sound'UTronVoice.1234.One'
      TimeSound(16)=None
      TimeSound(17)=None
      bBeep=False
}
