// ====================================================================
//  UTron Arcade Subsystem Menu
//  Classic 1980s Green-on-Black ENCOM Terminal Theme
//  By Kirk LaSalle & Antigravity AI
// ====================================================================

class UTronArcadeMenu extends UT2K4GUIPage;

var automated GUILabel l_Header;
var automated GUILabel l_Subtitle;
var automated GUILabel l_Status;
var automated GUILabel l_Footer;

var automated GUIButton b_DiscsOfUTron;
var automated GUIButton b_ArcadeClassic;
var automated GUIButton b_Back;

var float DiscAngle;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    Super.InitComponent(MyController, MyOwner);
    OnDraw = PageDraw;
}

function bool PageDraw(Canvas Canvas)
{
    local float CenterX, CenterY, Radius;
    local float Pulse;

    // 1. Paint entire background pitch black
    Canvas.SetPos(0, 0);
    Canvas.SetDrawColor(0, 0, 0, 255);
    Canvas.DrawTile(Texture'Engine.WhiteSquareTexture', Canvas.ClipX, Canvas.ClipY, 0, 0, 1, 1);

    // 2. Draw Lower-Left Glowing Tron Identity Disc
    CenterX = Canvas.ClipX * 0.22;
    CenterY = Canvas.ClipY * 0.68;
    Radius = Canvas.ClipY * 0.24;

    DiscAngle += Controller.RenderDelta * 45.0;
    if (DiscAngle > 360.0) DiscAngle -= 360.0;

    Pulse = 0.85 + 0.15 * Sin(PlayerOwner().Level.TimeSeconds * 4.0);

    // Outer Dark Ring
    Canvas.SetPos(CenterX - Radius, CenterY - Radius);
    Canvas.SetDrawColor(0, 40, 60, 220);
    Canvas.DrawTile(Material'XEffectMat.Shock_ring_a', Radius * 2, Radius * 2, 0, 0, 256, 256);

    // Glowing Cyan Disc Ring
    Canvas.SetPos(CenterX - Radius * 0.85, CenterY - Radius * 0.85);
    Canvas.SetDrawColor(0, 220 * Pulse, 255 * Pulse, 255);
    Canvas.DrawTile(Material'XEffectMat.Shock_ring_a', Radius * 1.7, Radius * 1.7, 0, 0, 256, 256);

    // Inner Electrical Core
    Canvas.SetPos(CenterX - Radius * 0.55, CenterY - Radius * 0.55);
    Canvas.SetDrawColor(0, 255, 200, 240);
    Canvas.DrawTile(Material'XEffectMat.Shock_Elec_a', Radius * 1.1, Radius * 1.1, 0, 0, 128, 128);

    // Core Pulse
    Canvas.SetPos(CenterX - Radius * 0.25, CenterY - Radius * 0.25);
    Canvas.SetDrawColor(200, 255, 255, 255);
    Canvas.DrawTile(Material'XEffectMat.shock_core', Radius * 0.5, Radius * 0.5, 0, 0, 128, 128);

    // Label Under the Disc
    Canvas.Font = Controller.GetMenuFont("UT2SmallFont").GetFont(Canvas.ClipX);
    Canvas.SetDrawColor(0, 255, 64, 255);
    Canvas.SetPos(CenterX - Radius * 0.7, CenterY + Radius * 0.95);
    Canvas.DrawText("ARCADE SYSTEM: READY");

    return false;
}

function bool InternalOnClick(GUIComponent Sender)
{
    if (Sender == b_DiscsOfUTron)
    {
        // Launch Discs of UTron Arena Match
        PlayerOwner().ClientTravel("DM-Rankin?Game=UTron2004.UTronDiscArena?Mutator=UTron2004.UTronMutator", TRAVEL_Absolute, false);
        Controller.CloseAll(false, true);
        return true;
    }
    else if (Sender == b_ArcadeClassic)
    {
        // Launch UTron Arcade Classic Match (90-Degree Light Cycles & Recognizers)
        PlayerOwner().ClientTravel("ONS-Torlan?Game=UTron2004.UTronArcadeClassic?Mutator=UTron2004.UTronMutator", TRAVEL_Absolute, false);
        Controller.CloseAll(false, true);
        return true;
    }
    else if (Sender == b_Back)
    {
        Controller.CloseMenu(false);
        return true;
    }

    return false;
}

