// ====================================================================
//  Class:  UTron.UTronHUD
//  Parent: Botpack.ChallengeTeamHUD
//			-=ViRTUAL INTERACTiVE=-
//  This is a uscript class created for the UTron Project. Some code
//  has been added to or donated by community coders and integrated
//  by the UTron team coders - KennyLives, Malaclypse, LedZep
//
//  Special Thanks to -
//  Mr. Self Destruct, Dalai, POSTaL, SPencer(mb10), PlanetUnreal and
//  it's hosted sites, Chimeric, BeyondUnreal, Numerous forums and more...
//
//  Thank you for all the help
//
// ====================================================================
//  UTronHUD - Base UTron HUD
// ====================================================================
class UTronHUD extends ChallengeTeamHUD Config(UTronUser);


// TODO (pickups)
// add functionality to other weapons

//-------------------------------------------//
//======Team Icon Textures==================================================
//#exec TEXTURE IMPORT FILE=TEXTURES\TeamN.PCX NAME=I_TeamN MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=TEXTURES\TeamB_01.pcx NAME=TeamB MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=TEXTURES\TeamR_01.pcx NAME=TeamR MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=TEXTURES\TeamG_01.pcx NAME=TeamG MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=TEXTURES\TeamY_01.pcx NAME=TeamY MIPS=OFF FLAGS=2

/*
//======Radar Textures==================================================
#exec TEXTURE IMPORT FILE=Textures\radar.pcx NAME=radar MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\good_blip.pcx NAME=good_blip MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\bad_blip.pcx NAME=bad_blip MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\proj_blip.pcx NAME=proj_blip MIPS=OFF FLAGS=2

//team blips
#exec texture IMPORT FILE=Textures\blipR.pcx NAME=blipR MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\blipB.pcx NAME=blipB MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\blipG.pcx NAME=blipG MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\blipY.pcx NAME=blipY MIPS=OFF FLAGS=2

//team Disc blips
#exec TEXTURE IMPORT FILE=Textures\blipDiscR.pcx NAME=blipDiscR MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\blipDiscB.pcx NAME=blipDiscB MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\blipDiscG.pcx NAME=blipDiscG MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\blipDiscY.pcx NAME=blipDiscY MIPS=OFF FLAGS=2
*/	//-------------------------------------------//



#exec TEXTURE IMPORT NAME=FacePanel0_ FILE=TEXTURES\FacePanel0_.PCX //GROUP="FacePanel" MIPS=OFF
#exec TEXTURE IMPORT NAME=FacePanel1_ FILE=TEXTURES\FacePanel1_.PCX //GROUP="FacePanel" MIPS=OFF
#exec TEXTURE IMPORT NAME=FacePanel2_ FILE=TEXTURES\FacePanel2_.PCX //GROUP="FacePanel" MIPS=OFF
#exec TEXTURE IMPORT NAME=FacePanel3_ FILE=TEXTURES\FacePanel3_.PCX //GROUP="FacePanel" MIPS=OFF
#exec TEXTURE IMPORT NAME=FacePanel1a_ FILE=TEXTURES\FacePanel1a_.PCX //GROUP="FacePanel" MIPS=OFF
#exec TEXTURE IMPORT NAME=FacePanel2a_ FILE=TEXTURES\FacePanel2a_.PCX //GROUP="FacePanel" MIPS=OFF
#exec TEXTURE IMPORT NAME=FacePanel3a_ FILE=TEXTURES\FacePanel3a_.PCX //GROUP="FacePanel" MIPS=OFF
#exec TEXTURE IMPORT NAME=FacePanel1b_ FILE=TEXTURES\FacePanel1b_.PCX //GROUP="FacePanel" MIPS=OFF
#exec TEXTURE IMPORT NAME=FacePanel2b_ FILE=TEXTURES\FacePanel2b_.PCX //GROUP="FacePanel" MIPS=OFF
#exec TEXTURE IMPORT NAME=FacePanel3b_ FILE=TEXTURES\FacePanel3b_.PCX //GROUP="FacePanel" MIPS=OFF

//----Status Bar Textures----------------------------------------
#exec TEXTURE IMPORT FILE=Textures\Bars.pcx MIPS=OFF NAME=TwoBars

#exec TEXTURE IMPORT FILE=Textures\UTronXhair003_targeting.pcx NAME=UTronXhair003_targeting
#exec TEXTURE IMPORT FILE=Textures\UTronXhair003_targetlocked.pcx NAME=UTronXhair003_targetlocked

//#exec TEXTURE IMPORT FILE=Textures\TargetRectile.pcx NAME=TargetRectile
//#exec TEXTURE IMPORT FILE=Textures\GoldBar.pcx NAME=GoldBar

#exec OBJ LOAD FILE=UTronHUD.utx PACKAGE=UTronHUD
#exec OBJ LOAD FILE=LadrStatic.utx PACKAGE=Botpack.LadrStatic

#exec TEXTURE IMPORT FILE=Textures\UTronXhair003_targeting.pcx NAME=UTronXhair003_targeting
#exec texture IMPORT FILE=Textures\UTronXhair003_targetlocked.pcx NAME=UTronXhair003_targetlocked
#exec texture IMPORT FILE=Textures\DotOutline.bmp name=IconOutline
#exec texture IMPORT FILE=Textures\Outline.bmp name=DockOutline
#exec texture IMPORT name=PHIcon FILE=Textures\Placeholdericon.bmp
// inventory manipulation stuff below



var class<UTronCriticalEventPlus> UTronTimeMessageClass;

var color LightCyanColor, SilverColor, BronzeColor;
var bool DEBUG;

var localized string PlayerString, FragsString, DeathsString, PingString;
var localized string TimeString, LossString, FPHString;


var  UTronTournamentPickup stash[16];
var  UTronTournamentPickup dock[3];
var int FirstStashItem;
var int NumStashItems;
var bool bDebug, bNoPlaceholders;

