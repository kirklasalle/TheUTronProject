// ====================================================================
//  Class:  UTronMedia.MCPVoice
//  Parent: Botpack.VoiceMale
//  This is the Master Control Program voice (UTronVoice.MCP)
//  This is to remain a part of ther UTronMedia package
// ====================================================================
class MCPVoice expands UTronVoicePack; //VoiceMale;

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
      NameSound(0)=Sound'UTronVoice.MCP.MCPRecruit'
      NameSound(2)=Sound'UTronVoice.MCP.MCPRecruit'
      NameSound(3)=Sound'UTronVoice.MCP.MCPRecruit'
      AckSound(0)=Sound'UTronVoice.MCP.MCP68Percent'
      AckSound(1)=Sound'UTronVoice.MCP.MCPAcknowledge'
      AckSound(2)=Sound'UTronVoice.MCP.MCPEndOfLine'
      AckString(0)="There's a 68.71% chance you're right"
      AckString(1)="Acknowledged"
      AckString(2)="End of line"
      AckAbbrev(0)="68.71% Chance"
      AckAbbrev(1)="Acknowledge"
      AckAbbrev(2)="End of Line"
      numAcks=3
      FFireSound(0)=Sound'UTronVoice.MCP.MCPBigError'
      FFireSound(1)=Sound'UTronVoice.MCP.MCPBrutal'
      FFireSound(2)=Sound'UTronVoice.MCP.MCPCannotAllow'
      FFireSound(3)=Sound'UTronVoice.MCP.MCPChances'
      FFireSound(4)=Sound'UTronVoice.MCP.MCPStop'
      FFireSound(5)=Sound'UTronVoice.MCP.MCPWhatMadeOf'
      FFireString(0)="I'm warning you!  You're entering a big error!"
      FFireString(1)="You're getting brutal.  Brutal and needlessly sadistic."
      FFireString(2)="You realize I cannot allow this!"
      FFireString(3)="You'd rather take your chances with me?"
      FFireString(4)="STOP!"
      FFireString(5)="I'd like to go against you and see what you're made of."
      FFireAbbrev(0)="Big Error"
      FFireAbbrev(1)="Brutal"
      FFireAbbrev(2)="Cannot Allow This"
      FFireAbbrev(3)="Chances With Me"
      FFireAbbrev(4)="Stop"
      FFireAbbrev(5)="What You're Made Of"
      numFFires=5
      TauntSound(0)=Sound'UTronVoice.MCP.MCP900-1200'
      TauntSound(1)=Sound'UTronVoice.MCP.MCPBlowAway'
      TauntSound(2)=Sound'UTronVoice.MCP.MCPchallenge4you'
      TauntSound(3)=Sound'UTronVoice.MCP.MCPChances'
      TauntSound(5)=Sound'UTronVoice.MCP.MCPDiesPlaying'
      TauntSound(6)=Sound'UTronVoice.MCP.MCPEasyOnYou'
      TauntSound(7)=Sound'UTronVoice.MCP.MCPEndOfLine'
      TauntSound(8)=Sound'UTronVoice.MCP.MCPIPushBack'
      TauntSound(9)=Sound'UTronVoice.MCP.MCPNotAProgram'
      TauntSound(10)=Sound'UTronVoice.MCP.MCPHeIsUser'
      TauntSound(11)=Sound'UTronVoice.MCP.MCPOutsideSystems'
      TauntSound(12)=Sound'UTronVoice.MCP.MCPPentagon'
      TauntSound(13)=Sound'UTronVoice.MCP.MCPPocketCalc'
      TauntSound(14)=Sound'UTronVoice.MCP.MCPProgramsAppropriated'
      TauntSound(15)=Sound'UTronVoice.MCP.MCPWhatMadeOf'
      TauntSound(16)=Sound'UTronVoice.MCP.MCPWhoUser'
      TauntSound(17)=Sound'UTronVoice.MCP.MCPGotSmarter'
      TauntString(0)="With the information I can access, I can run things 900 to 1200 times better than any human."
      TauntString(1)="Blow him away."
      TauntString(2)="I've got a little challenge for you."
      TauntString(3)="You'd rather take your chances with me?"
      TauntString(4)="*Target De-Rezed*"
      TauntString(5)="I want him in the games until he dies playing..."
      TauntString(6)="You're in trouble, program, make it easy on yourself."
      TauntString(7)="End of line."
      TauntString(8)="Somebody pushes me, I push back."
      TauntString(9)="He's not any kind of program."
      TauntString(10)="He's a User."
      TauntString(11)="Do you realize how many outside systems I've gone into?"
      TauntString(12)="I was planning to hit the Pentagon next week."
      TauntString(13)="I wonder how you'd take to working in a pocket calculator."
      TauntString(14)="Do you realize how many programs I've appropriated?"
      TauntString(15)="I'd like to go against you and see what you're made of."
      TauntString(16)="Who's your User?"
      TauntString(17)="I've gotten 2,415 times smarter since then."
      TauntAbbrev(0)="900-1200"
      TauntAbbrev(1)="Blow Away"
      TauntAbbrev(2)="Challenge For You"
      TauntAbbrev(3)="Chances"
      TauntAbbrev(4)="*De-Rez*"
      TauntAbbrev(5)="Dies Playing"
      TauntAbbrev(6)="Easy On Yourself"
      TauntAbbrev(7)="End Of Line"
      TauntAbbrev(8)="I Push Back"
      TauntAbbrev(9)="Not A Program"
      TauntAbbrev(10)="He's A User"
      TauntAbbrev(11)="Outside Systems"
      TauntAbbrev(12)="Pentagon"
      TauntAbbrev(13)="Pocket Calculator"
      TauntAbbrev(14)="Programs Appropriated"
      TauntAbbrev(15)="What You're Made Of"
      TauntAbbrev(16)="Who's Your User"
      TauntAbbrev(17)="Smarter"
      numTaunts=18
      OrderSound(0)=Sound'UTronVoice.MCP.MCPKeepProgsOut'
      OrderSound(1)=Sound'UTronVoice.MCP.MCPMakeComfort'
      OrderSound(2)=Sound'UTronVoice.MCP.MCPchallenge4you'
      OrderSound(3)=Sound'UTronVoice.MCP.MCPIPushBack'
      OrderSound(4)=Sound'UTronVoice.MCP.MCPEndOfLine'
      OrderSound(10)=Sound'UTronVoice.MCP.MCPGetFile'
      OrderSound(11)=Sound'UTronVoice.MCP.MCPBlowAway'
      OrderString(0)="Keep those programs out of the system."
      OrderString(1)="Hold this position.  Make yourself comfortable."
      OrderString(2)="I've got a little challenge for you.  Assault the base."
      OrderString(3)="Somebody pushes me, I push back.  Cover me!"
      OrderString(4)="Engage according to operational parameters.  End of Line."
      OrderString(10)="Take their flag, and get me that Chinese language file I asked for."
      OrderString(11)="Search and destroy.  Blow 'em away."
      OrderAbbrev(0)="Defend the Base"
      OrderAbbrev(1)="Hold this Position"
      OrderAbbrev(2)="Assault the Base"
      OrderAbbrev(3)="Cover Me"
      OrderAbbrev(4)="Freelance"
      OrderAbbrev(10)="Take The Flag"
      OrderAbbrev(11)="Search and Destroy"
      OtherSound(12)=Sound'UTronVoice.MCP.MCPPresence'
      OtherSound(14)=Sound'UTronVoice.MCP.MCPWarriorOnMesa'
      otherstring(12)="I feel a presence.  The enemy flag carrier is here."
      otherstring(14)="Another warrior is on the mesa.  I need backup!"
      OtherAbbrev(12)="Enemy Flag Carrier Is Here"
      OtherAbbrev(14)="I Need Backup"
}
