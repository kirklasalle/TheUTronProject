// ====================================================================
//  Class:  UTronMedia.UTronFemaleAIVoice
//  Parent: Botpack.VoiceFemale
//
//  <Enter a description here>
// ====================================================================

class UTronFemaleAIVoice extends VoiceFemale;

#exec OBJ LOAD FILE=..\Sounds\UTronAIvoice.uax PACKAGE=UTronAIVoice


function SetOtherMessage(int messageIndex, PlayerReplicationInfo Recipient, out Sound MessageSound, out Float MessageTime)
{
	if ( messageIndex == 3 )
	{
		if ( FRand() < 0.4 )
			messageIndex = 7;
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
      AckSound(0)=Sound'UTronVoice.AI.AIasistance'
      AckSound(1)=Sound'UTronVoice.AI.AIconfirmed'
      AckString(0)="How can I be of assistance?"
      AckString(1)="Confirmed"
      AckString(2)="What are your instructions"
      numAcks=3
      FFireSound(0)=Sound'UTronVoice.AI.AIdont'
      FFireSound(1)=Sound'UTronVoice.AI.AIdontdothat'
      FFireString(0)="Don't!"
      FFireString(1)="Don't do that"
      FFireAbbrev(1)="On your team!"
      numFFires=2
      TauntSound(0)=Sound'UTronVoice.AI.AIalertalert'
      TauntSound(1)=Sound'UTronVoice.AI.AIalertatmospheric'
      TauntSound(3)=Sound'UTronVoice.AI.AIalertpleuge'
      TauntSound(4)=Sound'UTronVoice.AI.AIbecareful'
      TauntSound(5)=Sound'UTronVoice.AI.AIbecarefulputeyeout'
      TauntSound(6)=Sound'UTronVoice.AI.AIbuttonhelp'
      TauntSound(7)=Sound'UTronVoice.AI.AIdead'
      TauntSound(8)=Sound'UTronVoice.AI.AIdetonationwilloccur'
      TauntSound(9)=Sound'UTronVoice.AI.AIdiplomaticcontact'
      TauntSound(10)=Sound'UTronVoice.AI.AIdontpanic'
      TauntSound(11)=Sound'UTronVoice.AI.AIdonttouchme'
      TauntSound(12)=Sound'UTronVoice.AI.AIdonttouchthat'
      TauntSound(13)=Sound'UTronVoice.AI.AIdosomething'
      TauntSound(14)=Sound'UTronVoice.AI.AIeveryoneisdead'
      TauntSound(15)=Sound'UTronVoice.AI.AIgoawaybusy'
      TauntSound(16)=Sound'UTronVoice.AI.AIniceday'
      TauntSound(17)=Sound'UTronVoice.AI.AInicetry-cantdothat'
      TauntSound(18)=Sound'UTronVoice.AI.AIno_onealive'
      TauntSound(19)=Sound'UTronVoice.AI.AIstopthat'
      TauntSound(20)=Sound'UTronVoice.AI.AIwishtocontinue'
      TauntString(0)="Alert alert!"
      TauntString(1)="Alert alert, atmospheric turbulance increasing!"
      TauntString(2)="Alert alert, a plauge is spreading fast!"
      TauntString(3)="Alert alert, a plauge virus is has struck the colny, your peopl are dieing!"
      TauntString(4)="Be careful!"
      TauntString(5)="Be careful, you'll put your eye out with that thing!"
      TauntString(6)="This button provides help"
      TauntString(7)="Dead."
      TauntString(8)="Detonation will occur!"
      TauntString(9)="Diplomatic contact acknowledged"
      TauntString(10)="Don't panic!"
      TauntString(11)="Don't touch me!"
      TauntString(12)="Don't touch that!"
      TauntString(13)="Why don't you do something?"
      TauntString(14)="Everyone is dead!"
      TauntString(15)="Go away, I'm busy!"
      TauntString(16)="Have a nice day"
      TauntString(17)="Nice try, but I'm afraid you can't do that!"
      TauntString(18)="No one is left alive, except for you."
      TauntString(19)="Stop that!"
      TauntString(20)="Do you wish to continue?"
      TauntString(21)="This is the panic button!"
      TauntString(22)="I'm sorry that's beyond my control, it's completely beyond my control"
      TauntAbbrev(0)="Alert alert"
      TauntAbbrev(1)="Alert alert atmospheric turbulance!"
      TauntAbbrev(2)="Alert alert plauge spreading"
      TauntAbbrev(3)="Alert alert plauge virus has struck"
      TauntAbbrev(4)="Be careful"
      TauntAbbrev(5)="Be careful, you'll put your eye out"
      TauntAbbrev(6)="Button provides help"
      TauntAbbrev(7)="Dead"
      TauntAbbrev(8)="Detonation will occur"
      TauntAbbrev(9)="Diplomatic contact acknowledged"
      TauntAbbrev(10)="Don't panic"
      TauntAbbrev(11)="Don't touch me"
      TauntAbbrev(12)="Don't touch that"
      TauntAbbrev(13)="Why don't you do something"
      TauntAbbrev(14)="Everyone is dead"
      TauntAbbrev(15)="Go awa I'm busy."
      TauntAbbrev(16)="Have a nice day."
      TauntAbbrev(17)="Nice try, but I'm afraid you can't do that"
      TauntAbbrev(18)="No one is left alive"
      TauntAbbrev(19)="Stop that"
      TauntAbbrev(20)="wish to continue"
      TauntAbbrev(21)="Panic button"
      numTaunts=22
      MatureTaunt(7)=1
      OrderSound(0)=Sound'UTronVoice.AI.AIalertalert'
      OrderSound(2)=Sound'UTronVoice.AI.AIdosomething'
      OrderSound(3)=Sound'UTronVoice.AI.AIhelp'
      OrderSound(4)=Sound'UTronVoice.AI.AIdiplomaticcontact'
      OrderSound(11)=Sound'UTronVoice.AI.AIdiplomaticcontactFULL'
      OrderString(0)="Alert alert - Defend the base."
      OrderString(1)="Hold this position."
      OrderString(2)="Why don't you do something?!?!."
      OrderString(3)="Help."
      OrderString(4)="Diplomatic contact acknowledge."
      OrderString(10)="Take their flag."
      OrderString(11)="Diplomatic contact acknowledge, what are your instructions"
      OrderAbbrev(0)="Defend"
      OrderAbbrev(1)="Hold this position"
      OrderAbbrev(2)="Attack"
      OrderAbbrev(3)="Help"
      OrderAbbrev(4)="Freelance."
      OtherSound(0)=Sound'UTronVoice.AI.AIalpha'
      OtherSound(1)=Sound'UTronVoice.AI.AIbeta'
      OtherSound(2)=Sound'UTronVoice.AI.AIdelta'
      OtherSound(3)=Sound'UTronVoice.AI.AIepsolan'
      OtherSound(6)=Sound'UTronVoice.AI.AIalertpleuge'
      OtherSound(7)=Sound'UTronVoice.AI.AIyourincommand'
      OtherSound(9)=Sound'UTronVoice.AI.AIwhat-instructions'
      OtherSound(10)=Sound'UTronVoice.AI.AIboldadministrator'
      OtherSound(12)=Sound'UTronVoice.AI.AIatemptopen'
      OtherSound(15)=Sound'UTronVoice.AI.AIdeepandinsightful'
      OtherSound(16)=Sound'UTronVoice.AI.AIdetonationwilloccur'
      otherstring(0)="Alpha"
      otherstring(1)="Beta"
      otherstring(2)="Delta"
      otherstring(3)="Epsolan"
      otherstring(4)="You're placed in command"
      otherstring(5)="A robot cannot be bulldozed"
      otherstring(6)="Alert alert a plauge virus has stuck the colony, your people are dying"
      otherstring(7)="You are in command"
      otherstring(8)="I've got our flag."
      otherstring(9)="What are you're instructions"
      otherstring(10)="Hang in there."
      otherstring(11)="Control point is secure."
      otherstring(12)="I will attemp to open diplomatic relations commander."
      otherstring(13)="I need some backup."
      otherstring(14)="Incoming!"
      otherstring(15)="I'm sure you have some kind of deep and insightful plan, so I will do as you ask"
      otherstring(16)="Detonation will occur"
      OtherAbbrev(1)="Alpha"
      OtherAbbrev(2)="Beta"
      OtherAbbrev(3)="Delta"
      OtherAbbrev(4)="Epsolan"
      OtherAbbrev(5)="cannot be bulldozed."
      OtherAbbrev(6)="A plauge virus has struck the colony"
      OtherAbbrev(9)="What are you're instructions"
      OtherAbbrev(11)="Point is secure."
      OtherAbbrev(12)="open diplomati relations."
      OtherAbbrev(15)="I'm sure you have a deep and insightful plan"
      OtherAbbrev(16)="Detonation will occur"
}