// vars to control on screen display of stash
var() float stashx,stashy,StashIconScale,StashGrout,DockY;
var() int stashwidth;
var color SafePickup,Unsafepickup;
var float dockpulse;
var int dockpulsedir;

// vars to add floating crosshair
var() vector    PlayerViewOffset;   	// Offset from view center.
var   float     Angle;
var   float     Angle2;
var   vector    TargetBlip;
var   vector    TargetBlip2;
var LDot LD;
var LDot LD2;

var bool bHideAimer,bHideStash;		   // they hide things ;)

var float ScaleX, ScaleY;		       // Entire hud is scaled by 1024x768

var discflying disc;
var PlayerPawn Player;

// vars to chat area
var FontInfo Fonts;

// vars for hudstatic fx for low energy levels
var float flickertime;


exec function ShrinkHUD()
{
   SaveConfig();
}
//--------
/*
simulated function DrawGameSynopsis(Canvas Canvas)
{
	local TournamentGameReplicationInfo GRI;
	local int i;

	GRI = TournamentGameReplicationInfo(PlayerOwner.GameReplicationInfo);
	if ( GRI != None )
		for ( i=0 ;i<4; i++ )
			DrawTeam(Canvas, GRI.Teams[i]);
}

simulated function DrawTeam(Canvas Canvas, TeamInfo TI)
{
	local float XL, YL;

	if ( (TI != None) && (TI.Size > 0) )
	{
	Canvas.Font = MyFonts.GetHugeFont( 1024.0 );
	Canvas.DrawColor = TeamColor[TI.TeamIndex];
	Canvas.SetPos(ScaleX, ScaleY - (336 + 128 * TI.TeamIndex));

	Canvas.DrawIcon(TeamIcon[TI.TeamIndex], Scale);
	Canvas.StrLen(int(TI.Score), XL, YL);
	Canvas.SetPos(ScaleX - XL, ScaleY - (336 + 128 * TI.TeamIndex)+ ((64 * ScaleY) - YL)/2 );

	Canvas.DrawText(int(TI.Score), false);
	}
}*/
//----------


simulated function postbeginplay()
{
	local int i;
	local canvas canvas;
	local float StashOffset;

	ScaleX = canvas.ClipX / 1024.0;
    ScaleY = 768.0 / 768.0;

	//StashOffset = HUDScale * Canvas.ClipX;//------------------

    if ( Level.NetMode != NM_Standalone )
        MOTDFadeOutTime = 350;
	MyFonts = FontInfo(spawn(Class<Actor>(DynamicLoadObject(FontInfoClass, class'Class'))));
	SetTimer(1.0, True);
	ServerInfo = Spawn(ServerInfoClass, Owner);
	//Stash
 	StashIconScale=StashIconScale*HUDScale;
	StashGrout=StashGrout*HUDScale;
 	StashX=StashX*HUDScale;
 	StashY=StashY*HUDScale;
 	DockY=DockY*HUDScale;

	//-------------------------------------------------
    //StashX = StashX * (Canvas.ClipX /1024.0)-StashX;
    //StashY = StashY * (Canvas.ClipX /768.0)-StashY;
    //-------------------------------------------------

	if ( (PlayerPawn(Owner).GameReplicationInfo != None)
		&& (PlayerPawn(Owner).GameReplicationInfo.RemainingTime > 0) )
		UTronTimeMessageClass = class<UTronCriticalEventPlus>(DynamicLoadObject("UTron.UTronTimeMessage", class'Class'));
	ServerInfo = Spawn(ServerInfoClass, Owner);

}

final function vector CalcDrawOffset()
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

function Aimer(canvas canvas)
{
	local actor Other;

      	local actor TargetedActor, tempactor;
      	local vector X, Y, Z, StartTrace, EndTrace, HitLocation, HitNormal, Dir, Ldot1pos;
      	local float v;
      	local float Dist;
    	local Pawn P;
    	local int XPos, YPos;
    	local float XScale;
    	local PlayerReplicationInfo PRI;
    	local rotator temprot;

	if (pawn(Owner) == None)
          	return;

	if ( Pawn(Owner).IsInState('FeigningDeath') )
         {
               LD.Destroy();
               LD2.Destroy();
         }

	StartTrace = Pawn(Owner).Location + CalcDrawOffset();
    EndTrace = StartTrace + vector(Pawn(Owner).ViewRotation) * 500;
    TargetedActor = Trace(HitLocation, HitNormal, EndTrace, StartTrace, True);

        if(targetedactor == none) hitlocation=endtrace;
       // if it's too far away then bring it back to 500 uu's away
        if(vsize(hitlocation-starttrace) > 500)
           {
             // compensate for actual view position if we're in behindview mode
             if(playerpawn(owner)!=none&&pawn(owner).bBehindview)
                PlayerPawn(owner).PlayerCalcView(TempActor, StartTrace,temprot );
             Ldot1pos = 500*(normal(hitlocation-starttrace))+starttrace;
           }
        else Ldot1Pos=Hitlocation;

        if(LD == none)
        	LD = Spawn(Class'LDot');
        LD.SetLocation(Ldot1Pos);

   // need to replace this with a team texture assignment or similar  LD.Canvas.DrawColor = HUDColor;

        if(TargetedActor!=none && TargetedActor.IsA('Pawn')) //**Verify that the actor is a Pawn**
        {
        	Angle += 0.20;
                TargetBlip.x = TargetedActor.Location.x;// + cos(angle) * (TargetedActor.CollisionRadius+5);
                TargetBlip.y = TargetedActor.Location.y;// + sin(angle) * (TargetedActor.CollisionRadius+5);
                TargetBlip.Z = TargetedActor.Location.z;

                LD.Setlocation(TargetBlip);
        	LD.bLockedOnTarget = true;
        	//Canvas.Drawcolor = HUDcolor;
		LD.SetDisplayProperties(STY_Normal, Texture'UTronXhair003_targetlocked', true, false);
        }

        else
        {
        	LD.bLockedOnTarget = false;
                //Canvas.Drawcolor = HUDcolor;
		LD.SetDisplayProperties(STY_Normal, Texture'UTronXhair003_targeting', true, false);
        }

	if(LD2 == none)
	    LD2 = Spawn(Class'LDot');
    LD2.SetLocation(HitLocation);

        if(TargetedActor!=none &&TargetedActor.IsA('Pawn'))
        {

       	Angle2 += 0.20;
        TargetBlip2.x = TargetedActor.Location.x - cos(angle2)  * (TargetedActor.CollisionRadius+30);
        TargetBlip2.y = TargetedActor.Location.y - sin(angle2)  * (TargetedActor.CollisionRadius+30);
        TargetBlip2.Z = TargetedActor.Location.z;
		LD2.Setlocation(TargetBlip2);
        }

}


