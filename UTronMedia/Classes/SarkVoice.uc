// ====================================================================
//  Class:  UTronMedia.SARKVoice
//  Parent: Botpack.VoiceMale
//  This is the Sark Character voice. The MCP right hand man
//  The Sark voice is remain a part of the UTronMedia package
// ====================================================================

class SARKVoice extends UTronVoicePack; //VoiceMale;

#exec OBJ LOAD FILE=..\Sounds\UTronVoice.uax PACKAGE=UTronvoice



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
      AckSound(0)=Sound'UTronVoice.Sark.SARKyougotit'
      AckSound(1)=Sound'UTronVoice.Sark.SARKsure'
      AckSound(2)=Sound'UTronVoice.Sark.SARKuser_request'
      AckSound(3)=Sound'UTronVoice.Sark.SARKgotit'
      AckSound(4)=Sound'UTronVoice.Sark.SARKacknowledge01'
      AckString(0)="You got it"
      AckString(1)="Sure"
      AckString(2)="I can't worry about every little user request"
      AckString(3)="Got it"
      AckString(4)="Acknowledge"
      numAcks=5
      FFireSound(0)=Sound'UTronVoice.Sark.SARKiwroteyou'
      FFireSound(1)=Sound'UTronVoice.Sark.SARKteam'
      FFireString(0)="Now wait a minute! I wrote you!"
      FFireString(1)="you should've joined me, we would of made a great team!"
      FFireString(2)="I have data from the MCP telling me there's somehing screwy"
      FFireAbbrev(1)="On your team!"
      numFFires=3
      TauntSound(0)=Sound'UTronVoice.Sark.SARKbitbrain'
      TauntSound(1)=Sound'UTronVoice.Sark.SARKelimination'
      TauntSound(2)=Sound'UTronVoice.Sark.SARKersdprgm'
      TauntSound(3)=Sound'UTronVoice.Sark.SARKfinish'
      TauntSound(5)=Sound'UTronVoice.Sark.SARKguts'
      TauntSound(7)=Sound'UTronVoice.Sark.SARKkeeparound'
      TauntSound(8)=Sound'UTronVoice.Sark.SARKlogicprb2'
      TauntSound(9)=Sound'UTronVoice.Sark.SARKmakelaf'
      TauntSound(10)=Sound'UTronVoice.Sark.SARKnice'
      TauntSound(11)=Sound'UTronVoice.Sark.SARKnullunit'
      TauntSound(12)=Sound'UTronVoice.Sark.SARKpersist'
      TauntSound(13)=Sound'UTronVoice.Sark.SARKprepare2terminate'
      TauntSound(14)=Sound'UTronVoice.Sark.SARKregret'
      TauntSound(15)=Sound'UTronVoice.Sark.SARKsitdown'
      TauntSound(16)=Sound'UTronVoice.Sark.SARKwait'
      TauntSound(17)=Sound'UTronVoice.Sark.SARKwouldntdare'
      TauntString(0)="Oh bitbrain!"
      TauntString(1)="Elimination?"
      TauntString(2)="We have erased that program!"
      TauntString(3)="Finsh the game!"
      TauntString(4)="Get them"
      TauntString(5)="I've been hoping you'd send me somebidy with a little bit of guts!"
      TauntString(6)="I don't know how you survived!?!"
      TauntString(7)="Maybe I should keep you around..."
      TauntString(8)="Bring in the Logic Probe!"
      TauntString(9)="Maybe I should keep you around just to make me laugh!"
      TauntString(10)="Nice."
      TauntString(11)="Nullunit!"
      TauntString(12)="You're very persistant!"
      TauntString(13)="Prepare to terminate!"
      TauntString(14)="You'll regret this!"
      TauntString(15)="Sit down."
      TauntString(16)="Wait, I need that!"
      TauntString(17)="You wouldn't dare!"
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
