// ====================================================================
//  UTron Total Conversion Main Menu
//  Classic 1980s Green-on-Black ENCOM Terminal Theme & Tron Portal
//  By Kirk LaSalle & Antigravity AI
// ====================================================================

class UTronMainMenu extends UT2k4MainMenu;

var automated GUILabel l_TerminalHeader;
var automated GUILabel l_TerminalStatus;
var automated GUILabel l_TerminalPrompt;
var automated GUILabel l_TerminalFooter;

var float DiscAngle;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    Super.InitComponent(MyController, MyOwner);

    // 1. Pure Pitch Black Terminal Background
    if (i_Background != None)
    {
        i_Background.Image = None;
        i_Background.ImageColor.R = 0;
        i_Background.ImageColor.G = 0;
        i_Background.ImageColor.B = 0;
        i_Background.ImageColor.A = 255;
    }

    // 2. Hide UT2004 Logos & Overlays
    if (i_UT2Logo != None)
    {
        i_UT2Logo.bVisible = false;
        i_UT2Logo.Image = None;
    }
    if (i_UT2Shader != None)
    {
        i_UT2Shader.bVisible = false;
        i_UT2Shader.Image = None;
    }
    if (i_PanHuge != None) i_PanHuge.bVisible = false;
    if (i_PanBig != None) i_PanBig.bVisible = false;
    if (i_PanSmall != None) i_PanSmall.bVisible = false;

    // 3. Configure Lower-Left TV Portal to Draw the Tron Identity Disc
    if (i_TV != None)
    {
        i_TV.OnDraw = TVDraw;
    }

    // 4. Retro 1980s Green-on-Black Terminal Button Captions (Restored Standard Order)
    if (b_SinglePlayer != None)
    {
        b_SinglePlayer.Caption = "> 1. ENCOM SYSTEM LADDER (CAMPAIGN)";
        b_SinglePlayer.Hint = "Play the single player tournament ladder.";
    }
    if (b_MultiPlayer != None)
    {
        b_MultiPlayer.Caption = "> 2. MULTIPLAYER NETWORK GRID (SERVERS)";
        b_MultiPlayer.Hint = "Connect to online multiplayer servers.";
    }
    if (b_Host != None)
    {
        b_Host.Caption = "> 3. HOST MCP ARENA SERVER";
        b_Host.Hint = "Host a multiplayer UTron Arcade or Disc Arena server.";
    }
    if (b_InstantAction != None)
    {
        b_InstantAction.Caption = "> 4. ENTER THE GAME GRID (INSTANT ACTION)";
        b_InstantAction.Hint = "Launch an Instant Action match. Select Discs of UTron or UTron Arcade Classic from Gametypes.";
    }
    if (b_ModsAndDemo != None)
    {
        b_ModsAndDemo.Caption = "> 5. USER ARCHIVES & COMMUNITY";
        b_ModsAndDemo.Hint = "View mods, demos, and user community content.";
    }
    if (b_Settings != None)
    {
        b_Settings.Caption = "> 6. TERMINAL CONFIGURATION (SETTINGS)";
        b_Settings.Hint = "Change controls, video, and audio settings.";
    }
    if (b_Quit != None)
    {
        b_Quit.Caption = "> 7. DEREZ & TERMINATE PROGRAM (QUIT)";
        b_Quit.Hint = "Exit the game.";
    }
}

function bool BkCharDraw(Canvas Canvas)
{
    // Override default character drawing: Paint entire screen pitch black
    Canvas.SetPos(0, 0);
    Canvas.SetDrawColor(0, 0, 0, 255);
    Canvas.DrawTile(Texture'Engine.WhiteSquareTexture', Canvas.ClipX, Canvas.ClipY, 0, 0, 1, 1);
    return true;
}

function bool PanHugeDraw(Canvas Canvas)
{
    return true; // Disable ticker tape panners
}

