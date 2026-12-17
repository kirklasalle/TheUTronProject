//=============================================================================
// Tron.
//=============================================================================
class Tron extends UTronTournamentPlayer;

#exec MESH IMPORT MESH=Tron ANIVFILE=MODELS\Tron_a.3d DATAFILE=MODELS\Tron_d.3d
#exec MESH ORIGIN MESH=Tron X=12 Y=0 Z=0 YAW=64 MLOD=0 LODSTYLE=12 
#exec MESH LODPARAMS MESH=Tron STRENGTH=0.1 

#exec MESH SEQUENCE MESH=Tron SEQ=All                      STARTFRAME=0 NUMFRAMES=687
#exec MESH SEQUENCE MESH=Tron SEQ=Breath1                  STARTFRAME=0 NUMFRAMES=15 Rate=15  Group=Waiting
#exec MESH SEQUENCE MESH=Tron SEQ=RunSm                    STARTFRAME=15 NUMFRAMES=10 Rate=15 
#exec MESH SEQUENCE MESH=Tron SEQ=AimDnSm                  STARTFRAME=25 NUMFRAMES=1 Group=Waiting
#exec MESH SEQUENCE MESH=Tron SEQ=AimDnLg                  STARTFRAME=26 NUMFRAMES=1 Group=Waiting
#exec MESH SEQUENCE MESH=Tron SEQ=AimUpLg                  STARTFRAME=27 NUMFRAMES=1 Group=Waiting
#exec MESH SEQUENCE MESH=Tron SEQ=AimUpSm                  STARTFRAME=28 NUMFRAMES=1 Group=Waiting
#exec MESH SEQUENCE MESH=Tron SEQ=BackRun                  STARTFRAME=29 NUMFRAMES=10 Rate=15 Group=Movingfire
#exec MESH SEQUENCE MESH=Tron SEQ=BackWlkLg                STARTFRAME=39 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Tron SEQ=BackWlkSm                STARTFRAME=54 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Tron SEQ=BlockSm                  STARTFRAME=69 NUMFRAMES=1 Group=Waiting
#exec MESH SEQUENCE MESH=Tron SEQ=Breath1L                 STARTFRAME=70 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Tron SEQ=Breath2                  STARTFRAME=85 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Tron SEQ=Breath2L                 STARTFRAME=100 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Tron SEQ=Chat1                    STARTFRAME=115 NUMFRAMES=20 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Tron SEQ=CockGun                  STARTFRAME=135 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Tron SEQ=CockGunL                 STARTFRAME=150 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Tron SEQ=Dead1                    STARTFRAME=165 NUMFRAMES=9
#exec MESH SEQUENCE MESH=Tron SEQ=Dead2                    STARTFRAME=174 NUMFRAMES=21 Rate=15 Group=TakeHit
#exec MESH SEQUENCE MESH=Tron SEQ=Dead3                    STARTFRAME=195 NUMFRAMES=21 Rate=15
#exec MESH SEQUENCE MESH=Tron SEQ=Dead4                    STARTFRAME=216 NUMFRAMES=10 Rate=15
#exec MESH SEQUENCE MESH=Tron SEQ=Dead5                    STARTFRAME=226 NUMFRAMES=16 Rate=15
#exec MESH SEQUENCE MESH=Tron SEQ=Dead6                    STARTFRAME=242 NUMFRAMES=16 Rate=15
#exec MESH SEQUENCE MESH=Tron SEQ=Dead7                    STARTFRAME=258 NUMFRAMES=16 Rate=15
#exec MESH SEQUENCE MESH=Tron SEQ=Dead8                    STARTFRAME=274 NUMFRAMES=10 Rate=15
#exec MESH SEQUENCE MESH=Tron SEQ=Dead9                    STARTFRAME=284 NUMFRAMES=10 Rate=15
#exec MESH SEQUENCE MESH=Tron SEQ=DeathEnd1                STARTFRAME=294 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Tron SEQ=DeathEnd2                STARTFRAME=295 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Tron SEQ=DeathEnd3                STARTFRAME=296 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Tron SEQ=DodgeB                   STARTFRAME=297 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Tron SEQ=DodgeF                   STARTFRAME=298 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Tron SEQ=DodgeL                   STARTFRAME=299 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Tron SEQ=DodgeR                   STARTFRAME=300 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Tron SEQ=DuckWlkS                 STARTFRAME=301 NUMFRAMES=30 Rate=15 Group=Ducking
#exec MESH SEQUENCE MESH=Tron SEQ=DuckWlkL                 STARTFRAME=331 NUMFRAMES=30 Rate=15 Group=Ducking
#exec MESH SEQUENCE MESH=Tron SEQ=GutHit                   STARTFRAME=361 NUMFRAMES=1 Group=TakeHit
#exec MESH SEQUENCE MESH=Tron SEQ=HeadHit                  STARTFRAME=362 NUMFRAMES=1 Group=TakeHit
#exec MESH SEQUENCE MESH=Tron SEQ=Fighter                  STARTFRAME=363 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Tron SEQ=JumpSmFr                 STARTFRAME=364 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Tron SEQ=LandLgFr                 STARTFRAME=365 NUMFRAMES=1 Group=Landing
#exec MESH SEQUENCE MESH=Tron SEQ=LandSmFr                 STARTFRAME=366 NUMFRAMES=1 Group=Landing
#exec MESH SEQUENCE MESH=Tron SEQ=LeftHit                  STARTFRAME=367 NUMFRAMES=1 Group=TakeHit
#exec MESH SEQUENCE MESH=Tron SEQ=Look                     STARTFRAME=368 NUMFRAMES=20 Rate=15
#exec MESH SEQUENCE MESH=Tron SEQ=LookL                    STARTFRAME=388 NUMFRAMES=20 Rate=15
#exec MESH SEQUENCE MESH=Tron SEQ=RightHit                 STARTFRAME=408 NUMFRAMES=1 Group=TakeHit
#exec MESH SEQUENCE MESH=Tron SEQ=RunLg                    STARTFRAME=409 NUMFRAMES=10 Rate=15
#exec MESH SEQUENCE MESH=Tron SEQ=RunLgFr                  STARTFRAME=419 NUMFRAMES=10 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Tron SEQ=StillFrRp                STARTFRAME=429 NUMFRAMES=12 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Tron SEQ=StillLg                  STARTFRAME=441 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Tron SEQ=StillLgFr                STARTFRAME=442 NUMFRAMES=10 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Tron SEQ=test                     STARTFRAME=452 NUMFRAMES=10 Rate=15
#exec MESH SEQUENCE MESH=Tron SEQ=StillSmFr                STARTFRAME=462 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Tron SEQ=StrafeL                  STARTFRAME=477 NUMFRAMES=10 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Tron SEQ=StrafeR                  STARTFRAME=487 NUMFRAMES=10 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Tron SEQ=JumpLgFr                 STARTFRAME=497 NUMFRAMES=1 Group=Jumping
#exec MESH SEQUENCE MESH=Tron SEQ=SwimLg                   STARTFRAME=498 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Tron SEQ=Taunt1                   STARTFRAME=513 NUMFRAMES=25 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Tron SEQ=TreadSm                  STARTFRAME=538 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Tron SEQ=TreadLg                  STARTFRAME=553 NUMFRAMES=15 Rate=15 Group=Waiting
#exec MESH SEQUENCE MESH=Tron SEQ=TurnLg                   STARTFRAME=568 NUMFRAMES=2  Group=Turning
#exec MESH SEQUENCE MESH=Tron SEQ=TurnSm                   STARTFRAME=570 NUMFRAMES=1  Group=Turning
#exec MESH SEQUENCE MESH=Tron SEQ=WalkLg                   STARTFRAME=571 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Tron SEQ=WalkLgFr                 STARTFRAME=586 NUMFRAMES=15 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Tron SEQ=WalkSm                   STARTFRAME=601 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Tron SEQ=WalkSmFr                 STARTFRAME=616 NUMFRAMES=15 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Tron SEQ=RunSmFr                  STARTFRAME=631 NUMFRAMES=10 Rate=15 Group=MovingFire
#exec MESH SEQUENCE MESH=Tron SEQ=SwimSm                   STARTFRAME=641 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Tron SEQ=Walk                     STARTFRAME=656 NUMFRAMES=15 Rate=15
#exec MESH SEQUENCE MESH=Tron SEQ=Dead10                   STARTFRAME=671 NUMFRAMES=16 Rate=15


