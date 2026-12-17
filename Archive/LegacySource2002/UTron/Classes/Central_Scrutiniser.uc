//-----------------------------------------------------------
// Control actor to create and synchronise recognizer invader arrays
//-----------------------------------------------------------

//#exec AUDIO IMPORT FILE="vadersnd\heart4.wav" NAME="beat1" GROUP=vaders
//#exec AUDIO IMPORT FILE="vadersnd\heart5.wav" NAME="beat2" GROUP=vaders
//#exec AUDIO IMPORT FILE="vadersnd\heart6.wav" NAME="beat3" GROUP=vaders
//#exec AUDIO IMPORT FILE="vadersnd\heart7.wav" NAME="beat4" GROUP=vaders
//#exec AUDIO IMPORT FILE="vadersnd\echopeow.wav" NAME="start" GROUP=vaders

class Central_Scrutiniser extends Info;
var recogvader invaders [100];   // behaving as a 10x10 array
var() vector Bottom_Left, Top_Right;
var BonusSaucer Saucer;
var() float saucertime; // number of seconds before saucer turns up
var float saucertimer;
var() int vadersize;
var() float steprate;
var() float firerate;
var() int basehealth; // amount of health per sheet each vader starts with
var() float movesmooth; // fraction of vadersize moved per step
var vector stepmove;
var int vaderindex;
var() int  xmin;
var int xmax,ymin,ymax,zmin,zmax;
var bool allstepped,turnx,turny,turnz,bDebug,bMoving;
var int xdir,ydir,zdir,vadercount,maxvaders,sheetcount,liveones;
var float x_factor; //amount sheet moves forward or back
var actor target;
var int toggler;
var float lastbeat;