//---------------------
//ugly weapon's hack
simulated function DrawWeapons(Canvas Canvas)
{
    local Weapon W, WeaponSlot[11];
    local inventory Inv;
    local int i, j, BaseY, BaseX, Pending, WeapX, WeapY;
    local float AmmoScale, WeaponOffset, WeapScale, WeaponX, TexX, TexY;

    ScaleX = canvas.ClipX / 1024.0;
    ScaleY = canvas.ClipY / 768.0;

	//BaseX = canvas.ClipX / 1024.0;
	//BaseY = canvas.ClipY / 768.0;

	WeapScale = WeaponScale * Scale;
	WeaponOffset = 0.1 * HUDScale * WeaponScale * Canvas.ClipX;

	Canvas.Style = Style;

    BaseX = 0.5 * (Canvas.ClipX - HudScale * WeaponScale * Canvas.ClipX);
    BaseX = canvas.ClipX / 1024.0;
    WeapScale = WeaponScale * Scale;
    Canvas.Style = Style;
    BaseY = Canvas.ClipY - 870 * WeapScale;
    WeaponOffset = 0.149 * HUDScale * WeaponScale * Canvas.ClipX;

    if ( PawnOwner.Weapon != None )
    {

        W = PawnOwner.Weapon;
        if ( (Opacity > 8) || !Level.bHighDetailMode )
            Canvas.Style = ERenderStyle.STY_Normal;
        WeaponX = BaseX + (W.InventoryGroup - 1) * WeaponOffset;

	Canvas.CurX = WeaponX;
        Canvas.CurY = BaseY;

        Canvas.DrawColor = HUDColor;
        Canvas.Style = ERenderStyle.STY_Translucent;
    //-------------------------------
    // RB first wrap all disc related stuff in a check to see if weapon is a disc
    // otherwise there will be a pile of accessed nones every frame when not using a disc
    // the variable 'disc' is set by the disc projectile when launched
   	if(w.isa('deadlydisc') )
      	{

      	// log(" //RB now either the disc is launched or not:");
	if(deadlydisc(w).bDiscaway && disc !=none)
        {
            // log(" //RB if disc is launched check for further status disc = "@disc@"seek ="@disc.seektarget);
             // disc=deadlydisc(w).disc;
             if(disc.seektarget==owner)
                {
                  // log(" // RB if it's returning it could be because it was blocked");
                  if(disc.bBlocked) // yep, that's a new variable... I forgot to put it in the disc before :-)
                    {
                    // RB if it was blocked it could be hostile
                    if(disc.bHostile)
                     {
                       //RB draw hostile return icon
                       Canvas.DrawColor = HUDcolor;
                       Canvas.DrawIcon(Texture'UTronHUD.Icons.hud_ico_disc_slapped1', WeapScale*1.5);
		       //playsound(sound'utronaivoice.aialertalert')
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
           	// log("  // RB it's not returning so draw normal disc away icon");
                Canvas.DrawColor = HUDcolor;
                Canvas.DrawIcon(Texture'UTronHUD.Icons.HUD_ICO_DISC_TOSS', WeapScale*1.5);
        	}
           	}
         	else
        	{
            	// if we're here then disc isn't away
      		// log("  // maybe we have a target acquired... charge = "@deadlydisc(pawnOwner.weapon).charge);
            	if(deadlydisc(pawnOwner.weapon).lockedTarget!=none)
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
    //===========================
        else
        Canvas.DrawIcon(W.StatusIcon, WeapScale*1);
        //Canvas.DrawColor = GoldColor;
        Canvas.CurX = WeaponX + 14 * WeapScale;
        Canvas.CurY = BaseY + 4 * WeapScale;
        Canvas.Style = Style;

	if ( W.InventoryGroup == 10 )
	WeaponSlot[W.InventoryGroup] = W;
        Canvas.CurX = WeaponX;
        Canvas.CurY = BaseY;

    }
    if ( Level.bHighDetailMode && (PawnOwner.PendingWeapon != None) )
    {
        Pending = PawnOwner.PendingWeapon.InventoryGroup;
        Canvas.CurX = BaseX + (Pending - 1) * WeaponOffset - 34 * WeapScale;
        Canvas.CurY = Canvas.ClipY - 96 * WeapScale;
        Canvas.Style = ERenderStyle.STY_Translucent;
        Canvas.DrawColor = GoldColor;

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
}
//end ugly weapon's hack
//===========================

simulated function bool AddToStash( UtronTournamentPickup pup )
{
if (NumStashItems >= 16)
  {
     log(" *Stash*  Stash overflow! attempting to add pickup "$pup);
     NumStashItems=16;
     return(false);
   }
Stash[NumStashItems]=pup;
pup.stashslot = NumStashItems;
NumStashItems ++;
if(bDebug)log("  *stash* item added to stash OK: item, numitems"$pup$","$NumStashItems);
return(true);
}


simulated function RemoveFromStash ( UtronTournamentPickup pup)
{
local int i,NewNumStashitems;
local bool gotit;

gotit=false;
NewNumStashItems=NumStashItems;
for(i=0;i<=NumStashItems-1;i++)
 {
   if (stash[i] == pup)
     {
       gotit=true;
       NumStashItems --;
     }
   if (gotit )
      {
        if(stash[i+1]!=none )
          {
            Stash[i] = Stash[i+1];
            stash[i].stashslot = i;
          }
      }
 }
// NumStashItems = NewNumStashItems;
}


simulated function mapstashitem(out float x, out float y, int i, canvas canvas)
{
// converts stash item number i into coordinates on screen
// currently trying a 'stack em up' mapping
local float f;

X= StashX + ( i % stashwidth)*((32+stashgrout)*hudscale);
Y= StashY - ((i/stashwidth)* ((32+stashgrout)*hudscale)) ;
//log(" *HUD* X Y i "@x@y@i);
}


simulated function drawstash(canvas canvas)
{
local int i,index;
local color tempdrawcolour;
local float X,Y;
// draw borders for three active positions
for(i=0;i<3;i++)
  {
    canvas.SetPos(( StashX) + i * (32 * StashIconScale + StashGrout)-(16*hudscale),StashY-(17*HudScale));
    canvas.DrawIcon(texture'iconoutline',StashIconScale);

  }

for( i=0; i<NumStashItems; i++)
  {
    index=(FirstStashItem + i )% NumStashItems ;
    mapstashitem(x,y,i,canvas);
    canvas.SetPos(x,y);
    if(stash[index].dockslot <0) canvas.DrawIcon(stash[index].Icon , StashIconScale);
    else
       {
         tempdrawcolour=canvas.DrawColor;
         canvas.DrawColor=canvas.DrawColor*0.25; //dim docked items in stash display
         canvas.DrawIcon(stash[index].Icon , StashIconScale);
         canvas.DrawColor=tempdrawcolour;
       }
    canvas.CurX = canvas.CurX+Stashgrout;
  }

}



simulated function drawdock(canvas canvas)
{
local int i;
local color hudcolour;

hudcolour=canvas.DrawColor;
for(i=0;i<3;i++)
  {
    canvas.SetPos((StashX) + i * ((32 * StashIconScale) + StashGrout)-(16*HUDscale),DockY-(17*HUDScale));
    canvas.DrawIcon(texture'DockOutline',StashIconScale);
  }

  canvas.SetPos(StashX,DockY);

for(i=0;i<3;i++)
  {
   if(dock[i]!=none)
     {
       if(dock[i].Ambient_Energy_Drain >0)
        {
          if(dock[i].bSafepickup) canvas.DrawColor=SafePickup;
          else canvas.DrawColor=UnsafePickup;
          canvas.DrawColor=canvas.DrawColor*dockpulse;
        }
       canvas.DrawIcon(dock[i].icon,StashIconScale);
       canvas.DrawColor=hudcolour;
     }
   else canvas.CurX+=32*StashIconScale;
   canvas.CurX = canvas.CurX+Stashgrout;
  }

}



exec function scrollstash(int direction)
{
	FirstStashItem = FirstStashItem + direction;
	if (FirstStashItem <0) FirstStashItem = NumStashItems-1;
	if (FirstStashItem == NumStashItems) FirstStashItem=0;
	if(bDebug) log(" *hud* setting first stash item = "$FirstStashItem);
	PlaySound(sound'UTronMedia1.SFX.SFXClick',,10,,,);
}



exec function dockit(int slot)
{
	local int stashaddress;
	local UtronTournamentPickup item;

    if (slot < 0 || slot >= 3 || numstashitems <= 0) return;

	if(dock[slot] != none)
   	{
    	if(bdebug) log(" dockslot occupied, undocking, slot ="$slot);
     		undockit(slot);
   	}
		stashaddress=slot;
		stashaddress=(firststashitem+stashaddress)% numstashitems;
		if(stash[stashaddress] == none )
   		{
     			if(bdebug)log(" *dock* illegal dock attempt, slot = "$slot$" Stashaddress = " $stashaddress$" numitems = "$numstashitems);
     		return;
   		}
			if(bDebug)log(" *dock* attempting to dock slot "$slot$" address is "$stashaddress);
			if(bdebug)log(" *dock* item is a "$stash[stashaddress]);

			item=stash[stashaddress];
			if(item.dockslot !=-1)
  			{
  			if(Bdebug)log(" *dock* already docked!! aborting");
    		return;
  			}
		if(item.bSafePickup && item.ambient_energy_drain >0 && pawn(owner).Health <= item.DeactivateThreshold)
  		{
    		if(bdebug) log(" *dock* unsafe docking attempted! ");
    		// play message or sound here
    		return;
  		}
		dock[slot]=item;
		utrontournamentplayer(owner).serversetdockslot(item, slot);
		item.dockslot = slot;
	if(bNoPlaceholders) RemoveFromStash(item);
	if(bDebug) log(" *dock* pickup docked OK, item = "$item$" Dockslot = "$item.dockslot);
	PlaySound(sound'UTronMedia1.SFX.SFXClickclick',,10,,,);
}



exec function undockit(int slot)
{
    if (slot < 0 || slot >= 3) return;
	if(dock[slot]==none) return;
	utrontournamentplayer(owner).serversetdockslot( dock[slot], -1);

	// replication from server in pickup not working so setting it locally here for now
	dock[slot].dockslot=-1;
	if(bNoPLaceHolders) addtostash(dock[slot]);
	dock[slot]=none;
	PlaySound(sound'UTronMedia1.SFX.SFXClickclick',,10,,,);
}

exec function undockall()
{
	undockit(1);
	undockit(2);
	undockit(0);
	if(!owner.isinstate('dying')) PlaySound(sound'UTronMedia1.SFX.SFXwhoosh',,10,,,);
}

simulated function DrawStatus(Canvas Canvas)
{
    local float StatScale, ChestAmount, ThighAmount, H1, H2, X, Y, DamageTime, W, H, Value, MaxValue; //testing after DamagTime val
    Local int ArmorAmount,CurAbs,i;
    Local inventory Inv,BestArmor;
    local bool bChestArmor, bShieldbelt, bThighArmor, bJumpBoots, bHasDoll;
    local Bot BotOwner;
    local UTronTournamentPlayer TPOwner, POwner;
    local texture Doll, DollBelt, DollArmor;


    ScaleX = canvas.ClipX / 1024.0;
    ScaleY = canvas.ClipY / 768.0;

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
            //X = Canvas.ClipX - 1250 * StatScale;
            X = Canvas.ClipX - 1024 * StatScale;
            if (PawnOwner.DamageScaling > 2.0)
                Canvas.DrawColor = PurpleColor;
            else
                Canvas.DrawColor = HUDColor;
            //Position for Doll
            Canvas.SetPos(10* ScaleX, 10*StatScale);
            Canvas.DrawTile(Doll, 128*StatScale, 256*StatScale, 0, 0, 128.0, 256.0);
            Canvas.DrawColor = HUDColor;
            if ( bShieldBelt )
            {
                Canvas.Style = ERenderStyle.STY_Translucent;
                Canvas.DrawColor = CyanColor;
                canvas.SetPos( -0.175* canvas.SizeX/5.0, -46* StatScale);
        	Canvas.DrawIcon(DollBelt, StatScale);

            }
            if ( bChestArmor )
            {
                ChestAmount = FMin(0.01 * ChestAmount,1);
                Canvas.DrawColor = HUDColor * ChestAmount;
                Canvas.SetPos(ScaleX+ 7, 7*StatScale);
        	Canvas.DrawTile(Doll, 128* StatScale, 64* StatScale, 128, 0, 128, 64);

            }
            if ( bThighArmor )
            {
                ThighAmount = FMin(0.02 * ThighAmount,1);
                Canvas.DrawColor = HUDColor * ThighAmount;
                Canvas.SetPos(ScaleX+ 7.5, 77* StatScale);
                Canvas.DrawTile(Doll, 128* StatScale, 64* StatScale, 128, 64, 128, 64);

            }
            if ( bJumpBoots )
            {
                Canvas.DrawColor = HUDColor;
                Canvas.SetPos(ScaleX+ 7, 140* StatScale);
                Canvas.DrawTile(Doll, 128* StatScale, 64* StatScale, 128, 128, 128, 64);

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
                        //This is our HUDfx or HUDstatic as I like to call it
                        canvas.SetPos( 0, 0 );
                        Canvas.DrawIcon(Texture'Botpack.LadrStatic.Static_a00', FMax(Canvas.ClipX, Canvas.ClipY)/256.0);
            	    }
                }
            }
        }
    }
  //TESTING
    Canvas.DrawColor = HUDColor;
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

    Canvas.DrawColor = WhiteColor;
    DrawBigNum(Canvas, Max(0, PawnOwner.Health), 170 * ScaleX, 30*ScaleY, 1);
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
    //Position for Armor
    //DrawBigNum(Canvas, Min(150,ArmorAmount), X + -180 * Scale, Y + 32 * Scale, 1);

    //Testing HUD bars
    POwner = UTronTournamentPlayer(Owner);  // We need to make sure we're dealing with a player here,
                                    // because not all Owners have health

    if (POwner != None) for( Inv=POwner.Inventory; Inv!=None; Inv=Inv.Inventory )
    {
            if (Inv.bIsAnArmor)
            {
            ArmorAmount += Inv.Charge;
            }
        else
            {
                i++;
                if ( i > 100 )
                break; // can occasionally get temporary loops in netplay
            }
     }

  if ( !bHideStatus )
  {
    Canvas.Style = ERenderStyle.STY_Translucent;
    Canvas.DrawColor = HUDcolor;
    //Yup, it's the two bars HUD tut from chimeric, thanks guys
    //Canvas.SetPos( 110* ScaleX, 30*ScaleY);
    //Canvas.DrawTile(Texture'TwoBars', 8, 128*(POwner.Health/10)/251, 16, 0, 16.0, 128.0);

    Canvas.SetPos( 15* ScaleX, 15*ScaleY);
    //Canvas.DrawTile(Texture'TwoBars', 90, 400*ArmorAmount/750, 0, 0, 16.0, 144.0); //Botpack.ShaneFX.Health.Bluestuff
    Canvas.DrawTile(Texture'Botpack.ShaneFX.Health.Bluestuff', 90*ScaleX, 350*ArmorAmount/750*ScaleY, 0, 0, 16*ScaleX, 144*ScaleY);
  }

}

//======================================================================
//This is the master function for anything that gets drawn to the screen
simulated function PostRender( Canvas canvas )
{
    local float XL, YL, XPos, YPos, FadeValue;
    local string Message;
    local int M, i, j, k, XOverflow;
    local float OldOriginX, OldOriginY;

    //====================================================================
    //Copied Straight from ChallengeHUD
    //This function call sets up just about everything you need to draw
    //Tiles on the screen... pretty sweet :) mb10
    ScaleX = canvas.ClipX / 1024.0; //this is what I've decided scale the entire hud by.
    ScaleY = canvas.ClipY / 768.0;  //entire hud by. Thanks to Dalai for the tip ;-)

    HUDSetup( canvas );

    //cutNcopy from CHallenge HUD
    if ( (PawnOwner == None) || (PlayerOwner.PlayerReplicationInfo == None) )
		return;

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
	Canvas.SetClip(600 * ScaleX /*- 10*/, Canvas.ClipY);

	bDrawFaceArea = false;

	if ( !PlayerOwner.bShowScores && !bForceScores && !PawnOwner.PlayerReplicationInfo.bIsSpectator && (Scale >= 0.4) )
	{
		DrawSpeechArea(Canvas, XL, YL);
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
			Canvas.SetPos(6, (680*ScaleY) + YL * YPos);//this is where I want to receive my messages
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

	if (j > 0)
	{
		bDrawMessageArea = True;
		MessageFadeCount = 2;
	}
	else
		bDrawMessageArea = false;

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

/*	//still need to work out locklevel crosshairs

	if ( !PlayerOwner.bBehindView && (PawnOwner.Weapon != None) && (Level.LevelAction == LEVACT_None) )
	{
		Canvas.DrawColor = WhiteColor;
		PawnOwner.Weapon.PostRender(Canvas);
		if ( !PawnOwner.Weapon.bOwnsCrossHair )
			DrawCrossHair(Canvas, 0,0 );
	}
*/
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
	//END COPY
	//----------------------------

	// Display MOTD
	if ( MOTDFadeOutTime > 0.0 )
		DrawMOTD(Canvas);

if( !bHideHUD )
  {
    if ( !PawnOwner.PlayerReplicationInfo.bIsSpectator )
    {
      canvas.Style = Style;
      canvas.DrawColor = HUDColor;
      //=====================================================
  /*    Canvas.DrawColor = HUDColor;
      canvas.SetPos( 5* ScaleX, 180* ScaleY );
      canvas.DrawIcon( Texture'UTronHUD.HUDText.Subroutines', Scale );

      Canvas.DrawColor = HUDColor;
      canvas.SetPos( 250* ScaleX, 5* ScaleY );
      canvas.DrawIcon( Texture'UTronHUD.HUDText.PowerCycles', Scale );

      Canvas.DrawColor = HUDColor;
      canvas.SetPos( 775* ScaleX, 5* ScaleY );
      canvas.DrawIcon( Texture'UTronHUD.HUDText.HighScore', Scale );

      Canvas.DrawColor = HUDColor;
      canvas.SetPos( 1325* ScaleX, 5* ScaleY );
      canvas.DrawIcon( Texture'UTronHUD.HUDText.PlayerScore', Scale );   */
      //=====================================================
      //---------------------------------
      //Aimer
      //Aimer(Canvas);

      // Draw Ammo
      if ( !bHideAmmo )
      DrawAmmo(Canvas);

      //Draw Health/Armor status
      DrawStatus(Canvas);

      // Display Weapons
      if ( !bHideAllWeapons )
                DrawWeapons(Canvas);

      // Display Frag count
      if ( !bAlwaysHideFrags && !bHideFrags )
        	DrawFragCount(Canvas);

      // Team Game Synopsis
      if ( !bHideTeamInfo )
        	DrawGameSynopsis(Canvas);

      // Display Identification Info
      if ( PawnOwner == PlayerOwner )
        	DrawIdentifyInfo(Canvas);

      // Draw leading player
		drawleader(canvas);

     // Display Life count
     		DrawLifeCount(Canvas);

     // Display DrawTeam
     		//DrawTeam(Canvas);

    // draw pickup stash and dock
    // 		drawstash(canvas);
    //        drawdock(canvas);
    //Next HUD mutator
    if ( HUDMutator != None )
        	HUDMutator.PostRender(Canvas);
    if(!bHideStash)
    {
     drawstash(canvas);
     drawdock(canvas);
    }
  //drawweapons(canvas);
   if(!bHideAimer) Aimer(canvas);

     }
  }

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
    if ( PlayerOwner.Player.Console.bTyping )
		DrawTypingPrompt(Canvas, PlayerOwner.Player.Console);
		DrawSpeechArea( Canvas, XL, YL );
    //Super.PostRender(Canvas);  //Commented out to force typing prompt to the drawspeach area
    // draw any noise etc resulting from low energy levels
    drawhealthfx(canvas, playerowner);
}

//////////////////////////////////////////////////////////////////////////////////////////////////////


simulated function DrawHealthFX(canvas canvas, playerpawn playerowner)
{
 // draw increasing amounts of noise as health approaches critical levels

 local float percenthealth;
 percenthealth = float(playerowner.Health)/playerowner.default.health * 100.0;
 if(percenthealth <= 20)
   {
     if(flickertime > rand(percenthealth)) //increase frequency of flicker as health goes down
       {
        flickertime = 0;
        if(rand(20) > percenthealth)  // increase chance of flicker happening as health goes down
          {
           canvas.Style = Style;
           canvas.DrawColor = HUDColor;
           //This is our HUDfx or HUDstatic as I like to call it
           canvas.SetPos( 0, 0 );
           Canvas.DrawIcon(Texture'Botpack.LadrStatic.Static_a00', FMax(Canvas.ClipX, Canvas.ClipY)/256.0);
          }
        }
   }
}


simulated function tick( float deltatime)
{
 flickertime += deltatime;
 dockpulse += deltatime*dockpulsedir;
 if(dockpulse > 1.0)
   {
    dockpulsedir=-1;
    DockPulse=1;
   }
 if(dockpulse < 0.05)
   {
    dockpulsedir=1;
    DockPulse=0.05;
   }
 if(pawn(owner).isinstate('dying'))
 {
   undockall();
   numstashitems=0;
 }
 super.Tick(deltatime);

}

//==================================

simulated function DrawAmmo(Canvas Canvas)
{
    local int X,Y;

    Canvas.Style = Style;
    Canvas.DrawColor = HUDColor;

    if ( (PawnOwner.Weapon == None) || (PawnOwner.Weapon.AmmoType == None) )
        return;
    Canvas.DrawColor = WhiteColor;//tsstin colors
    //Position for Ammo
    DrawBigNum(Canvas, PawnOwner.Weapon.AmmoType.AmmoAmount, 310* ScaleX, 100* ScaleY);
}


simulated function DrawFragCount(Canvas Canvas)  // though actually we're drawing score here for arcade gametype
{
    local float Whiten;
    local int X,Y;

    if ( PawnOwner.PlayerReplicationInfo == None )
        return;

    Canvas.Style = Style;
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
            Canvas.Style = ERenderStyle.STY_Translucent;
	}
        Whiten = 4 * Whiten - int(4 * Whiten);
        Canvas.DrawColor = Canvas.DrawColor + (HUDColor - Canvas.DrawColor) * Whiten;
    }
    Canvas.DrawColor = WhiteColor;//testin colors
    //Posotion for frag count
    DrawBigNum(Canvas, PawnOwner.PlayerReplicationInfo.Score, 800*ScaleX,  30*ScaleY);
}

