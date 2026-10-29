//=============================================================================
// Guard.
//=============================================================================
class Guard expands UTronTournamentMale;

#exec MESH IMPORT MESH=Guard ANIVFILE=MODELS\Guard_a.3d DATAFILE=MODELS\Guard_d.3d X=0 Y=0 Z=0
#exec MESH LODPARAMS MESH=Guard STRENGTH=0.1
#exec MESH ORIGIN MESH=Guard X=0 Y=0 Z=10 YAW=64

#exec MESH SEQUENCE MESH=Guard SEQ=All                      STARTFRAME=0 NUMFRAMES=587
#exec MESH SEQUENCE MESH=Guard SEQ=AimDnSm                  STARTFRAME=0 NUMFRAMES=1 Group=Waiting
#exec MESH SEQUENCE MESH=Guard SEQ=AimDnLg                  STARTFRAME=1 NUMFRAMES=1 Group=Waiting
#exec MESH SEQUENCE MESH=Guard SEQ=AimUpSm                  STARTFRAME=2 NUMFRAMES=1 Group=Waiting
#exec MESH SEQUENCE MESH=Guard SEQ=RunSm                    STARTFRAME=3 NUMFRAMES=10  Rate=15 
#exec MESH SEQUENCE MESH=Guard SEQ=RunSmFr                  STARTFRAME=13 NUMFRAMES=10 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Guard SEQ=Look                     STARTFRAME=23 NUMFRAMES=20 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Guard SEQ=LookL                    STARTFRAME=43 NUMFRAMES=20 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Guard SEQ=AimUpLg                  STARTFRAME=63 NUMFRAMES=1 Group=Waiting
#exec MESH SEQUENCE MESH=Guard SEQ=BackRun                  STARTFRAME=64 NUMFRAMES=10 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Guard SEQ=BackRunL                 STARTFRAME=74 NUMFRAMES=10 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Guard SEQ=BackWlkS                 STARTFRAME=84 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Guard SEQ=BackWlkL                 STARTFRAME=99 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Guard SEQ=BlockSm                  STARTFRAME=114 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Guard SEQ=Breath1                  STARTFRAME=115 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Guard SEQ=Breath1L                 STARTFRAME=130 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Guard SEQ=Breath2                  STARTFRAME=145 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Guard SEQ=Breath2L                 STARTFRAME=160 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Guard SEQ=Chat1                    STARTFRAME=175 NUMFRAMES=20 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Guard SEQ=CockGun                  STARTFRAME=195 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Guard SEQ=Dead1                    STARTFRAME=210 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Guard SEQ=CockGunL                 STARTFRAME=225 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Guard SEQ=Dead2                    STARTFRAME=240 NUMFRAMES=21 Rate=15
#exec MESH SEQUENCE MESH=Guard SEQ=DeathEnd                 STARTFRAME=261 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Guard SEQ=DeathEnd1                STARTFRAME=262 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Guard SEQ=DeathEnd2                STARTFRAME=263 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Guard SEQ=DodgeB                   STARTFRAME=264 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Guard SEQ=DodgeF                   STARTFRAME=265 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Guard SEQ=DodgeL                   STARTFRAME=266 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Guard SEQ=DodgeR                   STARTFRAME=267 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Guard SEQ=DuckWlkS                 STARTFRAME=268 NUMFRAMES=30 Rate=15 Group=Ducking
#exec MESH SEQUENCE MESH=Guard SEQ=DuckWlkL                 STARTFRAME=298 NUMFRAMES=30 Rate=15 Group=Ducking
#exec MESH SEQUENCE MESH=Guard SEQ=Dead3                    STARTFRAME=328 NUMFRAMES=30 Rate=15
#exec MESH SEQUENCE MESH=Guard SEQ=GutHit                   STARTFRAME=358 NUMFRAMES=1 Group=TakeHit
#exec MESH SEQUENCE MESH=Guard SEQ=HeadHit                  STARTFRAME=359 NUMFRAMES=1 Group=TakeHit
#exec MESH SEQUENCE MESH=Guard SEQ=JumpLgFr                 STARTFRAME=360 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Guard SEQ=JumpSmFr                 STARTFRAME=361 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Guard SEQ=LandLgFr                 STARTFRAME=362 NUMFRAMES=1 Group=Landing
#exec MESH SEQUENCE MESH=Guard SEQ=LandSmFr                 STARTFRAME=363 NUMFRAMES=1 Group=Landing
#exec MESH SEQUENCE MESH=Guard SEQ=LeftHit                  STARTFRAME=364 NUMFRAMES=1 Group=TakeHit
#exec MESH SEQUENCE MESH=Guard SEQ=LookSm                   STARTFRAME=365 NUMFRAMES=20 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Guard SEQ=RightHit                 STARTFRAME=385 NUMFRAMES=1  Group=TakeHit
#exec MESH SEQUENCE MESH=Guard SEQ=RunLg                    STARTFRAME=386 NUMFRAMES=10 Rate=15
#exec MESH SEQUENCE MESH=Guard SEQ=RunLgFr                  STARTFRAME=396 NUMFRAMES=10 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Guard SEQ=StillSmFr                STARTFRAME=406 NUMFRAMES=12 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Guard SEQ=StillSm                  STARTFRAME=418 NUMFRAMES=12 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Guard SEQ=StrafeL                  STARTFRAME=430 NUMFRAMES=10 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Guard SEQ=StrafeR                  STARTFRAME=440 NUMFRAMES=10 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Guard SEQ=SwimSm                   STARTFRAME=450 NUMFRAMES=10 Rate=15 Group=Swimming
#exec MESH SEQUENCE MESH=Guard SEQ=SwimLg                   STARTFRAME=460 NUMFRAMES=10 Rate=15 Group=Swimming
#exec MESH SEQUENCE MESH=Guard SEQ=Taunt1                   STARTFRAME=470 NUMFRAMES=25 Rate=15 Group=Gesture
#exec MESH SEQUENCE MESH=Guard SEQ=TreadLg                  STARTFRAME=495 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Guard SEQ=TreadSm                  STARTFRAME=510 NUMFRAMES=15 Rate=15  Group=Waiting
#exec MESH SEQUENCE MESH=Guard SEQ=TurnLg                   STARTFRAME=525 NUMFRAMES=1 Group=Turning
#exec MESH SEQUENCE MESH=Guard SEQ=TurnSm                   STARTFRAME=526 NUMFRAMES=1 Group=Turning
#exec MESH SEQUENCE MESH=Guard SEQ=WalkLg                   STARTFRAME=527 NUMFRAMES=15 Rate=15 
#exec MESH SEQUENCE MESH=Guard SEQ=WalkLgFr                 STARTFRAME=542 NUMFRAMES=15 Rate=15  Group=MovingFire
#exec MESH SEQUENCE MESH=Guard SEQ=WalkSm                   STARTFRAME=557 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Guard SEQ=WalkSmFr                 STARTFRAME=572 NUMFRAMES=15 Rate=15 Group=MovingFire


