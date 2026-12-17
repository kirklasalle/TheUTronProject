//=============================================================================
// Gridbug.
//=============================================================================
//class Gridbug expands Actor;
class Gridbug extends UTronScriptedPawn;


#exec MESH IMPORT MESH=Gridbug ANIVFILE=MODELS\Gridbug_a.3d DATAFILE=MODELS\Gridbug_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=Gridbug X=0 Y=0 Z=0 Yaw=0

#exec MESH SEQUENCE MESH=Gridbug SEQ=All       STARTFRAME=0   NUMFRAMES=369
#exec mesh SEQUENCE MESH=Gridbug SEQ=WalkFw    STARTFRAME=0   NUMFRAMES=20	RATE=15			Group=Move
#exec MESH SEQUENCE MESH=Gridbug SEQ=WalkBw    STARTFRAME=21   NUMFRAMES=2	RATE=15			Group=Move
#exec MESH SEQUENCE MESH=Gridbug SEQ=WalkLf    STARTFRAME=42   NUMFRAMES=20	RATE=15			Group=Move
#exec MESH SEQUENCE MESH=Gridbug SEQ=WalkRg    STARTFRAME=63   NUMFRAMES=20	RATE=15			Group=Move
#exec MESH SEQUENCE MESH=Gridbug SEQ=DodgeFw    STARTFRAME=85   NUMFRAMES=1				Group=Move
#exec MESH SEQUENCE MESH=Gridbug SEQ=DodgeBw   STARTFRAME=86  NUMFRAMES=1			        Group=Move
#exec MESH SEQUENCE MESH=Gridbug SEQ=DodgeLf   STARTFRAME=87   NUMFRAMES=1			        Group=Move
#exec MESH SEQUENCE MESH=Gridbug SEQ=DodgeRg    STARTFRAME=88   NUMFRAMES=1            			Group=Move
#exec MESH SEQUENCE MESH=Gridbug SEQ=Attack1    STARTFRAME=91   NUMFRAMES=14	RATE=10			Group=Fire
#exec MESH SEQUENCE MESH=Gridbug SEQ=JumpSt    STARTFRAME=106   NUMFRAMES=10    RATE=15			Group=Jumping
#exec MESH SEQUENCE MESH=Gridbug SEQ=JumpAir    STARTFRAME=117   NUMFRAMES=1				Group=Jumping
#exec mesh SEQUENCE MESH=Gridbug SEQ=JumpEnd    STARTFRAME=118   NUMFRAMES=10	RATE=15			Group=Landing
#exec MESH SEQUENCE MESH=Gridbug SEQ=Deactivate  STARTFRAME=130   NUMFRAMES=9	RATE=10
#exec MESH SEQUENCE MESH=Gridbug SEQ=Activate    STARTFRAME=140   NUMFRAMES=9	RATE=10
#exec MESH SEQUENCE MESH=Gridbug SEQ=Attack2   STARTFRAME=150     NUMFRAMES=19  RATE=15                Group=Fire
#exec MESH SEQUENCE MESH=Gridbug SEQ=Taunt1    STARTFRAME=170   NUMFRAMES=27	RATE=15			Group=Gesture
#exec MESH SEQUENCE MESH=Gridbug SEQ=Attack3    STARTFRAME=198   NUMFRAMES=36	RATE=15			Group=Fire
#exec MESH SEQUENCE MESH=Gridbug SEQ=Idle1    STARTFRAME=235   NUMFRAMES=18	RATE=10		        Group=Waiting
#exec MESH SEQUENCE MESH=Gridbug SEQ=Idle2    STARTFRAME=254   NUMFRAMES=19	RATE=10			Group=Waiting
#exec MESH SEQUENCE MESH=Gridbug SEQ=Taunt2    STARTFRAME=276   NUMFRAMES=26	RATE=15			Group=Gesture
#exec MESH SEQUENCE MESH=Gridbug SEQ=Pick    STARTFRAME=303   NUMFRAMES=21	RATE=13
#exec MESH SEQUENCE MESH=Gridbug SEQ=Attack4    STARTFRAME=325   NUMFRAMES=20	RATE=15			Group=Fire
#exec MESH SEQUENCE MESH=Gridbug SEQ=Shock    STARTFRAME=346   NUMFRAMES=16	RATE=10
#exec MESH SEQUENCE MESH=Gridbug SEQ=hitfw    STARTFRAME=365   NUMFRAMES=1				Group=TakeHit
#exec MESH SEQUENCE MESH=Gridbug SEQ=hitbw    STARTFRAME=366   NUMFRAMES=1				Group=TakeHit
#exec MESH SEQUENCE MESH=Gridbug SEQ=hitlf    STARTFRAME=367   NUMFRAMES=1				Group=TakeHit
#exec MESH SEQUENCE MESH=Gridbug SEQ=hitrg    STARTFRAME=368   NUMFRAMES=1				Group=TakeHit

