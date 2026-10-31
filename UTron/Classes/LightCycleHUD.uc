// ====================================================================
//  Class:  UTron.LightCycleHUD
//  Parent: Botpack.ChallengeTeamHUD
//
//  HUD class for the lightcycle
// ====================================================================

class LightCycleHUD extends ChallengeTeamHUD
			Config(UTronProject);

//======Team Icon Textures==================================================
//#exec TEXTURE IMPORT FILE=TEXTURES\TeamN.PCX NAME=I_TeamN MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=TEXTURES\TeamB_01.pcx NAME=TeamB_01 MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=TEXTURES\TeamR_01.pcx NAME=TeamR_01 MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=TEXTURES\TeamG_01.pcx NAME=TeamG_01 MIPS=OFF FLAGS=2
#exec texture IMPORT FILE=TEXTURES\TeamY_01.pcx NAME=TeamY_01 MIPS=OFF FLAGS=2

//=====VIsor Textures===================================================
//#exec texture IMPORT NAME=Visor11 FILE=textures\Visor11.pcx GROUP=Helmet MIPS=OFF FLAGS=2 LODSET=2
//#exec texture IMPORT NAME=Visor12 FILE=textures\Visor12.pcx GROUP=Helmet MIPS=OFF FLAGS=2 LODSET=2
//#exec texture IMPORT NAME=Visor13 FILE=textures\Visor13.pcx GROUP=Helmet MIPS=OFF FLAGS=2 LODSET=2
//#exec texture IMPORT NAME=Visor14 FILE=textures\Visor14.pcx GROUP=Helmet MIPS=OFF FLAGS=2 LODSET=2

//#exec texture IMPORT NAME=Visor31 FILE=textures\Visor31.pcx GROUP=Helmet MIPS=OFF FLAGS=2 LODSET=2
//#exec texture IMPORT NAME=Visor32 FILE=textures\Visor32.pcx GROUP=Helmet MIPS=OFF FLAGS=2 LODSET=2
//#exec texture IMPORT NAME=Visor33 FILE=textures\Visor33.pcx GROUP=Helmet MIPS=OFF FLAGS=2 LODSET=2
//#exec texture IMPORT NAME=Visor34 FILE=textures\Visor34.pcx GROUP=Helmet MIPS=OFF FLAGS=2 LODSET=2

//#exec texture IMPORT NAME=VisorShine FILE=textures\VisorShine.pcx GROUP=Helmet MIPS=OFF FLAGS=2 LODSET=2
//#exec texture IMPORT NAME=VisorCockpit FILE=textures\VisorCockpit.pcx GROUP=Helmet MIPS=OFF FLAGS=2 LODSET=2

//======Radar Textures==================================================
//#exec texture IMPORT NAME=ARadar FILE=Textures\RadarText.PCX GROUP="HUD" MIPS=OFF
#exec texture IMPORT NAME=ARadarBlip FILE=Textures\RadarBlipText.PCX GROUP="HUD" MIPS=OFF

//-----------testing radar area mapping texture below------------------------------
#exec texture IMPORT NAME=ARadar FILE=Textures\FloorPlate3.PCX GROUP="HUD" MIPS=OFF


//#exec texture IMPORT FILE=Textures\radar.pcx NAME=radar MIPS=OFF FLAGS=2
//#exec TEXTURE IMPORT FILE=Textures\good_blip.pcx NAME=good_blip MIPS=OFF FLAGS=2
//#exec TEXTURE IMPORT FILE=Textures\bad_blip.pcx NAME=bad_blip MIPS=OFF FLAGS=2
//#exec TEXTURE IMPORT FILE=Textures\proj_blip.pcx NAME=proj_blip MIPS=OFF FLAGS=2

//team blips
#exec TEXTURE IMPORT FILE=Textures\blipR.pcx NAME=blipR MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\blipB.pcx NAME=blipB MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\blipG.pcx NAME=blipG MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\blipY.pcx NAME=blipY MIPS=OFF FLAGS=2


// Master HUD render function.


var bool Initialized;
var bool postonce;
var texture radarIcon;
var texture radarBlipIcon;
var PlayerPawn PlayerOwner;
var float current_radius;
var float radius;
var bool showItems;
var bool showEnemies;
var bool showTeammates;

function PostBeginPlay()
{
  local PlayerPawn P;

  if( Initialized ) return;
  Initialized = true;

  super.PostBeginPlay();

  ForEach AllActors(class'PlayerPawn', P) PlayerOwner = P;

//  RegisterHUDMutator();
  radius = 150;
  current_radius = radius;
  showItems = true;
  showEnemies = true;
  showTeammates = true;
}

simulated function HUDSetup(canvas canvas)
{
	Super.HUDSetup(canvas);
	Scale = FClamp((HUDScale * Canvas.ClipX) / 1280.0, 0.5, 2.5);
}

