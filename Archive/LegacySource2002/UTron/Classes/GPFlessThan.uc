//-----------------------------------------------------------
// branch function
//-----------------------------------------------------------
class GPFlessThan extends GPnode;

function float evaluate()
{
  local float arg1,arg2;
  calls ++;
  arg1=children[0].evaluate();
  arg2=children[1].evaluate();
 // log(" LT  arg1 = "$arg1$" arg2 = "$arg2);
  if(arg1<arg2) return(children[2].evaluate());
  else
    return(children[3].evaluate());
}

function string makemytoken()
{
  return("<");
}

defaultproperties
{
      Childcount=4
}
