//-----------------------------------------------------------
// HIgh score table... single player only ATM
//-----------------------------------------------------------
class ArcadeHiScoreBoard extends TournamentScoreBoard config(utronarcade);

//======Team Icon Textures==================================================
//#exec TEXTURE IMPORT FILE=TEXTURES\TeamN.PCX NAME=I_TeamN MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=TEXTURES\TeamB.pcx NAME=TeamB MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=TEXTURES\TeamR.pcx NAME=TeamR MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=TEXTURES\TeamG.pcx NAME=TeamG MIPS=OFF FLAGS=2
#exec texture IMPORT FILE=TEXTURES\TeamY.pcx NAME=TeamY MIPS=OFF FLAGS=2

var HiScoreReplicationInfo HRI;
var float FaceAreaOffset, MinFaceAreaOffset;
var float ScaleX, ScaleY;		       // Entire hud is scaled by 1024x768
var bool bDrawFaceArea;
var texture FaceTexture, TeamIcon[4];
var float FaceTime;
var color FaceTeam;
var color FaceColor;


function DrawHeader( canvas Canvas )
{
    local GameReplicationInfo GRI;
    local float XL, YL;
    local font CanvasFont;
    local playerreplicationinfo PRI;
    local int j;

    Canvas.DrawColor = WhiteColor;
    GRI = PlayerPawn(Owner).GameReplicationInfo;

    Canvas.Font = MyFonts.GetHugeFont(Canvas.ClipX);

    Canvas.bCenter = true;
    Canvas.StrLen("Test", XL, YL);
    ScoreStart = 58.0/768.0 * Canvas.ClipY;
    CanvasFont = Canvas.Font;



    if ( GRI.GameEndedComments != "" )
    {
        Canvas.DrawColor = GoldColor;
        Canvas.SetPos(0, ScoreStart);
        Canvas.DrawText(GRI.GameEndedComments, True);
    }
    else
    {
      Canvas.SetPos(0, ScoreStart);
      canvas.bCenter=false;
        //DrawVictoryConditions(Canvas);

      PRI = pawn(owner).playerreplicationinfo;
      j=PRI.TeamID;
      PRI.TEamID=1;
      DrawNameAndStats( Canvas, PRI, 0, ScoreStart, false, true);
      PRI.teamID=j;
    }
    Canvas.bCenter = False;
    Canvas.Font = CanvasFont;

}

//--------------------------------------
  /*
function DrawTalkFace(Canvas Canvas, int i, float YPos)
{
	local pawn PawnOwner;

	//FaceTexture = PRI.TalkTexture;
	//FaceTeam = TeamColor[PRI.Team];
	ScaleX = canvas.ClipX / 1024.0;
    ScaleY = canvas.ClipY / 768.0;

    if ( (PawnOwner.PlayerReplicationInfo != None) && (!PawnOwner.PlayerReplicationInfo.bIsSpectator) )
	{
		Canvas.Style = ERenderStyle.STY_Normal;
		Canvas.SetPos(FaceAreaOffset, 0);
		Canvas.DrawColor = FaceTeam;
		Canvas.DrawTile(texture'LadrStatic.Static_a00', YPos + 7*ScaleY, YPos + 7*ScaleY, 0, 0, texture'Botpack.FacePanel1'.USize, texture'Botpack.FacePanel1'.VSize);
		Canvas.DrawColor = WhiteColor;
		Canvas.Style = ERenderStyle.STY_Normal;
		Canvas.SetPos(FaceAreaOffset + 4*ScaleY, 4*ScaleX);
		Canvas.DrawTile(FaceTexture, YPos - 1*ScaleY, YPos - 1*ScaleY, 0, 0, FaceTexture.USize, FaceTexture.VSize);
		Canvas.Style = ERenderStyle.STY_Translucent;
		Canvas.DrawColor = FaceColor;
		Canvas.SetPos(FaceAreaOffset, 0);
		Canvas.DrawTile(texture'LadrStatic.Static_a00', YPos + 7*ScaleY, YPos + 7*ScaleY, 0, 0, texture'LadrStatic.Static_a00'.USize, texture'LadrStatic.Static_a00'.VSize);
		Canvas.DrawColor = WhiteColor;
	}
}
       */
//--------------------------------------