simulated function DrawTeam(Canvas Canvas, TeamInfo TI)
{
	local float XL, YL, IconSize, IconX, IconY, TextX, TextY;

	if (TI != None && TI.Size > 0)
	{
		IconSize = 48.0 * FClamp(Scale, 0.6, 2.0);
		Canvas.Font = MyFonts.GetHugeFont(Canvas.ClipX);
		Canvas.DrawColor = TeamColor[TI.TeamIndex];

		IconX = Canvas.ClipX - IconSize - 16.0 * Scale;
		IconY = Canvas.ClipY - (180.0 + 56.0 * TI.TeamIndex) * Scale;

		Canvas.SetPos(IconX, IconY);
		Canvas.DrawTile(TeamIcon[TI.TeamIndex], IconSize, IconSize, 0, 0, 1024, 1024);

		Canvas.StrLen(int(TI.Score), XL, YL);
		TextX = IconX - XL - 8.0 * Scale;
		TextY = IconY + (IconSize - YL) * 0.5;
		Canvas.SetPos(TextX, TextY);
		Canvas.DrawText(int(TI.Score), false);
	}
}

Function Tick (float Deltatime)
{
  local PlayerPawn P;

  Super.Tick(DeltaTime);

  //if (!bHudMutator)
  //  RegisterHUDMutator();

  if( PlayerOwner == None ) ForEach AllActors(class'PlayerPawn', P) PlayerOwner = P;

}

