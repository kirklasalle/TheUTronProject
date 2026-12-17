// ====================================================================
//  Class:  UTronMedia.TronVoice
//  Parent: Botpack.VoiceMale
//  This is the Tron character voice for UTron
//  This is to remain a part of the UTronMedia package
// ====================================================================

class TronVoice extends UTronVoicePack; //VoiceMale;

#exec OBJ LOAD FILE=..\Sounds\UTronVoice.uax PACKAGE=UTronVoice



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
      OrderSound(0)=Sound'UTronVoice.Tron.TRONWatchDog'
      OrderSound(2)=Sound'UTronVoice.Tron.TRONGoodLuck'
      OrderSound(4)=Sound'UTronVoice.Tron.TRONFreesys'
      OrderSound(11)=Sound'UTronVoice.Tron.TRONnotifTronpgm01'
      OrderString(0)="Watchdog the sector."
      OrderString(1)="Hold position, Program."
      OrderString(2)="Engage MCP forces!"
      OrderString(3)="Cover me."
      OrderString(4)="Fight for the Users."
      OrderString(10)="Breach their core!"
      OrderString(11)="Not while Tron is running!"
      OrderAbbrev(0)="Defend"
      OrderAbbrev(2)="Attack"
      OrderAbbrev(4)="Freelance"
      OtherSound(0)=Sound'UTronVoice.Tron.TRONTron'
      OtherSound(1)=Sound'UTronVoice.Tron.TRONFreesys'
      OtherSound(2)=Sound'UTronVoice.Tron.TRONGoodPower'
      OtherSound(3)=Sound'UTronVoice.Tron.TRONGoodLuck'
      OtherSound(4)=Sound'UTronVoice.Tron.TRONMyUser'
      OtherString(0)="Tron online."
      OtherString(1)="My User has information that could make this a free system again."
      OtherString(2)="You forget how good the power feels until you get to a pure source."
      OtherString(3)="Good luck, hotshot."
      OtherString(4)="I fight for the Users!"
      OtherAbbrev(0)="Tron online"
      OtherAbbrev(1)="Free system"
      OtherAbbrev(2)="Pure power"
      OtherAbbrev(3)="Good luck"
      OtherAbbrev(4)="For the Users"
}
