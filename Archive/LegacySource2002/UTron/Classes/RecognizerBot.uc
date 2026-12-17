//=============================================================================
// Recognizer.
//Added code from reco tutor for botAI and attacking
//=============================================================================

class RecognizerBot extends UTronScriptedPawn;
#exec MESH IMPORT MESH=Recognizer ANIVFILE=MODELS\Recognizer_a.3d DATAFILE=MODELS\Recognizer_d.3d X=0 Y=0 Z=0
#exec MESH LODPARAMS MESH=Recognizer ZDISP=550
#exec MESH ORIGIN MESH=Recognizer X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=Recognizer SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Recognizer SEQ=test STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=Recognizer MESH=Recognizer
#exec MESHMAP SCALE MESHMAP=Recognizer X=0.1 Y=0.1 Z=0.2 //UTronMaleBotPlus;

// X=0 Y=0 Z=0 YAW=-16534 PITCH=0 ROLL=0 //
//#exec MESH MODELIMPORT MESH=RecognizerMesh MODELFILE=models\Recognizer.PSK LODSTYLE=10
#exec MESH  ORIGIN MESH=RecognizerMesh X=0 Y=0 Z=0 YAW=0 PITCH=0 ROLL=0 //X=0 Y=0 Z=0 YAW=0 PITCH=0 ROLL=0
//#exec ANIM IMPORT ANIM=RecognizerAnims ANIMFILE=models\Recognizer.PSA COMPRESS=1 MAXKEYS=999999
#exec MESHMAP   SCALE MESHMAP=RecognizerMesh X=0.1 Y=0.1 Z=0.1
//#exec MESH DEFAULTANIM MESH=RecognizerMesh ANIM=RecognizerAnims

// Animation sequences. These can replace or override the implicit (exporter-defined) sequences.
//#EXEC ANIM SEQUENCE ANIM=RecognizerAnims SEQ=Stomp STARTFRAME=0 NUMFRAMES=13 RATE=15,0000 COMPRESS=1,00 GROUP=None 
//#EXEC ANIM SEQUENCE ANIM=RecognizerAnims SEQ=Stomp_end STARTFRAME=13 NUMFRAMES=13 RATE=15,0000 COMPRESS=1,00 GROUP=None 

// Digest and compress the animation data. Must come after the sequence declarations.
// 'VERBOSE' gives more debugging info in UCC.log 
//#exec ANIM DIGEST ANIM=RecognizerAnims  //VERBOSE

#exec TEXTURE IMPORT NAME=JRecognizer_Black FILE=Textures\Recognizer_Black.PCX GROUP=Skins FLAGS=2    //skin0

#exec TEXTURE IMPORT NAME=JRecognizer_Red FILE=Textures\Recognizer_Red.PCX GROUP=Skins FLAGS=2    //skin1
//#exec TEXTURE IMPORT NAME=JRecognizer_Blue FILE=Textures\Recognizer_Blue.PCX GROUP=Skins FLAGS=2    //skin1
//#exec TEXTURE IMPORT NAME=JRecognizer_Green FILE=Textures\Recognizer_Green.PCX GROUP=Skins FLAGS=2    //skin1
//#exec TEXTURE IMPORT NAME=JRecognizer_Yellow FILE=Textures\Recognizer_Yellow.PCX GROUP=Skins FLAGS=2    //skin1

#exec MESHMAP SETTEXTURE MESHMAP=RecognizerMesh NUM=1 TEXTURE=JRecognizer_Black LODSET=2

#exec MESHMAP SETTEXTURE MESHMAP=RecognizerMesh NUM=0 TEXTURE=JRecognizer_Red LODSET=2
//#exec MESHMAP SETTEXTURE MESHMAP=RecognizerMesh NUM=0 TEXTURE=JRecognizer_Blue LODSET=2
//#exec MESHMAP SETTEXTURE MESHMAP=RecognizerMesh NUM=0 TEXTURE=JRecognizer_Green LODSET=2
//#exec MESHMAP SETTEXTURE MESHMAP=RecognizerMesh NUM=0 TEXTURE=JRecognizer_Yellow LODSET=2

#exec OBJ LOAD FILE=..\Textures\UTronDiscs.utx PACKAGE=UTronDiscs

var() float maxinterval,mininterval;
var() float detectradius; //how far out to look for actors to target with disc

var DiscFlying d;
var bool discback;
var pawn b;

