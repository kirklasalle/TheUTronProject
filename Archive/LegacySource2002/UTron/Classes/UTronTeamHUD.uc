// ====================================================================
//  Class:  UTron.UTronTeamHUD
//  Parent: Botpack.ChallengeTeamHUD
//
//  <Enter a description here>
// ====================================================================

class UTronTeamHUD extends UTronHUD Config(UTronProject);

//#exec TEXTURE IMPORT NAME=I_TeamN FILE=TEXTURES\I_TeamN.PCX GROUP="(All)" MIPS=OFF FLAGS=2
#exec texture IMPORT NAME=TeamB_01 FILE=TEXTURES\TeamB_01.pcx //GROUP="(Icons)" MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT NAME=TeamR_01 FILE=TEXTURES\TeamR_01.pcx //GROUP="(Icons)" MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT NAME=TeamG_01 FILE=TEXTURES\TeamG_01.pcx //GROUP="(Icons)" MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT NAME=TeamY_01 FILE=TEXTURES\TeamY_01.pcx //GROUP="(Icons)" MIPS=OFF FLAGS=2

/*
//======Radar Textures==================================================
#exec TEXTURE IMPORT FILE=Textures\radar.pcx NAME=radar MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\good_blip.pcx NAME=good_blip MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\bad_blip.pcx NAME=bad_blip MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\proj_blip.pcx NAME=proj_blip MIPS=OFF FLAGS=2

//team blips
#exec TEXTURE IMPORT FILE=Textures\blipR.pcx NAME=blipR MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\blipB.pcx NAME=blipB MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\blipG.pcx NAME=blipG MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\blipY.pcx NAME=blipY MIPS=OFF FLAGS=2

//team Disc blips
#exec TEXTURE IMPORT FILE=Textures\blipDiscR.pcx NAME=blipDiscR MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\blipDiscB.pcx NAME=blipDiscB MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\blipDiscG.pcx NAME=blipDiscG MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\blipDiscY.pcx NAME=blipDiscY MIPS=OFF FLAGS=2
*/

#exec OBJ LOAD FILE=UTronHUD.utx PACKAGE=UTronHUD
#exec OBJ LOAD FILE=LadrStatic.utx PACKAGE=Botpack.LadrStatic

var Texture TeamIcon[4];
var() color TeamColor[4];
var() color AltTeamColor[4];

var bool DEBUG;
var class<UTronCriticalEventPlus> UTronTimeMessageClass;

var PlayerPawn Player;
var FontInfo Fonts;
var float ScaleX, ScaleY;
var float TileW, TileH;

// Whether or not Team Beacon is enabled
var config bool bTeamBeacon;
var float      mMinScale;
var float      mMaxScale;

// Pretty much literal rip of the Team Beacon mutator...

// sets the sprite's texture based on team id
simulated function SetSymbol( TeamBeaconTag s, byte team)
{
  switch (team)
  {
    case 0:
      s.Texture = Texture'TeamR_01';
      break;
    case 1:
      s.Texture = Texture'TeamB_01';
      break;
    case 2:
      s.Texture = Texture'TeamG_01';
      break;
    case 3:
      s.Texture = Texture'TeamY_01';
      break;
    default:
      s.Texture = Texture'I_TeamN';
  }
}

simulated function Tick(float Delta)
{
  local Pawn     P;
  local float   dist;
  local Vector  dir;
  local Vector  loc;
  local byte     team_id;
  local int    num_used;
  local int     player_id;
  local int    team_count;
  local int    symbol_count;
  local float    draw_scale;
  local float    interp;
  
  local PlayerReplicationInfo PRI;
  local TeamBeaconTag s;

  // Don't continue if no PlayerOwner or Team Beacon is turned off
  if (PlayerOwner == None || !bTeamBeacon)
  {
    return;
  }

  // get the player's information
  team_id = PlayerOwner.PlayerReplicationInfo.Team;
  player_id = PlayerOwner.PlayerReplicationInfo.PlayerID;
  
  num_used = 0;
  team_count = 0;
  symbol_count = 0;
  // count the symbols in the client environment and set them available
  foreach AllActors (class 'UTron.TeamBeaconTag', s)
  {
    symbol_count++;
    s.bHidden = True; // we use this to set the symbol as 'available' for assignment
  }

  // cycle through the Pawns and assign symbols to team mates
  // this is far from the optimal way to do it
  foreach AllActors (class'Pawn', P)
  {
    PRI = P.PlayerReplicationInfo;
    if ( PRI == None )
      continue;
    if ( team_id == PRI.Team && player_id != PRI.PlayerID)
    {
      team_count++;
      if (team_count > symbol_count)// spawn if need more
      {
        s = Spawn(class 'UTron.TeamBeaconTag', P);
        s.bHidden = P.bHidden;
        s.SetOwner(P);
        symbol_count++;
      }
      else // otherwise, assign a free TeamBeaconTag to someone
      {
        foreach AllActors (class 'UTron.TeamBeaconTag', s)
        {
          if (s.bHidden == True)
          {
            s.bHidden = P.bHidden;
            s.SetOwner(P);
            break;
          }
        }
      }

      // set sprite location above their head
      loc = P.Location;
      loc.z += P.CollisionHeight * 1.75;
      // interp from min/max view distance, to scale the sprite based on distance
      dir = P.Location - PlayerOwner.Location;
      dist = VSize(Dir);
      interp = Dist/32768.0;
    
      // adjust sprite scale if zooming :kludged values:
      interp -= 0.3 * (1.0-(PlayerOwner.FOVAngle / PlayerOwner.DesiredFOV));
      // clamp
      if (interp < 0.0)
        interp = 0.0;
      if (interp > 1.0)
        interp = 1.0;
      draw_scale = Lerp( interp, mMinScale, mMaxScale); 
      s.SetLocation(loc);
      s.DrawScale = draw_scale;
      SetSymbol(s, team_id); // update the texture
    }
  }
}