function bool TVDraw(Canvas Canvas)
{
    local float CenterX, CenterY, Radius;
    local float Pulse;

    // Calculate Lower-Left Circle Coordinates
    CenterX = Canvas.ClipX * 0.22;
    CenterY = Canvas.ClipY * 0.68;
    Radius = Canvas.ClipY * 0.24;

    DiscAngle += Controller.RenderDelta * 45.0;
    if (DiscAngle > 360.0) DiscAngle -= 360.0;

    Pulse = 0.85 + 0.15 * Sin(PlayerOwner().Level.TimeSeconds * 4.0);

    // 1. Draw Outer Dark Ring
    Canvas.SetPos(CenterX - Radius, CenterY - Radius);
    Canvas.SetDrawColor(0, 40, 60, 220);
    Canvas.DrawTile(Material'XEffectMat.Shock_ring_a', Radius * 2, Radius * 2, 0, 0, 256, 256);

    // 2. Draw Glowing Tron Identity Disc Outer Ring (Cyan Neon)
    Canvas.SetPos(CenterX - Radius * 0.85, CenterY - Radius * 0.85);
    Canvas.SetDrawColor(0, 220 * Pulse, 255 * Pulse, 255);
    Canvas.DrawTile(Material'XEffectMat.Shock_ring_a', Radius * 1.7, Radius * 1.7, 0, 0, 256, 256);

    // 3. Draw Inner Electrical Core
    Canvas.SetPos(CenterX - Radius * 0.55, CenterY - Radius * 0.55);
    Canvas.SetDrawColor(0, 255, 200, 240);
    Canvas.DrawTile(Material'XEffectMat.Shock_Elec_a', Radius * 1.1, Radius * 1.1, 0, 0, 128, 128);

    // 4. Draw Center Tron Core Pulse
    Canvas.SetPos(CenterX - Radius * 0.25, CenterY - Radius * 0.25);
    Canvas.SetDrawColor(200, 255, 255, 255);
    Canvas.DrawTile(Material'XEffectMat.shock_core', Radius * 0.5, Radius * 0.5, 0, 0, 128, 128);

    // 5. Draw Terminal Label Under the Disc
    Canvas.Font = Controller.GetMenuFont("UT2SmallFont").GetFont(Canvas.ClipX);
    Canvas.SetDrawColor(0, 255, 64, 255);
    Canvas.SetPos(CenterX - Radius * 0.7, CenterY + Radius * 0.95);
    Canvas.DrawText("IDENTITY DISC: ONLINE");

    return true;
}

function bool ButtonClick(GUIComponent Sender)
{
    if (Sender == b_SinglePlayer)
    {
        Controller.OpenMenu(Controller.GetSinglePlayerPage());
        return true;
    }
    else if (Sender == b_InstantAction)
    {
        Controller.OpenMenu(Controller.GetInstantActionPage());
        return true;
    }
    return Super.ButtonClick(Sender);
}

defaultproperties
{
    Begin Object Class=GUILabel Name=TerminalHeaderLabel
        Caption="================================================================================\n>> ENCOM MAINFRAME OS [VERSION 4.1.82] -- MCP SECURITY ONLINE <<"
        TextAlign=TXTA_Center
        TextColor=(R=0,G=255,B=64,A=255)
        TextFont="UT2HeaderFont"
        WinTop=0.020000
        WinLeft=0.020000
        WinWidth=0.960000
        WinHeight=0.070000
        bTransparent=True
    End Object
    l_TerminalHeader=GUILabel'UTron2004.UTronMainMenu.TerminalHeaderLabel'

    Begin Object Class=GUILabel Name=TerminalStatusLabel
        Caption="USER LOGGED IN: FLYNN, K. [ACCESS LEVEL: SYSTEM ADMINISTRATOR] | SECTOR: THE GAME GRID"
        TextAlign=TXTA_Center
        TextColor=(R=0,G=220,B=80,A=255)
        TextFont="UT2MenuFont"
        WinTop=0.090000
        WinLeft=0.020000
        WinWidth=0.960000
        WinHeight=0.040000
        bTransparent=True
    End Object
    l_TerminalStatus=GUILabel'UTron2004.UTronMainMenu.TerminalStatusLabel'

    Begin Object Class=GUILabel Name=TerminalPromptLabel
        Caption="root@encom-grid:~# EXEC_PROGRAM --GAMETYPES: [DISCS OF UTRON] [UTRON ARCADE CLASSIC]"
        TextAlign=TXTA_Left
        TextColor=(R=0,G=255,B=64,A=255)
        TextFont="UT2MenuFont"
        WinTop=0.140000
        WinLeft=0.050000
        WinWidth=0.900000
        WinHeight=0.040000
        bTransparent=True
    End Object
    l_TerminalPrompt=GUILabel'UTron2004.UTronMainMenu.TerminalPromptLabel'

    Begin Object Class=GUILabel Name=TerminalFooterLabel
        Caption="================================================================================\n[ SYSTEM: 90-DEGREE ORTHOGONAL LIGHT CYCLE PROTOCOLS ACTIVE | IDENTITY DISCS ARMED ]"
        TextAlign=TXTA_Center
        TextColor=(R=0,G=180,B=60,A=255)
        TextFont="UT2SmallFont"
        WinTop=0.930000
        WinLeft=0.020000
        WinWidth=0.960000
        WinHeight=0.060000
        bTransparent=True
    End Object
    l_TerminalFooter=GUILabel'UTron2004.UTronMainMenu.TerminalFooterLabel'

    MenuSong="1-Alive"
}
