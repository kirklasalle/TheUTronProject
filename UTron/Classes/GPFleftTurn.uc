//-----------------------------------------------------------
// make mypawn steer left
//-----------------------------------------------------------
class GPFleftTurn extends GPnode;

function float evaluate()
{
  calls ++;
  if(mypawn.isa('GPCyclebot')) GPcyclebot(mypawn).lefts ++;
//  log(" **************** Left turn !!! *********************");
}

function string MakeMyToken()
{
 return("L");
}

defaultproperties
{
      Childcount=0
}
