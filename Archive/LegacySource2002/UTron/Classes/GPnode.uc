//-----------------------------------------------------------
// Genetic Programming parse tree node root class
//-----------------------------------------------------------
class GPnode extends Actor;


Var int Childcount;
var GPnode children[4], parent;
var int childnum, depth; // self = parent.chilren[childnum]
var string mytoken;
var actor mypawn;            // might not be always be a pawn, hence type = actor for now
var const string terminators, functions;
var const string alltypes;
var int calls;  // used for execution profiling, incremented each time evaluate is called



function float evaluate()
{
  calls ++;
  if (children[0] == None)
    return 0.0;
  return(children[0].evaluate());
}


function WriteToString( out string genome )
{
 local int i;
 // add profile data (calls) and this objects token to the string
 // then call on children to do the same

 genome = genome $ MakeMyToken() $ addprofiledata();
 if(childcount == 0) return;
 else
  {
    for(i=0;i<childcount;i++)
     {
      if (children[i] != None)
        children[i].WriteToString(genome);
     }
  }
}



function string makemytoken()
{
//log("makemytoken called on "$self);
// null token for base class, make this return the string that represents
// any subclass (mostly one char but constant terminators need to write out
// their value forinstance)
return("");
}



function string addprofiledata()
{
// compose string to hold profile data for this object
local string result;
//if (calls == 0) calls = rand(500000); // debug function, remove me!!!
result = "#"$calls$"#";
return(result);
}




function RandomGrow ( int depth, int maxdepth )
{
local int i,j,r;
local string char;
local GPnode node;
  //log(" random grow called on "$self@"depth = "$depth);
  for ( i =0; i<childcount;i++)
  {
    if(depth == maxdepth) {
      char = mid(terminators,rand(len(terminators)),1);
      node = addchild(char,i);
    }
    else
      {
       if(depth <2) char = mid(functions,rand(len(functions)),1); // add a bit of depth to start with for testing
        else char = mid(alltypes,rand(len(alltypes)),1);
       node = addchild( char,i);
       if(node != None && node.Childcount >0)  node.RandomGrow(depth+1,maxdepth);
      }
  }

}


Function ReadFromString( out string genome)
{
  local int i;
  local string parmstring, nextchar;
  local GPnode node;
  // first read any profile data (other parameters might be dealt with in subclass already
  // see GPTConstant for example )
  // so far we have only a call counter in profiling:
  nextchar = eat(genome,1);
  if(nextchar != "#" ) log (" *GPnode* !!! missing delimiter on profile callcount read, instead I found " $nextchar);
  parmstring=eat(genome, instr(genome,"#")+1);
  //log(" *GPnode* parmstring = "$parmstring);
  calls = int(parmstring);
 // log(" calls = " $calls);

  // now read in character for children and create them (if not a terminal)
  for ( i =0; i<childcount;i++)
  {
    // eat and analyse first (leftmost) char of string
    do
     {
       nextchar = eat(genome,1);
     }
    until (nextchar != "(" && nextchar !=")" );  // skip over parens if present
    node = addchild( nextchar,i);
    if (node != None)
      node.ReadFromString(genome);
 }
}

function string eat(out string food, int numchars)
{
  // snips off the first numchars from food string and returns that string
  local string result;
  result = left(food,numchars);
  food = right(food,len(food)-numchars);
  return (result);
}

function gpnode addchild(string childtype, int i)
{
  local class<actor>  childclass;
  local gpnode node;

   switch(childtype)
   {
    // functions first
      case "+":
          childclass = class'GPFplus';
          break;
      case "-":
          childclass = class'GPFminus';
          break;
      case "*":
          childclass = class'GPFmultiply';
          break;
      case "%":
          childclass = class'GPFsafeDivide';
          break;
      case "<":
          childclass = class'GPFlessThan';
          break;
      case "Q":
          childclass = class'GPFSqrt';
          break;
      case "N":
          childclass = class'GPFMin';
          break;
      case "X":
          childclass = class'GPFMax';
          break;
      // then the terminators
      case "R":
          childclass = class'GPFrightTurn';
          break;
      case "L":
          childclass = class'GPFleftTurn';
          break;
      case "K":
          childclass = class'GPTconstant';
          break;
      case "A":
          childclass = class'GPTlookAhead';
          break;
      case "B":
          childclass = class'GPTlookAheadRight';
          break;
      case "C":
          childclass = class'GPTlookRight';
          break;
      case "D":
          childclass = class'GPTlookBackRight';
          break;
      case "E":
          childclass = class'GPTlookBack';
          break;
      case "F":
          childclass = class'GPTlookBackLeft';
          break;
      case "G":
          childclass = class'GPTlookLeft';
          break;
      case "H":
          childclass = class'GPTlookAheadLeft';
          break;
      case "I":
          childclass = class'GPTCountRights';
          break;
      case "J":
          childclass = class'GPTCountLefts';
          break;
      default:
          log( " *gennode* Uh Oh! unknown token! "$childtype);
          return None;
    }
    if (childclass == None)
      return None;
    node = gpnode( spawn(childclass));
    children[i]=node;
    if (node != None)
    {
      node.mypawn = mypawn;
      node.parent=self;
      node.childnum=i;
      node.depth=depth+1;
    }
    return(node);
}

function prune()    // remove objects below this node
{
  local int i;
  if(childcount == 0 ) return;
  for(i=0;i<childcount;i++)
  {
    if(children[i] != None)
    {
      if(children[i].Childcount > 0)
        children[i].prune();
      children[i].Destroy();
      children[i]=none;
    }
  }
  return;
}

function countnodes(out int nodecount)
{
 local int i;
 //recursively count nodes in tree below this one
 nodecount ++;
 for (i=0;i<childcount;i++)
   if (children[i] != None)
     children[i].countnodes(nodecount);
 return;
}

function gpnode cloneme()
{
  // clone this object, used recursively to duplicate subtrees
  local int i;
  local gpnode newnode;

  newnode = spawn(class);
  if (newnode != None)
  {
    for(i=0;i<childcount;i++)
      if (children[i] != None)
        newnode.children[i] = children[i].cloneme();
    newnode.mypawn=mypawn;
  }
  return(newnode);
}


function logchildren()
{

   // debug function
   local int i;
   for(i=0;i<childcount;i++) log( self$"child "$i$" = "$children[i]);
}




function gpnode findnode(out int nodenum)
{
  local int i;
  local gpnode result;
  nodenum --;
  if(nodenum ==0) return(self);
  else
    {
       for (i=0;i<childcount;i++)
         if (children[i] != None)
         {
           result = children[i].findnode(nodenum);
           if(result != none)
              return(result);
         }
       return(none);
    }
}


function bool testnode( class nodetype)  // tests to see if self or any of it's children are of a certain class
{                                        // used to eliminate any trees with no steering commands in them as a
                                         // quick first test
  local int i;
  local bool result;

  if (self.Class == nodetype) return (true);
  else
     {
       for (i=0;i<childcount;i++)
         if (children[i] != None)
         {
           result = children[i].testnode(nodetype);
           if(result) return(true);
         }
         return(false);
     }
}

defaultproperties
{
      Childcount=1
      children(0)=None
      children(1)=None
      children(2)=None
      children(3)=None
      Parent=None
      childnum=0
      depth=0
      mytoken=""
      mypawn=None
      terminators="RLKABCDEFGHIJ"
      functions="+-*%<QNX"
      alltypes="+-*%<RLKABCDEFGHQNXIJ"
      calls=0
      DrawType=DT_None
}
