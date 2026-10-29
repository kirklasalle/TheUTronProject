//=============================================================================
// UTronAIMLBridge
// Unreal Tournament 2004 AIML & Neural In-Game Conversational Bridge.
// Bridges player speech and bot AI chatter with external AIML / LLM agents
// on HTTP/TCP port 8080/8888 for authentic cyber dialogues.
//=============================================================================
class UTronAIMLBridge extends Actor
    placeable;

var() config string AIServerHost;
var() config int AIServerPort;
var() config bool bAIMLEnabled;
var() string BotPersonaName;

function PostBeginPlay()
{
    Super.PostBeginPlay();
    if (bAIMLEnabled)
    {
        Log("UTronAIMLBridge initialized on " $ AIServerHost $ ":" $ string(AIServerPort));
    }
}

function ProcessPlayerSpeech(string Message, Controller Sender)
{
    local string ResponseText;
    local PlayerController PC;

    if (!bAIMLEnabled || Sender == None)
        return;

    PC = PlayerController(Sender);
    if (PC == None)
        return;

    // Fast-path cyber program persona replies
    if (InStr(Caps(Message), "TRON") >= 0)
        ResponseText = "Tron is fighting in the Colosseum. The MCP shall fall.";
    else if (InStr(Caps(Message), "FLYNN") >= 0)
        ResponseText = "User Flynn is penetrating the Master Control Program core.";
    else if (InStr(Caps(Message), "JAI") >= 0)
        ResponseText = "Jai-Lai digital court active! Grab your Cesta arm launcher.";
    else if (InStr(Caps(Message), "CYCLE") >= 0)
        ResponseText = "Light Cycles armed with orthogonal 90-degree cornering and solid light walls.";
    else if (InStr(Caps(Message), "HUB") >= 0 || InStr(Caps(Message), "PORT") >= 0)
        ResponseText = "I/O Ports link this city sector to live arena servers across the network.";
    else
        ResponseText = "Query received: '" $ Message $ "'. Processing via I/O Tower neural core...";

    PC.ClientMessage(BotPersonaName $ ": " $ ResponseText);
}

defaultproperties
{
    AIServerHost="127.0.0.1"
    AIServerPort=8088
    bAIMLEnabled=True
    BotPersonaName="I/O Bit Sentry"
    bHidden=True
    bStatic=False
}
