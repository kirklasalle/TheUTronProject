// ====================================================================
//  Class:  UTronVoice.Tron
//  Parent: Botpack.VoiceMale
//  This is the Tron character voice for UTron
//  This is to remain a part of the UTronVoice package
// ====================================================================

class Tron extends VoiceMale;

#exec OBJ LOAD FILE=..\Sounds\UTronVoice.uax PACKAGE=UTronVoice
#exec OBJ LOAD FILE=..\Sounds\Male2Voice.uax PACKAGE=Male2Voice


function SetOtherMessage(int messageIndex, PlayerReplicationInfo Recipient, out Sound MessageSound, out Float MessageTime)
{
	if ( messageIndex == 3 )
	{
		if ( FRand() < 0.3 )
			messageIndex = 7;
		else if ( FRand() < 0.5 )
			messageIndex = 15;
	}
	else if ( messageIndex == 4 )
	{
		if ( FRand() < 0.3 )
			messageIndex = 6;
		else if ( FRand() < 0.5 )
			messageIndex = 13;
	}
	else if ( messageIndex == 10 )
	{
		SetTimer(3 + FRand(), false); // wait for initial request to be spoken
		if ( FRand() < 0.5 )
		{
			DelayedResponse = AckString[2]$CommaText$GetCallSign(recipient);
			Phrase[0] = AckSound[2];
			PhraseTime[0] = AckTime[2];
			if ( (Level.NetMode == NM_Standalone) && (recipient.TeamID == 0) )
			{
				Phrase[1] = NameSound[recipient.Team];
				PhraseTime[1] = NameTime[recipient.Team];
			}
			return;
		}
	}
	Super.SetOtherMessage(messageIndex, Recipient, MessageSound, MessageTime);
}

