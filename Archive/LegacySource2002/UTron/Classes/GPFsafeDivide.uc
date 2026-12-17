//-----------------------------------------------------------
//  safe division function (returns zero for divide by zero)
//-----------------------------------------------------------
class GPFsafeDivide extends GPnode;


function float evaluate()
{
  local float arg1,arg2;
   calls ++;
  arg1=children[0].evaluate();
  arg2=children[1].evaluate();
  if(arg2 == 0) return(0);
  else
    return(arg1/arg2);
}

function string makemytoken()
{
  return("%");
}

defaultproperties
{
      Childcount=2
}
