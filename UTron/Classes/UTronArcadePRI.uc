//-----------------------------------------------------------
//
//-----------------------------------------------------------
class UTronArcadePRI extends UTronPRI;

var int Lives, LastScore, WaitingStartTime;
var bool bIsGhost;

replication
{
  // Replicate from server to client
  reliable if ( Role == ROLE_Authority )
    Lives, LastScore;
}

function prebeginplay()
{
  log("*****************someone's spawning a utronarcadepri! "$owner);
  if(level.game.isa('UTronArcadeGame')) lives=UTronArcadeGame(level.Game).startlives;
  super.PreBeginPlay();
}


function postbeginplay()
{
 // quick hack to clear log of large no of accessed nones from all sorts of places when bots get assigned
 // a team of 255 for some reason.
 log ("*******************************checking team  == "$team);
  if(team == 255) team = default.Team;
 log("post check team = "$team);
 super.postbeginplay();
}

defaultproperties
{
      Lives=0
      LastScore=0
      WaitingStartTime=0
      bIsGhost=False
      Team=1
}
