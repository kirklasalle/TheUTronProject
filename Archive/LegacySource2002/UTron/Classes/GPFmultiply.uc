//-----------------------------------------------------------
// arithmetic multiplication function
//-----------------------------------------------------------
class GPFmultiply extends GPnode;


function float evaluate()
{
   calls ++;
  return( children[0].evaluate() * children[1].evaluate());
}

function string makemytoken()
{
  return("*");
}

defaultproperties
{
      Childcount=2
}
