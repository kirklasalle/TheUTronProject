//-----------------------------------------------------------
// returnsd the max of its children
//-----------------------------------------------------------
class GPFmaX extends GPnode;

function float evaluate()
{
  calls ++;
  return( Fmax(children[0].evaluate() , children[1].evaluate()));
}

function string makemytoken()
{
  return("X");
}

defaultproperties
{
      Childcount=2
}
