//-----------------------------------------------------------
// Actor which drops snake powerups for snake game,
// set cornertags to tags of two actors on the map
// (use keypoints maybe) which define corners of axially
// aligned square drop area
// Set toptag to tag of actor at height which items should be
// dropped from
//specify class of article to be dropped
//-----------------------------------------------------------
class SnakeFoodDropper extends Info;


var ()name cornertag1,cornertag2,toptag;
var() class <actor> ItemType;
var float minx,maxx,miny,maxy,height;
var vector acorner, othercorner;
var() int dropdelay;
var int numdropped;

function prebeginplay()
{
  local actor a;

  foreach allactors( class'actor',a)
    {
      if (a.Tag == cornertag1)
        {
          acorner = a.Location ;
          log( " *snake* found corner 1, location is "$acorner);
        }

      if (a.Tag == cornertag2)
       {
        othercorner = a.Location;
        log( " *snake* found corner 2, location is "$othercorner);
       }

      if (a.Tag == toptag)
        {
          height = a.location.z;
          log( " *snake* found top, height is"$height);
        }
    }

  minx=fmin(acorner.X, othercorner.X );
  maxx=fmax(acorner.X , othercorner.X );
  miny=fmin(acorner.Y , othercorner.Y );
  maxy=fmax(acorner.Y , othercorner.Y );
  super.PreBeginPlay();
  settimer(dropdelay,false);
  log( "*food dropper* got corners xmin, xmax "$minx@maxx$" ymin ymax "$miny@maxy);
}

function postbeginplay()
{
 DropOne();
 super.PostBeginPlay();
}

function dropone()
{
 local vector DropPoint;
 // make a noise here perhaps
 local float temp;
 temp=frand();
 DropPoint.X=minx+ (temp* (maxx-minx));
 DropPoint.Y=miny+ (frand()* (maxy-miny));
 DropPoint.Z=height;
// log(" *snakedropper* dropping another "$DropPoint);
 // do trace test to see if it's too close to a wall
 spawn(itemtype,self,,DropPoint);
}

function timer()
{
  dropone();
  numdropped++;
  if(numdropped < 5) settimer(dropdelay,false);
}

defaultproperties
{
      cornertag1="None"
      cornertag2="None"
      toptag="None"
      ItemType=None
      minx=0.000000
      maxx=0.000000
      miny=0.000000
      maxy=0.000000
      Height=0.000000
      acorner=(X=0.000000,Y=0.000000,Z=0.000000)
      othercorner=(X=0.000000,Y=0.000000,Z=0.000000)
      dropdelay=5
      numdropped=0
}
