//-----------------------------------------------------------
// Make Mypawn steer right
//-----------------------------------------------------------
class GPFrightTurn extends GPnode;

function string makemytoken()
{
  return("R");
}

function float evaluate()
{
   calls ++;
  if(mypawn.isa('GPCyclebot')) GPcyclebot(mypawn).rights ++;
 // log(" **************** Right turn !!! *********************");
}

defaultproperties
{
      Childcount=0
}
