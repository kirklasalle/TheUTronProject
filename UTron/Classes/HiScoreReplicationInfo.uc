//-----------------------------------------------------------
//  class used to hold highscore data on server and replicate it to clients
//  suggest you subclass this in your map's mylevel to create unique
//  hiscore table for your map.
//-----------------------------------------------------------
class HiScoreReplicationInfo extends ReplicationInfo Config(UTronProject);

//var string[32] clientscorenames[10];
var string clientscorenames[10]; 	//Warning, String sizes are now obsolete; all strings are dynamically sized
					//this was the warning I received

struct scoredata
  {
    var int points;
    var int level;
    var int lives;
    var string playername;
    var int playtime;
  };


struct clientscoredata
  {
    var int points;
    var int lives;
    var int playtime;
    var int level;
  };
  

var clientscoredata clienthighscores[10]; 
var config scoredata highscores[10];
 
replication
{
  reliable if(role == role_authority) clienthighscores, clientscorenames;
}  

function prebeginplay()
{
 local int i;
 for(i=0;i<9;i++) 
    {
     clienthighscores[i].points=highscores[i].points;
     clienthighscores[i].points=highscores[i].points;
     clienthighscores[i].points=highscores[i].points;
     clientscorenames[i]=highscores[i].playername;
    }
}     

function checkforhiscore(pawn player)
{
local int i,j;
local playerreplicationinfo pri;

pri=player.PlayerReplicationInfo; 
if(role==role_authority  ) //only put score into table on server
      {
      log("*********************go for table insertion" $self);
        // insert latest score in table if necessary
       for ( i=0; i<10; i++ )
       {
        if(highscores[i].points<pri.score || highscores[i].playername == "")
        {
          j=i;
          for(i=9;i>j;i--)  highscores[i]=highscores[i-1];
          highscores[j].points=pri.score;
          highscores[j].playername=pri.playername;
          //highscores[j].level=UTronDOT(level.game).stage;
          highscores[j].lives=pri.deaths; // that's 'lives used to get this far', you see!
          i=999;
          //add in times etc later
          break;
        }
       }

      saveconfig();
      notifychange();
     }
}

 
function notifychange()
{
   local int i;
   
 if(role==role_authority)
   {
     for(i=0;i<9;i++) 
       {
        clienthighscores[i].points = highscores[i].points;
        clienthighscores[i].lives = HighScores[i].lives;
        clienthighscores[i].playtime = HighScores[i].playtime;
        clientScorenames[i] = HighScores[i].playername;
       } 
     log(" *scorebd* clienthighscores being set on HRI "@i@clienthighscores[i].points);
     if(role == role_authority) 
       {
         log(" *HRI*  respect my authoritahh! ");
       }  
   }  
}

defaultproperties
{
      clientscorenames(0)=""
      clientscorenames(1)=""
      clientscorenames(2)=""
      clientscorenames(3)=""
      clientscorenames(4)=""
      clientscorenames(5)=""
      clientscorenames(6)=""
      clientscorenames(7)=""
      clientscorenames(8)=""
      clientscorenames(9)=""
      clienthighscores(0)=(points=0,Lives=0,playtime=0,Level=0)
      clienthighscores(1)=(points=0,Lives=0,playtime=0,Level=0)
      clienthighscores(2)=(points=0,Lives=0,playtime=0,Level=0)
      clienthighscores(3)=(points=0,Lives=0,playtime=0,Level=0)
      clienthighscores(4)=(points=0,Lives=0,playtime=0,Level=0)
      clienthighscores(5)=(points=0,Lives=0,playtime=0,Level=0)
      clienthighscores(6)=(points=0,Lives=0,playtime=0,Level=0)
      clienthighscores(7)=(points=0,Lives=0,playtime=0,Level=0)
      clienthighscores(8)=(points=0,Lives=0,playtime=0,Level=0)
      clienthighscores(9)=(points=0,Lives=0,playtime=0,Level=0)
      highscores(0)=(points=2326,Level=0,Lives=7,PlayerName="Bot4",playtime=0)
      highscores(1)=(points=1629,Level=0,Lives=3,PlayerName="Program",playtime=0)
      highscores(2)=(points=1596,Level=0,Lives=6,PlayerName="Flynn",playtime=0)
      highscores(3)=(points=1302,Level=0,Lives=1,PlayerName="Program",playtime=0)
      highscores(4)=(points=1092,Level=0,Lives=2,PlayerName="Program",playtime=0)
      highscores(5)=(points=957,Level=0,Lives=4,PlayerName="Flynn",playtime=0)
      highscores(6)=(points=943,Level=0,Lives=1,PlayerName="Program",playtime=0)
      highscores(7)=(points=874,Level=0,Lives=4,PlayerName="Flynn",playtime=0)
      highscores(8)=(points=694,Level=0,Lives=1,PlayerName="Program",playtime=0)
      highscores(9)=(points=663,Level=0,Lives=4,PlayerName="Bot3",playtime=0)
}