#exec MESHMAP NEW   MESHMAP=Gridbug MESH=Gridbug
#exec MESHMAP SCALE MESHMAP=Gridbug X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=gridbug_01 FILE=Textures\gridbug_01.PCX GROUP=Skins FLAGS=2 // 1 - Default
#exec MESHMAP SETTEXTURE MESHMAP=gridbug NUM=0 TEXTURE=gridbug_01


// Attack damage.
var() byte BiteDamage;		// Basic damage done by bite.
var() byte LungeDamage;		// Basic damage done by bite.
var(Sounds) sound bite;
var(Sounds) sound stab;
var(Sounds) sound lunge;
var(Sounds) sound chew;
var(Sounds) sound tear;

var(Sounds) sound Active1;
var(Sounds) sound Active2;
var(Sounds) sound Jump;

var() float TimeChange;
var bool bStomped;
var bool bfrozen;
function JumpOffPawn()

{
	Super.JumpOffPawn();
	PlayAnim('WalkFw', 1.0, 0.2);
	//PlayAnim('DodgeFw', 1.0, 0.2);
}

function SetMovementPhysics()
{
	SetPhysics(PHYS_Spider);
}

function eAttitude AttitudeToCreature(Pawn Other)
{
	if ( Other.IsA('Gridbug') )
		return ATTITUDE_Friendly;
	else if ( Other.IsA('Sark') )
	{
		if ( Other.IsA('Gridbug') )
			return ATTITUDE_Ignore;
		else
			return ATTITUDE_Friendly;
	}
	//else if ( Other.IsA('WarLord') || Other.IsA('Queen') )
		//return ATTITUDE_Friendly;
	else if ( Other.IsA('UTronTournamentPlayer') )
		return ATTITUDE_Hate;


}

function PlayWaiting()
{
	local float decision;
	local float animspeed;
	animspeed = 0.4 + 0.6 * FRand();
	decision = FRand();
	if ( !bool(NextAnim) || (decision < 0.4) ) //pick first waiting animation
	{
		if ( !bQuiet )
			PlaySound(Active1, SLOT_Talk, 0.7,,800);
		NextAnim = 'Attack1';
	}
	else if (decision < 0.55)
		NextAnim = 'pick';
	else if (decision < 0.7)
	{
		if ( !bQuiet )
			PlaySound(Active2, SLOT_Talk, 0.7,,800);
		NextAnim = 'Idle1';
	}
	else if (decision < 0.7)
		NextAnim = 'Idle2';
	else
		NextAnim = 'pick';

	LoopAnim(NextAnim, animspeed);
}

function PlayPatrolStop()
{
	PlayWaiting();
}

function PlayWaitingAmbush()
{
	PlayWaiting();
}

function PlayChallenge()
{
	if ( FRand() < 0.3 )
		PlayWaiting();
	else
		PlayAnim('Taunt1');
}

function TweenToFighter(float tweentime)
{
	TweenAnim('Taunt1', tweentime);
}

function TweenToRunning(float tweentime)
{
	if (AnimSequence != 'WalkFw' || !bAnimLoop)
		TweenAnim('WalkFw', tweentime);
}

function TweenToWalking(float tweentime)
{
	TweenAnim('WalkFw', tweentime);
}

function TweenToWaiting(float tweentime)
{
	TweenAnim('pick', tweentime);
}

function TweenToPatrolStop(float tweentime)
{
	TweenAnim('pick', tweentime);
}

function PlayRunning()
{
	PlaySound(sound'scuttle1pp', SLOT_Interact);
	LoopAnim('WalkFw', -4.0/GroundSpeed,,0.4);
}

function PlayWalking()
{
	PlaySound(sound'scuttle1pp', SLOT_Interact);
	LoopAnim('WalkFw', -4.0/GroundSpeed,,0.4);
}

function PlayThreatening()
{
	PlayWaiting();
}

function PlayTurning()
{
	TweenAnim('WalkFw', 0.3);
}