function DrawNameAndStats(Canvas Canvas, PlayerReplicationInfo PRI, float XOffset, float YOffset, bool bCompressed, bool bLocalplayer)
{
    local float XL, YL, XL2, YL2, XL3, YL3;
    local Font CanvasFont;
    Local PlayerPawn PlayerOwner;
    local int Time;
    local TeamInfo TI;

    PlayerOwner = PlayerPawn(Owner);

    Canvas.Font = MyFonts.GetBigFont(Canvas.ClipX);

    // Draw Name
    if ( PRI.bAdmin )
        Canvas.DrawColor = WhiteColor;
    else if ( bLocalPlayer )
        Canvas.DrawColor = GoldColor;
    else
        Canvas.DrawColor = CyanColor;

    if (TI != None) Canvas.DrawIcon(TeamIcon[TI.TeamIndex], 0);//-------------------------
    Canvas.SetPos(Canvas.ClipX * 0.1875, YOffset);
    Canvas.DrawText(PRI.PlayerName, False);

    Canvas.StrLen( "0000", XL, YL );

    // Draw Score
    if ( !bCompressed )
        Canvas.DrawColor = LightCyanColor;

    Canvas.StrLen( int(PRI.Score), XL2, YL );
    Canvas.SetPos( Canvas.ClipX * 0.625 + XL * 0.5 - XL2, YOffset );
    Canvas.DrawText( int(PRI.Score), false );

    // Draw Deaths
    Canvas.StrLen( int(PRI.Deaths), XL2, YL );
    Canvas.SetPos( Canvas.ClipX * 0.75 + XL * 0.5 - XL2, YOffset );
    Canvas.DrawText( int(PRI.Deaths), false );

    if ( (Canvas.ClipX > 512) )
    {
        Canvas.DrawColor = WhiteColor;
        Canvas.Font = MyFonts.GetSmallestFont(Canvas.ClipX);

        // Draw Time
        Time = Max(1, (Level.TimeSeconds + PlayerOwner.PlayerReplicationInfo.StartTime - PRI.StartTime)/60);
        Canvas.TextSize( TimeString$": 999", XL3, YL3 );
        Canvas.SetPos( Canvas.ClipX * 0.75 + XL, YOffset );
        Canvas.DrawText( TimeString$":"@Time, false );

        // Draw Level
        Canvas.TextSize( FPHString$": 999", XL2, YL2 );
        Canvas.SetPos( Canvas.ClipX * 0.75 + XL, YOffset + 0.5 * YL );
        Canvas.DrawText( FPHString$": "@PRI.TeamID, false );

        XL3 = FMax(XL3, XL2);
        // Draw Ping
        Canvas.SetPos( Canvas.ClipX * 0.75 + XL + XL3 + 16, YOffset );
        Canvas.DrawText( PingString$":"@PRI.Ping, false );
    }
}


function ShowScores( canvas Canvas )
{
    local PlayerReplicationInfo PRI;
    local int PlayerCount, i,j;
    local float XL, YL, Scale;
    local float YOffset, YStart;
    local font CanvasFont;
    local bool bInserted;
    local float savescore,savedeaths;
    local string savename;
    local int saveid;


   log("******************showscores called on "$self);
    Canvas.Style = ERenderStyle.STY_Normal;

   // Header
    Canvas.SetPos(0, 0);
    DrawHeader(Canvas);

    PRI=pawn(owner).playerreplicationinfo;
    if (UTronTournamentPlayer(Owner) != None) HRI = UTronTournamentPlayer(Owner).HRI;
    CanvasFont = Canvas.Font;
    Canvas.Font = MyFonts.GetBigFont(Canvas.ClipX);

    Canvas.SetPos(0, 160.0/768.0 * Canvas.ClipY);
    DrawCategoryHeaders(Canvas);

    Canvas.StrLen( "TEST", XL, YL );
    YStart = Canvas.CurY;
    YOffset = YStart;
   /* for(i=0;i<10;i++) if(clienthighscores[i].playername!="") playercount++;
    if ( PlayerCount > 10 )
        PlayerCount = FMin(PlayerCount, (Canvas.ClipY - YStart)/YL - 1);
   */ playercount = 10;
    Canvas.SetPos(0, 0);
    bInserted=false;
    YOffset=Ystart;
    for ( I=0; I<playercount; I++ )
    {
        /*  if(clienthighscores[i].points < pawn(owner).playerreplicationinfo.score && !bInserted)
         {
           PRI = pawn(owner).playerreplicationinfo;
           Yoffset=yoffset+ (YL*1.5);
           bInserted=True;
           j=PRI.TeamID;
           //PRI.TEamID=UTronDOT(level.game).stage;
           DrawNameAndStats( Canvas, PRI, 0, YOffset, false, true);
           PRI.teamID=j;
           Yoffset=Yoffset+(YL/2);
           playercount --;
         }
         else
         {   */
           savescore=pri.Score;
           savedeaths=PRI.Deaths;
           savename=pri.PlayerName;
           saveid=pri.TeamID;

           pri.score=HRI.clienthighscores[i].points;
           pri.playername= HRI.clientscorenames[i];
           pri.deaths=HRI.clienthighscores[i].lives;
           pri.teamid= HRI.clienthighscores[i].level;
           YOffset = YOffset + YL;
           DrawNameAndStats( Canvas, PRI, 0, YOffset, false, false );

           pri.Score=savescore;
           pri.Deaths=savedeaths;
           pri.PlayerName=savename;
           pri.TeamID=saveid;

    }
    Canvas.DrawColor = WhiteColor;
    Canvas.Font = CanvasFont;

    // Trailer
    if ( !Level.bLowRes )
    {
        Canvas.Font = MyFonts.GetSmallFont( Canvas.ClipX );
        DrawTrailer(Canvas);
    }
    Canvas.DrawColor = WhiteColor;
    Canvas.Font = CanvasFont;
}

defaultproperties
{
      HRI=None
      FaceAreaOffset=0.000000
      MinFaceAreaOffset=0.000000
      ScaleX=0.000000
      ScaleY=0.000000
      bDrawFaceArea=False
      FaceTexture=None
      TeamIcon(0)=Texture'UTron.TeamR'
      TeamIcon(1)=Texture'UTron.TeamB'
      TeamIcon(2)=Texture'UTron.TeamG'
      TeamIcon(3)=Texture'UTron.TeamY'
      FaceTime=0.000000
      FaceTeam=(R=0,G=0,B=0,A=0)
      FaceColor=(R=50,G=50,B=50,A=0)
      DeathsString="Lives"
      FPHString="Level"
}
