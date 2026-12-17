//=============================================================================
// UTronAIMLTcpClient
// Live non-blocking IpDrv.TcpLink JSON-line client for UT2004 -> 127.0.0.1:8089
//=============================================================================
class UTronAIMLTcpClient extends TcpLink;

var UTronAIMLBridge BridgeOwner;
var PlayerController PendingRecipient;
var string PendingPayload;
var string TargetHost;
var int TargetPort;

function SendQuery(UTronAIMLBridge InBridge, PlayerController InRecipient, string Host, int PortNum, string JsonLine)
{
    local IpAddr Addr;

    BridgeOwner = InBridge;
    PendingRecipient = InRecipient;
    TargetHost = Host;
    TargetPort = PortNum;
    PendingPayload = JsonLine;

    LinkMode = MODE_Line;
    ReceiveMode = RMODE_Event;

    if (Host == "" || Host == "127.0.0.1" || Host ~= "localhost")
    {
        StringToIpAddr("127.0.0.1", Addr);
        Addr.Port = PortNum;
        BindPort();
        if (!Open(Addr))
            FallbackAndClose();
    }
    else
    {
        Resolve(Host);
    }
    SetTimer(2.5, False);
}

event Resolved(IpAddr Addr)
{
    Addr.Port = TargetPort;
    BindPort();
    if (!Open(Addr))
        FallbackAndClose();
}

event ResolveFailed()
{
    FallbackAndClose();
}

event Opened()
{
    SendText(PendingPayload $ Chr(10));
}

event ReceivedLine(string Line)
{
    if (BridgeOwner != None)
        BridgeOwner.DeliverTcpReply(PendingRecipient, Line);
    PendingRecipient = None;
    Close();
}

event Closed()
{
    SetTimer(0.0, False);
    Destroy();
}

event Timer()
{
    FallbackAndClose();
}

function FallbackAndClose()
{
    if (BridgeOwner != None && PendingRecipient != None)
        BridgeOwner.DeliverFallbackReply(PendingRecipient, PendingPayload);
    PendingRecipient = None;
    if (IsConnected())
        Close();
    else
        Destroy();
}

defaultproperties
{
}
