// ====================================================================
//  Class:  UTVoice.Guard
//  Parent: Botpack.VoiceMale
//  This is the Guard Warrior Elite Class character voice
//  This is to remain a part of the UTronVoice package
// ====================================================================

class Guard extends VoiceMale;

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
      AckSound(3)=Sound'UTronVoice.Sark.SARKgotit'
      AckString(3)="Got it"
      numAcks=1
      FFireSound(0)=Sound'UTronVoice.Guard.GUARDnullunit'
      FFireString(0)="Nullunit!"
      FFireAbbrev(0)="Nullunit"
      numFFires=1
      TauntSound(0)=Sound'UTronVoice.Guard.GUARDvacate'
      TauntSound(1)=Sound'UTronVoice.Guard.GUARDCaught'
      TauntSound(5)=Sound'UTronVoice.RAM.RAMwatchthoseff'
      TauntSound(7)=Sound'UTronVoice.RAM.RAMmakeyouplay'
      TauntSound(9)=Sound'UTronVoice.RAM.RAMThinkTheUserethere'
      TauntString(0)="Vacate entry port program !"
      TauntString(1)="We caught him trying to raid our high clearance memory"
      TauntString(2)="he came into the system with a stolen password!"
      TauntString(3)="We got a pirate program here!"
      TauntString(5)="Wanna watch those force fields!"
      TauntString(7)="Gonna make you play video games!"
      TauntString(8)="Gonna be having plenty of chances to get hurt"
      TauntString(9)="Really think the users are still there?"
      TauntAbbrev(0)="Vacate entry port program"
      TauntAbbrev(1)="We caught him"
      TauntAbbrev(2)="he came into the system"
      TauntAbbrev(3)="Wanna watch those"
      TauntAbbrev(5)="Wanna watch those"
      TauntAbbrev(7)="play video games"
      TauntAbbrev(8)="plenty of chances to get hurt!"
      TauntAbbrev(9)="users are still there?"
      numTaunts=10
      OrderString(3)="Cover me."
}