//TODO- Use face area code for Highscore display?
function DrawTalkFace(Canvas Canvas, int i, float YPos) {}

//--------------------------
//No game Synopsys just yet
//--------------------------

function bool DrawSpeechArea( Canvas Canvas, float XL, float YL )
{
	local float YPos, Yadj;
	local float WackNumber;
	local int paneltype;

 	ScaleX = canvas.ClipX / 1024.0;
	ScaleY = canvas.ClipY / 768.0;


	YPos = FMax(YL * 4 + 8, 7 * ScaleY);
	Yadj = YPos + 27;//------------------------------------
	YPos *= 2;
	Canvas.Style = ERenderStyle.STY_Translucent;
	Canvas.DrawColor = HUDColor * MessageFadeTime;
	//Canvas.DrawTile(texture'LadrStatic.Static_a00', Yadj, Yadj, 0, 0, texture'LadrStatic.Static_a00'.USize, texture'LadrStatic.Static_a00'.VSize);

	WackNumber = 512*Scale - 128; // 256*Scale - (512*Scale - (768*Scale - 64 + FaceAreaOffset));//--------------------------------------------------------get rid of the faceoffset
	if ( !PlayerOwner.Player.Console.bTyping )
		paneltype = 0;
	else
	{
		Canvas.StrLen("(>"@PlayerOwner.Player.Console.TypedStr$"_", XL, YL);
		if (XL < 768*Scale)
			paneltype = 1;
		else
			paneltype = 2;
	}

	//Fisrt facepanel section
	Canvas.SetPos(0,1000*ScaleX);
	Canvas.DrawTile(FP1[paneltype], 256*Scale +1 * Yadj, YPos, 0, 0, FP1[paneltype].USize, FP1[paneltype].VSize);//--------------------------------------------------------get rid of the faceoffset

	Yadj += 256 * Scale;
	//Second facepanel section
	Canvas.SetPos(Yadj,1000*ScaleX);
	Canvas.DrawTile(FP2[paneltype], WackNumber, YPos, 0, 0, FP2[paneltype].USize, FP2[paneltype].VSize);

	//Third facepanel section
	Canvas.SetPos(Yadj + WackNumber, 1000*ScaleX);
	Canvas.DrawTile(FP3[paneltype], 64, YPos, 0, 0, FP3[paneltype].USize, FP3[paneltype].VSize);
	return true;
}

