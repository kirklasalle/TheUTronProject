//=============================================================================
// Recognizer.
//
// A heavily armoured search and destroy vehicle with assisted AI
// Still need to add script for game play
//=============================================================================
class RecognizerScripted extends UTronScriptedPawn;
#exec MESH IMPORT MESH=Recognizer ANIVFILE=MODELS\Recognizer_a.3d DATAFILE=MODELS\Recognizer_d.3d X=0 Y=0 Z=0
#exec MESH LODPARAMS MESH=Recognizer ZDISP=550
#exec MESH ORIGIN MESH=Recognizer X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=Recognizer SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Recognizer SEQ=test STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=Recognizer MESH=Recognizer
#exec MESHMAP SCALE MESHMAP=Recognizer X=0.1 Y=0.1 Z=0.2 //UTronMaleBotPlus;

// X=0 Y=0 Z=0 YAW=-16534 PITCH=0 ROLL=0 //
//#exec MESH MODELIMPORT MESH=RecognizerMesh MODELFILE=models\Recognizer.PSK LODSTYLE=10
#exec mesh  ORIGIN MESH=RecognizerMesh X=0 Y=0 Z=0 YAW=64 PITCH=0 ROLL=0
//#exec ANIM IMPORT ANIM=RecognizerAnims ANIMFILE=models\Recognizer.PSA COMPRESS=1 MAXKEYS=999999

#exec mesh LODPARAMS MESH=RecognizerMesh ZDISP=550


#exec MESHMAP   scale MESHMAP=RecognizerMesh X=0.1 Y=0.1 Z=0.1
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

//-----------------------------------------------------------------------
//RecognizerScripted -
//Patrolling
// Actions- Stomp, capture, netDerez/capture, scan (radar), supershock ?
//-----------------------------------------------------------------------


/* PreSetMovement()
default for walking creature.  Re-implement in subclass
for flying capability
*/

function PreBeginPlay()
{

}

function PreSetMovement()
{
	MaxDesiredSpeed = 0.6 + 0.13 * skill;
	bCanJump = true;
	bCanWalk = true;
	bCanSwim = true;
	bCanFly = true;
	MinHitWall = -0.6;
	if (Intelligence > BRAINS_Reptile)
		bCanOpenDoors = true;
	if (Intelligence == BRAINS_Human)
		bCanDoSpecial = true;
}

function SetMovementPhysics()
{
	if (Region.Zone.bWaterZone)
		SetPhysics(PHYS_Flying);
	else
		SetPhysics(PHYS_Flying);
}

//--------------------------
function PlayWaiting(){}
function PlayPatrolStop(){}
function PlayWaitingAmbush(){}
function PlayChallenge(){}
function TweenToFighter(float tweentime){}
function TweenToRunning(float tweentime){}
function TweenToWalking(float tweentime){}
function TweenToWaiting(float tweentime){}
function TweenToPatrolStop(float tweentime){}
function PlayRunning(){}
function PlayWalking(){}
function PlayDying(name DamageType, vector HitLocation){}
function PlayTakeHit(float tweentime, vector HitLoc, int Damage){}
function TweenToFalling(){}
function PlayInAir(){}
function PlayLanded(float impactVel){}
function PlayTurning(){}
//--------------------------

function PlayThreatening()
{
	if ( FRand() < 0.8 )
	{
		//PlaySound(NeedASound, SLOT_Interact);
		PlayAnim('Stomp', 0.4);
	}

}

function PlayVictoryDance()
{
	PlayAnim('Stomp', 0.6, 0.1);
	///PlaySound(Threaten, SLOT_Talk);
}

//------------------------------------------------------------
//
// STATE LoneFlyer
//pulled from RUNE bird code
//------------------------------------------------------------
/*
state() LoneFlyer
{
ignores SeePlayer, EnemyNotVisible, HearNoise, Bump, HitWall, HeadZoneChange, FootZoneChange, ZoneChange, Falling, WarnTarget, LongFall, PainTimer, Landed;

	function Trigger(actor other, pawn eventInstigator)
	{
		local InterpolationPoint i;

		if(Event != 'None')
			foreach AllActors(class 'InterpolationPoint', i, Event)
				if(i.Position == 0)
				{ // Found a matching path
					SetCollision(true, false, false);
					bCollideWorld = False;
					Target = i;
					SetPhysics(PHYS_Interpolating);
					PhysRate = 1.0;
					PhysAlpha = 0.0;
					bInterpolating = true;
					return;
				}
	}

begin:
	//LoopAnim('fly', 1.0, 0.1);
}
*/

defaultproperties
{
      CarcassType=Class'Botpack.TBossCarcass'
      bCanStrafe=True
      MeleeRange=550.000000
      AirSpeed=300.000000
      SightRadius=2000.000000
      FOVAngle=120.000000
      Health=1024
      SelectionMesh="UTron.RecognizerSelect"
      AmbientSound=Sound'UTronMedia1.Recognizer.RECOAmb'
      DrawType=DT_Mesh
      Mesh=LodMesh'UTron.Recognizer'
      DrawScale=5.000000
      AmbientGlow=150
      CollisionRadius=500.000000
      CollisionHeight=500.000000
      Mass=120.000000
}
