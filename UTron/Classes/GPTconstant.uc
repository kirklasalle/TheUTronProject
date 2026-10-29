//-----------------------------------------------------------
//  terminator node, returns constant
//-----------------------------------------------------------
class GPTconstant extends GPnode;
var float val;

function postbeginplay()
{
  // assign random value to constant on creation
  val = frand();
//  log(self$"has value "$val);
}


function float evaluate()
{
     calls ++;
    return(val);
}

function string makemytoken()
{
  return("K"$val);
}

Function ReadFromString( out string genome)
{
  local string s;
  //read in float value from string and assign to val
  // then parse next char as normal
  s=eat(genome,8);
  val = float(s);
  super.ReadFromString(genome);
}

function gpnode cloneme()
{
  local gpnode newnode;
  newnode = super.cloneme();
  GPTconstant(newnode).val = val;
  return(newnode);
}

defaultproperties
{
      Val=0.000000
      Childcount=0
}
