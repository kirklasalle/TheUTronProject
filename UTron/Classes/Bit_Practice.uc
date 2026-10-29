// ====================================================================
//  Class:  UTron.Bit_Practice
//  Parent: UTron.UTronScriptedPawn
//  
//  For training player to use the Targeting feature
//  of the DeadlyDisc.
// ====================================================================

class Bit_Practice extends UTronScriptedPawn;

#exec MESH IMPORT MESH=bit ANIVFILE=MODELS\bit_a.3d DATAFILE=MODELS\bit_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=bit X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=bit SEQ=All    STARTFRAME=0 NUMFRAMES=42
#exec MESH SEQUENCE MESH=bit SEQ=No    	STARTFRAME=0 NUMFRAMES=20
#exec MESH SEQUENCE MESH=bit SEQ=Yes	STARTFRAME=21 NUMFRAMES=19

#exec TEXTURE IMPORT NAME=BIT_01 FILE=Textures\BIT_01.pcx GROUP=Skins FLAGS=2 // 1 - Default
#exec MESHMAP SETTEXTURE MESHMAP=bit NUM=0 TEXTURE=BIT_01

#exec MESHMAP NEW   MESHMAP=bit MESH=bit
#exec MESHMAP SCALE MESHMAP=bit X=0.1 Y=0.1 Z=0.2



#exec OBJ LOAD FILE=..\Sounds\UTronVoice.uax PACKAGE=UTronVoice.Bit

var() name GoalTag;
var	actor GoalActor;
var() float CircleRadius;
var float Angle;
var	vector CircleCenter;
var() bool bCircle;

var Texture BitSkin[4];

function PreBeginPlay()
{
	Super.PreBeginPlay();
	CircleCenter = Location;
	//if ( GoalTag != '' )
	if ( GoalTag != 'UTronTournamentPlayer' )
	{
		AirSpeed = 5 * AirSpeed;
		ForEach AllActors(class 'Actor', GoalActor, GoalTag)
		
			Break;
			Skin=BitSkin[Pawn(GoalActor).PlayerReplicationInfo.Team];//testing
	}
	
	
}

//=============================================
function WhatToDoNext(name LikelyState, name LikelyLabel)
{
	local Pawn aPawn;

	aPawn = Level.PawnList;
	while ( aPawn != None )
	{
		//if ( (aPawn.IsA('PlayerPawn') || aPawn.IsA('ScriptedPawn'))
		if ( (aPawn.IsA('UTronTournamentPlayer') || aPawn.IsA('UTronScriptedPawn'))
			&& (VSize(Location - aPawn.Location) < 500)
			&& CanSee(aPawn) )
		{
			if ( SetEnemy(aPawn) )
			{
				GotoState('MoveToGoal');
				return;
			}
		}
		aPawn = aPawn.nextPawn;
	}
	
	Super.WhatToDoNext(LikelyState, LikelyLabel);
}
/*
function WhatToDoNext()
{
	if ( bCircle )
		GotoState('Circle');
	else if ( GoalActor != None )
		GotoState('MoveToGoal');
	else
		GotoState('Meander');
}
*/
//============================================

function PlayCall()
{
	if ( FRand() < 0.4 ) 
		PlaySound(sound'BITYes',,3 + FRand(),,, 1 + 0.7 * FRand());
		TweenAnim('Yes', 0.1);
		
	//else
	if ( FRand() < 0.2 )
		PlaySound(sound'BITNo',,3 + FRand(),,, 0.8 + 0.4 * FRand());
		TweenAnim('No', 0.1);
		
}

function PlayHit(float Damage, vector HitLocation, name damageType, vector Momentum)
{
	if ( FRand() < 0.5 )
		TweenAnim('No', 0.1);
		PlaySound(sound'BITNo',,,,, 1.2);
		
	AirSpeed = 1.5 * Default.AirSpeed;	
	bCircle = false;
	SetPhysics(PHYS_Falling);
	GotoState('TakeHit');
}

function PlayDeathHit(float Damage, vector HitLocation, name damageType, vector Momentum)
{
	if ( FRand() < 0.5 )
	PlaySound(sound'BITNo');
	TweenAnim('No', 0.2);
	
}


function Died(pawn Killer, name damageType, vector HitLocation)
{
	local Actor A;

	if( Event != '' )
		foreach AllActors( class 'Actor', A, Event )
		
			A.Trigger( Self, Killer );
	
	if ( Region.Zone.bDestructive && (Region.Zone.ExitActor != None) )
	{
		Spawn(Region.Zone.ExitActor);
		Destroy();
		return;
	}
	GotoState('Dying');
}



auto state startup
{
	
	
	
	function Trigger( actor Other, pawn EventInstigator )
	{
		if ( GoalActor != None )
			GotoState('MoveToGoal');
	}
	       
  

Begin:
	if ( GoalActor == None )
		WhatToDoNext('','');
		  else
		    GotoState('Meander');
}

