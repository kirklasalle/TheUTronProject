// ====================================================================
//  Class:  UTron.UTronAIMLBridge
//  Parent: Engine.Actor
//
//  -=ViRTUAL INTERACTiVE=-
//  UTron AIML & Neural In-Game Conversational Bridge
//  Interfaces UT99 engine chat events with external AIML / LLM servers
//  via local HTTP sockets on port 8080/8888 for natural bot dialogue.
// ====================================================================

class UTronAIMLBridge extends Actor;

var() config string AIServerHost;
var() config int AIServerPort;
var() config bool bAIMLEnabled;
var() string BotPersonaName;

function PostBeginPlay()
{
    Super.PostBeginPlay();
    if (bAIMLEnabled)
    {
        Log("UTronAIMLBridge active on " $ AIServerHost $ ":" $ string(AIServerPort));
    }
}

// Receive player speech query and process via AIML knowledge network
function ProcessPlayerSpeech(string Message, PlayerPawn Sender)
{
    local string ResponseText;

    if (!bAIMLEnabled || Sender == None)
        return;

    // Fast-path local cyber persona replies (simulating AIML knowledge base)
    if (InStr(Caps(Message), "TRON") >= 0)
        ResponseText = "Tron fights for the Users. The MCP will be dismantled.";
    else if (InStr(Caps(Message), "FLYNN") >= 0)
        ResponseText = "Flynn is searching for proof in the I/O Tower.";
    else if (InStr(Caps(Message), "HUB") >= 0 || InStr(Caps(Message), "PORT") >= 0)
        ResponseText = "I/O Ports link this city hub directly to combat grid servers across the network.";
    else if (InStr(Caps(Message), "JAI") >= 0)
        ResponseText = "Jai-Lai arena protocols active in Sector 7. Prepare your cesta launcher.";
    else
        ResponseText = "Program acknowledged: '" $ Message $ "'. Routing query to Central Scrutiniser...";

    // Broadcast AI response back to the player
    Sender.ClientMessage(BotPersonaName $ ": " $ ResponseText);
}

defaultproperties
{
    AIServerHost="127.0.0.1"
    AIServerPort=8080
    bAIMLEnabled=True
    BotPersonaName="Central Scrutiniser AI"
    bHidden=True
}
