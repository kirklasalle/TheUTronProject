// ====================================================================
//  Class:  UTron.UTronDOTScoreBoard
//  Parent: Botpack.TeamScoreBoard
//
//  <Enter a description here>
// ====================================================================

class UTronDOTScoreBoard extends TeamScoreBoard
        Config(UTronProject);

var HiScoreReplicationInfo HRI;

/* don't need this now... might be useful in future though 
function postnetbeginplay()
{
  local int i;
  bTableready= true;
  for(i=0;i<9;i++) log ( " *score* highscore table from server is: "$clienthighscores[i].points);
  super.PostNetBeginPlay();
  
}  

function packstring(int index, string topack )
{
  local int i;
  for (i=0;i<31;i++)
    {
      if( i+1<len(topack)) clientscorenames[index*32+i]=asc(mid(topack,i,1));
      else  clientscorenames[index*32+i]= asc(" ");
    }  
}      
      
function string unpackstring(int index)
{
 local string temp;
 local int i;
 temp = "";
 for(i=0;i<32;i++) temp=temp$chr(clientscorenames[index*32+i]);
 return(temp);
} 
 */
function prebeginplay()
{
 
   
 log(" *scorebd*  scoreboard spawned ... "$self);  
 super.prebeginplay();
}  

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
      //PRI.TEamID=UTronDOT(level.game).stage;
      DrawNameAndStats( Canvas, PRI, 0, ScoreStart, false, true);
      PRI.teamID=j;
    }
    Canvas.bCenter = False;
    Canvas.Font = CanvasFont;

}


function DrawNameAndStats(Canvas Canvas, PlayerReplicationInfo PRI, float XOffset, float YOffset, bool bCompressed, bool bLocalplayer)
{
    local float XL, YL, XL2, YL2, XL3, YL3;
    local Font CanvasFont;
    Local PlayerPawn PlayerOwner;
    local int Time;

    PlayerOwner = PlayerPawn(Owner);

    Canvas.Font = MyFonts.GetBigFont(Canvas.ClipX);

    // Draw Name
    if ( PRI.bAdmin )
        Canvas.DrawColor = WhiteColor;
    else if ( bLocalPlayer )
        Canvas.DrawColor = GoldColor;
    else
        Canvas.DrawColor = CyanColor;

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
    //Canvas.DrawText("/ "$int(Deaths), False);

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
    
    
   //log("******************showscores called on "$self);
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
      FragsString="Points"
      DeathsString="Lives used"
      FPHString="Level"
      bAlwaysRelevant=True
}
