// ============================================================
// koth.kothscoreboard
// ============================================================

class Cyclescoreboard extends tournamentscoreboard;

// We're going to change drawcategoryheaders() to only draw
// cycle time, and not frags/deaths/etc.
function drawcategoryheaders(Canvas Canvas)
{
  local float offset, xl, yl;

  offset = Canvas.cury;
  Canvas.drawcolor = whitecolor;

  Canvas.strlen(playerstring, xl, yl);
  Canvas.setpos((Canvas.clipx / 8)*2 - xl/2, offset);
  Canvas.drawtext(playerstring);

  Canvas.strlen("Grid Time", xl, yl);
  Canvas.setpos((Canvas.clipx / 8)*5 - xl/2, offset);
  Canvas.drawtext("Grid Time");

}

// Also need to adjust drawnameandping to draw cycle time instead
// of frags and deaths, etc.  Note this is mainly just a cut
// and paste of the tournament scoreboard, I didn't really see
// the need to make a brand new scoreboard, just change the
// existing one slightly to fit our needs.
function DrawNameandPing(Canvas Canvas, PlayerReplicationInfo pri, float xOffset, float yOffset, bool bCompressed)
{
 	local float xl, yl, xl2, yl2, xl3, yl3;
  	local font Canvasfont;
	local bool blocalplayer;
  	local playerpawn playerowner;
  	local int time, Cycletime;
  	local Cycleplayerreplicationinfo cpri;
  	local Cyclebotreplicationinfo cbri;

  	playerowner = playerpawn(owner);

  	bLocalPlayer = (pri.playername == playerowner.playerreplicationinfo.playername);
  	Canvas.font = myfonts.getbigfont(Canvas.Clipx);

  	// Draw name
  	if ( pri.badmin )
    		Canvas.Drawcolor = whitecolor;
  	else if ( blocalplayer ) 
    		Canvas.Drawcolor = goldcolor;
 	else 
   		Canvas.Drawcolor = cyancolor;

  	Canvas.setpos(Canvas.Clipx * 0.1875, yoffset);
  	Canvas.Drawtext(pri.playername, false);

  	Canvas.strlen( "0000", xl, yl );

  	// Draw score
  	if ( !blocalplayer )
    		Canvas.Drawcolor = lightcyancolor;

        // here is where we determine the up-to-date time
        // to display, and just replace what used to Draw
        // the score with our up-to-date time. :)
  if (pri.isa('Cycleplayerreplicationinfo'))
  {
    cpri = Cycleplayerreplicationinfo(pri);
    Cycletime = cpri.totaltime;
    if (cpri.bisinzone)
      Cycletime += level.timeseconds - cpri.zoneentertime;
  }
  else if (pri.isa('Cyclebotreplicationinfo'))
  {
    cbri = Cyclebotreplicationinfo(pri);
    Cycletime = cbri.totaltime;
    if (cbri.bisinzone)
      Cycletime += level.timeseconds - cbri.zoneentertime;
  }
  
  Canvas.Strlen( Cycletime, xl2, yl );
  Canvas.Setpos( Canvas.Clipx * 0.625 + xl * 0.5 - xl2, yoffset );
  Canvas.Drawtext( Cycletime, false );

  if ( (Canvas.Clipx > 512) && (Level.NetMode != NM_Standalone) )
  {
    Canvas.DrawColor = WhiteColor;
    Canvas.Font = MyFonts.GetSmallestFont(Canvas.ClipX);

    // Draw Time
    Time = Max(1, (Level.TimeSeconds + PlayerOwner.PlayerReplicationInfo.StartTime - PRI.StartTime)/60);
    Canvas.TextSize( TimeString$": 999", XL3, YL3 );
    Canvas.SetPos( Canvas.ClipX * 0.75 + XL, YOffset );
    Canvas.DrawText( TimeString$":"@Time, false );

    // Draw FPH
    Canvas.TextSize( FPHString$": 999", XL2, YL2 );
    Canvas.SetPos( Canvas.ClipX * 0.75 + XL, YOffset + 0.5 * YL );
    Canvas.DrawText( FPHString$": "@int(60 * PRI.Score/Time), false );

    XL3 = FMax(XL3, XL2);
    // Draw Ping
    Canvas.SetPos( Canvas.ClipX * 0.75 + XL + XL3 + 16, YOffset );
    Canvas.DrawText( PingString$":"@PRI.Ping, false );

    // Draw Packetloss
    Canvas.SetPos( Canvas.ClipX * 0.75 + XL + XL3 + 16, YOffset + 0.5 * YL );
    Canvas.DrawText( LossString$":"@PRI.PacketLoss$"%", false );
  }
}

defaultproperties
{
}
