//=============================================================================
// Sark.
//=============================================================================
class Sark extends UTronTournamentPlayer;

#exec MESH IMPORT MESH=Sark ANIVFILE=MODELS\Sark_a.3d DATAFILE=MODELS\Sark_d.3d X=0 Y=0 Z=0
#exec MESH LODPARAMS MESH=Sark STRENGTH=0.1
#exec MESH ORIGIN MESH=Sark X=0 Y=0 Z=-7 YAW=64
				//Y=-16

#exec MESH SEQUENCE MESH=Sark SEQ=All                      STARTFRAME=0 NUMFRAMES=674
#exec MESH SEQUENCE MESH=Sark SEQ=Breath1                  STARTFRAME=0 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Sark SEQ=AimDnSm                  STARTFRAME=15 NUMFRAMES=1 Group=Waiting
#exec MESH SEQUENCE MESH=Sark SEQ=AimDnLg                  STARTFRAME=16 NUMFRAMES=1 Group=Waiting
#exec MESH SEQUENCE MESH=Sark SEQ=AimUpLg                  STARTFRAME=17 NUMFRAMES=1 Group=Waiting
#exec MESH SEQUENCE MESH=Sark SEQ=AimUpSm                  STARTFRAME=18 NUMFRAMES=1 Group=Waiting
#exec MESH SEQUENCE MESH=Sark SEQ=BackRun                  STARTFRAME=19 NUMFRAMES=10 Rate=15
#exec MESH SEQUENCE MESH=Sark SEQ=BackWlkL                 STARTFRAME=29 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Sark SEQ=BackWlkS                 STARTFRAME=44 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Sark SEQ=BlockSm                  STARTFRAME=59 NUMFRAMES=1 
#exec MESH SEQUENCE MESH=Sark SEQ=Breath1L                 STARTFRAME=60 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Sark SEQ=Breath2                  STARTFRAME=75 NUMFRAMES=20 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Sark SEQ=Breath2L                 STARTFRAME=95 NUMFRAMES=20 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Sark SEQ=Chat1                    STARTFRAME=115 NUMFRAMES=20 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Sark SEQ=CockGun                  STARTFRAME=135 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Sark SEQ=CockGunL                 STARTFRAME=150 NUMFRAMES=20 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Sark SEQ=Dead1                    STARTFRAME=170 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Sark SEQ=Dead2                    STARTFRAME=185 NUMFRAMES=21 Rate=15 Group=TakeHit
#exec MESH SEQUENCE MESH=Sark SEQ=Dead3                    STARTFRAME=206 NUMFRAMES=9  Rate=15
#exec MESH SEQUENCE MESH=Sark SEQ=Dead4                    STARTFRAME=215 NUMFRAMES=9 Rate=15
#exec MESH SEQUENCE MESH=Sark SEQ=Dead5                    STARTFRAME=224 NUMFRAMES=9 Rate=15 Group=TakeHit
#exec MESH SEQUENCE MESH=Sark SEQ=Dead6                    STARTFRAME=233 NUMFRAMES=9  Rate=15
#exec MESH SEQUENCE MESH=Sark SEQ=Dead7                    STARTFRAME=242 NUMFRAMES=9  Rate=15
#exec MESH SEQUENCE MESH=Sark SEQ=Dead8                    STARTFRAME=251 NUMFRAMES=9  Rate=15
#exec MESH SEQUENCE MESH=Sark SEQ=Dead9                    STARTFRAME=260 NUMFRAMES=9  Rate=15
#exec MESH SEQUENCE MESH=Sark SEQ=DeathEnd                 STARTFRAME=269 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Sark SEQ=DeathEnd1                STARTFRAME=270 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Sark SEQ=DeathEnd2                STARTFRAME=271 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Sark SEQ=DeathEnd3                STARTFRAME=272 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Sark SEQ=DodgeB                   STARTFRAME=273 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Sark SEQ=DodgeF                   STARTFRAME=274 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Sark SEQ=DodgeL                   STARTFRAME=275 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Sark SEQ=DodgeR                   STARTFRAME=276 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Sark SEQ=DuckWlkS                 STARTFRAME=277 NUMFRAMES=30 Rate=15 Group=Crouching
#exec MESH SEQUENCE MESH=Sark SEQ=DuckWlkL                 STARTFRAME=307 NUMFRAMES=30 Rate=15 Group=Crouching
#exec MESH SEQUENCE MESH=Sark SEQ=GutHit                   STARTFRAME=337 NUMFRAMES=1 Group=TakeHit
#exec MESH SEQUENCE MESH=Sark SEQ=LeftHit                  STARTFRAME=338 NUMFRAMES=1 Group=TakeHit
#exec MESH SEQUENCE MESH=Sark SEQ=Look                     STARTFRAME=339 NUMFRAMES=20 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Sark SEQ=LookL                    STARTFRAME=359 NUMFRAMES=20 Rate=15 Group=TakeHit
#exec MESH SEQUENCE MESH=Sark SEQ=RightHit                 STARTFRAME=379 NUMFRAMES=1  Group=TakeHit
#exec MESH SEQUENCE MESH=Sark SEQ=RunLg                    STARTFRAME=380 NUMFRAMES=10 Rate=15 
#exec MESH SEQUENCE MESH=Sark SEQ=RunLgFr                  STARTFRAME=390 NUMFRAMES=10 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Sark SEQ=RunSm                    STARTFRAME=400 NUMFRAMES=10 Rate=15
#exec MESH SEQUENCE MESH=Sark SEQ=RunSmFr                  STARTFRAME=410 NUMFRAMES=10 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Sark SEQ=StillSmFr                STARTFRAME=420 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Sark SEQ=StillFrRp                STARTFRAME=435 NUMFRAMES=12 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Sark SEQ=StillLg                  STARTFRAME=447 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Sark SEQ=StillLgFr                STARTFRAME=462 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Sark SEQ=StillSm                  STARTFRAME=477 NUMFRAMES=10 Rate=15
#exec MESH SEQUENCE MESH=Sark SEQ=StrafeL                  STARTFRAME=487 NUMFRAMES=15 Rate=15  Group=MovingFire
#exec MESH SEQUENCE MESH=Sark SEQ=StarfeR                  STARTFRAME=502 NUMFRAMES=10 Rate=15  Group=MovingFire
#exec MESH SEQUENCE MESH=Sark SEQ=SwimSm                   STARTFRAME=512 NUMFRAMES=15 Rate=15 Group=Swimming
#exec MESH SEQUENCE MESH=Sark SEQ=SwimLg                   STARTFRAME=527 NUMFRAMES=15 Rate=15 Group=Swimming
#exec MESH SEQUENCE MESH=Sark SEQ=Taunt1                   STARTFRAME=542 NUMFRAMES=25 Rate=15 Group=Gesture
#exec MESH SEQUENCE MESH=Sark SEQ=TreadSm                  STARTFRAME=567 NUMFRAMES=20 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Sark SEQ=TreadLg                  STARTFRAME=587 NUMFRAMES=20 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Sark SEQ=TurnLg                   STARTFRAME=607 NUMFRAMES=1 Group=Turning
#exec MESH SEQUENCE MESH=Sark SEQ=TurnSm                   STARTFRAME=608 NUMFRAMES=1 Group=Turning
#exec MESH SEQUENCE MESH=Sark SEQ=WalkLg                   STARTFRAME=609 NUMFRAMES=15 Rate=15 
#exec MESH SEQUENCE MESH=Sark SEQ=WalkLgFr                 STARTFRAME=624 NUMFRAMES=15 Rate=15  Group=MovingFire
#exec MESH SEQUENCE MESH=Sark SEQ=WalkSm                   STARTFRAME=639 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Sark SEQ=WalkSmFr                 STARTFRAME=654 NUMFRAMES=15 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Sark SEQ=HeadHit                  STARTFRAME=669 NUMFRAMES=1 Group=TakeHit
#exec MESH SEQUENCE MESH=Sark SEQ=JumpSmFr                 STARTFRAME=670 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Sark SEQ=JumpLgFr                 STARTFRAME=671 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Sark SEQ=LandLgFr                 STARTFRAME=672 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Sark SEQ=LandSmFr                 STARTFRAME=673 NUMFRAMES=1 Group=Jumping

