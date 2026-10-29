// ====================================================================
//  Class:  UTron.Energy
//  Parent: Botpack.ShockProj
//
//  Original coded by KennyLives and adapted for UTron
//
//  This is a UTron Project uscript class created and
//  developed by in whole or part by KennyLives, ZedSquared
//  and LedZepperus (LedZep) Some code has been added to
//  or donated by community coders and integrated by the
//  UTron team coders
//========================================================
class Energy extends Projectile;//ShockProj;

#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax PACKAGE=UTronMedia1

var Actor Seeking;
var vector InitialDir, instigvel, NewVel;
Var Int Hits;
var bool bAway;
var bool bDelayTime;

//===============================================
//vector code originally pinched from Beyond Unreal forum's when searching for
//crosshair info... adapted for our energy protextors for the EnergyORB
//thanks guys
var() vector    PlayerViewOffset;   // Offset from view center.
var   float     Angle;
var   float     Angle2;
var   float     BackingTime;
var   bool      bWasHit;
var   vector    EPShield;
var   vector    EPShield2;
var EnergyProtect EP;
var EnergyProtect EP2;

var Projectile Energy;
var sound AmbientFly;
var int NumWallHits;

var() Sound ExploSound;

replication
{
	unreliable if( Role==ROLE_Authority )
		EnergyProtector, KillEP;
}

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	if ( Level.bDropDetail )
		LightType = LT_None;
}

simulated function Explode(vector HitLocation,vector HitNormal)
{
	local Pawn P;
    	P = Pawn(Owner);

	PlaySound(ImpactSound, SLOT_Misc, 0.5,,, 0.5+FRand());
	HurtRadius(Damage, 70, MyDamageType, MomentumTransfer, Location );
	if ((Damage > 60) || (pawn(owner).PlayerReplicationInfo.Team ==1) )

		Spawn(class'ut_RingExplosion3',,, HitLocation+HitNormal*8,rotator(HitNormal));
	else
	if ((Damage > 60) ||(pawn(owner).PlayerReplicationInfo.Team ==0) )
		//Spawn(class'ut_RingExplosion',,, HitLocation+HitNormal*8,rotator(Velocity));
		Spawn(class'ut_SuperRing2',,, HitLocation+HitNormal*8,rotator(Velocity));

	Destroy();
}

simulated final function vector CalcDrawOffset()
{
    local vector DrawOffset, WeaponBob;
    local Pawn PawnOwner;

    PawnOwner = Pawn(Owner);
    DrawOffset = vect(9,0,0);

    if ( (Level.NetMode == NM_DedicatedServer)
        || ((Level.NetMode == NM_ListenServer) && (Owner.RemoteRole == ROLE_AutonomousProxy)) )
        DrawOffset += (PawnOwner.BaseEyeHeight * vect(0,0,1));
    else
    {
        DrawOffset += (PawnOwner.EyeHeight * vect(0,0,1));
    }
    return DrawOffset;
}

simulated function Tick(float DeltaTime)
{
	super.tick(deltatime);
	EnergyProtector(DeltaTime, Hits);
	PlaySound(AmbientSound, SLOT_Ambient, 32.0, , 1000);
	if(bWasHit && BackingTime>0)
		BackupProcess(DeltaTime);
}

simulated function BackupProcess(float DT)
{
	BackingTime-=DT;
	if(BackingTime<=0)
	{
		BackingTime=0;
		GoToState('BackPause');
	}
}

simulated function KillEP(int epNum)
{
	if(epNum==1 && EP!=None)
		EP.Destroy();
	else if(epNum==2 && EP2!=None)
		EP2.Destroy();
}

simulated function EnergyProtector(float DeltaTime, int myHits)
{
        if(EP == None && myHits == 0)
        	EP = Spawn(Class'EnergyProtect');
        if(EP2 == None && myHits <= 1)
        	EP2 = Spawn(Class'EnergyProtect');


        Angle += DeltaTime * 12;
        EPShield.x = Location.x + cos(angle) * (CollisionRadius+8);
        EPShield.y = Location.y + sin(angle) * (CollisionRadius+8);
        EPShield.Z = Location.z - cos(Angle) * (CollisionHeight+8);
	EP.Setlocation(EPShield);

	Angle2 += DeltaTime * 12;
        EPShield2.x = Location.x - cos(angle2)  * (CollisionRadius+8);
        EPShield2.y = Location.y - sin(angle2)  * (CollisionRadius+8);
        EPShield2.Z = Location.z + cos(Angle2)  * (CollisionRadius+8);
	EP2.Setlocation(EPShield2);
}

simulated function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation, vector momentum, name damageType )
{
	Hits++;

     	if(Hits == 1)
     		KillEP(1);

     	if(Hits == 2)
     		KillEP(2);

	If (Hits==3 && Energy !=None)
     	{
	KillEP(1);
	KillEP(2);
	//Energy.Destroy();
     	SuperExplosion();
     	return;
     	}

     SetTimer(1.0, False);
     Velocity *= -1;
     BackingTime=300 /vsize (velocity);
     bWasHit=True;
}

simulated state BackPause
{
	Begin:
	bWasHit=False;
	NewVel = velocity*=-1;
	Velocity=vect(0,0,0);
	Sleep(0.75);
	velocity=NewVel;
	SetTimer(1.0, True);
	GoToState('Flying');
}



