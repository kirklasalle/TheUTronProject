//-----------------------------------------------------------
// GP Square root fnction
//-----------------------------------------------------------
class GPFSqrt extends GPnode;

function float evaluate()
{
   calls ++;
  return( sqrt(children[0].evaluate() ));
}

function string makemytoken()
{
  return("Q");
}

defaultproperties
{
}