defaultproperties
{
    Begin Object Class=GUILabel Name=ArcadeHeaderLabel
        Caption="================================================================================\n>> ENCOM MAINFRAME -- UTRON ARCADE SUBSYSTEM <<"
        TextAlign=TXTA_Center
        TextColor=(R=0,G=255,B=64,A=255)
        TextFont="UT2HeaderFont"
        WinTop=0.030000
        WinLeft=0.020000
        WinWidth=0.960000
        WinHeight=0.070000
        bTransparent=True
    End Object
    l_Header=GUILabel'UTron2004.UTronArcadeMenu.ArcadeHeaderLabel'

    Begin Object Class=GUILabel Name=ArcadeSubtitleLabel
        Caption="SELECT GAME GRID PROTOCOL:"
        TextAlign=TXTA_Center
        TextColor=(R=0,G=220,B=80,A=255)
        TextFont="UT2MenuFont"
        WinTop=0.110000
        WinLeft=0.020000
        WinWidth=0.960000
        WinHeight=0.040000
        bTransparent=True
    End Object
    l_Subtitle=GUILabel'UTron2004.UTronArcadeMenu.ArcadeSubtitleLabel'

    Begin Object Class=GUIButton Name=DiscsOfUTronButton
        Caption="> [ 1 ] DISCS OF UTRON"
        CaptionAlign=TXTA_Left
        StyleName="TextButton"
        FontScale=FNS_Medium
        Hint="Enter the Discs of Tron platform arena. Combat with ricocheting Identity Discs and deflector shields."
        WinTop=0.320000
        WinLeft=0.420000
        WinWidth=0.550000
        WinHeight=0.080000
        TabOrder=1
        OnClick=UTronArcadeMenu.InternalOnClick
    End Object
    b_DiscsOfUTron=GUIButton'UTron2004.UTronArcadeMenu.DiscsOfUTronButton'

    Begin Object Class=GUIButton Name=ArcadeClassicButton
        Caption="> [ 2 ] UTRON ARCADE CLASSIC"
        CaptionAlign=TXTA_Left
        StyleName="TextButton"
        FontScale=FNS_Medium
        Hint="1982 Arcade Simulation: 90-degree orthogonal Light Cycles, Recognizers, and deadly Light Walls."
        WinTop=0.450000
        WinLeft=0.420000
        WinWidth=0.550000
        WinHeight=0.080000
        TabOrder=2
        OnClick=UTronArcadeMenu.InternalOnClick
    End Object
    b_ArcadeClassic=GUIButton'UTron2004.UTronArcadeMenu.ArcadeClassicButton'

    Begin Object Class=GUIButton Name=BackButton
        Caption="> [ 3 ] RETURN TO SYSTEM ROOT (MAIN MENU)"
        CaptionAlign=TXTA_Left
        StyleName="TextButton"
        FontScale=FNS_Medium
        Hint="Return to the main terminal menu."
        WinTop=0.600000
        WinLeft=0.420000
        WinWidth=0.550000
        WinHeight=0.080000
        TabOrder=3
        OnClick=UTronArcadeMenu.InternalOnClick
    End Object
    b_Back=GUIButton'UTron2004.UTronArcadeMenu.BackButton'

    Begin Object Class=GUILabel Name=ArcadeFooterLabel
        Caption="================================================================================\n[ UTRON ARCADE 2004 -- DESIGNED BY KIRK LASALLE ]"
        TextAlign=TXTA_Center
        TextColor=(R=0,G=180,B=60,A=255)
        TextFont="UT2SmallFont"
        WinTop=0.930000
        WinLeft=0.020000
        WinWidth=0.960000
        WinHeight=0.060000
        bTransparent=True
    End Object
    l_Footer=GUILabel'UTron2004.UTronArcadeMenu.ArcadeFooterLabel'

    bDisconnectOnOpen=True
    bAllowedAsLast=True
    WinTop=0.000000
    WinHeight=1.000000
}