//==================================================================
simulated function DrawTypingPrompt( canvas Canvas, console Console )
{
	local string TypingPrompt;
	local float XL, YL, YPos, XOffset;
	local float MyOldClipX, OldClipY, OldOrgX, OldOrgY;

	MyOldClipX = Canvas.ClipX;
	OldClipY = Canvas.ClipY;
	OldOrgX = Canvas.OrgX;
	OldOrgY = Canvas.OrgY;

	ScaleX = canvas.ClipX / 1024.0;
    	ScaleY = canvas.ClipY / 768.0;

	Canvas.DrawColor = GreenColor;
	TypingPrompt = "(>"@Console.TypedStr$"_";

	Canvas.Font = MyFonts.GetSmallFont( Canvas.ClipX );
	//testing font types
	//Canvas.Font = Canvas.MedFont;

	Canvas.StrLen( "TEST", XL, YL );
	YPos = YL*4 + 8;
	if (PawnOwner.PlayerReplicationInfo.bIsSpectator) //not shrinking HUD or using faces
		XOffset = 0;
	//else
		//XOffset = FMax(0,FaceAreaOffset + 15*Scale + YPos);

	//set the start position of my promt here
	Canvas.SetOrigin(XOffset, FMax(0,YPos + 560 * ScaleY));

	//This is how long I want the string to be before I clip it
	Canvas.SetClip( 768 * ScaleX, Canvas.ClipY );

	//This is how I want to indent the prompt
	Canvas.SetPos(10 * ScaleY, ScaleX );
	Canvas.DrawText( TypingPrompt, false );
	Canvas.SetOrigin( OldOrgX, OldOrgY );
	Canvas.SetClip( MyOldClipX, OldClipY );
}

