// ====================================================================
//  Class:  UTronMedia.BitVoice
//  Parent: Botpack.VoiceMale
//
//  <Enter a description here>
// ====================================================================

#exec OBJ LOAD FILE=..\Sounds\UTronVoice.uax PACKAGE=UTronVoice

class BitVoice extends UTronVoicePack; //VoiceMale;


function SetOtherMessage(int messageIndex, PlayerReplicationInfo Recipient, out Sound MessageSound, out Float MessageTime)
{
	if ( messageIndex == 3 )
	{
		if ( FRand() < 0.3 )
			messageIndex = 7;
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
      AckSound(0)=Sound'UTronVoice.Bit.BITyes'
      AckSound(1)=Sound'UTronVoice.Bit.BITno'
      AckString(0)="Yes"
      AckString(1)="No"
      numAcks=2
}
