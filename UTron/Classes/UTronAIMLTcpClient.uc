// ====================================================================
//  UTron.UTronAIMLTcpClient
//  Non-blocking IpDrv.TcpLink request worker connecting to localhost:8089
//  (tools/utron_aiml_server.py), with deterministic offline fallback.
// ====================================================================
class UTronAIMLTcpClient extends TcpLink;

var UTronAIMLBridge OwnerBridge;
var PlayerPawn Requester;
var string PendingQuery;
var bool bDelivered;

function DispatchQuery(UTronAIMLBridge Bridge, PlayerPawn Sender, string Host, int PortNum, string QueryText)
{
    local IpAddr Addr;

    OwnerBridge = Bridge;
    Requester = Sender;
    PendingQuery = Left(QueryText, 240);
    bDelivered = False;

    LinkMode = MODE_Line;
    ReceiveMode = RMODE_Event;

    // Default to 127.0.0.1 loopback if StringToIpAddr succeeds; otherwise resolve or fallback
    if (StringToIpAddr(Host, Addr))
    {
        Addr.Port = PortNum;
        if (BindPort() > 0 && Open(Addr))
        {
            SetTimer(0.45, False);
            return;
        }
    }
    DeliverFallback();
}

event Opened()
{
    SendText(PendingQuery);
}

event ReceivedLine(string Line)
{
    if (!bDelivered && Line != "")
    {
        bDelivered = True;
        if (Requester != None && !Requester.bDeleteMe)
            Requester.ClientMessage(Line);
    }
    Close();
}

event Closed()
{
    if (!bDelivered)
        DeliverFallback();
    else
        Destroy();
}

function Timer()
{
    if (!bDelivered)
        DeliverFallback();
}

function DeliverFallback()
{
    if (!bDelivered)
    {
        bDelivered = True;
        if (OwnerBridge != None && Requester != None && !Requester.bDeleteMe)
            OwnerBridge.SendOfflinePersonaReply(PendingQuery, Requester);
    }
    if (IsConnected())
        Close();
    Destroy();
}

defaultproperties
{
}