simulated function DrawCrossHair( canvas canvas, int X, int Y) { }//need to put the disc locking textures here maybe?

simulated function drawleader(canvas canvas)
{
   local playerreplicationinfo leading, PRI;
   local int i;
   local playerpawn player,P;


    foreach AllActors(class'PlayerPawn', P)
        if(Viewport(P.Player) != None)
            Player = P;


   // find the leading player .. ripped stright from scrollingmessagetexture.uc, thanks!
        Leading = none;

        for (i=0; i<32; i++)
        {
            if (Player.GameReplicationInfo.PRIArray[i] != none)
            {
                PRI = Player.GameReplicationInfo.PRIArray[i];
                if ( !PRI.bIsSpectator && (Leading==None || PRI.Score>Leading.Score) )
                    Leading = PRI;
            }
        }
        if(Leading == None)
            Leading = Player.PlayerReplicationInfo;

      DrawnameAndStats(canvas,leading,0,0,false,false);

 }

function DrawNameAndStats(Canvas Canvas, PlayerReplicationInfo PRI, float XOffset, float YOffset, bool bCompressed, bool bLocalplayer)
{
    local float XL, YL, XL2, YL2, XL3, YL3;
    local Font CanvasFont;
    local PlayerPawn PlayerOwner;
    local int Time;

    local UTronArcadePRI UAPRI;
    local UTronArcadeGame UAG;

    if(utronarcadepri(PRI) != none)  UAPRI=utronarcadepri(PRI);

    PlayerOwner = PlayerPawn(Owner);
    Canvas.Font = MyFonts.GetBigFont(Canvas.ClipX);
    //Canvas.Font = Canvas.MedFont;

    // Draw Name
    if ( PRI.bAdmin )
        Canvas.DrawColor = GoldColor;

    else if ( bLocalPlayer )
        //Canvas.DrawColor = GoldColor;
    Canvas.DrawColor = CyanColor;
    else
        Canvas.DrawColor = WhiteColor;

    // Draw Name
    canvas.SetPos( 500* ScaleX, 30* ScaleY );
    Canvas.DrawText(PRI.PlayerName, False);
    Canvas.StrLen( "0000", XL, YL );

    // Draw Score
    if ( !bCompressed )
        Canvas.DrawColor = LightCyanColor;
    //Canvas.DrawColor = PurpleColor;
    Canvas.StrLen( int(PRI.Score), XL2, YL );
    canvas.SetPos( 450* ScaleX, 30* ScaleY );
    Canvas.DrawText( int(PRI.Score), false );

    // Draw Level
    //Canvas.TextSize( FPHString$": 999", XL2, YL2 );
    canvas.SetPos( 15* ScaleX, 330* ScaleY );
    Canvas.DrawText( FPHString$":"@PRI.TeamID, false );
}
simulated function DrawLifeCount(Canvas Canvas)  // very simple start to things.
{
    local float Whiten;
    local int X,Y;
    local float XL,YL;
    local UTRonArcadePri UAPRI;
    if ( PawnOwner.PlayerReplicationInfo == None )
        return;
    if ( UtronArcadePRI(pawnowner.PlayerReplicationInfo) != none) UAPRI=UTronArcadePRI(pawnowner.PlayerReplicationInfo);
       else return;

    Canvas.Style = Style;
    Canvas.Font = MyFonts.GetBigFont(Canvas.ClipX);
    //Canvas.Font = Canvas.MedFont;

    if ( UAPRI.bAdmin )
        Canvas.DrawColor = GoldColor;
	Canvas.DrawColor = WhiteColor;

    //Draw Lives/Deaths
    Canvas.StrLen(UAPRI.Lives, XL, YL);
    canvas.SetPos( 15* ScaleX, 300* ScaleY );
    Canvas.DrawText( "Lives: "$UAPRI.Lives, false );
}

