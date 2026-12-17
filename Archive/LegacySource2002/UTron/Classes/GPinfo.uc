//-----------------------------------------------------------
//  class to hold gp info like code string, pool ID and performance
//  stats
//-----------------------------------------------------------
class GPinfo extends Info;
var string code;
var int ID;
var int gameswonVhumans;
var int GameslostVhumans;
var int gameswonVbots;
Var int gameslostVbots;

function initialise()
{
gameswonVhumans=0;
GameslostVhumans=0;
gameswonVbots=0;
gameslostVbots=0;
code="";
}

defaultproperties
{
      Code=""
      Id=0
      gameswonVhumans=0
      GameslostVhumans=0
      gameswonVbots=0
      gameslostVbots=0
}