simulated function PostRender( canvas Canvas )
{
	local float XL, YL, XPos, YPos, FadeValue;
	local string Message;
	local int M, i, j, k, XOverflow;
	local float OldOriginX;
	local PlayerPawn P;
	local Pawn T;

	//----------------
	//RADAR - Originaly coded by mb10 (Spencer)
	local float Scale;
    local Actor act;
    local vector position;
    local float theta;
    local float cosT;
    local float sinT;
    local int x, y;
	//----------------


	HUDSetup(canvas);
	if ( (PawnOwner == None) || (PlayerOwner.PlayerReplicationInfo == None) )
		return;

	P = PlayerPawn(Owner);
 /*
	   scale = ChallengeHUD(PlayerOwner.MyHUD).Scale;
          //radar texture
        Canvas.Style = ERenderStyle.STY_Translucent;
	    Canvas.SetPos( 0, 550);
        Canvas.DrawColor.R = 50;
        Canvas.DrawColor.G = 50;
        Canvas.DrawColor.B = 50;
	    Canvas.DrawIcon( radarIcon, Scale);

        if( current_radius < radius ) current_radius = current_radius + 1;
        else if( current_radius > radius ) current_radius = current_radius - 1;
         //radar text
        Canvas.Font = Canvas.SmallFont;
        Canvas.SetPos( 64 * Scale, 700 * scale );
        Canvas.DrawColor.R = 64;
        Canvas.DrawColor.G = 255;
        Canvas.DrawColor.B = 255;
        Canvas.DrawText( "Max Sector Range: "$int(current_radius) );

        theta =  (16384 - PlayerOwner.Rotation.Yaw) * Pi / 32768;
        cosT = Cos( theta );
        sinT = Sin( theta );

        foreach AllActors( class'Actor', act )
        {
          if( act != None && (Inventory(act) != None || Pawn(act) != None) )
          {
            if( act.IsA('Inventory') )
            {
              Canvas.DrawColor.R = 0;
              Canvas.DrawColor.G = 255;
              Canvas.DrawColor.B = 0;
              if( !showItems || Inventory(act).bActive || Inventory(act).bHeldItem )
              {
                continue;
              }
            } else {
              if( Pawn(act).PlayerReplicationInfo.Team == 255 ||
                  Pawn(act).PlayerReplicationInfo.Team != PlayerOwner.PlayerReplicationInfo.Team )
              {
                if( !showEnemies ) continue;
                Canvas.DrawColor.R = 255;
                Canvas.DrawColor.G = 0;
                Canvas.DrawColor.B = 0;
              } else {
                if( !showTeammates ) continue;
                Canvas.DrawColor.R = 0;
                Canvas.DrawColor.G = 128;
                Canvas.DrawColor.B = 255;
              }
            }
            position = act.Location - PlayerOwner.Location;

            if( (position.Z < 500 && position.Z > -500 ) &&
                (position.X*position.X + position.Y*position.Y) / 100 <= (current_radius*current_radius) )
            {
              x = position.X * cosT - position.Y * sinT;
              x = x*128/current_radius;

              y = position.X * sinT + position.Y * cosT;
              y = y*128/current_radius;
                //player blip
              Canvas.DrawColor.A = 255.0 * abs(position.Z)/500.0;
              Canvas.SetPos( (128 - x/10 - 2) * Scale, (750 - y/10 - 2)*Scale );
              Canvas.DrawIcon( radarBlipIcon, scale );
            }
          }
        }
          */

/*//------------------------------------HUD glass effect while in 1st person view------------------

	//if ( ( Level.bHighDetailMode ) || ( !PlayerOwner.bBehindView) )
	if ( !PlayerOwner.bBehindView)
	{
		Canvas.Style = ERenderStyle.STY_Translucent;
		Canvas.SetPos( (-1 * P.ViewRotation.Yaw) * (Canvas.ClipX / 65535), 0 );
		Canvas.DrawRect(Texture'VisorShine', Canvas.ClipX , Canvas.ClipY);

		if ( P.ViewRotation.Yaw >= 0 )
			Canvas.SetPos( (-1 * P.ViewRotation.Yaw) * (Canvas.ClipX / 65535) + Canvas.ClipX, 0 );

        else
			Canvas.SetPos( (-1 * P.ViewRotation.Yaw) * (Canvas.ClipX / 65535) - Canvas.ClipX, 0 );
        Canvas.DrawRect(Texture'VisorShine', Canvas.ClipX , Canvas.ClipY);

	}

	Canvas.Style = ERenderStyle.STY_Normal;

if ( !PlayerOwner.bBehindView)
{

     Canvas.DrawColor = HUDColor * (Opacity + 0.9);
//first row
	Canvas.SetPos(0.0,0.0);
	Canvas.DrawRect(Texture'Visor11', Canvas.ClipX / 4.0 , Canvas.ClipY / 3.0);
	Canvas.SetPos(Canvas.ClipX / 4.0 ,0.0);
	Canvas.DrawRect(Texture'Visor12', Canvas.ClipX / 4.0 , Canvas.ClipY / 3.0);
	Canvas.SetPos(2*(Canvas.ClipX / 4.0) ,0.0);
	Canvas.DrawRect(Texture'Visor13', Canvas.ClipX / 4.0 , Canvas.ClipY / 3.0);
	Canvas.SetPos(3*(Canvas.ClipX / 4.0) ,0.0);
	Canvas.DrawRect(Texture'Visor14', Canvas.ClipX / 4.0 , Canvas.ClipY / 3.0);

//third row
	Canvas.SetPos(0.0, 2*(Canvas.ClipY / 3.0));
	Canvas.DrawRect(Texture'Visor31', Canvas.ClipX / 4.0 , Canvas.ClipY / 3.0);
	Canvas.SetPos(Canvas.ClipX / 4.0 , 2*(Canvas.ClipY / 3.0));
	Canvas.DrawRect(Texture'Visor32', Canvas.ClipX / 4.0 , Canvas.ClipY / 3.0);
	Canvas.SetPos(2*(Canvas.ClipX / 4.0) , 2*(Canvas.ClipY / 3.0));
	Canvas.DrawRect(Texture'Visor33', Canvas.ClipX / 4.0 , Canvas.ClipY / 3.0);
	Canvas.SetPos(3*(Canvas.ClipX / 4.0) , 2*(Canvas.ClipY / 3.0));
	Canvas.DrawRect(Texture'Visor34', Canvas.ClipX / 4.0 , Canvas.ClipY / 3.0);
}

//----------end glass effect code for 1st person view-----------------------------------*/


	if ( bShowInfo )
	{
		ServerInfo.RenderInfo( Canvas );
		return;
	}

	Canvas.Font = MyFonts.GetSmallFont( Canvas.ClipX );
	OldOriginX = Canvas.OrgX;
	// Master message short queue control loop.
	Canvas.Font = MyFonts.GetSmallFont( Canvas.ClipX );
	Canvas.StrLen("TEST", XL, YL);
	Canvas.SetClip(768*Scale - 10, Canvas.ClipY);
	bDrawFaceArea = false;
	if ( !bHideFaces && !PlayerOwner.bShowScores && !bForceScores && !bHideHUD
			&& !PawnOwner.PlayerReplicationInfo.bIsSpectator && (Scale >= 0.4) )
	{
		DrawSpeechArea(Canvas, XL, YL);
		bDrawFaceArea = (FaceTexture != None) && (FaceTime > Level.TimeSeconds);
		if ( bDrawFaceArea )
		{
			if ( !bHideHUD && ((PawnOwner.PlayerReplicationInfo == None) || !PawnOwner.PlayerReplicationInfo.bIsSpectator) )
				Canvas.SetOrigin( FMax(YL*4 + 8, 70*Scale) + 7*Scale + 6 + FaceAreaOffset, Canvas.OrgY );
		}
	}

	for (i=0; i<4; i++)
	{
		if ( ShortMessageQueue[i].Message != None )
		{
			j++;

			if ( bResChanged || (ShortMessageQueue[i].XL == 0) )
			{
				if ( ShortMessageQueue[i].Message.Default.bComplexString )
					Canvas.StrLen(ShortMessageQueue[i].Message.Static.AssembleString(
											self,
											ShortMessageQueue[i].Switch,
											ShortMessageQueue[i].RelatedPRI,
											ShortMessageQueue[i].StringMessage),
								   ShortMessageQueue[i].XL, ShortMessageQueue[i].YL);
				else
					Canvas.StrLen(ShortMessageQueue[i].StringMessage, ShortMessageQueue[i].XL, ShortMessageQueue[i].YL);
				Canvas.StrLen("TEST", XL, YL);
				ShortMessageQueue[i].numLines = 1;
				if ( ShortMessageQueue[i].YL > YL )
				{
					ShortMessageQueue[i].numLines++;
					for (k=2; k<4-i; k++)
					{
						if (ShortMessageQueue[i].YL > YL*k)
							ShortMessageQueue[i].numLines++;
					}
				}
			}

			// Keep track of the amount of lines a message overflows, to offset the next message with.
			Canvas.SetPos(6, 2 + YL * YPos);
			YPos += ShortMessageQueue[i].numLines;
			if ( YPos > 4 )
				break;

			if ( ShortMessageQueue[i].Message.Default.bComplexString )
			{
				// Use this for string messages with multiple colors.
				ShortMessageQueue[i].Message.Static.RenderComplexMessage(
					Canvas,
					ShortMessageQueue[i].XL,  YL,
					ShortMessageQueue[i].StringMessage,
					ShortMessageQueue[i].Switch,
					ShortMessageQueue[i].RelatedPRI,
					None,
					ShortMessageQueue[i].OptionalObject
					);
			}
			else
			{
				Canvas.DrawColor = ShortMessageQueue[i].Message.Default.DrawColor;
				Canvas.DrawText(ShortMessageQueue[i].StringMessage, False);
			}
		}
	}

	Canvas.DrawColor = WhiteColor;
	Canvas.SetClip(OldClipX, Canvas.ClipY);
	Canvas.SetOrigin(OldOriginX, Canvas.OrgY);

	if ( PlayerOwner.bShowScores || bForceScores )
	{
		if ( (PlayerOwner.Scoring == None) && (PlayerOwner.ScoringType != None) )
			PlayerOwner.Scoring = Spawn(PlayerOwner.ScoringType, PlayerOwner);
		if ( PlayerOwner.Scoring != None )
		{
			PlayerOwner.Scoring.OwnerHUD = self;
			PlayerOwner.Scoring.ShowScores(Canvas);
			if ( PlayerOwner.Player.Console.bTyping )
				DrawTypingPrompt(Canvas, PlayerOwner.Player.Console);
			return;
		}
	}

	YPos = FMax(YL*4 + 8, 70*Scale);
//	if ( bDrawFaceArea )
//		DrawTalkFace( Canvas,0, YPos );
	if (j > 0)
	{
		bDrawMessageArea = True;
		MessageFadeCount = 2;
	}
	else
		bDrawMessageArea = False;

	if ( !bHideCenterMessages )
	{
		// Master localized message control loop.
		for (i=0; i<10; i++)
		{
			if (LocalMessages[i].Message != None)
			{
				if (LocalMessages[i].Message.Default.bFadeMessage && Level.bHighDetailMode)
				{
					Canvas.Style = ERenderStyle.STY_Translucent;
					FadeValue = (LocalMessages[i].EndOfLife - Level.TimeSeconds);
					if (FadeValue > 0.0)
					{
						if ( bResChanged || (LocalMessages[i].XL == 0) )
						{
							if ( LocalMessages[i].Message.Static.GetFontSize(LocalMessages[i].Switch) == 1 )
								LocalMessages[i].StringFont = MyFonts.GetBigFont( Canvas.ClipX );
							else // ==2
								LocalMessages[i].StringFont = MyFonts.GetHugeFont( Canvas.ClipX );
							Canvas.Font = LocalMessages[i].StringFont;
							Canvas.StrLen(LocalMessages[i].StringMessage, LocalMessages[i].XL, LocalMessages[i].YL);
							LocalMessages[i].YPos = LocalMessages[i].Message.Static.GetOffset(LocalMessages[i].Switch, LocalMessages[i].YL, Canvas.ClipY);
						}
						Canvas.Font = LocalMessages[i].StringFont;
						Canvas.DrawColor = LocalMessages[i].DrawColor * (FadeValue/LocalMessages[i].LifeTime);
						Canvas.SetPos( 0.5 * (Canvas.ClipX - LocalMessages[i].XL), LocalMessages[i].YPos );
						Canvas.DrawText( LocalMessages[i].StringMessage, False );
					}
				}
				else
				{
					if ( bResChanged || (LocalMessages[i].XL == 0) )
					{
						if ( LocalMessages[i].Message.Static.GetFontSize(LocalMessages[i].Switch) == 1 )
							LocalMessages[i].StringFont = MyFonts.GetBigFont( Canvas.ClipX );
						else // == 2
							LocalMessages[i].StringFont = MyFonts.GetHugeFont( Canvas.ClipX );
						Canvas.Font = LocalMessages[i].StringFont;
						Canvas.StrLen(LocalMessages[i].StringMessage, LocalMessages[i].XL, LocalMessages[i].YL);
						LocalMessages[i].YPos = LocalMessages[i].Message.Static.GetOffset(LocalMessages[i].Switch, LocalMessages[i].YL, Canvas.ClipY);
					}
					Canvas.Font = LocalMessages[i].StringFont;
					Canvas.Style = ERenderStyle.STY_Normal;
					Canvas.DrawColor = LocalMessages[i].DrawColor;
					Canvas.SetPos( 0.5 * (Canvas.ClipX - LocalMessages[i].XL), LocalMessages[i].YPos );
					Canvas.DrawText( LocalMessages[i].StringMessage, False );
				}
			}
		}
	}
	Canvas.Style = ERenderStyle.STY_Normal;

	if ( !PlayerOwner.bBehindView && (PawnOwner.Weapon != None) && (Level.LevelAction == LEVACT_None) )
	{
		Canvas.DrawColor = WhiteColor;
		PawnOwner.Weapon.PostRender(Canvas);
		if ( !PawnOwner.Weapon.bOwnsCrossHair )
			DrawCrossHair(Canvas, 0,0 );
	}

	if ( (PawnOwner != Owner) && PawnOwner.bIsPlayer )
	{
		Canvas.Font = MyFonts.GetSmallFont( Canvas.ClipX );
		Canvas.bCenter = true;
		Canvas.Style = ERenderStyle.STY_Normal;
		Canvas.DrawColor = CyanColor * TutIconBlink;
		Canvas.SetPos(4, Canvas.ClipY - 96 * Scale);
		Canvas.DrawText( LiveFeed$PawnOwner.PlayerReplicationInfo.PlayerName, true );
		Canvas.bCenter = false;
		Canvas.DrawColor = WhiteColor;
		Canvas.Style = Style;
	}

	if ( bStartUpMessage && (Level.TimeSeconds < 5) )
	{
		bStartUpMessage = false;
		PlayerOwner.SetProgressTime(7);
	}
	if ( (PlayerOwner.ProgressTimeOut > Level.TimeSeconds) && !bHideCenterMessages )
		DisplayProgressMessage(Canvas);

	// Display MOTD
	if ( MOTDFadeOutTime > 0.0 )
		DrawMOTD(Canvas);

	if( !bHideHUD )
	{
		if ( !PawnOwner.PlayerReplicationInfo.bIsSpectator )
		{
			Canvas.Style = Style;
             // Display Identification Info
	         if ( PawnOwner == PlayerOwner )
			      DrawIdentifyInfo(Canvas);
	          // Draw Health/Armor status
			DrawStatus(Canvas);
			DrawCycleTelemetry(Canvas);

    	/*	// Draw Ammo
			if ( !bHideAmmo )
				DrawAmmo(Canvas);



			// Display Weapons
			if ( !bHideAllWeapons )
				DrawWeapons(Canvas);
			else*/ if ( Level.bHighDetailMode
					&& (PawnOwner == PlayerOwner) && (PlayerOwner.Handedness == 2) )
			{
				// if weapon bar hidden and weapon hidden, draw weapon name when it changes
				if ( PawnOwner.PendingWeapon != None )
				{
					WeaponNameFade = 1.0;
					Canvas.Font = MyFonts.GetBigFont( Canvas.ClipX );
					Canvas.DrawColor = PawnOwner.PendingWeapon.NameColor;
					Canvas.SetPos(Canvas.ClipX - 360 * Scale, Canvas.ClipY - 64 * Scale);
					Canvas.DrawText(PawnOwner.PendingWeapon.ItemName, False);
				}
				else if ( (Level.NetMode == NM_Client)
						&& PawnOwner.IsA('TournamentPlayer') && (TournamentPlayer(PawnOwner).ClientPending != None) )
				{
					WeaponNameFade = 1.0;
					Canvas.Font = MyFonts.GetBigFont( Canvas.ClipX );
					Canvas.DrawColor = TournamentPlayer(PawnOwner).ClientPending.NameColor;
					Canvas.SetPos(Canvas.ClipX - 360 * Scale, Canvas.ClipY - 64 * Scale);
					Canvas.DrawText(TournamentPlayer(PawnOwner).ClientPending.ItemName, False);
				}
				else if ( (WeaponNameFade > 0) && (PawnOwner.Weapon != None) )
				{
					Canvas.Font = MyFonts.GetBigFont( Canvas.ClipX );
					Canvas.DrawColor = PawnOwner.Weapon.NameColor;
					if ( WeaponNameFade < 1 )
						Canvas.DrawColor = Canvas.DrawColor * WeaponNameFade;
					Canvas.SetPos(Canvas.ClipX - 360 * Scale, Canvas.ClipY - 64 * Scale);
					Canvas.DrawText(PawnOwner.Weapon.ItemName, False);
				}
			}
			// Display Frag count
			/*if ( !bAlwaysHideFrags && !bHideFrags )
				DrawFragCount(Canvas);*/
		}
		// Team Game Synopsis
		if ( !bHideTeamInfo )
			DrawGameSynopsis(Canvas);

//		// Display Identification Info
//		if ( PawnOwner == PlayerOwner )
//			DrawIdentifyInfo(Canvas);

		if ( HUDMutator != None )
			HUDMutator.PostRender(Canvas);

		if ( (PlayerOwner.GameReplicationInfo != None) && (PlayerPawn(Owner).GameReplicationInfo.RemainingTime > 0) )
		{
			if ( TimeMessageClass == None )
				TimeMessageClass = class<CriticalEventPlus>(DynamicLoadObject("Botpack.TimeMessage", class'Class'));

			if ( (PlayerOwner.GameReplicationInfo.RemainingTime <= 300)
			  && (PlayerOwner.GameReplicationInfo.RemainingTime != LastReportedTime) )
			{
				LastReportedTime = PlayerOwner.GameReplicationInfo.RemainingTime;
				if ( PlayerOwner.GameReplicationInfo.RemainingTime <= 30 )
				{
					bTimeValid = ( bTimeValid || (PlayerOwner.GameReplicationInfo.RemainingTime > 0) );
					if ( PlayerOwner.GameReplicationInfo.RemainingTime == 30 )
						TellTime(5);
					else if ( bTimeValid && PlayerOwner.GameReplicationInfo.RemainingTime <= 10 )
						TellTime(16 - PlayerOwner.GameReplicationInfo.RemainingTime);
				}
				else if ( PlayerOwner.GameReplicationInfo.RemainingTime % 60 == 0 )
				{
					M = PlayerOwner.GameReplicationInfo.RemainingTime/60;
					TellTime(5 - M);
				}
			}
		}
	}
	if ( PlayerOwner.Player.Console.bTyping )
		DrawTypingPrompt(Canvas, PlayerOwner.Player.Console);

	if ( PlayerOwner.bBadConnectionAlert && (PlayerOwner.Level.TimeSeconds > 5) )
	{
		Canvas.Style = ERenderStyle.STY_Normal;
		Canvas.DrawColor = WhiteColor;
		Canvas.SetPos(Canvas.ClipX - (64*Scale), Canvas.ClipY / 2);
		Canvas.DrawIcon(texture'DisconnectWarn', Scale);
	}
}

