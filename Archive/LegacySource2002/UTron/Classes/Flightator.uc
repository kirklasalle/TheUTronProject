//-----------------------------------------------------------
//
//-----------------------------------------------------------
class Flightator extends Pickup;


//#exec TEXTURE IMPORT NAME=Jflightate_01 FILE=Textures\flightate_01.PCX GROUP=Skins FLAGS=2
//#exec MESHMAP SETTEXTURE MESHMAP=disktrail NUM=1 TEXTURE=Jflightate_01
var() vector amplitudes,frequencies,phases ;
var() float sep,ht;
// value ranges (for now) are amplitude: -250 .. +250
// frequencies: 0..5
// phases: 0..1
function postbeginplay()
{
 //spawn three coloured light sources over (or in) powerup, ajust offsets below as necessary
 //later... better make that three *pairs* cos it's too dim!
 // still not good but maybe better when enclosed in suitable model with nice white walls

 // plan to represent this in pickup icons with three little three bar histograms, each with
 // a red,green, and blue bar. That way icons show fine differentiation but user can get
 // an idea of properties from external view.


 // Further ideas... rather than just passing parms to flying disc, maybe just
 // define a function in here which gets called from tick in disc via some indirection
 // from player (i.e. reference to active flightator in inventry) and returns delta V in
 // vector form so there can be a seperate one of these for target homing, team mate avoidance
 // etc... need to look carefully at network aspects of this though... also a bit restrictive on
 // what disc variables delta v function has access to  perhaps

 local vector x,y,z,loc,hls;
 local pickuplight el;
 sep=140;
 ht =  74;
 getaxes(rotation,x,y,z);
  loc = location +(sep * x) +(ht*z);
  el = spawn(class'pickuplight',,,loc);
  if (el != none)
  {
    hls=colourmap(amplitudes);
    el.lighthue=hls.x;
    el.lightbrightness=hls.y;
    el.lightsaturation=hls.z;
  }
   el = spawn(class'pickuplight',,,loc);
  if (el != none)
  {
    el.lighthue=hls.x;
    el.lightbrightness=hls.y;
    el.lightsaturation=hls.z;
     }

 /////////////////////////////////
  loc = location +(ht*z);
  el = spawn(class'pickuplight',,,loc);
  if(el != none)
  {
    hls=colourmap(frequencies);
    el.lighthue=hls.x; el.lightbrightness=hls.y; el.lightsaturation=hls.z;
    }
  el = spawn(class'pickuplight',,,loc);
  if(el != none)
  {
    el.lighthue=hls.x; el.lightbrightness=hls.y; el.lightsaturation=hls.z;
    }

  ///////////////////


  loc = location-(sep * x) + (ht*z);
  el = spawn(class'pickuplight',,,loc);
  if(el !=none)
  {
    hls=colourmap(phases);
    el.lighthue=hls.x; el.lightbrightness=hls.y; el.lightsaturation=hls.z;
  }

  el = spawn(class'pickuplight',,,loc);
  if(el !=none)
  {
    el.lighthue=hls.x; el.lightbrightness=hls.y; el.lightsaturation=hls.z;
  }

  amplitudes=amplitudes * 500; // normalise to range +-250

}

event destroyed()
{
 local pickuplight deadlight;
 local float range;
 range = sqrt((ht*ht)+ (sep*sep)) +5 ;// why + 5 ? just in case rounding down makes this miss
 foreach radiusactors(class 'Pickuplight', deadlight,range )
   {
   deadlight.destroy();
   }
 super.destroyed();
}


function vector colourmap ( vector rgb)
{
 local float min;
 local float max;
 local vector hls;
 local float r,g,b,h,l,s;
 // clamp em all to range 0...1;
 rgb.x= Fclamp(rgb.x,0,1);
 rgb.y= Fclamp(rgb.y,0,1);
 rgb.z= Fclamp(rgb.z,0,1);

 r=rgb.x; //sanity improving assignments!
 g=rgb.y;
 b=rgb.z;
// log("rgb is");
// log(rgb);

 // find minimum and maximum
 max = Fmax(fmax(r,g),b) ;
 min = Fmin(Fmin(r,g),b);


 l = (max+min)/2; //lightness

 if (max==min)  //i.e it's pure grey
   {
     s = 0;
     h = 0;
   }
 else
   {
    if (l < 0.5)  s =(max-min)/(max+min);
    If (l >=0.5)  s =(max-min)/(2.0-max-min);
   }
  
  If (R == max)  h  = (G-B)/(max-min);
  If (G == max) h = 2.0 + (B-R)/(max-min);
  If (B == max)    h = 4.0 + (R-G)/(max-min);

  //this leaves h from 0...6 , l,s from 0..1 now scale to what unreal wants:
  // in this case 0..255   ,apart from saturation which seems to want 0..100 ish
  hls.x=(h/6)*255;
  hls.y=(l*255);
  hls.z=(s*127);
 // log(hls);
  return( hls);

 }


auto state pickup
{
function Touch(actor other)
{
 local DeadlyDisc d;
 local Inventory Copy;

   if ( Pawn(Other)!=None && Pawn(Other).bIsPlayer)
          {    // this really needs handling in player code or as activation routine not just
               //    touch but is in here for demo
               d = DeadlyDisc(Pawn(Other).FindInventoryType(class'DeadlyDisc'));
               if ( (d != None) )
               {
                 d.amplitudes=amplitudes;
                 d.frequencies=frequencies;
                 d.phases=phases;
               }
               if (d.isinstate('discaway'))
                  {
                   log("attempting parms assign on the fly");
                   d.disc.setfreqs(frequencies);
                   d.disc.setphases(phases);
                   d.disc.setamps(frequencies);
                  }
              // log(d);
          }
  super.touch(other);
}





}

defaultproperties
{
      amplitudes=(X=0.000000,Y=0.000000,Z=0.000000)
      frequencies=(X=0.000000,Y=0.000000,Z=0.000000)
      phases=(X=0.000000,Y=0.000000,Z=0.000000)
      sep=0.000000
      ht=0.000000
      bCanHaveMultipleCopies=True
      PickupMessage="activated a flightator"
      PickupViewScale=5.000000
      Mesh=LodMesh'UnrealI.DiceM'
      DrawScale=20.000000
      ScaleGlow=2.000000
      CollisionRadius=60.000000
}