auto state Flying
{
	simulated function ProcessTouch (Actor Other, vector HitLocation)
     	{
        local Weapon W;
	local Pawn PawnOwner;
	W = PawnOwner.Weapon;

	//If ( (Other!=Instigator) && (!Other.IsA('Projectile') || (Other.CollisionRadius > 0)) )
	//	Explode(HitLocation,Normal(HitLocation-Other.Location));

	if ( PawnOwner.Weapon != None )
		If ( (Other!=Instigator) && (!Other.IsA('Projectile') || (Other.CollisionRadius > 0))
			/* || (w.isa('deadlydisc')) && (w.IsInState('blocking'))*/ )
	hits++;

	if ( (Hits == 1))// || (w.isa('deadlydisc')) && (Other.IsInState('blocking'))	)
     	KillEP(1);

	if ( (Hits == 2))// || (w.isa('deadlydisc')) && (Other.IsInState('blocking'))	)
     	KillEP(2);

	If ((Hits==3) || (Energy == None) )

	KillEP(1);
	KillEP(1);
	SuperExplosion();
}

simulated function BeginState()
    {
          local vector Dir;
	  PlaySound(AmbientSound, SLOT_Misc, 2.0);//maybe put this in tick or elsewhere
          Dir = vector(Rotation);
          SetTimer(0.1, true);
          // add on instigators velocity to stop overrunning orb immediatly
          instigvel=instigator.velocity;
          Velocity = (speed * Dir) + instigvel;
	  //Velocity = vector(Rotation) * speed;
          Acceleration = Dir * 75;
     	}

	simulated function Landed( vector HitNormal )
     	{
          SuperExplosion();
	}
}

simulated function HitWall (vector HitNormal, actor Wall)
{
	local vector Vel2D, Norm2D;
	local SmallSpark s;

	PlaySound(ImpactSound, SLOT_Misc, 2.0);
	if ( (Mover(Wall) != None) && Mover(Wall).bDamageTriggered )
	{
		if ( Role == ROLE_Authority )
		Wall.TakeDamage( Damage, instigator, Location, MomentumTransfer * Normal(Velocity), MyDamageType);
		Destroy();
		return;
	}
	Hits++;

	s = Spawn(Class'SmallSpark',,,Location+HitNormal*5,rotator(HitNormal));
	s.RemoteRole = ROLE_None;

	if(Hits == 1)
     		KillEP(1);

     	if(Hits == 2)
     		KillEP(2);

	If (Hits==3)
     	{
		SuperExplosion();
     	return;
     	}

		SetTimer(1.0, False);
     		Velocity*=-1;
     		BackingTime=300/vsize(velocity);
     		bWasHit=True;
	}

simulated function SuperExplosion()
{
     //HurtRadius(Damage*3, 250, MyDamageType, MomentumTransfer*2, Location );
     HurtRadius(165, 250, 'jolted', 110, Location );
     Spawn(Class'ut_ComboRing',,'',Location, Instigator.ViewRotation);
     PlaySound(Sound'UTronMedia1.SFXderez6',,20.0,,2000,0.6);
     Destroy();
     KillEP(1);
     KillEP(2);
     if (Energy !=None)
     {
     self.Destroy();
     }
}


simulated function Timer()
{
     local vector SeekingDir;
     local float MagnitudeVel;
     Local Pawn i, ci;
     // turn off initial kick of velocity once away from instigator
     if(!bAway && (vsize(location-instigator.location) > 400))
        {
           bAway=true;
           velocity = velocity - instigvel;
        }

     if ( InitialDir == vect(0,0,0) ) InitialDir = Normal(Velocity);
     If ( (Seeking == None) || (Seeking == Instigator) )
     {
          foreach visiblecollidingactors(class'Pawn', I, 1000,, true)
          {
               If (i != Instigator && I.Health >0)
               {
                   if(ci==none || vsize(i.location-location)< vsize(ci.location-location))
                      	   ci=i;
		    log("found a target"$i);
                      Seeking = I;
               }
          }
	   Seeking=ci;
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
      Seeking=None
      InitialDir=(X=0.000000,Y=0.000000,Z=0.000000)
      instigvel=(X=0.000000,Y=0.000000,Z=0.000000)
      newVel=(X=0.000000,Y=0.000000,Z=0.000000)
      Hits=0
      bAway=False
      bDelayTime=False
      PlayerViewOffset=(X=0.000000,Y=0.000000,Z=0.000000)
      Angle=0.000000
      Angle2=0.000000
      BackingTime=0.000000
      bWasHit=False
      EPShield=(X=0.000000,Y=0.000000,Z=0.000000)
      EPShield2=(X=0.000000,Y=0.000000,Z=0.000000)
      EP=None
      EP2=None
      Energy=None
      AmbientFly=None
      NumWallHits=0
      ExploSound=Sound'UnrealShare.General.SpecialExpl'
      speed=200.000000
      Damage=100.000000
      MomentumTransfer=90000
      MyDamageType="jolted"
      ImpactSound=Sound'UnrealShare.General.Expla02'
      bAlwaysRelevant=True
      bNetTemporary=False
      RemoteRole=ROLE_SimulatedProxy
      AmbientSound=Sound'UTronMedia1.SFX.SFXGeneric26'
      DrawType=DT_Sprite
      Style=STY_Translucent
      Texture=Texture'Botpack.ASMDAlt.ASMDAlt_a00'
      DrawScale=0.200000
      bUnlit=True
      CollisionRadius=12.000000
      CollisionHeight=12.000000
      bProjTarget=True
      LightType=LT_Steady
      LightBrightness=255
      LightHue=165
      LightSaturation=72
      LightRadius=6
      bBounce=True
      bFixedRotationDir=True
      RotationRate=(Pitch=45345,Yaw=33453,Roll=63466)
      DesiredRotation=(Pitch=23442,Yaw=34234,Roll=34234)
}