//=================================================================================


 //==================================
//function SetDamage(vector HitLoc, float damage) { }
//simulated function PostBeginPlay() { }
//exec function GrowHUD() { SaveConfig(); }
//exec function ShrinkHUD() { SaveConfig(); }
simulated function ChangeCrosshair(int d) { }
simulated function Texture LoadCrosshair(int c) { }
simulated function DrawAmmo(Canvas Canvas) { }
simulated function DrawWeapons(Canvas Canvas) { }
function DrawTalkFace(Canvas Canvas, int i, float YPos) { }
simulated function DrawCrossHair( canvas Canvas, int X, int Y) { }
//simulated function DrawStatus(Canvas Canvas) {}
simulated function DrawFragCount(Canvas Canvas) {}
//==================================
simulated function DrawStatus(Canvas Canvas)
{
	local float StatScale, ChestAmount, ThighAmount, H1, H2, X, Y, DamageTime;
	Local int ArmorAmount,CurAbs,i;
	Local inventory Inv,BestArmor;
	local bool bChestArmor, bShieldbelt, bThighArmor, bJumpBoots, bHasDoll;
	local Bot BotOwner;
	local TournamentPlayer TPOwner;
	local texture Doll, DollBelt;

	ArmorAmount = 0;
	CurAbs = 0;
	i = 0;
	BestArmor=None;
if ( PlayerOwner.bBehindView)//do not draw if in 1st person view
 {
	for( Inv=PawnOwner.Inventory; Inv!=None; Inv=Inv.Inventory )
	{
		if (Inv.bIsAnArmor)
		{
			if ( Inv.IsA('UT_Shieldbelt') )
				bShieldbelt = true;
			else if ( Inv.IsA('Thighpads') )
			{
				ThighAmount += Inv.Charge;
				bThighArmor = true;
			}
			else
			{
				bChestArmor = true;
				ChestAmount += Inv.Charge;
			}
			ArmorAmount += Inv.Charge;
		}
		else if ( Inv.IsA('UT_JumpBoots') )
			bJumpBoots = true;
		else
		{
			i++;
			if ( i > 100 )
				break; // can occasionally get temporary loops in netplay
		}
	}

	if ( !bHideStatus )
	{
		TPOwner = TournamentPlayer(PawnOwner);
		if ( Canvas.ClipX < 0 )
			bHasDoll = false;
		else if ( TPOwner != None)
		{
			Doll = TPOwner.StatusDoll;
			DollBelt = TPOwner.StatusBelt;
			bHasDoll = true;
		}
		else
		{
			BotOwner = Bot(PawnOwner);
			if ( BotOwner != None )
			{
				Doll = BotOwner.StatusDoll;
				DollBelt = BotOwner.StatusBelt;
				bHasDoll = true;
			}
		}

    	if ( bHasDoll )
		{
			Canvas.Style = ERenderStyle.STY_Translucent;
			StatScale = Scale * StatusScale;
			X = Canvas.ClipX - 128 * StatScale;
			Canvas.SetPos(X, 0);
			if (PawnOwner.DamageScaling > 2.0)
				Canvas.DrawColor = PurpleColor;
			else
				Canvas.DrawColor = HUDColor;
			Canvas.DrawTile(Doll, 128*StatScale, 256*StatScale, 0, 0, 128.0, 256.0);
			Canvas.DrawColor = HUDColor;
			if ( bShieldBelt )
			{
				Canvas.DrawColor = BaseColor;
				Canvas.DrawColor.B = 0;
				Canvas.SetPos(X, 0);
				Canvas.DrawIcon(DollBelt, StatScale);
			}
			if ( bChestArmor )
			{
				ChestAmount = FMin(0.01 * ChestAmount,1);
				Canvas.DrawColor = HUDColor * ChestAmount;
				Canvas.SetPos(X, 0);
				Canvas.DrawTile(Doll, 128*StatScale, 64*StatScale, 128, 0, 128, 64);
			}
			if ( bThighArmor )
			{
				ThighAmount = FMin(0.02 * ThighAmount,1);
				Canvas.DrawColor = HUDColor * ThighAmount;
				Canvas.SetPos(X, 64*StatScale);
				Canvas.DrawTile(Doll, 128*StatScale, 64*StatScale, 128, 64, 128, 64);
			}
			if ( bJumpBoots )
			{
				Canvas.DrawColor = HUDColor;
				Canvas.SetPos(X, 128*StatScale);
				Canvas.DrawTile(Doll, 128*StatScale, 64*StatScale, 128, 128, 128, 64);
			}
		     Canvas.Style = Style;
			if ( (PawnOwner == PlayerOwner) && Level.bHighDetailMode && !Level.bDropDetail )
			{
				for ( i=0; i<4; i++ )
				{
					DamageTime = Level.TimeSeconds - HitTime[i];
					if ( DamageTime < 1 )
					{
						Canvas.SetPos(X + HitPos[i].X * StatScale, HitPos[i].Y * StatScale);
						if ( (HUDColor.G > 100) || (HUDColor.B > 100) )
							Canvas.DrawColor = RedColor;
						else
							Canvas.DrawColor = (WhiteColor - HudColor) * FMin(1, 2 * DamageTime);
						Canvas.DrawColor.R = 255 * FMin(1, 2 * DamageTime);
						//Canvas.DrawTile(Texture'BotPack.HudElements1', StatScale * HitDamage[i] * 25, StatScale * HitDamage[i] * 64, 0, 64, 25.0, 64.0);
					}
				}
			}
		}

	}
	Canvas.DrawColor = HUDColor;

	if ( bHideStatus && bHideAllWeapons )
	{
		X = 0.5 * Canvas.ClipX;
		Y = Canvas.ClipY - 64 * Scale;
	}
	else
	{
		X = Canvas.ClipX - 128 * StatScale - 140 * Scale;
		Y = 64 * Scale;
	}
	Canvas.SetPos(X,Y);
	if ( PawnOwner.Health < 50 )
	{
		H1 = 1.5 * TutIconBlink;
		H2 = 1 - H1;
		Canvas.DrawColor = WhiteColor * H2 + (HUDColor - WhiteColor) * H1;
	}
	else
		Canvas.DrawColor = HUDColor;
	//Canvas.DrawTile(Texture'BotPack.HudElements1', 128*Scale, 64*Scale, 128, 128, 128.0, 64.0);

	if ( PawnOwner.Health < 50 )
	{
		H1 = 1.5 * TutIconBlink;
		H2 = 1 - H1;
		Canvas.DrawColor = Canvas.DrawColor * H2 + (WhiteColor - Canvas.DrawColor) * H1;
	}
	else
		Canvas.DrawColor = WhiteColor;

	DrawBigNum(Canvas, Max(0, PawnOwner.Health), X + 4 * Scale, Y + 16 * Scale, 1);

	Canvas.DrawColor = HUDColor;
	if ( bHideStatus && bHideAllWeapons )
	{
		X = 0.5 * Canvas.ClipX - 128 * Scale;
		Y = Canvas.ClipY - 64 * Scale;
	}
	else
	{
		X = Canvas.ClipX - 128 * StatScale - 140 * Scale;
		Y = 0;
	}
	Canvas.SetPos(X, Y);
	//Canvas.DrawTile(Texture'BotPack.HudElements1', 128*Scale, 64*Scale, 0, 192, 128.0, 64.0);
	if ( bHideStatus && bShieldBelt )
		Canvas.DrawColor = GoldColor;
	else
		Canvas.DrawColor = WhiteColor;
	DrawBigNum(Canvas, Min(150,ArmorAmount), X + 4 * Scale, Y + 16 * Scale, 1);

  }
}



