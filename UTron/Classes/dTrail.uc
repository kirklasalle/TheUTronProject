//=============================================================================
// Trail.
//=============================================================================
class dTrail extends Effects;

#exec MESH IMPORT MESH=Trail ANIVFILE=MODELS\Trail_a.3d DATAFILE=MODELS\Trail_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=Trail X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=Trail SEQ=All                      STARTFRAME=0 NUMFRAMES=20
#exec MESH SEQUENCE MESH=Trail SEQ=Wobble                   STARTFRAME=0 NUMFRAMES=20

#exec MESHMAP NEW   MESHMAP=Trail MESH=Trail
#exec MESHMAP SCALE MESHMAP=Trail X=0.1 Y=0.1 Z=0.2


var float decay;
var int tickcount;

simulated function prebeginplay()
{

     super.prebeginplay();
     decay = 1/default.lifespan;
   //  Disable('Tick');
   //  SetTimer(persist_time,false);

}

simulated function Tick( float DeltaTime )
   {
         fade(deltatime);
      //    tickcount++;
   }


simulated function fade(float deltatime)
{
   scaleGlow = scaleglow - (decay*DeltaTime); //linear decay
   drawscale=default.drawscale*scaleglow;
   if(scaleglow <0 )
      {
       scaleglow=0;
       destroy();
      }
}




/*
function destroyed()
{
  log(" Tick count for this trailseg was " $tickcount);
}
*/
 // put code below into defaults block to make trail emit light
/* LightType=LT_Steady
     LightEffect=LE_NonIncidence
     LightBrightness=255
     LightHue=170
     LightSaturation=69
     LightRadius=5


     Mesh=LodMesh'UTron.trail'
      Texture=Texture'UnrealShare.Effects.T_PStar'*/

defaultproperties
{
      decay=0.000000
      TickCount=0
      RemoteRole=ROLE_SimulatedProxy
      LifeSpan=0.150000
      DrawType=DT_Mesh
      Style=STY_Translucent
      Mesh=LodMesh'UTron.DiscProj'
      AmbientGlow=255
      bUnlit=True
      LightBrightness=255
      LightSaturation=255
      LightRadius=5
}
