//-----------------------------------------------------------
// Retruns the minimum of its arguments
//-----------------------------------------------------------
class GPFMin extends GPnode;
 function float evaluate()
{
   calls ++;
  return( Fmin(children[0].evaluate(), children[1].evaluate()));
}

function string makemytoken()
{
  return("N");
}

defaultproperties
{
      Childcount=2
}