simulated function PostBeginPlay()
{
    local int i;

    if ( Level.NetMode != NM_Standalone )
        MOTDFadeOutTime = 350;
    FaceAreaOffset = -64;
    MyFonts = FontInfo(spawn(Class<Actor>(DynamicLoadObject(FontInfoClass, class'Class'))));
    Super.PostBeginPlay();
    SetTimer(1.0, True);

    if ( (PlayerPawn(Owner).GameReplicationInfo != None)
        && (PlayerPawn(Owner).GameReplicationInfo.RemainingTime > 0) )
        UTronTimeMessageClass = class<UTronCriticalEventPlus>(DynamicLoadObject("UTron.UTronTimeMessage", class'Class'));

    ServerInfo = Spawn(ServerInfoClass, Owner);
}

simulated function DrawGameSynopsis(Canvas Canvas)
{
    local TournamentGameReplicationInfo GRI;
    local int i;

    GRI = TournamentGameReplicationInfo(PlayerOwner.GameReplicationInfo);
    if ( GRI != None )
        for ( i=0 ;i<4; i++ )
            DrawTeam(Canvas, GRI.Teams[i]);
}
simulated function DrawTeam(Canvas Canvas, TeamInfo TI) { /*Don't wan to render the team icons just yet*/ }

//=============================================
//ugly hack for player status render to the HUD

