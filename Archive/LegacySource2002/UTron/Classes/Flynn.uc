//=============================================================================
// Flynn.
//=============================================================================
class Flynn expands UTronTournamentPlayer;

#exec MESH IMPORT MESH=Flynn ANIVFILE=MODELS\Flynn_a.3d DATAFILE=MODELS\Flynn_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=Flynn X=35 Y=0 Z=-6 LODSET=12 YAW=64
#exec MESH LODPARAMS MESH=Flynn STRENGTH=0.1

#exec MESH SEQUENCE MESH=Flynn SEQ=All                      STARTFRAME=0 NUMFRAMES=675
#exec MESH SEQUENCE MESH=Flynn SEQ=Breath1                  STARTFRAME=0 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=AimDnSm                  STARTFRAME=15 NUMFRAMES=1  Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=AimDnLg                  STARTFRAME=16 NUMFRAMES=1  Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=AimUpLg                  STARTFRAME=17 NUMFRAMES=1 Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=AimUpSm                  STARTFRAME=18 NUMFRAMES=1 Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=RunSmFr                  STARTFRAME=19 NUMFRAMES=10 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Flynn SEQ=StillSmFr                STARTFRAME=29 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=StillSm                  STARTFRAME=44 NUMFRAMES=10 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=BackRun                  STARTFRAME=54 NUMFRAMES=10 Rate=15  Group=MovingFire
#exec MESH SEQUENCE MESH=Flynn SEQ=BlockSm                  STARTFRAME=64 NUMFRAMES=1 
#exec MESH SEQUENCE MESH=Flynn SEQ=Breath1L                 STARTFRAME=65 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=Breath2                  STARTFRAME=80 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=Breath2L                 STARTFRAME=95 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=Chat1                    STARTFRAME=110 NUMFRAMES=20 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=Chat2                    STARTFRAME=130 NUMFRAMES=20 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=CockGun                  STARTFRAME=150 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=CockGunL                 STARTFRAME=165 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=Dead1                    STARTFRAME=180 NUMFRAMES=15 Rate=15 Group=TakeHit
#exec MESH SEQUENCE MESH=Flynn SEQ=Dead2                    STARTFRAME=195 NUMFRAMES=21 Rate=15 Group=TakeHit
#exec MESH SEQUENCE MESH=Flynn SEQ=DeathEnd1                STARTFRAME=216 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Flynn SEQ=DeathEnd2                STARTFRAME=217 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Flynn SEQ=DeathEnd3                STARTFRAME=218 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Flynn SEQ=DodgeB                   STARTFRAME=219 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Flynn SEQ=DodgeF                   STARTFRAME=220 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Flynn SEQ=DodgeL                   STARTFRAME=221 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Flynn SEQ=DodgeR                   STARTFRAME=222 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Flynn SEQ=DuckWlkS                 STARTFRAME=223 NUMFRAMES=30 Rate=15 Group=Ducking
#exec MESH SEQUENCE MESH=Flynn SEQ=DuckWlkL                 STARTFRAME=253 NUMFRAMES=30 Rate=15 Group=Ducking
#exec MESH SEQUENCE MESH=Flynn SEQ=GutHit                   STARTFRAME=283 NUMFRAMES=1 Group=TakeHit
#exec MESH SEQUENCE MESH=Flynn SEQ=HeadHit                  STARTFRAME=284 NUMFRAMES=1 Group=TakeHit
#exec MESH SEQUENCE MESH=Flynn SEQ=JumpLgFr                 STARTFRAME=285 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Flynn SEQ=JumpSmFr                 STARTFRAME=286 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Flynn SEQ=LandLgFr                 STARTFRAME=287 NUMFRAMES=1 Group=Landing
#exec MESH SEQUENCE MESH=Flynn SEQ=LandSmFr                 STARTFRAME=288 NUMFRAMES=1 Group=Landing
#exec MESH SEQUENCE MESH=Flynn SEQ=LookL                    STARTFRAME=289 NUMFRAMES=20 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=Look                     STARTFRAME=309 NUMFRAMES=20 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=RightHit                 STARTFRAME=329 NUMFRAMES=1  Group=TakeHit
#exec MESH SEQUENCE MESH=Flynn SEQ=RunLg                    STARTFRAME=330 NUMFRAMES=10 Rate=15 
#exec MESH SEQUENCE MESH=Flynn SEQ=RunLgFr                  STARTFRAME=340 NUMFRAMES=10 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Flynn SEQ=RunSm                    STARTFRAME=350 NUMFRAMES=10 Rate=15 
#exec MESH SEQUENCE MESH=Flynn SEQ=StillFrRp                STARTFRAME=360 NUMFRAMES=12 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=StillLg                  STARTFRAME=372 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Flynn SEQ=StillLgFr                STARTFRAME=387 NUMFRAMES=10 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=StrafeL                  STARTFRAME=397 NUMFRAMES=10 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Flynn SEQ=StrafeR                  STARTFRAME=407 NUMFRAMES=10 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Flynn SEQ=SwimSm                   STARTFRAME=417 NUMFRAMES=15 Rate=15 Group=Swimming
#exec MESH SEQUENCE MESH=Flynn SEQ=SwimLg                   STARTFRAME=432 NUMFRAMES=15 Rate=15 Group=Swimming
#exec MESH SEQUENCE MESH=Flynn SEQ=Taunt1                   STARTFRAME=447 NUMFRAMES=25 Rate=15 Group=Gesture
#exec MESH SEQUENCE MESH=Flynn SEQ=TreadLg                  STARTFRAME=472 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=TreadSm                  STARTFRAME=487 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Flynn SEQ=TurnLg                   STARTFRAME=502 NUMFRAMES=1 Group=Turning
#exec MESH SEQUENCE MESH=Flynn SEQ=TurnSm                   STARTFRAME=503 NUMFRAMES=1 Group=Turning
#exec MESH SEQUENCE MESH=Flynn SEQ=WalkLg                   STARTFRAME=504 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Flynn SEQ=WalkLgfr                 STARTFRAME=519 NUMFRAMES=15 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Flynn SEQ=WalkSm                   STARTFRAME=534 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Flynn SEQ=WalkSmFr                 STARTFRAME=549 NUMFRAMES=15 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Flynn SEQ=Dead3                    STARTFRAME=564 NUMFRAMES=21 Rate=15
#exec MESH SEQUENCE MESH=Flynn SEQ=Dead4                    STARTFRAME=585 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Flynn SEQ=Dead5                    STARTFRAME=600 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Flynn SEQ=Dead6                    STARTFRAME=615 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Flynn SEQ=Dead7                    STARTFRAME=630 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Flynn SEQ=Dead8                    STARTFRAME=645 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Flynn SEQ=Dead9                    STARTFRAME=660 NUMFRAMES=15 Rate=15


#exec MESHMAP SCALE MESHMAP=Flynn X=0.1 Y=0.1 Z=0.2

static function SetMultiSkin(Actor SkinActor, string SkinName, string FaceName, byte TeamNum)
{
	local string MeshName, SkinItem, SkinPackage;

	MeshName = SkinActor.GetItemName(string(SkinActor.Mesh));

	SkinItem = SkinActor.GetItemName(SkinName);
	SkinPackage = Left(SkinName, Len(SkinName) - Len(SkinItem));

	if(SkinPackage == "")
	{
		SkinPackage="FlynnSkins.";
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
//	if( Pawn(SkinActor) != None ) 
//		Pawn(SkinActor).PlayerReplicationInfo.TalkTexture = Texture(DynamicLoadObject(SkinName$"flyn5", class'Texture'));
}

defaultproperties
{
      FixedSkin=3
      TeamSkin1=2
      TeamSkin2=1
      DefaultSkinName="FlynnSkins.flyn"
      DefaultPackage="FlynnSkins."
      SelectionMesh="UTron.FlynnSelect"
      Mesh=LodMesh'UTron.Flynn'
      DrawScale=1.200000
      AmbientGlow=40
}