event Trigger( Actor Other, Pawn EventInstigator )
  {
    local recogvader vader;
    local int i,rows,cols;
    local float x,y,z;
    local vector vaderloc;
    local pawn p;
    if(bdebug) log("instigator was:   " $eventinstigator);
   // instigator=utronarcadegame(level.game).scapegoat;
    if( Top_Right.x != Bottom_left.x )
      {
        log("****************************** vader corners not coplanar, aborting spawn");
        return;
      }
     else vaderloc.x = top_right.x;
     i=0;
    foreach allactors(class'recogvader',vader,) i++;
    //log("vadercount by iterator is " $i);
    if (i==0 || (i==1 && saucer !=none))
      {
        for(p=level.pawnlist;p!=none;p=p.nextpawn)
      if(p.isa('tournamentplayer'))tournamentplayer(p).clientplaysound(Sound'Botpack.PulseGun.PulseFire',true,true);

        for ( vaderloc.Z  = Bottom_Left.Z; Vaderloc.Z < Top_Right.Z; Vaderloc.Z += vadersize)
           {
            rows++;
            for ( vaderloc.Y  = Bottom_left.Y; Vaderloc.y < Top_Right.Y; Vaderloc.Y += vadersize)
              {
                vader =spawn(class'recogvader',,,vaderloc,);
                if(vader !=none )
                   {
                    if(i<=99) invaders[i]=vader;
                    else
                      {
                        log("*********************************************** vader array overflow!");
                        break;
                      }
                    vader.index=i;
                    vader.boss=self;
                    vader.health=basehealth*(sheetcount/2); //take more shots to kill each two sheets
                    vadercount++;
                   }
                else log("****** vader spawn failure at location " $vaderloc);
                i++;
              }
             if(bDebug) log(" end of row, cols = " $i);
            }
       maxvaders=vadercount;
       settimer (steprate,true);
    }
  //  else summonsaucer();   // for debug only?
  }

  event timer()
  {
   local vector newplace;
   local recogvader vader;
   saucertimer+=timerrate;
   if(saucertimer >= saucertime)
     {
       summonsaucer();
       saucertimer=0;
       Saucertime=default.saucertime+rand(SaucerTime*2);
     }


   if(target == none || frand() <0.07 ) selecttarget();

   if(saucer != none)
         {
          if(((saucer.location == saucer.destination) || saucer.location == saucer.oldlocation)&& frand() < 0.05)
            {
             /* newplace = saucer.location+(vrand()*(frand()*50));
              newplace.x=fclamp(newplace.x,top_Right.x,xmin);
              newplace.y=fclamp(newplace.y,top_right.y,bottom_left.y);*/
              newplace =vrand()*((top_right.x -xmin )/2);
              newplace.z=top_right.z;
              saucer.shift(newplace);
            }
          if(frand() < 0.03) saucer.shoot(target,sheetcount+1);
         }


     // skip past any dead invaders
   while (vaderindex < maxvaders && invaders[vaderindex]==none) vaderindex++;

   if(vaderindex >= maxvaders)  // i.e. all live vaders have been moved a step
     {
       compute_next_step();
       PlayBeat();
       vaderindex=0;
       if(liveones==0 && Saucer == none) settimer(0.0,false);
       liveones=0;

       return;
     }
   vader=invaders[vaderindex];
   newplace=vader.location+stepmove;
  // log("shifting vader " $invaders[vaderindex] $"which is idx " $vaderindex $" to " $newplace );
   vader.shift(newplace);
   newplace=newplace+stepmove;
   //now check to see if we're encroaching on any limits
   turny=turny ||(newplace.y < ymin || newplace.y > ymax);
   turnz=turnz ||(newplace.z < zmin || newplace.z > zmax);
   turnx=turnx ||(newplace.x < xmin || newplace.x > xmax);

   if(frand() < firerate*(sheetcount+1) && !(vader.IsInState('Spinout') )) vader.shoot(target,sheetcount);

   liveones ++;
   Vaderindex ++;
  }


  function selecttarget()
  {
    local pawn p;
    local bool bGotOne;
    bGotOne=false;
    while (!BgotOne)
       for(p=level.pawnlist;p!=none;p=p.nextpawn)
        if(frand() < 0.1)
         {
            target=p;
            bGotone=true;
            // log("*******************acquired target " $target);
         }
   }


  function compute_next_step()
  {
   if (turny && (stepmove.z !=0)) //finished an up or down move after hitting side limit
     {                            //so start heading away from side now
       stepmove.x=0.0;
       stepmove.z=0.0;
       ydir=ydir * -1;
       stepmove.y=vadersize*movesmooth*ydir;
       turny=false;
       return;
     }


   if(turny && (stepmove.z == 0)) // the invaders hit a side limit during horizontal move
     {                           // so move up or down this time
       if(turnx)   // and forwards or back if we hit an x limit last time
         {
           xdir = xdir * -1;
           turnx=false;
         }
       if(turnz || sheetcount > 3) stepmove.x= vadersize * xdir;
       else stepmove.x=0;  // also move forward if we hit the floor or ceiling
       stepmove.y=0;
       if(turnz)
         {
          zdir=zdir * -1;
          turnz=false;
         }
       stepmove.z=vadersize*movesmooth*zdir;
     }


     }


  function playbeat()
  {
  local pawn p;
  local sound beat;


  switch (toggler)
    {
      case 0:
           beat = Sound'Botpack.PulseGun.PulseBolt';
           break;
      case 1:
           beat = Sound'Botpack.PulseGun.PulseBolt';
           break;
      case 2:
           beat = Sound'Botpack.PulseGun.PulseBolt';
           break;
      case 3:
           beat = Sound'Botpack.PulseGun.PulseBolt';
           break;
    }
  toggler=(toggler+1)%4;
  for(p=level.pawnlist;p!=none;p=p.nextpawn)
      if(p.isa('tournamentplayer'))tournamentplayer(p).clientplaysound(beat,false,true);
  }


  function markdead(int index)  //called by invader when it's killed
  {
  local tile a;
  locaL bool bGotOne;
  local recogvader vader;
  bGotOne=false;
  vadercount--;
  //log("index " $index $"just marked dead");
  vader=invaders[index];
  invaders[index]=none;
  switch (vadercount)  // ramp up the speed  and shooting as vadercount drops
     {
       case(int(maxvaders *0.75)):
            movesmooth=movesmooth * 1.25;
            firerate=firerate*2;
            break;
       case(int(maxvaders * 0.5)):
            movesmooth=movesmooth * 1.25;
            firerate=firerate*1.5;
            break;
       case(int(maxvaders * 0.25)):
            movesmooth=movesmooth * 1.25;
            firerate=firerate*1.5;
            break;
       case 0:
       case -1: //a little paranoia :-)
           // log("**********************************vadercount is zero  " $Vadercount);
            sheetcount ++;
            utronarcadegame(level.game).stage = sheetcount;
            movesmooth=default.movesmooth;
            firerate=default.firerate;
            while(!bGotOne)  // find some tiles and shoot them to restart level
            {
              foreach allactors (class'tile',a,)
                if(frand()<0.2)
                  {
                    vader.shoot(a,sheetcount);
                   // log("****************level restart shot fired" $sheetcount);
                    bGotOne=True;
                  }
             }
      }

  }

  function summonsaucer()
  {
    local vector saucerloc, saucerdest;
    // bring forth the bonus saucer!
    if(saucer == none && vadercount >=8 )
      {
        Saucerloc=top_right;
        saucer=spawn(class'BonusSaucer',self,,saucerloc);
        if(saucer==none) log ("****************saucer spawn failure!");
        saucerdest=vrand()*(top_right.x - xmin);
        saucerdest.z = top_right.z;
        saucer.shift(saucerdest);
       // play a sound here too
       }
  }


  function prebeginplay()
  {
    ymin = bottom_left.y - vadersize;
    ymax = top_right.y + vadersize;
    zmin = bottom_left.z - vadersize;
    zmax = top_right.z + vadersize;
    xmax = bottom_left.x;
    stepmove = vect(0,0,0);
    stepmove.y = vadersize * movesmooth;
    ydir=1; // start off moving right
    zdir=-2; // and down (vertical steps are twice the size of horzontal ones)
    xdir = -2;// and out of the screen
    turny=false;
    turnz=false;
    spawn(class'ProjSpawnNotify');
  }