defaultproperties
{
      UTronTimeMessageClass=None
      GreenColor=(R=0,G=255,B=0,A=0)
      WhiteColor=(R=255,G=255,B=255,A=0)
      GoldColor=(R=255,G=255,B=0,A=0)
      BlueColor=(R=0,G=0,B=255,A=0)
      LightCyanColor=(R=128,G=255,B=255,A=0)
      SilverColor=(R=138,G=164,B=166,A=0)
      BronzeColor=(R=203,G=147,B=52,A=0)
      CyanColor=(R=0,G=128,B=255,A=0)
      RedColor=(R=255,G=0,B=0,A=0)
      DEBUG=False
      PlayerString=""
      FragsString=""
      DeathsString=""
      PingString="Ping"
      TimeString="Time"
      LossString="Loss"
      FPHString="Level"
      stash(0)=None
      stash(1)=None
      stash(2)=None
      stash(3)=None
      stash(4)=None
      stash(5)=None
      stash(6)=None
      stash(7)=None
      stash(8)=None
      stash(9)=None
      stash(10)=None
      stash(11)=None
      stash(12)=None
      stash(13)=None
      stash(14)=None
      stash(15)=None
      dock(0)=None
      dock(1)=None
      dock(2)=None
      FirstStashItem=0
      NumStashItems=0
      bDebug=False
      bNoPlaceholders=False
      stashx=10.000000
      stashy=200.000000
      StashIconScale=1.000000
      StashGrout=3.000000
      DockY=232.000000
      stashwidth=3
      SafePickup=(R=40,G=254,B=40,A=0)
      Unsafepickup=(R=245,G=47,B=18,A=0)
      dockpulse=0.100000
      dockpulsedir=1
      PlayerViewOffset=(X=0.000000,Y=0.000000,Z=0.000000)
      Angle=0.000000
      Angle2=0.000000
      TargetBlip=(X=0.000000,Y=0.000000,Z=0.000000)
      TargetBlip2=(X=0.000000,Y=0.000000,Z=0.000000)
      LD=None
      LD2=None
      bHideAimer=False
      bHideStash=False
      ScaleX=0.000000
      ScaleY=0.000000
      Disc=None
      Player=None
      Fonts=None
      FP1(0)=Texture'UTron.FacePanel1_'
      FP1(1)=Texture'UTron.FacePanel1b_'
      FP1(2)=Texture'UTron.FacePanel1a_'
      FP2(0)=Texture'UTron.FacePanel2_'
      FP2(1)=Texture'UTron.FacePanel2b_'
      FP2(2)=Texture'UTron.FacePanel2a_'
      FP3(0)=Texture'UTron.FacePanel3_'
      FP3(1)=Texture'UTron.FacePanel3b_'
      FP3(2)=Texture'UTron.FacePanel3a_'
      flickertime=0.000000
      TeamIcon(0)=Texture'UTron.TeamR'
      TeamIcon(1)=Texture'UTron.TeamB'
      TeamIcon(2)=Texture'UTron.TeamG'
      TeamIcon(3)=Texture'UTron.TeamY'
      HUDScale=1.000000
      WeaponScale=1.000000
}