//-----------------------------------

simulated function DrawCycleTelemetry(Canvas Canvas)
{
	local float XPos, YPos, HUDScaleFactor;
	local CyclePawn CP;
	local string SpdStr, TrailStr;

	CP = CyclePawn(PlayerOwner);
	if (CP == None)
		return;

	HUDScaleFactor = FClamp(Canvas.ClipX / 1280.0, 0.6, 2.0);
	Canvas.Font = MyFonts.GetSmallFont(Canvas.ClipX);
	Canvas.Style = ERenderStyle.STY_Normal;

	XPos = 16.0 * HUDScaleFactor;
	YPos = Canvas.ClipY - 68.0 * HUDScaleFactor;

	// 1. Speed readout
	if (CP.bTurboBoost)
	{
		Canvas.DrawColor.R = 0;
		Canvas.DrawColor.G = 255;
		Canvas.DrawColor.B = 255; // Bright Cyan
		SpdStr = "SPEED: " $ int(CP.GroundSpeed) $ " [TURBO BOOST +35% (" $ Left(string(CP.TurboTimer), 3) $ "s)]";
	}
	else if (CP.bAirBrake)
	{
		Canvas.DrawColor.R = 255;
		Canvas.DrawColor.G = 160;
		Canvas.DrawColor.B = 0; // Bright Orange
		SpdStr = "SPEED: " $ int(CP.GroundSpeed) $ " [AIRBRAKE ENGAGED -50% (Tap W to release)]";
	}
	else
	{
		Canvas.DrawColor.R = 100;
		Canvas.DrawColor.G = 220;
		Canvas.DrawColor.B = 255;
		SpdStr = "SPEED: " $ int(CP.GroundSpeed) $ " [NORMAL 100%]";
	}

	Canvas.SetPos(XPos, YPos);
	Canvas.DrawText(SpdStr, false);

	// 2. Trail status
	YPos += 14.0 * HUDScaleFactor;
	if (CP.bDroppingTrail)
	{
		Canvas.DrawColor.R = 0;
		Canvas.DrawColor.G = 255;
		Canvas.DrawColor.B = 180;
		TrailStr = "CYCLE TRAIL: [ACTIVE]";
	}
	else
	{
		Canvas.DrawColor.R = 255;
		Canvas.DrawColor.G = 80;
		Canvas.DrawColor.B = 80;
		TrailStr = "CYCLE TRAIL: [OFF]";
	}

	Canvas.SetPos(XPos, YPos);
	Canvas.DrawText(TrailStr, false);

	// 3. Subtle controls hint
	YPos += 13.0 * HUDScaleFactor;
	Canvas.DrawColor.R = 120;
	Canvas.DrawColor.G = 150;
	Canvas.DrawColor.B = 180;
	Canvas.SetPos(XPos, YPos);
	Canvas.DrawText("CONTROLS: [W/S] +/-20%  [2xW] Turbo  [2xS] Brake  [E] Dismount", false);
}

defaultproperties
{
      Initialized=False
      postonce=False
      radarIcon=Texture'UTron.HUD.ARadar'
      radarBlipIcon=Texture'UTron.HUD.ARadarBlip'
      PlayerOwner=None
      current_radius=0.000000
      Radius=0.000000
      showItems=False
      showEnemies=False
      showTeammates=False
      TeamIcon(0)=Texture'UTron.TeamR_01'
      TeamIcon(1)=Texture'UTron.TeamB_01'
      TeamIcon(2)=Texture'UTron.TeamG_01'
      TeamIcon(3)=Texture'UTron.TeamY_01'
      HUDScale=1.000000
      WeaponScale=1.000000
}
