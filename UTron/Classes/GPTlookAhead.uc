//-----------------------------------------------------------
//  Terminal node... traces forward to see if there's a wall
//  there
//-----------------------------------------------------------
class GPTlookAhead extends GPnode;

function float evaluate()
{
local vector TraceStart,TraceEnd,HitLoc,hitnorm;
local actor a;
local rotator rot;
local float result;
 calls ++;
rot =  mypawn.Rotation;
Tracestart=mypawn.Location;
Traceend=mypawn.Location+vector(rot)*10000;
a = Trace(HitLoc, HitNorm, Traceend, TraceStart, True);
//log(" ahead trace returns "$a);
//log("level = "$level);
if(a!=none && (a.IsA('wall')&& wall(a).traces(tracestart,hitloc))|| a == level)
  result = (1-(vsize(HitLoc - TraceStart)/10000)); //far wall = 0 close wall = 1
 else result = 0;

//log(" **** lookahead returns "$result);
return(result);

}

function string makemytoken()
{
  return("A");
}

defaultproperties
{
      Childcount=0
}