defaultproperties
{
      AckSound(0)=Sound'UTronVoice.Tron.TRONTron'
      AckString(0)="Tron"
      numAcks=1
      FFireSound(0)=Sound'UTronVoice.Tron.TRONFrustrating'
      FFireSound(1)=Sound'UTronVoice.Tron.TRON_No02'
      FFireSound(2)=Sound'UTronVoice.Tron.TRONMyUser'
      FFireString(0)="Frustrating"
      FFireString(1)="No!"
      FFireString(2)="MyUser"
      FFireAbbrev(0)="Frustrating!"
      FFireAbbrev(1)="No!"
      FFireAbbrev(2)="My User"
      numFFires=3
      TauntSound(0)=Sound'UTronVoice.Tron.TRON_No'
      TauntSound(1)=Sound'UTronVoice.Tron.TRONAlsobetter'
      TauntSound(2)=Sound'UTronVoice.Tron.TRONbaitstor'
      TauntSound(3)=Sound'UTronVoice.Tron.TRONCalledTron'
      TauntSound(5)=Sound'UTronVoice.Tron.TRONDontgetit'
      TauntSound(7)=Sound'UTronVoice.Tron.TRONForgethowgood'
      TauntSound(9)=Sound'UTronVoice.Tron.TRONFreesys'
      TauntSound(10)=Sound'UTronVoice.Tron.TRONGoodLuck'
      TauntSound(11)=Sound'UTronVoice.Tron.TRONGoodPower'
      TauntSound(13)=Sound'UTronVoice.Tron.TRONnotifTronpgm01'
      TauntSound(14)=Sound'UTronVoice.Tron.TRONSantaClaus'
      TauntSound(15)=Sound'UTronVoice.Tron.TRONSentmemo'
      TauntSound(16)=Sound'UTronVoice.Tron.TRONSpaceCowboy'
      TauntSound(17)=Sound'UTronVoice.Tron.TRONWatchDog'
      TauntString(0)="No!"
      TauntString(1)="I'm also better then you!"
      TauntString(2)="System got more bugs then a bait store!"
      TauntString(3)="Well it's called Tron"
      TauntString(5)="I don't get it"
      TauntString(7)="You forget how good the power feels, until you get to a pure source"
      TauntString(8)="Another free program offline"
      TauntString(9)="My user has information that could make this a free system again"
      TauntString(10)="Good luck hotshot"
      TauntString(11)="You don't know how good the power feels!"
      TauntString(12)="You invented Space Paranoids!?!?"
      TauntString(13)="Not if my Tron program is running!"
      TauntString(14)="This guys a little like Santa Claus!"
      TauntString(15)="I sent you a memo."
      TauntString(16)="The best programmer ENCOM ever saw and he winds up playing space cowboy!"
      TauntString(17)="Watchdog the MCP as well"
      TauntAbbrev(0)="No"
      TauntAbbrev(1)="I'm also better"
      TauntAbbrev(2)="More bugs then a..."
      TauntAbbrev(3)="Well it's called Tron"
      TauntAbbrev(5)="I don't get it"
      TauntAbbrev(7)="How good the power feels"
      TauntAbbrev(8)="...free program offline"
      TauntAbbrev(9)="...free system again"
      TauntAbbrev(10)="Good luck hotshot"
      TauntAbbrev(11)="...good ...power"
      TauntAbbrev(12)="Invented Space paranoids"
      TauntAbbrev(13)="Not if Tron is running"
      TauntAbbrev(14)="little like Snata Claus"
      TauntAbbrev(15)="sent you a memo"
      TauntAbbrev(16)="Space Cowboy"
      TauntAbbrev(17)="Watchdog the MCP"
      numTaunts=18
      OrderSound(2)=Sound'UTronVoice.Sark.SARKconscripts'
      OrderSound(4)=Sound'UTronVoice.Sark.SARKgetthem01'
      OrderSound(11)=Sound'UTronVoice.Sark.SARKcontinuepursute'
      OrderString(0)="Serve your system."
      OrderString(1)="wait!"
      OrderString(2)="I want those conscripts."
      OrderString(3)="Cover me."
      OrderString(4)="Engage according to operational parameters."
      OrderString(10)="Get them!!."
      OrderString(11)="Continue pursuit of the remaining conscipts."
      OrderAbbrev(0)="Defend"
      OrderAbbrev(2)="Attack"
      OrderAbbrev(4)="Freelance."
      OtherSound(1)=Sound'UTronVoice.Sark.SARKagainstthoseguys'
      OtherSound(2)=Sound'UTronVoice.Sark.SARKbetterthings'
      OtherSound(3)=Sound'UTronVoice.Sark.SARKgroup7'
      OtherSound(4)=Sound'UTronVoice.Sark.SARKguts'
      OtherSound(5)=Sound'UTronVoice.Sark.SARKmostefficient'
      OtherSound(6)=Sound'UTronVoice.Sark.SARKmsureu'
      OtherSound(7)=Sound'UTronVoice.Sark.SARKoutofhands'
      OtherSound(10)=Sound'UTronVoice.Sark.SARKsrvsystm'
      OtherSound(11)=Sound'UTronVoice.Sark.SARKtampring'
      OtherSound(12)=Sound'UTronVoice.Sark.SARKthankyouMC'
      OtherSound(13)=Sound'UTronVoice.Sark.SARKuserwroteyou'
      OtherSound(14)=Sound'UTronVoice.Sark.SARKwhatkinaprog'
      otherstring(0)="That can be arranged!"
      otherstring(1)="I'd love to go up against one of those guys!"
      otherstring(2)="I've got things to do then to have religious discussions with you."
      otherstring(3)="I've shut down group 7 for a very good reason."
      otherstring(4)="I've been hoping you'd send me somebody with a little nit of guts!"
      otherstring(5)="The MCP is the most efficient way of handling what we do!"
      otherstring(6)="Yes I'm sure you understand it should only be a couple of days."
      otherstring(7)="It's out of your hands now."
      otherstring(8)="Renounce this superstisious and histerical belief."
      otherstring(9)="You should of joined me, we'd have made a great team."
      otherstring(10)="The MCP has chosen you to serve your system on the game grid"
      otherstring(11)="Someone with that access has been tampering."
      otherstring(12)="Thank you Master Control."
      otherstring(13)="A user even wrote you."
      otherstring(14)="What kind of program is he?!?"
      OtherAbbrev(1)="to go against those guys!"
      OtherAbbrev(2)="religious discussions."
      OtherAbbrev(3)="Shutdown group 7 access."
      OtherAbbrev(6)="I'm sure you understand."
      OtherAbbrev(8)="Renounce superstisiuos belief."
      OtherAbbrev(9)="You should've joined me."
      OtherAbbrev(11)="Someone is tampering."
      OtherAbbrev(12)="A user even wrote you."
}
