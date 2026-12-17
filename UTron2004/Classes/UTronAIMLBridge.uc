//=============================================================================
// UTronAIMLBridge
// Clean-Core v2.0 Live TCP AIML & Neural In-Game Conversational Bridge (UT2004).
// Connects via UTronAIMLTcpClient (IpDrv.TcpLink) to tools/ai_bridge/utron_aiml_server.py
// on 127.0.0.1:8089 with automatic offline persona fallback.
//=============================================================================
class UTronAIMLBridge extends Actor
    config(User)
    placeable;

var() config string AIServerHost;
var() config int AIServerPort;
var() config bool bAIMLEnabled;
var() string BotPersonaName;

function PostBeginPlay()
{
    Super.PostBeginPlay();
    if (bAIMLEnabled)
        Log("[UTronAIMLBridge] Live TCP bridge active -> " $ AIServerHost $ ":" $ string(AIServerPort));
}

function string EscapeJson(string Raw)
{
    local string OutStr, Ch;
    local int i;

    for (i = 0; i < Len(Raw); i++)
    {
        Ch = Mid(Raw, i, 1);
        if (Ch == "\"")
            OutStr = OutStr $ "'";
        else if (Ch == "\\")
            OutStr = OutStr $ "/";
        else if (Asc(Ch) >= 32)
            OutStr = OutStr $ Ch;
    }
    return OutStr;
}

function ProcessPlayerSpeech(string Message, Controller Sender)
{
    local PlayerController PC;
    local UTronAIMLTcpClient Client;
    local string SenderName, Payload;

    if (!bAIMLEnabled || Sender == None || Message == "")
        return;

    PC = PlayerController(Sender);
    if (PC == None)
        return;

    SenderName = "Program";
    if (Sender.PlayerReplicationInfo != None && Sender.PlayerReplicationInfo.PlayerName != "")
        SenderName = Sender.PlayerReplicationInfo.PlayerName;

    Payload = "{\"sender\":\"" $ EscapeJson(SenderName) $ "\",\"persona\":\"" $ EscapeJson(BotPersonaName) $ "\",\"message\":\"" $ EscapeJson(Message) $ "\"}";
    Client = Spawn(class'UTronAIMLTcpClient', Self);
    if (Client != None)
        Client.SendQuery(Self, PC, AIServerHost, AIServerPort, Payload);
    else
        DeliverFallbackReply(PC, Message);
}

function DeliverTcpReply(PlayerController Recipient, string JsonLine)
{
    local int KeyPos, QuoteStart, QuoteEnd;
    local string Reply;

    if (Recipient == None)
        return;

    KeyPos = InStr(JsonLine, "\"reply\"");
    if (KeyPos >= 0)
    {
        QuoteStart = InStr(Mid(JsonLine, KeyPos + 7), "\"");
        if (QuoteStart >= 0)
        {
            Reply = Mid(JsonLine, KeyPos + 7 + QuoteStart + 1);
            QuoteEnd = InStr(Reply, "\"");
            if (QuoteEnd >= 0)
                Reply = Left(Reply, QuoteEnd);
        }
    }

    if (Reply == "")
    {
        DeliverFallbackReply(Recipient, JsonLine);
        return;
    }
    Recipient.ClientMessage(BotPersonaName $ ": " $ Reply);
}

function DeliverFallbackReply(PlayerController PC, string Message)
{
    local string ResponseText, Upper;

    if (PC == None)
        return;

    Upper = Caps(Message);
    if (InStr(Upper, "TRON") >= 0)
        ResponseText = "Tron is fighting in the Colosseum. The MCP shall fall.";
    else if (InStr(Upper, "FLYNN") >= 0)
        ResponseText = "User Flynn is penetrating the Master Control Program core.";
    else if (InStr(Upper, "JAI") >= 0)
        ResponseText = "Jai-Lai digital court active! Grab your Cesta arm launcher.";
    else if (InStr(Upper, "CYCLE") >= 0)
        ResponseText = "Light Cycles armed with orthogonal 90-degree cornering and planar light walls.";
    else if (InStr(Upper, "HUB") >= 0 || InStr(Upper, "PORT") >= 0)
        ResponseText = "I/O Ports link this city sector to live arena servers across the network.";
    else
        ResponseText = "Greetings Program! I/O Tower neural core standing by.";

    PC.ClientMessage(BotPersonaName $ ": " $ ResponseText);
}

defaultproperties
{
    AIServerHost="127.0.0.1"
    AIServerPort=8089
    bAIMLEnabled=True
    BotPersonaName="I/O Bit Sentry"
    bHidden=True
    bStatic=False
}
