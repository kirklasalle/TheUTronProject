//-----------------------------------------------------------
//  trigger that controls all the lifetiles
//-----------------------------------------------------------
class LifeTileClock extends Triggers;

var bool bLoop;
var int trigcounter, untrigcounter, samecount, oldcount;
var() int sleeptime; 
var int sleepframes;
// this one is idle until shot once, then loops until shot again.
// and uses untrigger to count when all triggered stuff is finished
// it won't loop untill it's been untriggered as many times as it triggered things
// it also always triggers twice
// Currently a bit messy due to shreds of various ideas still clinging on :-)
// might even be able to do away with much of this and just let tick sync the tiles
// in their code, need to make sure thay all start off on same frame though.

function Trigger( actor Other, pawn EventInstigator )
{
    Instigator = EventInstigator;
    bLoop= true;
    gotostate('Dispatch');
}

function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation, 
                        Vector momentum, name damageType)
{
    Bloop = true;
    gotostate('Dispatch');    
}


// Dispatch events.
//
state Dispatch
{


  function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
                        Vector momentum, name damageType)
  {
    Bloop = false;
  }


  function Trigger( actor Other, pawn EventInstigator )
  {
    Instigator = EventInstigator;
    bLoop= false;
  }


function untrigger( actor other, pawn EventInstigator)
{
 //because untrigs could come in before we're finished triggering

 untrigcounter ++;
 // Log("untriggered in dispatch state");
} 


Begin:
    sleep(FMax(0.01, float(sleeptime)/1000.0));
    trigcounter=-1;  // to compensate for extra trig given to trigger light, as trig light doesn't untrig this actor
    untrigcounter=0;
        if( Event != '' )
          {
            foreach AllActors( class 'Actor', Target, Event )
             {
                Target.Trigger( Self, Instigator );
                trigcounter ++;
             }
          }
       //  log("untrigs:  " $untrigcounter);
    // log("trigs :   " $trigcounter);
    // log(event);
     sleepframes=default.sleepframes;
     gotostate('waitthenretrig');

}


state waitthenretrig
{
  function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation, 
                        Vector momentum, name damageType)
  {
    bloop = false;
  }


  function Trigger( actor Other, pawn EventInstigator )
  {
    bloop=false;
  }


  function untrigger( actor other, pawn EventInstigator)
  {
    untrigcounter++;
  }

  function tick(float deltatime)
  {
 // log("tick");
  //log("untrigs:  " $untrigcounter);
 // log("trigs :   " $trigcounter);
  if(untrigcounter == trigcounter ||(samecount >=5))  // wait till all untriggers are in
                                        // fixme... find out why tile can miss untrig when being
                                        // shot while game running
     {
       if(samecount >=5)
       {
         log("missed again! triggers" $trigcounter );
         log("untriggers" $untrigcounter);
       }

       sleepframes --;
       if(sleepframes <=0)
        {
         untrigcounter ++; // to stop multiple retrig if retrig takes longer than a tick()
         retrigger();
        }
        samecount=0;
     }
     else
        {
          if(untrigcounter == oldcount) samecount++;  // nasty bodge to sort out fixme above
          oldcount=untrigcounter;
        }
  }


function retrigger()
{
 if( event != '' )
        {
        // log("in second trig routine");
            foreach AllActors( class 'Actor', Target, event )
             {
                Target.Trigger( Self, Instigator );
             }
        }
      if(bloop)
      {
      //  log("going to despatch state");
         gotostate('Dispatch');
      }
    else
    {// log("goting to state '' ");
      gotostate('');
    }
}


}

defaultproperties
{
      bLoop=True
      trigcounter=0
      untrigcounter=0
      samecount=0
      oldcount=0
      sleeptime=50
      sleepframes=3
      Texture=Texture'Engine.S_Dispatcher'
      bProjTarget=True
}
