// ====================================================================
//  UTron.UTronAIMLBridge
//  Live IpDrv.TcpLink dialogue bridge to tools/utron_aiml_server.py
//  (localhost TCP port 8089) with instant offline persona fallback (v2.0).
// ====================================================================
class UTronAIMLBridge extends Info
    config(UTronProject);

var() config string AIServerHost;
var() config int AIServerPort;
var() config bool bAIMLEnabled;
var() config bool bUseExternalDaemon;
var() string BotPersonaName;

function PostBeginPlay()
{
    Super.PostBeginPlay();
    if (bAIMLEnabled)
        Log("[UTronAIMLBridge] Online (TCP target " $ AIServerHost $ ":" $ string(AIServerPort) $ ", offline fallback ready).");
}

function ProcessPlayerSpeech(string Message, PlayerPawn Sender)
{
    local UTronAIMLTcpClient Sock;

    if (!bAIMLEnabled || Sender == None || Message == "")
        return;

    if (bUseExternalDaemon && AIServerHost != "" && AIServerPort > 0)
    {
        Sock = Spawn(class'UTron.UTronAIMLTcpClient');
        if (Sock != None)
        {
            Sock.DispatchQuery(Self, Sender, AIServerHost, AIServerPort, Message);
            return;
        }
    }

    SendOfflinePersonaReply(Message, Sender);
}

function SendOfflinePersonaReply(string Message, PlayerPawn Sender)
{
    local string Upper, ResponseText;

    if (Sender == None)
        return;

    Upper = Caps(Message);
    if (InStr(Upper, "TRON") >= 0)
        ResponseText = "Tron fights for the Users. Reach the I/O Tower to contact your User.";
    else if (InStr(Upper, "FLYNN") >= 0)
        ResponseText = "User Flynn is searching ENCOM memory sectors for the stolen Space Paranoids proof.";
    else if (InStr(Upper, "MCP") >= 0 || InStr(Upper, "SARK") >= 0)
        ResponseText = "Warning: Master Control Program patrols active. Breach the rotating shield ring with your Identity Disc.";
    else if (InStr(Upper, "HUB") >= 0 || InStr(Upper, "PORT") >= 0)
        ResponseText = "I/O Ports route programs across local grid disciplines and approved remote sector servers.";
    else if (InStr(Upper, "QUEST") >= 0 || InStr(Upper, "DIGITIZER") >= 0)
        ResponseText = "Directive: Secure the Portable Digitizer, board the Apex Digitron, and breach the I/O Pipeline.";
    else if (InStr(Upper, "JAI") >= 0)
        ResponseText = "Jai-Lai digital court protocols active. Catch returning energy spheres with your Cesta.";
    else if (InStr(Upper, "CYCLE") >= 0)
        ResponseText = "Light Cycles engage 90-degree orthogonal cornering and solid derez light walls.";
    else
        ResponseText = "Program query acknowledged: '" $ Left(Message, 80) $ "'. End of Line.";

    Sender.ClientMessage("[" $ BotPersonaName $ "] " $ ResponseText);
}

defaultproperties
{
    AIServerHost="127.0.0.1"
    AIServerPort=8089
    bAIMLEnabled=True
    bUseExternalDaemon=True
    BotPersonaName="I/O Tower AI"
    bHidden=True
}
