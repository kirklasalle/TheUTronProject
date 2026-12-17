//-----------------------------------------------------------
// feedback number of right turns this move
//-----------------------------------------------------------
class GPTCountRights extends GPnode;
function float evaluate()
{
   calls ++;
  if(mypawn.isa('GPCyclebot')) return (GPcyclebot(mypawn).totrights);
//  log(" **************** Left turn !!! *********************");
}

function string MakeMyToken()
{
 return("I");
}

defaultproperties
{
      Childcount=0
}
