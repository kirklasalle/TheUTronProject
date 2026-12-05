//-----------------------------------------------------------
//Pulses flow along arrays of these tiles when triggered
//Use them for wiring up doors and traps and things or just
//for decoration that can be used by advanced players to tell
//when somone is about.
//-----------------------------------------------------------
class diffuser extends tile;


var float charge,olddrawscale;
var() float faderate,transfer,touchiness,baseglow,steptime,threshold;
var() float delaytime;
var() bool bFadeOut;
var int i;
var actor a;

var() enum ETileType
{
     TT_Normal,              // standard diffuser tile, use for wiring and decoration
     TT_Switcher,            // Tile switches on/off when shot
     TT_Toggler,             // Tile reacts to every other pulse only
     TT_Neuron,              // Tile discharges on passing charge threshold
     TT_Delayed,             // Tile discharges after delay
} TileType;


function prebeginplay()
{
 Scaleglow=BaseGlow;
 super.prebeginplay();
}

 function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
                              Vector momentum, name damageType)
{
   if(!bInvulnerable)
      {
       acceptcharge(touchiness, instigatedby);
       if(TileType==TT_switcher)  gotostate('off');
      }

}


function Touch( actor Other )
{
  if(other.isa('pawn'))
    {
      acceptcharge(touchiness, pawn(other));
    }
}

event trigger (actor other, pawn eventinstigator)
{
  acceptcharge(touchiness,eventinstigator);
}

function acceptcharge(float stimulus, pawn initialiser)
 {
  charge=charge+stimulus;
  if(TileType == TT_neuron) scaleglow=baseglow+(charge/threshold);
  else scaleglow = baseglow+charge;
  if(TileType != TT_Neuron || charge >= threshold) gotostate('push');
  instigator=initialiser;
  if( event != '')
  {
    if(!((TileType == TT_Neuron )&& (charge < threshold)))
     foreach AllActors( class 'Actor', A, Event )
          A.Trigger( self, instigator );
  }
 }



state push //////////////////////////////////////////////////////////////
{



function acceptcharge(float stimulus, pawn initialiser)
 {
 }



Begin:

    if(TileType==TT_Delayed) sleep(delaytime);
        else sleep(steptime);
    if(TileType==TT_Neuron) charge = touchiness; // to allow stacking of neurons
    // to make a counter delay element otherwise they all pass on enough charge to fire when the first one goes off
    for (nindex=0;nindex <num_neighbours; nindex ++)
           if (diffuser(neighbours[nindex]) != None)
             diffuser(neighbours[nindex]).acceptcharge(charge*transfer, instigator);

    gotostate('refractory');


}



state refractory //////////////////////////////////////////////////////////
{
 ignores touch;
 function  timer()
  {
    charge=charge/faderate;
    if(bFadeOut == true) scaleglow=charge+baseglow;
    if(charge <0.05)
      {
       i=0;
       if(TileType==TT_Toggler || TileType==TT_Toggler) gotostate('off');
         else gotostate('');
      }else settimer(steptime,false);
  }


function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
                              Vector momentum, name damageType)
{
   if(!bInvulnerable && TileType == TT_Switcher) gotostate('off');
}


 function acceptcharge(float stimulus, pawn initialiser)
 {
 }

 Begin:
     sleep(steptime);
     sleep(steptime); /// in case fadetime is to short
     settimer(steptime,false);

}



state() off  ///////////////////////////////////////////////////////////////////////
{
 ignores touch;

 function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
                              Vector momentum, name damageType)
  {
   if(!bInvulnerable && (TileType ==TT_Switcher))
      {
         drawscale=olddrawscale;
         gotostate('');
      }
  }

 function acceptcharge(float stimulus, pawn initialiser)
 {
  if(tileType == TT_toggler)
     {
      drawscale=olddrawscale;
      gotostate('');
     }
 }

 function beginstate()
  {
    scaleglow=baseglow;
    olddrawscale=drawscale;
    drawscale=drawscale /5; // shrink it.. maybe change this to a rotation instead
  }

}

defaultproperties
{
      Charge=0.000000
      olddrawscale=0.000000
      faderate=1.300000
      transfer=0.950000
      touchiness=2.000000
      baseglow=0.000000
      steptime=0.100000
      Threshold=999.000000
      DelayTime=0.000000
      bFadeOut=True
      i=0
      A=None
      TileType=TT_Normal
      ScaleGlow=0.000000
}
