// ====================================================================
//  Class:  UTronVoice.UTronMale1
//  Parent: Botpack.VoiceMale
//  This is a Generic UTron voice
//  This is to remain a part of the UTronVoice package
// ====================================================================
class UTronMale1 expands VoiceMale;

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
      NameSound(0)=Sound'UTronVoice.UTronMale1.TM1blueleader'
      NameSound(1)=Sound'UTronVoice.UTronMale1.TM1goldleader'
      NameSound(3)=Sound'UTronVoice.UTronMale1.TM1greenleader'
      AckSound(0)=Sound'UTronVoice.UTronMale1.TM1basesecure'
      AckSound(1)=Sound'UTronVoice.UTronMale1.TM1baseuncovere'
      AckSound(2)=Sound'UTronVoice.UTronMale1.TM1filesdeleted'
      AckSound(3)=Sound'UTronVoice.UTronMale1.TM1flagcapt'
      AckSound(4)=Sound'UTronVoice.UTronMale1.TM1flaghere'
      AckSound(6)=Sound'UTronVoice.UTronMale1.TM1gottheflag'
      AckSound(7)=Sound'UTronVoice.UTronMale1.TM1gotyerback'
      AckSound(8)=Sound'UTronVoice.UTronMale1.TM1received3'
      AckSound(9)=Sound'UTronVoice.UTronMale1.TM1objective'
      AckSound(10)=Sound'UTronVoice.UTronMale1.TM1position'
      AckSound(11)=Sound'UTronVoice.UTronMale1.TM1received'
      AckSound(12)=Sound'UTronVoice.UTronMale1.TM1received2'
      AckString(0)="Base is Secure !!!"
      AckString(1)="Base is Uncovered !!!"
      AckString(2)="Enemy Files Deleted !"
      AckString(3)="Enemy Flag Has been Captured"
      AckString(4)="Enemy Flag Carrier is Here !"
      AckString(5)="Roger that !"
      AckString(6)="I've got The Flag !"
      AckString(7)="I've got Your Back !"
      AckString(8)="Distress packet received !"
      AckString(9)="Objective has been Destoyed !"
      AckString(10)="I'm in Postition !"
      AckString(11)="Command received !"
      AckString(12)="Distress call received !"
      AckAbbrev(0)="Base is Secure"
      AckAbbrev(1)="Base is Uncovered"
      AckAbbrev(2)="Enemy files deleted"
      AckAbbrev(3)="Enemy Flag captured"
      AckAbbrev(4)="Enemy Flag Carrier is Here"
      AckAbbrev(5)="roger that"
      AckAbbrev(6)="Got The Flag"
      AckAbbrev(7)="Got your back"
      AckAbbrev(8)="Distress packet received"
      AckAbbrev(9)="Objective Destoyed"
      AckAbbrev(10)="In position"
      AckAbbrev(11)="command received"
      AckAbbrev(12)="Distress call received"
      numAcks=13
      FFireString(0)="Same team "
      FFireString(1)="I'm on your team !"
      FFireAbbrev(0)="Same team"
      FFireAbbrev(1)="on your team"
      numFFires=2
      TauntSound(0)=Sound'UTronVoice.UTronMale1.TM1byteme'
      TauntSound(1)=Sound'UTronVoice.UTronMale1.TM1callhelp'
      TauntSound(2)=Sound'UTronVoice.UTronMale1.TM1chessprogram'
      TauntSound(3)=Sound'UTronVoice.UTronMale1.TM1delete'
      TauntSound(4)=Sound'UTronVoice.UTronMale1.TM1derez'
      TauntSound(5)=Sound'UTronVoice.UTronMale1.TM1dieprogram'
      TauntSound(6)=Sound'UTronVoice.UTronMale1.TM1dotcrap'
      TauntSound(7)=Sound'UTronVoice.UTronMale1.TM1eatthis'
      TauntSound(8)=Sound'UTronVoice.UTronMale1.TM1eliminated'
      TauntSound(9)=Sound'UTronVoice.UTronMale1.TM1endofline'
      TauntSound(10)=Sound'UTronVoice.UTronMale1.TM1gotaim'
      TauntSound(11)=Sound'UTronVoice.UTronMale1.TM1lamer'
      TauntSound(12)=Sound'UTronVoice.UTronMale1.TM1packetmonkey'
      TauntSound(13)=Sound'UTronVoice.UTronMale1.TM1wwwhatever'
      TauntString(0)="Byte Me !!!"
      TauntString(1)="Call the HelpDesk !!!"
      TauntString(2)="Chess Program !!!"
      TauntString(3)="Ctrl+Alt+Deleeeete !!!"
      TauntString(4)="Derezzz !!!"
      TauntString(5)="DIE PROGRAM !!!"
      TauntString(6)="DOT Crap !!!"
      TauntString(7)="Eat This !!!!"
      TauntString(8)="Program Eliminated !!!"
      TauntString(9)="End of Line !!!"
      TauntString(10)="You've Got AIM!"
      TauntString(11)="Lamer !"
      TauntString(12)="Packet Monkey !"
      TauntString(13)="wwwhatever !"
      TauntAbbrev(0)="Byte Me !"
      TauntAbbrev(1)="Call The Helpdesk"
      TauntAbbrev(2)="Chess Program"
      TauntAbbrev(3)="Ctrl+Alt+Del"
      TauntAbbrev(4)="Derez"
      TauntAbbrev(5)="Die program"
      TauntAbbrev(6)="DotCrap"
      TauntAbbrev(7)="Eat This"
      TauntAbbrev(8)="Program Eliminated"
      TauntAbbrev(9)="End of Line"
      TauntAbbrev(10)="You've Got AIM"
      TauntAbbrev(11)="Lamer"
      TauntAbbrev(12)="Packet Monkey"
      TauntAbbrev(13)="wwwhatever"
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
      OtherSound(0)=Sound'UTronVoice.UTronMale1.TM1baseuncovere'
      OtherSound(1)=Sound'UTronVoice.UTronMale1.TM1getourflag'
      OtherSound(2)=Sound'UTronVoice.UTronMale1.TM1gottheflag'
      OtherSound(3)=Sound'UTronVoice.UTronMale1.TM1format'
      OtherSound(4)=Sound'UTronVoice.UTronMale1.TM1getdebugger'
      OtherSound(5)=Sound'UTronVoice.UTronMale1.TM1guruerror'
      OtherSound(6)=Sound'UTronVoice.UTronMale1.TM1initialize'
      OtherSound(7)=Sound'UTronVoice.UTronMale1.TM1mandown'
      OtherSound(8)=Sound'UTronVoice.UTronMale1.TM1press4'
      OtherSound(14)=Sound'UTronVoice.UTronMale1.TM1eliminated'
      otherstring(0)="Base is uncovered !"
      otherstring(1)="Somebody get our flag back !"
      otherstring(2)="I've got the flag !"
      otherstring(3)="Format Complete !"
      otherstring(4)="Get The Debugger !"
      otherstring(5)="You've got AIM"
      otherstring(6)="Guru Meditation Error !"
      otherstring(7)="Initialized !"
      otherstring(8)="Mandown !"
      otherstring(9)="Press 4 for Customer service"
      otherstring(10)="Please re-install yourself !"
      otherstring(11)="Re-boot repent retry !"
      otherstring(12)="Security routine report"
      otherstring(13)="286mhz !"
      otherstring(14)="I'm Under attack !"
      otherstring(15)="Exectuting  !"
      otherstring(16)="Fatal Error !"
      otherstring(17)="File Transfer Initiated !"
      OtherAbbrev(0)="baseuncovered"
      OtherAbbrev(1)="gotOURflag"
      OtherAbbrev(2)="I've got the flag"
      OtherAbbrev(3)="Format Complete"
      OtherAbbrev(4)="Derez"
      OtherAbbrev(5)="mandown"
      OtherAbbrev(6)="initialize"
      OtherAbbrev(7)="Mandown"
      OtherAbbrev(8)="Press 4"
      OtherAbbrev(9)="Please re-install"
      OtherAbbrev(10)="reboot repetn retry"
      OtherAbbrev(11)="security routine"
      OtherAbbrev(12)="286"
      OtherAbbrev(13)="Under attack"
      OtherAbbrev(14)="eliminated"
      OtherAbbrev(15)="executing"
      OtherAbbrev(16)="fatal error"
      OtherAbbrev(17)="file transfer initiated"
}