simulated function DrawStatus(Canvas Canvas)
{
    local float StatScale, ChestAmount, ThighAmount, H1, H2, X, Y, DamageTime;
    Local int ArmorAmount,CurAbs,i;
    Local inventory Inv,BestArmor;
    local bool bChestArmor, bShieldbelt, bThighArmor, bJumpBoots, bHasDoll;
    local Bot BotOwner;
    local UTronTournamentPlayer TPOwner;
    local texture Doll, DollBelt, DollArmor;

    ArmorAmount = 0;
    CurAbs = 0;
    i = 0;
    BestArmor=None;
    for( Inv=PawnOwner.Inventory; Inv!=None; Inv=Inv.Inventory )
    {
        if (Inv.bIsAnArmor)
        {
            if ( Inv.IsA('UT_Shieldbelt') )
                bShieldbelt = true;

            else if ( Inv.IsA('EMS') )
            {
                bSHieldbelt = true;
            }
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
        TPOwner = UTronTournamentPlayer(PawnOwner);
        if ( Canvas.ClipX < 400 )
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
            X = Canvas.ClipX - 200 * StatScale;
            if (PawnOwner.DamageScaling > 2.0)
                Canvas.DrawColor = PurpleColor;
            else
                Canvas.DrawColor = HUDColor;
            //=================
            //Position for Doll
            //=================
            Canvas.SetPos(x, 56*StatScale);
            Canvas.DrawTile(Doll, 128*StatScale, 256*StatScale, 0, 0, 128.0, 256.0);
            Canvas.DrawColor = HUDColor;

            if ( bShieldBelt )
            {
                Canvas.DrawColor = BaseColor;
                Canvas.DrawColor.B = 0;
                canvas.SetPos( 4.0 * canvas.SizeX/5.0, 0);
                Canvas.DrawIcon(DollBelt, StatScale);
            }
            if ( bChestArmor )
            {
                ChestAmount = FMin(0.01 * ChestAmount,1);
                Canvas.DrawColor = HUDColor * ChestAmount;
                Canvas.SetPos(x, 56*StatScale);
                Canvas.DrawTile(Doll, 128*StatScale, 64*StatScale, 128, 0, 128, 64);

            }
            if ( bThighArmor )
            {
                ThighAmount = FMin(0.02 * ThighAmount,1);
                Canvas.DrawColor = HUDColor * ThighAmount;
                Canvas.SetPos(x, 121*StatScale);
                Canvas.DrawTile(Doll, 128*StatScale, 64*StatScale, 128, 64, 128, 64);

            }
            if ( bJumpBoots )
            {
                Canvas.DrawColor = HUDColor;
                Canvas.SetPos(x, 185*StatScale);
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

                        canvas.Style = Style;
                        canvas.DrawColor = HUDColor;

                        //===================================================
                        //This is our HUDfx or HUDstatic as I like to call it
                        TileW = canvas.ClipX / 5.0;
                        TileH = canvas.ClipY / 4.0;

                        canvas.SetPos( 0, 0 );
                        canvas.DrawTile( Texture'UTronHUD.FX.UTronHUDFX1_1x1', TileW, TileH, 0, 0, 256, 256 );

                        canvas.SetPos( TileW, 0 );
                        canvas.DrawTile( Texture'UTronHUD.FX.UTronHUDFX1_1x2', TileW, TileH, 0, 0, 256, 256 );

                        canvas.SetPos( 2.0 * TileW, 0 );
                        canvas.DrawTile( Texture'UTronHUD.FX.UTronHUDFX1_1x3', TileW, TileH, 0, 0, 256, 256 );

                        canvas.SetPos( 3.0 * TileW, 0 );
                        canvas.DrawTile( Texture'UTronHUD.FX.UTronHUDFX1_1x4', TileW, TileH, 0, 0, 256, 256 );

                        canvas.SetPos( 4.0 * TileW, 0 );
                        canvas.DrawTile( Texture'UTronHUD.FX.UTronHUDFX1_1x5', TileW, TileH, 0, 0, 256, 256 );

                        canvas.SetPos( 4.0 * TileW, TileH );
                        canvas.DrawTile( Texture'UTronHUD.FX.UTronHUDFX1_2x5', TileW, TileH, 0, 0, 256, 256 );

                        canvas.SetPos( 0, 2.0 * TileH );
                        canvas.DrawTile( Texture'UTronHUD.FX.UTronHUDFX1_3x1', TileW, TileH, 0, 0, 256, 256 );

                        canvas.SetPos( 4.0 * TileW, 2.0 * TileH );
                        canvas.DrawTile( Texture'UTronHUD.FX.UTronHUDFX1_3x5', TileW, TileH, 0, 0, 256, 256 );

                        canvas.SetPos( 0, 3.0 * TileH );
                        canvas.DrawTile( Texture'UTronHUD.FX.UTronHUDFX1_4x1', TileW, TileH, 0, 0, 256, 256 );

                        canvas.SetPos( TileW, 3.0 * TileH );
                        canvas.DrawTile( Texture'UTronHUD.FX.UTronHUDFX1_4x2', TileW, TileH, 0, 0, 256, 256 );

                        canvas.SetPos( 4.0 * TileW, 3.0 * TileH );
                        canvas.DrawTile( Texture'UTronHUD.FX.UTronHUDFX1_4x5', TileW, TileH, 0, 0, 256, 256 );
			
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

    if ( PawnOwner.Health < 50 )
    {
        H1 = 1.5 * TutIconBlink;
        H2 = 1 - H1;
        Canvas.DrawColor = Canvas.DrawColor * H2 + (WhiteColor - Canvas.DrawColor) * H1;
    }
    else
        Canvas.DrawColor = WhiteColor;//testin colors
    //=====================
    //Position for Health
    DrawBigNum(Canvas, Max(0, PawnOwner.Health), X + -70 * Scale, Y + 47 * Scale, 1);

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


    if ( bHideStatus && bShieldBelt )
        Canvas.DrawColor = GoldColor;
    else
        Canvas.DrawColor = WhiteColor;
    //=====================
    //Position for Armor
    DrawBigNum(Canvas, Min(150,ArmorAmount), X + -180 * Scale, Y + 32 * Scale, 1);
}

simulated function DrawAmmo(Canvas Canvas)
{
    local int X,Y;

    Canvas.Style = Style;
    Canvas.DrawColor = HUDColor;
    if ( bHideAllWeapons || (HudScale * WeaponScale * Canvas.ClipX <= Canvas.ClipX - 256 * Scale) )
        Y = Canvas.ClipY - 63.5 * Scale;
    else
        Y = Canvas.ClipY - 127.5 * Scale;
    if ( bHideAllWeapons )
        X = 0.5 * Canvas.ClipX + 128 * Scale;
    else
        X = Canvas.ClipX - 128 * Scale;
    Canvas.SetPos(X, Y);


    if ( (PawnOwner.Weapon == None) || (PawnOwner.Weapon.AmmoType == None) )
        return;

    Canvas.DrawColor = WhiteColor;
    //=====================
    //Position for Ammo
    DrawBigNum(Canvas, PawnOwner.Weapon.AmmoType.AmmoAmount, X + -1105 * Scale, Y + 16 * Scale);
}

simulated function DrawFragCount(Canvas Canvas)
{
    local float Whiten;
    local int X,Y;

    if ( PawnOwner.PlayerReplicationInfo == None )
        return;

    Canvas.Style = Style;
    if ( bHideAllWeapons || (HudScale * WeaponScale * Canvas.ClipX <= Canvas.ClipX - 256 * Scale) )
        Y = Canvas.ClipY - 63.5 * Scale;
    else
        Y = Canvas.ClipY - 127.5 * Scale;
    if ( bHideAllWeapons )
        X = 0.5 * Canvas.ClipX - 256 * Scale;
    Canvas.CurX = X;
    Canvas.CurY = Y;
    Canvas.DrawColor = HUDColor;
    Whiten = Level.TimeSeconds - ScoreTime;
    if ( Whiten < 3.0 )
    {
        if ( HudColor == GoldColor )
            Canvas.DrawColor = WhiteColor;
        else
            Canvas.DrawColor = GoldColor;
        if ( Level.bHighDetailMode )
        {
            Canvas.CurX = X - 64 * Scale;
            Canvas.CurY = Y - 32 * Scale;
            Canvas.Style = ERenderStyle.STY_Translucent;

        }
        Canvas.CurX = X;
        Canvas.CurY = Y;
        Whiten = 4 * Whiten - int(4 * Whiten);
        Canvas.DrawColor = Canvas.DrawColor + (HUDColor - Canvas.DrawColor) * Whiten;
    }


    Canvas.DrawColor = WhiteColor;

    //=======================
    //Posotion for frag count
    DrawBigNum(Canvas, PawnOwner.PlayerReplicationInfo.Score, X + 40 * Scale, Y + -160 * Scale);
}

//=========================
//No game Synopsys just yet
//=========================

//END ugly status hack
//=====================


/*
//=====================
//ugly weapon's hack
simulated function DrawWeapons(Canvas Canvas)
{

    local DiscFlying disc;
    local Weapon W, WeaponSlot[11];
    local inventory Inv;
    local int i, j, BaseY, BaseX, Pending, WeapX, WeapY;
    local float AmmoScale, WeaponOffset, WeapScale, WeaponX, TexX, TexY;

    BaseX = 0.5 * (Canvas.ClipX - HudScale * WeaponScale * Canvas.ClipX);
    WeapScale = WeaponScale * Scale;
    Canvas.Style = Style;
    BaseY = Canvas.ClipY - 127 * WeapScale;
    WeaponOffset = 0.149 * HUDScale * WeaponScale * Canvas.ClipX;

    if ( PawnOwner.Weapon != None )
    {

        W = PawnOwner.Weapon;
        if ( (Opacity > 8) || !Level.bHighDetailMode )
            Canvas.Style = ERenderStyle.STY_Normal;
        WeaponX = BaseX + (W.InventoryGroup - 1) * WeaponOffset;
        Canvas.CurX = WeaponX;
        Canvas.CurY = BaseY;
        Canvas.DrawColor = WhiteColor;

    //============================
    //Testing weapon status Icons
    //============================
    //RB first wrap all disc related stuff in a check to see if weapon is a disc
    // otherwise there will be a pile of accessed nones every frame when not using a disc
    if(w.isa('deadlydisc') )
      {
        //RB now either the disc is launched or not:

        if(w.isinstate('discaway'))
        {
             //RB if disc is launched check for further status
             disc=deadlydisc(w).disc;
             if(disc.isinstate('returning'))
                {
                 // RB if it's returning it could be because it was blocked
                  if(disc.bBlocked) // yep, that's a new variable... I forgot to put it in the disc before :-)
                    {
                    // RB if it was blocked it could be hostile
                    if(disc.bHostile)
                     {
                       //RB draw hostile return icon
                       Canvas.DrawColor = HUDcolor;
                       Canvas.DrawIcon(Texture'UTronHUD.Icons.hud_ico_disc_slapped1', WeapScale*1.5);
        }
                   else
        {
                        //RB draw normal block icon
                        Canvas.DrawColor = HUDcolor;
                        Canvas.DrawIcon(Texture'UTronHUD.Icons.hud_ico_disc_blocked1', WeapScale*1.5);
                     }
                   }
                  else
                   {
                    // RB draw normal return icon (summoned back by owner, timed out, or hit something)
                     Canvas.DrawColor = HUDcolor;
        Canvas.DrawIcon(Texture'UTronHUD.Icons.hud_ico_disc_return', WeapScale*1.5);
        }

               }
             else
        {
                // RB it's not returning so draw normal disc away icon
                Canvas.DrawColor = HUDcolor;
                Canvas.DrawIcon(Texture'UTronHUD.Icons.HUD_ICO_DISC_TOSS', WeapScale*1.5);
        }
           }
         else
        {
            // if we're here then disc isn't away
            // maybe we have a target acquired...
       if(deadlydisc(pawnOwner.weapon).LockedTarget!=none)
         {
          Canvas.DrawColor = HUDcolor;
          Canvas.DrawIcon(Texture'UTronHUD.Icons.hud_ico_disc_locked1', WeapScale*1.5);
         }
       else
         {
          // and maybe not...
          Canvas.DrawColor = HUDcolor;
          Canvas.DrawIcon(Texture'UTronHUD.Icons.hud_ico_disc_armed', WeapScale*1.5);
         }

        }


        }
	// end of disc specific stuff
        //============================
        else
        Canvas.DrawIcon(W.StatusIcon, WeapScale*1.5);
        Canvas.CurX = WeaponX + 4 * WeapScale;
        Canvas.CurY = BaseY + 4 * WeapScale;
        Canvas.Style = Style;
        if ( W.InventoryGroup == 10 )
        //Canvas.DrawTile(Texture'BotPack.HudElements1', 0.75 * WeapScale * 25, 0.75 * WeapScale * 64, 25*W.InventoryGroup, 0, 25.0, 64.0);

        WeaponSlot[W.InventoryGroup] = W;
        Canvas.CurX = WeaponX;
        Canvas.CurY = BaseY;
        //Canvas.DrawTile(Texture'BotPack.HUDWeapons', 128 * WeapScale, 64 * WeapScale, 128, 64, 128, 64);
    }
    if ( Level.bHighDetailMode && (PawnOwner.PendingWeapon != None) )
    {
        Pending = PawnOwner.PendingWeapon.InventoryGroup;
        Canvas.CurX = BaseX + (Pending - 1) * WeaponOffset - 64 * WeapScale;
        Canvas.CurY = Canvas.ClipY - 96 * WeapScale;
        Canvas.Style = ERenderStyle.STY_Translucent;
        Canvas.DrawColor = GoldColor;
        //Canvas.DrawTile(Texture'BotPack.HUDWeapons', 256 * WeapScale, 128 * WeapScale, 0, 128, 256.0, 128.0);
    }
    else
        Pending = 100;

    Canvas.Style = Style;
    i = 0;
    for ( Inv=PawnOwner.Inventory; Inv!=None; Inv=Inv.Inventory )
    {
        if ( Inv.IsA('Weapon') && (Inv != PawnOwner.Weapon) )
        {
            W = Weapon(Inv);
            if ( WeaponSlot[W.InventoryGroup] == None )
                WeaponSlot[W.InventoryGroup] = W;
            else if ( (WeaponSlot[W.InventoryGroup] != PawnOwner.Weapon)
                    && ((W == PawnOwner.PendingWeapon) || (WeaponSlot[W.InventoryGroup].AutoSwitchPriority < W.AutoSwitchPriority)) )
                WeaponSlot[W.InventoryGroup] = W;
        }
        i++;
        if ( i > 100 )
            break; // can occasionally get temporary loops in netplay
    }
    W = PawnOwner.Weapon;

    // draw weapon list
    TexX = 128 * WeapScale;
    TexY = 64 * WeapScale;
    for ( i=1; i<11; i++ )
    {
        if ( WeaponSlot[i] == None )
        {
            Canvas.Style = Style;
            Canvas.DrawColor =  0.5 * HUDColor;
            Canvas.CurX = BaseX + (i - 1) * WeaponOffset;
            Canvas.CurY = BaseY;

            WeapX = ((i-1)%4) * 64;
            WeapY = ((i-1)/4) * 32;
            //Canvas.DrawTile(Texture'BotPack.HUDWeapons',TexX,TexY,WeapX,WeapY,64.0,32.0);
        }
        else if ( WeaponSlot[i] != W )
        {
            if ( Pending == i )
            {
                if ( (Opacity > 8) || !Level.bHighDetailMode )
                    Canvas.Style = ERenderStyle.STY_Normal;
                Canvas.DrawColor = SolidHUDColor;
            }
            else
            {
                Canvas.Style = Style;
                Canvas.DrawColor = 0.5 * HUDColor;
            }
            Canvas.CurX = BaseX + (i - 1) * WeaponOffset;
            Canvas.CurY = BaseY;

            if ( WeaponSlot[i].bSpecialIcon )
                Canvas.DrawIcon(WeaponSlot[i].StatusIcon, WeapScale);
            else
            {
                WeapX = ((i-1)%4) * 64;
                WeapY = ((i-1)/4) * 32;
                //Canvas.DrawTile(Texture'BotPack.HUDWeapons',TexX,TexY,WeapX,WeapY,64.0,32.0);
            }
        }
    }

}
*/
//end ugly weapon's hack
//========================
simulated function DrawTypingPrompt( canvas Canvas, console Console )
{
    local string TypingPrompt;
    local float XL, YL, YPos, XOffset;
    local float MyOldClipX, OldClipY, OldOrgX, OldOrgY;

    MyOldClipX = Canvas.ClipX;
    OldOrgX = Canvas.OrgX;
    OldOrgY = Canvas.OrgY;

    Canvas.DrawColor = GreenColor;
    TypingPrompt = "(>"@Console.TypedStr$"_";
    Canvas.Font = MyFonts.GetSmallFont( Canvas.ClipX );
    Canvas.StrLen( "TEST", XL, YL );
    YPos = YL*4 + 8;
    if (PawnOwner.PlayerReplicationInfo.bIsSpectator) //|| bHideHUD || bHideFaces)
        XOffset = 0;
    //else
        //XOffset = FMax(0,FaceAreaOffset + 15*Scale + YPos);
    Canvas.SetOrigin(XOffset, FMax(30,YPos + 7*Scale));
    //=======================================================================
    //This is how far I want the string to go before it starts on the next line
    Canvas.SetClip( 425* Scale, Canvas.ClipY );
    Canvas.SetPos( 30, 0 );
    Canvas.DrawText( TypingPrompt, false );
    Canvas.SetOrigin( OldOrgX, OldOrgY );
    Canvas.SetClip( MyOldClipX, OldClipY );
}



/*
//=============================================================
simulated function DrawPortal(canvas Canvas)
{
    local Projectile projectile1, proj;
    local Pawn pawn1, p;
    local rotator CirclingRotation;

    projectile1 = None;

  // Pick the last found projectile (the newest one)
  foreach AllActors(class'projectile', proj)
    projectile1 = proj;

  pawn1 = None;
  foreach AllActors(class'Pawn', p)
    // If the pawn is not the player and is not a HorseFly
    // (portals using individual FlockPawns such as HorseFlies crash
    // Unreal for some reason).
    if (p != owner && !p.IsA('FlockPawn'))
      // pick the last found pawn (the newest one)
      pawn1 = p;

  // Setup the font
  Canvas.Reset();
  Canvas.Font = Canvas.MedFont;
  Canvas.DrawColor.r = 255;
  Canvas.DrawColor.g = 255;
  Canvas.DrawColor.b = 255;

  // Projectile cam
  if (projectile1 != None)
  {
    // Portal's starting X
    // (the number of pixels from the left side of the screen)
    Canvas.DrawPortal(442.5,

    // Portal's starting Y
    // (the number of pixels from the top of the screen)
    15,

    // height of the portal (30% of the total screen width)
    Canvas.SizeX*0.19,

    // width of the portal (30% of the total screen height)
    Canvas.SizeY*0.15,

    // the camera actor
    // it doesn't seem to make any difference what you put here,
    // as long as it is a valid actor
    self,

    // the location of the camera (40 units behind the projectile)
    projectile1.Location -80 * vector(projectile1.Rotation),

    // the rotation of the camera
    projectile1.Rotation,

    // the field of view angle of the camera (optional)
    135);

    // Display the title for the portal
    Canvas.SetPos(Canvas.SizeX*0.02, Canvas.SizeY*0.05);
    Canvas.DrawText("Projectile Cam");

    // Display the name of the projectile
    Canvas.SetPos(Canvas.SizeX*0.02, Canvas.SizeY*0.25);
    Canvas.DrawText(projectile1.name);
  }

}
*/

//======================================================================
//This is the master function for anything that gets drawn to the screen
simulated function PostRender( Canvas canvas )
{
    local float XL, YL, XPos, YPos, FadeValue;
    local string Message;
    local int M, i, j, k, XOverflow;
    local float OldOriginX, OldOriginY;
    local playerpawn pp;
    local float XScale, PickDiff;
    local float XLength;
    local texture T;
	

  //This function call sets up just about everything you need to draw
  //Tiles on the screen... pretty sweet :)
  HUDSetup( canvas );


  //===================================================================
  //Copied Straight from ChallengeHUD -- inheritance...
  //sometimes it's a blessing sometimes it's a bitch
  //===================================================================

    if ( (PawnOwner == None) || (PlayerOwner.PlayerReplicationInfo == None) )
        return;

    if ( bShowInfo )
    {
        ServerInfo.RenderInfo( Canvas );
        return;
    }

    Canvas.Font = MyFonts.GetSmallFont( Canvas.ClipX );
    OldClipX = Canvas.ClipX;
    OldOriginX = Canvas.OrgX;
        OldOriginY = Canvas.OrgY;
    // Master message short queue control loop.
    Canvas.Font = MyFonts.GetSmallFont( Canvas.ClipX );
    Canvas.StrLen("TEST", XL, YL);
    //=================================================
    //this is where I want to receive my messages
    Canvas.SetClip(425*Scale - 10, Canvas.ClipY);
    bDrawFaceArea = false;
        Canvas.SetOrigin( 30*Scale, 67*Scale );
    if ( !bHideFaces && !PlayerOwner.bShowScores && !bForceScores && !bHideHUD
            && !PawnOwner.PlayerReplicationInfo.bIsSpectator && (Scale >= 0.4) )
    {
        //DrawSpeechArea(Canvas, XL, YL);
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
	    //========================================================================================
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

    YPos = FMax(YL*4 + 8, 70*Scale);
    if ( bDrawFaceArea )
        DrawTalkFace( Canvas, 0, YPos );

    Canvas.DrawColor = WhiteColor;
    Canvas.SetClip(OldClipX, Canvas.ClipY);
    Canvas.SetOrigin(OldOriginX, OldOriginY);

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

    if (j > 0)
    {
        bDrawMessageArea = True;
        MessageFadeCount = 3;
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
  
  //END OF COPY
  //===================================================================
  canvas.SetOrigin(0, 0 );
  canvas.SetClip(canvas.ClipX, canvas.ClipY);

  if( !bHideHUD )
  {
    if ( !PawnOwner.PlayerReplicationInfo.bIsSpectator )
    {
      canvas.Style = Style;
      canvas.DrawColor = HUDColor;

      TileW = canvas.ClipX / 5.0;
      TileH = canvas.ClipY / 4.0;

      canvas.SetPos( 0, 0 );
      canvas.DrawTile( Texture'UTronHUD.HUD.HUD1x1', TileW, TileH, 0, 0, 256, 256 );

      canvas.SetPos( TileW, 0 );
      canvas.DrawTile( Texture'UTronHUD.HUD.HUD1x2', TileW, TileH, 0, 0, 256, 256 );

      canvas.SetPos( 2.0 * TileW, 0 );
      canvas.DrawTile( Texture'UTronHUD.HUD.HUD1x3', TileW, TileH, 0, 0, 256, 256 );

      canvas.SetPos( 3.0 * TileW, 0 );
      canvas.DrawTile( Texture'UTronHUD.HUD.HUD1x4', TileW, TileH, 0, 0, 256, 256 );

      canvas.SetPos( 4.0 * TileW, 0 );
      canvas.DrawTile( Texture'UTronHUD.HUD.HUD1x5', TileW, TileH, 0, 0, 256, 256 );

      canvas.SetPos( 4.0 * TileW, TileH );
      canvas.DrawTile( Texture'UTronHUD.HUD.HUD2x5', TileW, TileH, 0, 0, 256, 256 );

      canvas.SetPos( 0, 2.0 * TileH );
      canvas.DrawTile( Texture'UTronHUD.HUD.HUD3x1', TileW, TileH, 0, 0, 256, 256 );

      canvas.SetPos( 4.0 * TileW, 2.0 * TileH );
      canvas.DrawTile( Texture'UTronHUD.HUD.HUD3x5', TileW, TileH, 0, 0, 256, 256 );

      canvas.SetPos( 0, 3.0 * TileH );
      canvas.DrawTile( Texture'UTronHUD.HUD.HUD4x1', TileW, TileH, 0, 0, 256, 256 );

      canvas.SetPos( TileW, 3.0 * TileH );
      canvas.DrawTile( Texture'UTronHUD.HUD.HUD4x2', TileW, TileH, 0, 0, 256, 256 );

      canvas.SetPos( 4.0 * TileW, 3.0 * TileH );
      canvas.DrawTile( Texture'UTronHUD.HUD.HUD4x5', TileW, TileH, 0, 0, 256, 256 );

      //=====================================================
      //testing HUDText
      //Setting texture color
      Canvas.DrawColor = GreenColor;
      canvas.SetPos( 3.62 * TileW, 0.58 * TileH );
      canvas.DrawIcon( Texture'UTronHUD.HUDText.PowerCycles', Scale * (TileH / 256.0) );
      //=====================================================

      // Draw Ammo
      if ( !bHideAmmo )
    DrawAmmo(Canvas);

     // Draw Health/Armor status
    DrawStatus(Canvas);

            // Display Weapons
            if ( !bHideAllWeapons )
                DrawWeapons(Canvas);
            else if ( Level.bHighDetailMode
                    && (PawnOwner == PlayerOwner) && (PlayerOwner.Handedness == 2) )
            {


    if (Crosshair>=CrosshairCount) Return;
    if ( Canvas.ClipX < 512 )
        XScale = 0.5;
    else
        XScale = FMax(1, int(0.1 + Canvas.ClipX/640.0));
    PickDiff = Level.TimeSeconds - PickupTime;
    if ( PickDiff < 0.4 )
    {
        if ( PickDiff < 0.2 )
            XScale *= (1 + 5 * PickDiff);
        else
            XScale *= (3 - 5 * PickDiff);
    }
    XLength = XScale * 64.0;

    Canvas.bNoSmooth = False;
    if ( PlayerOwner.Handedness == -1 )
        Canvas.SetPos(0.503 * (Canvas.ClipX - XLength), 0.504 * (Canvas.ClipY - XLength));
    else if ( PlayerOwner.Handedness == 1 )
        Canvas.SetPos(0.497 * (Canvas.ClipX - XLength), 0.496 * (Canvas.ClipY - XLength));
    else
        Canvas.SetPos(0.5 * (Canvas.ClipX - XLength), 0.5 * (Canvas.ClipY - XLength));
    Canvas.Style = ERenderStyle.STY_Translucent;
    Canvas.DrawColor = 15 * CrosshairColor;

    T = CrossHairTextures[Crosshair];
    if( T == None )
        T = LoadCrosshair(Crosshair);

    Canvas.DrawTile(T, XLength, XLength, 0, 0, 64, 64);
    Canvas.bNoSmooth = True;
    Canvas.Style = Style;
    
}

            }

      // Display Frag count
      if ( !bAlwaysHideFrags && !bHideFrags )
        DrawFragCount(Canvas);
	
	//Draw aimer 
	//Aimer(Canvas);

      // Team Game Synopsis
      if ( !bHideTeamInfo )
        DrawGameSynopsis(Canvas);

      // Display Identification Info
      if ( PawnOwner == PlayerOwner )
        DrawIdentifyInfo(Canvas);

      if ( HUDMutator != None )
        HUDMutator.PostRender(Canvas);
    
//============================================
//another ugly hack to test the time messages

if ( (PlayerOwner.GameReplicationInfo != None) && (PlayerPawn(Owner).GameReplicationInfo.RemainingTime > 0) )
        {
            if ( UTronTimeMessageClass == None )
                UTronTimeMessageClass = class<UTronCriticalEventPlus>(DynamicLoadObject("UTron.UTronTimeMessage", class'Class'));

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

//end ugly hack
//==========================================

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


simulated function TellTime(int num)
{
    PlayerOwner.ReceiveLocalizedMessage( UTronTimeMessageClass, Num );
}

simulated function DrawCrossHair( canvas canvas, int X, int Y){ }

defaultproperties
{
      TeamIcon(0)=None
      TeamIcon(1)=None
      TeamIcon(2)=None
      TeamIcon(3)=None
      TeamColor(0)=(R=255,G=0,B=0,A=0)
      TeamColor(1)=(R=0,G=128,B=255,A=0)
      TeamColor(2)=(R=0,G=255,B=0,A=0)
      TeamColor(3)=(R=255,G=255,B=0,A=0)
      AltTeamColor(0)=(R=200,G=0,B=0,A=0)
      AltTeamColor(1)=(R=0,G=94,B=187,A=0)
      AltTeamColor(2)=(R=0,G=128,B=0,A=0)
      AltTeamColor(3)=(R=255,G=255,B=128,A=0)
      DEBUG=False
      UTronTimeMessageClass=None
      Player=None
      Fonts=None
      ScaleX=0.000000
      ScaleY=0.000000
      bTeamBeacon=False
      mMinScale=0.000000
      mMaxScale=0.000000
}