defaultproperties
{
      invaders(0)=None
      invaders(1)=None
      invaders(2)=None
      invaders(3)=None
      invaders(4)=None
      invaders(5)=None
      invaders(6)=None
      invaders(7)=None
      invaders(8)=None
      invaders(9)=None
      invaders(10)=None
      invaders(11)=None
      invaders(12)=None
      invaders(13)=None
      invaders(14)=None
      invaders(15)=None
      invaders(16)=None
      invaders(17)=None
      invaders(18)=None
      invaders(19)=None
      invaders(20)=None
      invaders(21)=None
      invaders(22)=None
      invaders(23)=None
      invaders(24)=None
      invaders(25)=None
      invaders(26)=None
      invaders(27)=None
      invaders(28)=None
      invaders(29)=None
      invaders(30)=None
      invaders(31)=None
      invaders(32)=None
      invaders(33)=None
      invaders(34)=None
      invaders(35)=None
      invaders(36)=None
      invaders(37)=None
      invaders(38)=None
      invaders(39)=None
      invaders(40)=None
      invaders(41)=None
      invaders(42)=None
      invaders(43)=None
      invaders(44)=None
      invaders(45)=None
      invaders(46)=None
      invaders(47)=None
      invaders(48)=None
      invaders(49)=None
      invaders(50)=None
      invaders(51)=None
      invaders(52)=None
      invaders(53)=None
      invaders(54)=None
      invaders(55)=None
      invaders(56)=None
      invaders(57)=None
      invaders(58)=None
      invaders(59)=None
      invaders(60)=None
      invaders(61)=None
      invaders(62)=None
      invaders(63)=None
      invaders(64)=None
      invaders(65)=None
      invaders(66)=None
      invaders(67)=None
      invaders(68)=None
      invaders(69)=None
      invaders(70)=None
      invaders(71)=None
      invaders(72)=None
      invaders(73)=None
      invaders(74)=None
      invaders(75)=None
      invaders(76)=None
      invaders(77)=None
      invaders(78)=None
      invaders(79)=None
      invaders(80)=None
      invaders(81)=None
      invaders(82)=None
      invaders(83)=None
      invaders(84)=None
      invaders(85)=None
      invaders(86)=None
      invaders(87)=None
      invaders(88)=None
      invaders(89)=None
      invaders(90)=None
      invaders(91)=None
      invaders(92)=None
      invaders(93)=None
      invaders(94)=None
      invaders(95)=None
      invaders(96)=None
      invaders(97)=None
      invaders(98)=None
      invaders(99)=None
      Bottom_Left=(X=0.000000,Y=0.000000,Z=0.000000)
      Top_Right=(X=0.000000,Y=0.000000,Z=0.000000)
      Saucer=None
      saucertime=45.000000
      saucertimer=0.000000
      vadersize=0
      steprate=0.030000
      firerate=0.030000
      basehealth=10
      MoveSmooth=0.170000
      stepmove=(X=0.000000,Y=0.000000,Z=0.000000)
      vaderindex=0
      xmin=0
      xmax=0
      ymin=0
      ymax=0
      zmin=0
      zmax=0
      allstepped=False
      turnx=False
      turny=False
      turnz=False
      bDebug=False
      bMoving=False
      xdir=0
      ydir=0
      zdir=0
      vadercount=0
      maxvaders=0
      sheetcount=0
      liveones=0
      x_factor=0.000000
      Target=None
      toggler=0
      lastbeat=0.000000
      bDirectional=True
}