#exec MESHMAP SCALE MESHMAP=Sark X=0.1 Y=0.1 Z=0.2
static function SetMultiSkin(Actor SkinActor, string SkinName, string FaceName, byte TeamNum)
{
	local string MeshName, SkinItem, SkinPackage;

	MeshName = SkinActor.GetItemName(string(SkinActor.Mesh));

	SkinItem = SkinActor.GetItemName(SkinName);
	SkinPackage = Left(SkinName, Len(SkinName) - Len(SkinItem));

	if(SkinPackage == "")
	{
		SkinPackage="SarkSkins.";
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
//		Pawn(SkinActor).PlayerReplicationInfo.TalkTexture = Texture(DynamicLoadObject(SkinName$"Guard5", class'Texture'));
}

defaultproperties
{
      FixedSkin=3
      TeamSkin1=2
      TeamSkin2=1
      DefaultSkinName="SarkSkins.sark"
      DefaultPackage="SarkSkins."
      StatusDoll=Texture'UTronHUD.Doll.SarkDoll1'
      StatusBelt=Texture'UTronHUD.Doll.SarkDoll3'
      SelectionMesh="UTron.SarkSelect"
      Mesh=LodMesh'UTron.Sark'
      DrawScale=1.400000
      AmbientGlow=40
}