state TakeHit
{
	ignores seeplayer, enemynotvisible;

Begin:
	FinishAnim();
	Sleep(0.3);
	PlaySound(sound'BITNo');
	TweenAnim('No', 0.1);
	//WhatToDoNext();
	GotoState('Meander');
}

state meander
{
	ignores seeplayer, enemynotvisible;

	singular function ZoneChange( ZoneInfo NewZone )
	{
		if (NewZone.bWaterZone || NewZone.bPainZone)
		{
			SetLocation(OldLocation);
			Velocity = vect(0,0,0);
			Acceleration = vect(0,0,0);
			MoveTimer = -1.0;
		}
	}
	 		
begin:
	SetPhysics(PHYS_Flying);
wander:
	if ( FRand() < 0.2 )
		PlayCall();
	Destination = CircleCenter + FRand() * CircleRadius * VRand();
	if ( Abs(Destination.Z - CircleCenter.Z) > 200 )
		Destination.Z = CircleCenter.Z; 
	if ( (Destination.Z >= Location.Z) || (FRand() < 3.0) )
		LoopAnim('Yes');
		PlaySound(sound'BITYes');
		
		if ( FRand() < 0.7 )
		LoopAnim('No');
		//PlaySound(sound'BITNo');
	
	MoveTo(Destination);
	Goto('Wander');
	
}


state movetogoal
{
	ignores seeplayer, enemynotvisible;
	
	function HitWall(vector HitNormal, actor Wall)
	{
		GoalActor = None;
		GotoState('Meander');
	}
 		
begin:
	SetPhysics(PHYS_Flying);
wander:
	if ( FRand() < 0.5 )
		PlayCall();
	LoopAnim('Yes', 2.0);
	PlaySound(sound'BITYes');
	MoveTo(GoalActor.Location);
	If ( VSize(Location - GoalActor.Location) < 100 )
		Destroy();
	else
		Goto('Wander');
}

state circle
{
	ignores seeplayer, enemynotvisible;

	singular function ZoneChange( ZoneInfo NewZone )
	{
		if (NewZone.bWaterZone || NewZone.bPainZone)
		{
			SetLocation(OldLocation);
			Velocity = vect(0,0,0);
			Acceleration = vect(0,0,0);
			MoveTimer = -1.0;
		}
	}
	 		
begin:
	SetPhysics(PHYS_Flying);
wander:
	//I think this is causing the access nones... fixme
	
	if ( FRand() < 0.2 )
	{
		LoopAnim('Yes');
		PlaySound(sound'BITYes');
		PlayCall();
	}
	else
		PlayAnim('Yes');
		PlaySound(sound'BITYes');
	Angle += 1.0484; //2*3.1415/6;	
	Destination.X = CircleCenter.X - CircleRadius * Sin(Angle);
	Destination.Y = CircleCenter.Y + CircleRadius * Cos(Angle);
	Destination.Z = CircleCenter.Z + 30 * FRand() - 15;
	MoveTo(Destination);
	Goto('Wander');
}

State Dying
{
	ignores seeplayer, enemynotvisible;

	function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation, 
							Vector momentum, name damageType)
	{
		destroy();
	}
//==========================
	function Landed(vector HitNormal)
	{
		local rotator newRot;

		newRot = Rotation;
		newRot.Pitch = 0;
		newRot.Roll = 0;
		If ( FRand() < 0.5 )
			TweenAnim('No', 0.2);
			PlaySound(sound'BITNo');//=======================testing
		//else//=======================testing
		
		If ( FRand() < 0.3 )
		
		TweenAnim('No', 0.2);
		PlaySound(sound'BITNo');	
		SetRotation(newRot);
		SetPhysics(PHYS_None);
		SetTimer(2.0, True);
		
	}	
//==========================
	function Timer()
	{
		if ( !PlayerCanSeeMe() )
			Destroy();
	}
			
Begin:
	SetPhysics(PHYS_Falling);
	Style=STY_Translucent;
	Sleep(5);
	ScaleGlow=10.5;
	Timer();
	Destroy();
}			

defaultproperties
{
      GoalTag="None"
      GoalActor=None
      CircleRadius=250.000000
      Angle=0.000000
      CircleCenter=(X=0.000000,Y=0.000000,Z=0.000000)
      bCircle=False
      BitSkin(0)=Texture'Botpack.Skins.RedSkin2'
      BitSkin(1)=Texture'Botpack.Skins.BlueSkin2'
      BitSkin(2)=None
      BitSkin(3)=Texture'Botpack.GoldSkin2'
      AirSpeed=400.000000
      AccelRate=800.000000
      SightRadius=2000.000000
      Health=900
      Land=None
      DrawType=DT_Mesh
      Texture=Texture'Botpack.Skins.JDomN0'
      Skin=Texture'Botpack.Skins.JDomN0'
      Mesh=LodMesh'UTron.Bit'
      DrawScale=0.400000
      bUnlit=True
      bMeshEnviroMap=True
      CollisionHeight=6.000000
      RotationRate=(Pitch=12000,Yaw=20000,Roll=12000)
}
