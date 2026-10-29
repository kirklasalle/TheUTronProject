//-----------------------------------------------------------
// feedback number of right turns this move
//-----------------------------------------------------------
class GPTCountLefts extends GPnode;
function float evaluate()
{
   calls ++;
  if(mypawn.isa('GPCyclebot')) return (GPcyclebot(mypawn).totlefts);
//  log(" **************** Left turn !!! *********************");
}

function string MakeMyToken()
{
 return("J");
}

defaultproperties
{
      Childcount=0
}