#exec MESHMAP SCALE MESHMAP=Guard X=0.1 Y=0.1 Z=0.2

static function SetMultiSkin(Actor SkinActor, string SkinName, string FaceName, byte TeamNum)
{
	local string MeshName, SkinItem, SkinPackage;

	MeshName = SkinActor.GetItemName(string(SkinActor.Mesh));

	SkinItem = SkinActor.GetItemName(SkinName);
	SkinPackage = Left(SkinName, Len(SkinName) - Len(SkinItem));

	if(SkinPackage == "")
	{
		SkinPackage="GuardSkins.";
		SkinName=SkinPackage$SkinName;
	}

	if( TeamNum != 255 )
	{
		if(!SetSkinElement(SkinActor, 0, SkinName$"1T_"$String(TeamNum), default.DefaultSkinName$"1T_"$String(TeamNum)))
		{
			if(!SetSkinElement(SkinActor, 0, SkinName$"1", default.DefaultSkinName$"1"))
			{
				SetSkinElement(SkinActor, 0, default.DefaultSkinName$"1T_"$String(TeamNum), default.DefaultSkinName$"1T_"$String(TeamNum));
				SkinName=default.DefaultSkinName;
			}
		}
		SetSkinElement(SkinActor, 1, SkinName$"2T_"$String(TeamNum), SkinName$"2T_"$String(TeamNum));
		SetSkinElement(SkinActor, 2, SkinName$"3T_"$String(TeamNum), SkinName$"3T_"$String(TeamNum));
		SetSkinElement(SkinActor, 3, SkinName$"4T_"$String(TeamNum), SkinName$"4T_"$String(TeamNum));
	}
	else
	{
		if(!SetSkinElement(SkinActor, 0, SkinName$"1", default.DefaultSkinName))
			SkinName=default.DefaultSkinName;

		SetSkinElement(SkinActor, 1, SkinName$"2", SkinName$"2");
		SetSkinElement(SkinActor, 2, SkinName$"3", SkinName$"3");
		SetSkinElement(SkinActor, 3, SkinName$"4", SkinName$"4");
	}
//no face stuff
	//if( Pawn(SkinActor) != None ) 
		//Pawn(SkinActor).PlayerReplicationInfo.TalkTexture = Texture(DynamicLoadObject(SkinName$"Guard5", class'Texture'));
}

//--------//temp disable here  TODO
function TweenToWaiting(float tweentime){}
//--------

defaultproperties
{
      FixedSkin=3
      TeamSkin1=2
      TeamSkin2=1
      DefaultSkinName="GuardSkins.guar"
      DefaultPackage="GuardSkins."
      StatusDoll=Texture'UTronHUD.Doll.GuardDoll1'
      StatusBelt=Texture'UTronHUD.Doll.GuardDoll3'
      SelectionMesh="UTron.GuardSelect"
      Mesh=LodMesh'UTron.Guard'
      DrawScale=1.500000
      AmbientGlow=40
}