function PlayDying(name DamageType, vector HitLocation){}
function PlayTakeHit(float tweentime, vector HitLoc, int damage){}

//-----------------------------------------------

/*function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
{
    if  (DamageType == ('stomped'))
        {
            //InstigatedBy.PlaySound(sound'Stomp');
            //Pawn(Owner).ClientMessage("Gridbug deactivated!",'CriticalEvent');
            InstigatedBy.ClientMessage("Gridbug deactivated!",'CriticalEvent');
            gotostate('Deactivated');
        }
}

state Deactivated
{

		//gotostate('Sleepingbug');

     function sleeping()
     {
		local gridbug g;

        LoopAnim('Deactivate');
		//AnimRate = 0.0;
		//SimAnim.Y = 0;
		//SetCollision(false,false,false);
		//bFrozen = true;

		SetTimer(1.5, true);
		g.Velocity = vect(0,0,0);
		g.SetPhysics(PHYS_None);
     }

Begin:
     Disable('AnimEnd');
     Disable('Tick');
   //if (debug)  Log("**Gridbug*************************************DEACTIVATED***********");
   loopanim('Deactivate',1,0.2);
   sleep(10.0);
   //GotoState('Weaponized');
   //-------------------
     Finishanim();
     Enable('Tick');
     Enable('AnimEnd');

}
*/

//----------------------------------------------
function PlayVictoryDance()
{
    PlayAnim('Taunt1');
}

function PlayMeleeAttack()
{
	local float dist, decision;

	decision = FRand();
	dist = VSize(Target.Location - Location);
	if (dist > CollisionRadius + Target.CollisionRadius + 45)
		decision = 0.0;

	if (Physics == PHYS_Falling)
		decision = 1.0;
	if (Target == None)
		decision = 1.0;

	if (decision < 0.15)
	{
		PlaySound(Lunge, SLOT_Interact);
		Enable('Bump');
		PlayAnim('Attack2');
		Velocity = 450 * Normal(Target.Location + Target.CollisionHeight * vect(0,0,0.75) - Location);
		if (dist > CollisionRadius + Target.CollisionRadius + 35)
			Velocity.Z += 0.7 * dist;
		SetPhysics(PHYS_Falling);
	}
  	else
  	{
  		PlaySound(Stab, SLOT_Interact);
  		PlayAnim('Attack4');
		MeleeRange = 50;
		MeleeDamageTarget(BiteDamage, vect(0,0,0));
		MeleeRange = Default.MeleeRange;
	}
}

state MeleeAttack
{
ignores SeePlayer, HearNoise;

	singular function Bump(actor Other)
	{
		Disable('Bump');
		if ( (Other == Target) && (AnimSequence == 'Attack1') )
			if (MeleeDamageTarget(LungeDamage, vect(0,0,0)))
			{
				if (FRand() < 0.5)
					PlaySound(Tear, SLOT_Interact);
				else
					PlaySound(Bite, SLOT_Interact);
			}
	}
}

auto state StartUp
{
	function SetMovementPhysics()
	{
		//SetPhysics(PHYS_None); // don't fall at start
		SetPhysics(PHYS_Spider);
	}
}

defaultproperties
{
      BiteDamage=50
      LungeDamage=75
      Bite=None
      Stab=Sound'UTronMedia.SFX.SFXClickclick'
      lunge=None
      Chew=None
      Tear=None
      Active1=Sound'UTronMedia.SFX.SFXDoorOP'
      Active2=Sound'UTronMedia.SFX.SFXDoorOP'
      Jump=Sound'UTronMedia.SFX.SFXGeneric04'
      TimeChange=0.000000
      bStomped=False
      bFrozen=False
      Aggressiveness=10.000000
      bCanStrafe=True
      MeleeRange=80.000000
      GroundSpeed=260.000000
      WaterSpeed=100.000000
      JumpZ=340.000000
      Visibility=100
      SightRadius=3000.000000
      PeripheralVision=-0.400000
      Die=Sound'UTronMedia.Gridbug.GBActivate'
      CombatStyle=1.000000
      DrawType=DT_Mesh
      Mesh=LodMesh'UTron.Gridbug'
      DrawScale=0.400000
      SoundVolume=128
      CollisionRadius=28.000000
      CollisionHeight=20.000000
      Mass=40.000000
      RotationRate=(Pitch=3072,Yaw=65000,Roll=0)
}
