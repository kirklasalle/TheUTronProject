// ====================================================================
//  Class:  UTronMedia.GuardVoice
//  Parent: Botpack.VoiceMale
//  This is the Guard Warrior Elite Class character voice
//  This is to remain a part of the UTronMedia package
// ====================================================================

class GuardVoice extends UTronVoicePack; //VoiceMale;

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
      NameSound(0)=Sound'UTronVoice.Guard.Guard1Redleader'
      NameSound(2)=Sound'UTronVoice.Guard.Guard2Greenleader'
      NameSound(3)=Sound'UTronVoice.Guard.Guard3Goldleader'
      AckSound(0)=Sound'UTronVoice.Guard.GuardCommandReceived'
      AckSound(1)=Sound'UTronVoice.Guard.GuardConfirmed'
      AckSound(2)=Sound'UTronVoice.Guard.GuardInprogress'
      AckSound(3)=Sound'UTronVoice.Guard.GuardOnit'
      AckString(0)="Command received."
      AckString(1)="Confirmed"
      AckString(2)="I'm in progress"
      AckString(3)="I'm on it."
      numAcks=4
      FFireSound(0)=Sound'UTronVoice.Guard.GuardSameteam'
      FFireSound(1)=Sound'UTronVoice.Guard.GuardOnteamNullunit'
      FFireString(0)="uhhg! Same team!"
      FFireString(1)="I'm on your team, Nullunit!"
      FFireAbbrev(1)="On your team!"
      numFFires=2
      TauntSound(0)=Sound'UTronVoice.Guard.GuardTakethat'
      TauntSound(1)=Sound'UTronVoice.Guard.GuardYoulikethat'
      TauntSound(2)=Sound'UTronVoice.Guard.GuardYeahbitch'
      TauntSound(3)=Sound'UTronVoice.Guard.GuardBoomBaby'
      TauntSound(4)=Sound'UTronVoice.Guard.GuardBurningHigh'
      TauntSound(5)=Sound'UTronVoice.Guard.GuardNoAstroAthelete'
      TauntSound(6)=Sound'UTronVoice.Guard.GuardDerezBitch'
      TauntSound(7)=Sound'UTronVoice.Guard.GuardCantHandle'
      TauntSound(8)=Sound'UTronVoice.Guard.GuardBottleneck'
      TauntSound(9)=Sound'UTronVoice.Guard.GuardDidthathurt'
      TauntSound(10)=Sound'UTronVoice.Guard.GuardROFLMAO'
      TauntSound(11)=Sound'UTronVoice.Guard.GuardBitesthedust'
      TauntSound(12)=Sound'UTronVoice.Guard.GuardJustderez'
      TauntSound(13)=Sound'UTronVoice.Guard.Guard286'
      TauntSound(15)=Sound'UTronVoice.Guard.GuardVideopunk'
      TauntSound(16)=Sound'UTronVoice.Guard.GuardFdiskYourself'
      TauntSound(17)=Sound'UTronVoice.Guard.GUARDnullunit'
      TauntString(0)="Take that!"
      TauntString(1)="How'd You like that?"
      TauntString(2)="Yeah, bitch!"
      TauntString(3)="Boom, baby!"
      TauntString(4)="Burning on high speed"
      TauntString(5)="Ha, you're no astro athelete!"
      TauntString(6)="Derez, bitch."
      TauntString(7)="You can't HANDLE the Elite Guard."
      TauntString(8)="Bottle neck."
      TauntString(9)="Now tell me, did that hurt?."
      TauntString(10)="ROFLMAO"
      TauntString(11)="Another one bites the dust!"
      TauntString(12)="I just derezed that guy."
      TauntString(13)="286!"
      TauntString(14)="If the boys could see me now!"
      TauntString(15)="video punk!"
      TauntString(16)="Go Fdisk yourself!"
      TauntString(17)="Nullunit!"
      numTaunts=18
      MatureTaunt(2)=1
      MatureTaunt(6)=1
      OrderSound(0)=Sound'UTronVoice.Guard.GuardDefendDomain'
      OrderSound(1)=Sound'UTronVoice.Guard.GuardHoldlocation'
      OrderSound(2)=Sound'UTronVoice.Guard.GuardAssultDomain'
      OrderSound(4)=Sound'UTronVoice.Guard.GuardAlgorithmic'
      OrderSound(11)=Sound'UTronVoice.Guard.GuardSearchandDestroy'
      OrderString(0)="Defend the Domain."
      OrderString(1)="Hold your memory location."
      OrderString(2)="Assault the Domain."
      OrderString(3)="I need a fire wall!"
      OrderString(4)="Engage algorithmic procedures."
      OrderString(10)="Take their Data."
      OrderString(11)="Search and destroy all conscripts."
      OrderAbbrev(0)="Defend Domain"
      OrderAbbrev(2)="Attack Domain"
      OrderAbbrev(4)="Use AI."
      OtherSound(0)=Sound'UTronVoice.Guard.GuardSystemBreech'
      OtherSound(1)=Sound'UTronVoice.Guard.GuardGetDataback'
      OtherSound(2)=Sound'UTronVoice.Guard.GuardGotData'
      OtherSound(3)=Sound'UTronVoice.Guard.GuardGotYouSecure'
      OtherSound(4)=Sound'UTronVoice.Guard.GuardImHit'
      OtherSound(5)=Sound'UTronVoice.Guard.GuardProgramsDown'
      OtherSound(6)=Sound'UTronVoice.Guard.GuardTooMany'
      OtherSound(7)=Sound'UTronVoice.Guard.GuardExecuteprocedure'
      OtherSound(8)=Sound'UTronVoice.Guard.GuardIveGotourData'
      OtherSound(9)=Sound'UTronVoice.Guard.GuardLocationAlpha'
      OtherSound(10)=Sound'UTronVoice.Guard.GuardTransferInprogress'
      OtherSound(11)=Sound'UTronVoice.Guard.GuardDomainSecure'
      OtherSound(13)=Sound'UTronVoice.Guard.GuardNeedBackup'
      OtherSound(14)=Sound'UTronVoice.Guard.GuardTruncateProgram'
      OtherSound(15)=Sound'UTronVoice.Guard.GuardGotYouSecured'
      OtherSound(16)=Sound'UTronVoice.Guard.GuardObjectDestroyed'
      OtherSound(17)=Sound'UTronVoice.Guard.GUARDvacate'
      OtherSound(18)=Sound'UTronVoice.Guard.GUARDCaught'
      OtherSound(19)=Sound'UTronVoice.Guard.GUARDpassword'
      OtherSound(20)=Sound'UTronVoice.Guard.GUARDpiratepgm'
      otherstring(0)="We have a System breech!"
      otherstring(1)="Somebody get our Data back!"
      otherstring(2)="I've got the data."
      otherstring(3)="I've got you secure."
      otherstring(4)="I'm hit!"
      otherstring(5)="A Program's down!"
      otherstring(6)="There's too many of them!"
      otherstring(7)="You, execute procedure!"
      otherstring(8)="I've got our Data."
      otherstring(9)="I'm installed into location Alpha."
      otherstring(10)="Transfer in progress."
      otherstring(11)="Domain is secure."
      otherstring(12)="Enemy Data hack is here."
      otherstring(13)="I need backup."
      otherstring(14)="Truncate that program."
      otherstring(15)="I've got you Secured."
      otherstring(16)="Data Object destroyed."
      otherstring(17)="Vacate entry port program!"
      otherstring(18)="We caught him trying to raid our high clearance memory"
      otherstring(19)="He came into the system with a stolen password."
      otherstring(20)="Got a pirate program here."
      OtherAbbrev(1)="Get our flag!"
      OtherAbbrev(2)="Got the flag."
      OtherAbbrev(3)="Got your back."
      OtherAbbrev(6)="Under attack!"
      OtherAbbrev(8)="Got our flag."
      OtherAbbrev(9)="In position."
      OtherAbbrev(11)="Point is secure."
      OtherAbbrev(12)="Enemy carrier here."
      OtherAbbrev(15)="Got you covered."
}
