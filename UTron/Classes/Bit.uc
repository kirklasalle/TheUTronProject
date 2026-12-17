//=============================================================================
// The Bit.
//
// A single data bit with 2 states ON/OFF (Yes/NO)- you get the picture ;)
// acoompanies most programs. Still need to add script for game play
//
// Need to have bit set goal actor and use appropriate team skin.
// Bit will slowly give health to friendlies and slowly take health from enemy.
//
//
//=============================================================================
class bit extends UTronScriptedPawn;

#exec MESH IMPORT MESH=bit ANIVFILE=MODELS\bit_a.3d DATAFILE=MODELS\bit_d.3d X=0 Y=0 Z=0
#exec mesh ORIGIN MESH=bit X=0 Y=0 Z=0

#exec mesh SEQUENCE MESH=bit SEQ=All    STARTFRAME=0 NUMFRAMES=42
#exec mesh SEQUENCE MESH=bit SEQ=No    	STARTFRAME=0 NUMFRAMES=20
#exec MESH SEQUENCE MESH=bit SEQ=Yes	STARTFRAME=21 NUMFRAMES=19

#exec TEXTURE IMPORT NAME=BIT_01 FILE=Textures\BIT_01.pcx GROUP=Skins FLAGS=2 // 1 - Default
#exec MESHMAP SETTEXTURE MESHMAP=bit NUM=0 TEXTURE=BIT_01

#exec MESHMAP NEW   MESHMAP=bit MESH=bit
#exec MESHMAP SCALE MESHMAP=bit X=0.1 Y=0.1 Z=0.2



#exec OBJ LOAD FILE=..\Sounds\UTronVoice.uax PACKAGE=UTronVoice

var() 	name GoalTag;  //scripting and other mapping uses~
var()	Actor GoalActor;
var() 	float CircleRadius;
var() 	bool bCircle;

var 	float Angle;
var	    vector CircleCenter;
var texture BitSkins[4];

function PreBeginPlay()
{
	Super.PreBeginPlay();

	CircleCenter = Location;

	if ( GoalTag != '' )
	{
		AirSpeed = 5 * AirSpeed;
		foreach AllActors(class 'Actor', GoalActor, GoalTag)

		if (GoalActor != None && GoalActor.IsA('UTronTournamentPlayer') && Pawn(GoalActor).PlayerReplicationInfo != None && Pawn(GoalActor).PlayerReplicationInfo.Team < 4)
		{
		Skin=BitSkins[Pawn(GoalActor).PlayerReplicationInfo.Team];
		Texture=BitSkins[Pawn(GoalActor).PlayerReplicationInfo.Team];
        }
			//Break;
	}


}

function PreSetMovement()
{
	bCanSwim = false;
	bCanFly = true;
	if (Intelligence > BRAINS_Reptile)
		bCanOpenDoors = true;
	if (Intelligence == BRAINS_Human)
		bCanDoSpecial = true;
}

function PlayCall()
{
	if ( FRand() < 0.7 )
		{
        //PlaySound(Sound'UTronVoice.Bit.BITyes',,3 + FRand(),,, 1 + 0.7 * FRand());
		PlaySound(Sound'UTronVoice.Bit.BITyes');
		TweenAnim('Yes', 1.0);
		}
    else if ( FRand() < 0.1 )
            {
             PlaySound(Sound'UTronVoice.Bit.BITno');
             TweenAnim('No', 0.1);
            }
            else if ((health < 10 ) && ( FRand() < 0.7 ))
		    //PlaySound(Sound'UTronVoice.Bit.BITno',,3 + FRand(),,, 0.8 + 0.4 * FRand());
		    PlaySound(Sound'UTronVoice.Bit.BITno');
            TweenAnim('No', 0.1);
            PlaySound(Sound'UTronVoice.Bit.BITno');
            TweenAnim('No', 0.1);
            PlaySound(Sound'UTronVoice.Bit.BITno');
            TweenAnim('No', 0.1);

}

function PlayHit(float Damage, vector HitLocation, name damageType, vector Momentum)
{
	if ( FRand() < 0.15 )
		TweenAnim('No', 0.1);
		PlaySound(Sound'UTronVoice.Bit.BITno');
		TweenAnim('No', 0.1);
		PlaySound(Sound'UTronVoice.Bit.BITno');
		TweenAnim('No', 0.1);
		PlaySound(Sound'UTronVoice.Bit.BITno');

        AirSpeed = 1.5 * Default.AirSpeed;
        bCircle = false;
	    SetPhysics(PHYS_Falling);
	    GotoState('TakeHit');
}

state TakeHit
{
	ignores seeplayer, enemynotvisible;

Begin:
	FinishAnim();
	Sleep(0.3);
	PlaySound(Sound'UTronVoice.Bit.BITno');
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
		TweenAnim('Yes',0.5);
		//PlaySound(Sound'UTronVoice.Bit.BITyes'); //I has to shut the damn thing up a lil 8)

		/*if ( FRand() < 0.2 )
		TweenAnim('No',2.0);
		PlaySound(Sound'UTronVoice.Bit.BITno');*/

	MoveTo(Destination);
	Goto('Wander');
}

