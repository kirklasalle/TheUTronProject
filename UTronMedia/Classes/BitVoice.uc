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
    local int AckIdx;

    if (messageIndex == 3)
    {
        if (FRand() < 0.3)
            messageIndex = 7;
    }
    else if (messageIndex == 4)
    {
        if (FRand() < 0.3)
            messageIndex = 6;
    }
    else if (messageIndex == 10)
    {
        SetTimer(3.0 + FRand(), false);
        if (FRand() < 0.5 && numAcks > 0)
        {
            AckIdx = Min(2, numAcks - 1);
            if (Recipient != None)
                DelayedResponse = AckString[AckIdx] $ CommaText $ GetCallSign(Recipient);
            else
                DelayedResponse = AckString[AckIdx];
            Phrase[0] = AckSound[AckIdx];
            PhraseTime[0] = AckTime[AckIdx];
            if (Level.NetMode == NM_Standalone && Recipient != None && Recipient.TeamID == 0 && Recipient.Team < 4)
            {
                Phrase[1] = NameSound[Recipient.Team];
                PhraseTime[1] = NameTime[Recipient.Team];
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
