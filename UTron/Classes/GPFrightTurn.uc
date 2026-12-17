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
  return 0.0;
}

defaultproperties
{
      Childcount=0
}