function PlayDeathHit(float Damage, vector HitLocation, name damageType, vector Momentum)
{
	if ( FRand() < 0.5 )
	PlaySound(Sound'UTronVoice.Bit.BITno');
	TweenAnim('No', 0.2);
	PlaySound(Sound'UTronVoice.Bit.BITno');
	TweenAnim('No', 0.2);
	PlaySound(Sound'UTronVoice.Bit.BITno');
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
	PlaySound(Sound'UTronVoice.Bit.BITno');
	TweenAnim('No', 0.05);
}


//---------------------------------------------------------------
auto state startup
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		if ( GoalActor != None )
			GotoState('MoveToGoal');
	}

Begin:
	if ( GoalActor == None )
		GotoState('Meander');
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
	TweenAnim('Yes', 0.5);
	//PlaySound(Sound'UTronVoice.Bit.BITyes');
	MoveTo(GoalActor.Location);
	If ( VSize(Location - GoalActor.Location) < 100 )
		Destroy();
	else
		Goto('Wander');
}
//---------------------------------------------------------------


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
	if ( FRand() < 0.2 )
	{
		TweenAnim('Yes',0.5);
		//PlaySound(Sound'UTronVoice.Bit.BITyes');
		PlayCall();
	Angle += 1.0484; //2*3.1415/6;
	Destination.X = CircleCenter.X - CircleRadius * Sin(Angle);
	Destination.Y = CircleCenter.Y + CircleRadius * Cos(Angle);
	Destination.Z = CircleCenter.Z + 30 * FRand() - 15;
	MoveTo(Destination);
	}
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
//==========================//=======================testing
	function Landed(vector HitNormal)
	{
		local rotator newRot;

		newRot = Rotation;
		newRot.Pitch = 0;
		newRot.Roll = 0;
		If ( FRand() < 10.5 )
			TweenAnim('No', 0.2);
			PlaySound(Sound'UTronVoice.Bit.BITno');
		//else

		If ( FRand() < 5.3 )

		TweenAnim('No', 0.2);
		PlaySound(Sound'UTronVoice.Bit.BITno');
		SetRotation(newRot);
		SetPhysics(PHYS_None);
		SetTimer(2.0, True);

	}
//==========================//=======================testing
	function Timer()
	{
		if ( !PlayerCanSeeMe() )
			Destroy();
	}

Begin:
	SetPhysics(PHYS_Falling);
	Style=STY_Translucent;
	Sleep(3);
	ScaleGlow=10.5;
	Timer();
	Destroy();
}

simulated function Timer()
{
     local vector SeekingDir, instigvel, InitialDir;
     local float MagnitudeVel;
     local Pawn i, ci;
     local Actor Seeking;
     //vector , NewVel; var Actor Seeking;

     If ( (Seeking == None) || (Seeking == Instigator) )
     {
          foreach visiblecollidingactors(class'Pawn', I, 1000,, true)
          {
               If (i != Instigator && I.Health >0)
               {
                   if(GoalActor==none || vsize(i.location-location)< vsize(GoalActor.location-location))
                      	   GoalActor=i;
		    log("found a target"$i);
                      Seeking = I;
               }
          }
	   Seeking=GoalActor;
     }
     Else if ( (Seeking != None) && (Seeking != Instigator) )
     {
          SeekingDir = Normal(Seeking.Location - Location);
          if ( (SeekingDir Dot InitialDir) > 0 )
          {
               MagnitudeVel = VSize(Velocity);
               SeekingDir = Normal(SeekingDir * 0.5 * MagnitudeVel + Velocity);
               Velocity =  MagnitudeVel * SeekingDir;
               Acceleration = 75 * SeekingDir;
               SetRotation(rotator(Velocity));
	  }
     }
}

defaultproperties
{
      GoalTag="None"
      GoalActor=None
      CircleRadius=64.000000
      bCircle=True
      Angle=0.000000
      CircleCenter=(X=0.000000,Y=0.000000,Z=0.000000)
      BitSkins(0)=Texture'Botpack.Skins.RedSkin2'
      BitSkins(1)=Texture'Botpack.Skins.BlueSkin2'
      BitSkins(2)=Texture'Botpack.Jgreen'
      BitSkins(3)=Texture'Botpack.GoldSkin2'
      AirSpeed=400.000000
      AccelRate=800.000000
      SightRadius=2000.000000
      Health=300
      Land=None
      DrawType=DT_Mesh
      Texture=Texture'Botpack.Skins.JDomN0'
      Skin=Texture'Botpack.Skins.JDomN0'
      Mesh=LodMesh'UTron.Bit'
      DrawScale=0.200000
      AmbientGlow=200
      bUnlit=True
      bMeshEnviroMap=True
      MultiSkins(1)=Texture'Botpack.Skins.BlueSkin2'
      MultiSkins(2)=Texture'Botpack.Jgreen'
      MultiSkins(3)=Texture'Botpack.GoldSkin2'
      CollisionHeight=6.000000
      RotationRate=(Pitch=12000,Yaw=20000,Roll=12000)
}