var input float 
	aBaseX, aBaseY, aBaseZ,
	aMouseX, aMouseY,
	aForward, aTurn, aStrafe, aUp, 
	aLookUp, aExtra4, aExtra3, aExtra2,
	aExtra1, aExtra0;

function postbeginplay()
{
  settimer(frand()*maxinterval + mininterval,false);
super.postbeginplay();

}

/*
function ForceMeshToExist()
{
	Spawn(class'Recognizer');
}
*/

/*
//snippet from recotutor
function tick(float deltatime)
{
  local rotator dir;
  if(b !=none)
   {
    dir = rotator( b.location-location);
   //dir.roll=0;
    dir.pitch=0;
    dir.yaw=(dir.yaw-16534)&65535;
    if (vsize(b.location - location) > detectradius)
      {
        b=none;
      }
    setrotation(dir);
    
   }
}
*/

function PreSetMovement()
{
	bCanJump = true;
	bCanWalk = false; //has no legs that walk... and no animation for it
	bCanSwim = false;//don't want it going into the water
	bCanFly = true;
	//MinHitWall = -0.6;  // Still need to find the right distance
	bCanOpenDoors = false;
	bCanDoSpecial = false;
}



function SetMovementPhysics()
{
	if (Enemy != None)
		SetPhysics(PHYS_Flying); 
	else if (Physics != PHYS_Falling)
		SetPhysics(PHYS_Flying);
}

singular function Falling()
{
	SetPhysics(PHYS_Flying);
	if (bIsPlayer)
	{
		PlayInAir();
		return;
	}
		
	if (health > 0)
		SetFall();
}



function timer()
{
  local pawn a;
  
  local bool gotone, no_one_in_range;
  local rotator dir;
  local Vector Start, X,Y,Z;

  gotone=false;
  
  if(d.bDeleteme==true || d == none)
  {
    do 
    {
         no_one_in_range= true;
         foreach radiusactors(class'pawn',a,detectradius,)  
          {
            no_one_in_range=false;
            if(frand()<0.25 ) 
              {
               b=a;
               dir = rotator(a.location - location );
               gotone=true;
              }
          }
    }
    until (gotone==true || no_one_in_range == true)

    if (no_one_in_Range==true)  
      {
         dir=rotator(vrand()); 
         dir.pitch=frand()*256;
      }
  
    GetAxes(dir,X,Y,Z);
    Start = Location  + (5* X) +(5 * Y)+(-48 * Z);
    d = Spawn(class'DiscFlying',self,, Start,dir);
    PlayAnim('stomp'); 
  
    if(no_one_in_range==false &&  frand()<0.5) // 50% chance of homing missile emerging

     {
       d.seektarget=b; 
       d.maxdv = (frand() * 70)+10;  
       d.Multiskins[1]=Texture'UTronDiscs.RedDisc_01';
               
     } 
     else d.outward_time=5.0;// so disc doesn't bounce around aimlessly for too long
 
    dir.pitch=0;
    dir.roll=0;
    dir.yaw=(dir.yaw-16534)&65535; //correct for orientation of recogniser model
    setrotation(dir);  

  }
  settimer(frand()*maxinterval + mininterval,false);
   
}

defaultproperties
{
      maxinterval=1.000000
      mininterval=3.000000
      detectradius=1024.000000
      D=None
      discback=True
      B=None
      aBaseX=0.000000
      aBaseY=0.000000
      aBaseZ=0.000000
      aMouseX=0.000000
      aMouseY=0.000000
      aForward=0.000000
      aTurn=0.000000
      aStrafe=0.000000
      aUp=0.000000
      aLookUp=0.000000
      aExtra4=0.000000
      aExtra3=0.000000
      aExtra2=0.000000
      aExtra1=0.000000
      aExtra0=0.000000
      Aggressiveness=0.500000
      GroundSpeed=200.000000
      AirSpeed=340.000000
      AccelRate=600.000000
      Visibility=244
      SightRadius=1000.000000
      PeripheralVision=-0.500000
      Health=900
      SelectionMesh="UTron.RecognizerSelect"
      HitSound1=Sound'UTronMedia1.SFX.SFXbump'
      Land=None
      AmbientSound=Sound'UTronMedia1.Recognizer.RECOAmb'
      DrawType=DT_Mesh
      Mesh=LodMesh'UTron.Recognizer'
      DrawScale=6.000000
      AmbientGlow=80
      CollisionRadius=500.000000
      CollisionHeight=500.000000
}
