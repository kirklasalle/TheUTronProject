// ====================================================================
//  UTron.UTronChatMutator
//  Wires player chat messages into UTronAIMLBridge and handles validated
//  admin/standalone 'mutate ioport <url>' commands for UTronCustomIOPort.
// ====================================================================
class UTronChatMutator extends Mutator;

var UTronAIMLBridge Bridge;

function bool MutatorTeamMessage(Actor Sender, Pawn Receiver, PlayerReplicationInfo PRI,
    string S, name Type, optional bool bBeep)
{
    local PlayerPawn PP;

    PP = PlayerPawn(Sender);
    // Trigger once per broadcast (when Receiver == Sender) to avoid N duplicate replies
    if (PP != None && Receiver == Sender && S != "")
    {
        if (Bridge == None)
        {
            foreach AllActors(class'UTron.UTronAIMLBridge', Bridge)
                break;
        }
        if (Bridge != None)
        {
            if (Level.Game.IsA('UTronRedigitized') || Level.Game.IsA('UTronHubGame')
                || Left(S, 1) == "@" || InStr(Caps(S), "TRON") >= 0 || InStr(Caps(S), "MCP") >= 0)
            {
                Bridge.ProcessPlayerSpeech(S, PP);
            }
        }
    }

    if (NextMessageMutator != None)
        return NextMessageMutator.MutatorTeamMessage(Sender, Receiver, PRI, S, Type, bBeep);
    return True;
}

function Mutate(string MutateString, PlayerPawn Sender)
{
    local string DestURL;
    local UTronCustomIOPort CustomPort;
    local UTronQuestManager QM;
    local UTronQuestInventory QI;

    if (Sender != None && Left(Caps(MutateString), 7) == "IOPORT ")
    {
        DestURL = Mid(MutateString, 7);
        if (Level.NetMode != NM_Standalone && !Sender.bAdmin)
        {
            Sender.ClientMessage("Central I/O Terminal: Administrator authorization required on public servers.");
        }
        else
        {
            foreach AllActors(class'UTron.UTronCustomIOPort', CustomPort)
            {
                if (CustomPort.SetCustomDestination(DestURL))
                    Sender.ClientMessage("Central I/O Terminal updated to: " $ DestURL);
                else
                    Sender.ClientMessage("Central I/O Terminal: Destination rejected by server travel policy.");
            }
        }
    }
    else if (Sender != None && Caps(MutateString) == "QUEST")
    {
        QI = UTronQuestInventory(Sender.FindInventoryType(class'UTron.UTronQuestInventory'));
        if (QI != None && QI.ActiveQuestID != "")
            Sender.ClientMessage("ACTIVE QUEST [" $ QI.ActiveQuestID $ "]: " $ QI.ActiveQuestTitle $ " - " $ QI.ActiveQuestObjective);
        else
        {
            foreach AllActors(class'UTron.UTronQuestManager', QM)
            {
                QM.ResumeOrStartCampaign(Sender);
                break;
            }
        }
    }

    Super.Mutate(MutateString, Sender);
}

defaultproperties
{
}
