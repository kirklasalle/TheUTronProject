//-----------------------------------------------------------
//
//-----------------------------------------------------------
class GPTlookAheadLeft extends GPnode;

function float evaluate()
{
local vector TraceStart,TraceEnd,HitLoc,hitnorm;
local actor a;
local rotator rot;
local float result;
//log("lookaheadleft");
 calls ++;
rot =  mypawn.Rotation;
rot.Yaw=(rot.Yaw+ 57640 )& 65535; // 315 degrees clockwise
Tracestart=mypawn.Location;
Traceend=mypawn.Location+vector(rot)*10000;
a = Trace(HitLoc, HitNorm, Traceend, TraceStart, True);
if(a!=none && (a.IsA('wall')&& wall(a).traces(tracestart,hitloc))|| a == level)
  result = (1-(vsize(HitLoc - TraceStart)/10000)); //far wall = 0 close wall = 1
 else result = 0;
 return(result);
}

function string makemytoken()
{
  return("H");
}

defaultproperties
{
      Childcount=0
}
