// ====================================================================
//  Class:  UTronMedia.FlynnVoice
//  Parent: Botpack.VoiceMale
//  This is the Flynn Character voice for UTron
//  This is to remain a part of the UTronMedia package
// ====================================================================

class FlynnVoice extends UTronVoicePack; //VoiceMale;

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
      NameSound(0)=Sound'UTronVoice.UTronMale1.TM1blueleader'
      NameSound(1)=Sound'UTronVoice.UTronMale1.TM1goldleader'
      NameSound(3)=Sound'UTronVoice.UTronMale1.TM1greenleader'
      AckSound(0)=Sound'UTronVoice.UTronMale1.TM1basesecure'
      AckSound(1)=Sound'UTronVoice.UTronMale1.TM1baseuncovere'
      AckString(0)="Base is Secure !!!"
      AckString(1)="Base is Uncovered !!!"
      AckAbbrev(0)="Base is Secure"
      AckAbbrev(1)="Base is Uncovered"
      TauntSound(0)=Sound'UTronVoice.Flynn.FLYNNAha'
      TauntSound(1)=Sound'UTronVoice.Flynn.FLYNNBustedagain'
      TauntSound(2)=Sound'UTronVoice.Flynn.FLYNNBestpgm'
      TauntSound(3)=Sound'UTronVoice.Flynn.FLYNNHeyheyhey'
      TauntSound(4)=Sound'UTronVoice.Flynn.FLYNNGottenridofme'
      TauntSound(5)=Sound'UTronVoice.Flynn.FLYNNHowbout'
      TauntSound(6)=Sound'UTronVoice.Flynn.FLYNNiplaybetter'
      TauntSound(7)=Sound'UTronVoice.Flynn.FLYNNeccho'
      TauntSound(8)=Sound'UTronVoice.Flynn.FLYNNliveones'
      TauntSound(9)=Sound'UTronVoice.Flynn.FLYNNscsidata'
      TauntSound(10)=Sound'UTronVoice.Flynn.FLYNNnotyoungBright'
      TauntSound(11)=Sound'UTronVoice.Flynn.FLYNNCanforge6'
      TauntSound(12)=Sound'UTronVoice.Flynn.FLYNNArrgh'
      TauntSound(13)=Sound'UTronVoice.Flynn.FLYNNHey'
      TauntString(0)="Aha!"
      TauntString(1)="Busted again..."
      TauntString(2)="And that was my best program."
      TauntString(3)="Hey, hey, hey, it's the big master control program everybody's been talking about"
      TauntString(4)="they never should've gotten rid of me!"
      TauntString(5)="How about this one!"
      TauntString(6)="I play video games better then anybody!"
      TauntString(7)="On the other side of the screen, it all looks so easy!"
      TauntString(8)="ahh, This town is full of live ones."
      TauntString(9)="Come on you SCSI data!"
      TauntString(10)="Not so young, not so bright"
      TauntString(11)="I can forge us a group 6 access"
      TauntString(12)="Arrhg !"
      TauntString(13)="Hey !"
      TauntAbbrev(0)="Aha!"
      TauntAbbrev(1)="Busted again..."
      TauntAbbrev(2)="my best program"
      TauntAbbrev(3)="Hey, hey, hey"
      TauntAbbrev(4)="never should've gotten rid of me"
      TauntAbbrev(5)="How about this one"
      TauntAbbrev(6)="play video games better"
      TauntAbbrev(7)="it all looks so easy"
      TauntAbbrev(8)="full of live ones"
      TauntAbbrev(9)="you SCSI data"
      TauntAbbrev(10)="not so bright"
      TauntAbbrev(11)="forge us a group 6"
      TauntAbbrev(12)="Arrhg"
      TauntAbbrev(13)="Aha"
      numTaunts=14
      OrderSound(0)=Sound'UTronVoice.UTronMale1.TM1defend'
      OrderSound(1)=Sound'UTronVoice.UTronMale1.TM1maintain'
      OrderSound(2)=Sound'UTronVoice.UTronMale1.TM1attack2'
      OrderSound(3)=Sound'UTronVoice.UTronMale1.TM1coverme'
      OrderSound(4)=Sound'UTronVoice.UTronMale1.TM1freelance'
      OrderSound(10)=Sound'UTronVoice.UTronMale1.TM1attack3'
      OrderSound(11)=Sound'UTronVoice.UTronMale1.TM1getourflag'
      OrderSound(12)=Sound'UTronVoice.UTronMale1.TM1maintain'
      OrderString(0)="Defend The Base !"
      OrderString(1)="Maintain This Memory Location !"
      OrderString(2)="Assult the Domain !"
      OrderString(3)="Cover Me !"
      OrderString(4)="Activate Artificial Inteligence !"
      OrderString(10)="Assault the Tower !"
      OrderString(11)="Somebody get our Flag back !"
      OrderAbbrev(0)="Defend the Base"
      OrderAbbrev(1)="Maintain Location"
      OrderAbbrev(2)="Attack2"
      OrderAbbrev(3)="Cover Me"
      OrderAbbrev(4)="Freelance"
      OrderAbbrev(10)="Attack3"
      OrderAbbrev(11)="Get our Flag"
      OrderAbbrev(12)="Maintain Location"
      OtherSound(0)=Sound'UTronVoice.Flynn.FLYNNonlysolutn'
      OtherSound(1)=Sound'UTronVoice.Flynn.FLYNNSmalltalk'
      OtherSound(2)=Sound'UTronVoice.Flynn.FLYNNticket'
      OtherSound(3)=Sound'UTronVoice.Flynn.FLYNNWhatRyousay'
      OtherSound(4)=Sound'UTronVoice.Flynn.FLYNNprivatemem'
      OtherSound(5)=Sound'UTronVoice.Flynn.FLYNNSpaceparanoids'
      OtherSound(7)=Sound'UTronVoice.Flynn.FLYNNKiddingme'
      OtherSound(8)=Sound'UTronVoice.Flynn.FLYNNHavebeenhack'
      OtherSound(14)=Sound'UTronVoice.Flynn.FLYNNMakemyself'
      OtherSound(15)=Sound'UTronVoice.Flynn.FLYNNToomany'
      OtherSound(16)=Sound'UTronVoice.Flynn.FLYNNVerySneaky'
      OtherSound(17)=Sound'UTronVoice.Flynn.FLYNNUglyWord'
      OtherSound(18)=Sound'UTronVoice.Flynn.FLYNNMoveAside'
      OtherSound(19)=Sound'UTronVoice.Flynn.FLYNNGetTheconnect'
      OtherSound(20)=Sound'UTronVoice.Flynn.FLYNNdontpushme'
      OtherSound(21)=Sound'UTronVoice.Flynn.FLYNNbecauseman'
      OtherSound(22)=Sound'UTronVoice.Flynn.FLYNN_No'
      otherstring(0)="Like the man says... no problems only solutions."
      otherstring(1)="Never were much for small talk were ya."
      otherstring(2)="Look if this is about those parking tickets?!"
      otherstring(3)="wai.. wha..  what are you saying now?"
      otherstring(4)="Private memory file."
      otherstring(5)="Space paranoids"
      otherstring(6)="Greeting Program !"
      otherstring(7)="You're kidding me!"
      otherstring(8)="I have been doing a little hacking here as a matter of fact"
      otherstring(14)="I make these myself, you want one"
      otherstring(15)="There's too many of them !"
      otherstring(16)="very very sneaky"
      otherstring(17)="embezzling is such an ugly word !"
      OtherAbbrev(0)="no problems only solutions"
      OtherAbbrev(1)="much for small talk"
      OtherAbbrev(2)="parking tickets"
      OtherAbbrev(3)="what are you saying"
      OtherAbbrev(4)="Private memory file"
      OtherAbbrev(5)="Space paranoids"
      OtherAbbrev(6)="Greeting Program"
      OtherAbbrev(7)="You're kidding"
      OtherAbbrev(8)="doing a little hacking"
      OtherAbbrev(14)="I make these myself"
      OtherAbbrev(15)="too many of them"
      OtherAbbrev(16)="very very sneaky"
      OtherAbbrev(17)="such an ugly word"
}
