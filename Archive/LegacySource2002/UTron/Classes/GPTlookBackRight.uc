//-----------------------------------------------------------
//
//-----------------------------------------------------------
class GPTlookBackRight extends GPnode;

function float evaluate()
{
local vector TraceStart,TraceEnd,HitLoc,hitnorm;
local actor a;
local rotator rot;
local float result;
  calls ++;
rot =  mypawn.Rotation;
rot.Yaw=rot.Yaw+24512 & 65535; // 135 degrees clockwise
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
  return("D");
}

defaultproperties
{
      Childcount=0
}