#exec MESHMAP SCALE MESHMAP=Tron X=0.1 Y=0.1 Z=0.2

static function SetMultiSkin(Actor SkinActor, string SkinName, string FaceName, byte TeamNum)
{
	local string MeshName, SkinItem, SkinPackage;

	MeshName = SkinActor.GetItemName(string(SkinActor.Mesh));

	SkinItem = SkinActor.GetItemName(SkinName);
	SkinPackage = Left(SkinName, Len(SkinName) - Len(SkinItem));

	if(SkinPackage == "")
	{
		SkinPackage="TronSkins.";
		SkinName=SkinPackage$SkinName;
	}
	
	//if not one of the four (4) team...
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
	{	//then use default (purple) skin
		if(!SetSkinElement(SkinActor, 0, SkinName$"1", default.DefaultSkinName))
			SkinName=default.DefaultSkinName;

		SetSkinElement(SkinActor, 1, SkinName$"2", SkinName$"2");
		SetSkinElement(SkinActor, 2, SkinName$"3", SkinName$"3");
		SetSkinElement(SkinActor, 3, SkinName$"4", SkinName$"4");
	}
	
	//we don't use the face/talk texture or feature
	//if( Pawn(SkinActor) != None ) 
		//Pawn(SkinActor).PlayerReplicationInfo.TalkTexture = Texture(DynamicLoadObject(SkinName$"tron5", class'Texture'));
}

defaultproperties
{
      FixedSkin=3
      TeamSkin1=2
      TeamSkin2=1
      DefaultSkinName="TronSkins.tron"
      DefaultPackage="TronSkins."
      SelectionMesh="UTron.TronSelect"
      Mesh=LodMesh'UTron.Tron'
      DrawScale=1.200000
      AmbientGlow=40
}
