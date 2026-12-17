// ====================================================================
//  UTron.UTronQuestManager
//  Per-player travel-persistent Storyline & Quest Engine (v2.0).
//  Eliminates the 8-slot global exhaustion leak & preserves custom INI quests.
// ====================================================================
class UTronQuestManager extends Info
    config(UTronQuests);

struct FQuestDefinition
{
    var string QuestID;
    var string QuestTitle;
    var string QuestObjective;
    var string Description;
    var name TargetTag;
    var string NextQuestID;
    var int Reward;
};

var config FQuestDefinition QuestRegistry[16];
var config int NumRegisteredQuests;

var UTronQuest ActiveQuests[32];
var int NumActiveQuests;

event PostBeginPlay()
{
    Super.PostBeginPlay();
    InitializeStoryline();
}

function InitializeStoryline()
{
    local int ExistingCount;

    ExistingCount = NumRegisteredQuests;

    // Canonical 5-stage storyline ("Tron Re-Digitized"); preserves custom modder entries at indices 5..15
    RegisterStoryQuest(0, "REDIG_01", "The Portable Digitizer",
        "Locate and secure the prototype handheld digitizer device in Sector 4.",
        'Sector4_Lab', "REDIG_02", 250);
    RegisterStoryQuest(1, "REDIG_02", "Securing The Apex Digitron",
        "Acquire the high-performance Digitron pursuit vehicle from the vehicle depot.",
        'Vehicle_Depot', "REDIG_03", 500);
    RegisterStoryQuest(2, "REDIG_03", "Corridor Transit",
        "Navigate through the outer grid sectors, evading MCP Recon sentinels.",
        'Outer_Highway', "REDIG_04", 750);
    RegisterStoryQuest(3, "REDIG_04", "I/O Pipeline Breach",
        "Breach the primary I/O transmission conduit while MCP forces pursue.",
        'IOPipeline_Entrance', "REDIG_05", 1000);
    RegisterStoryQuest(4, "REDIG_05", "Escape to the Real World",
        "Engage the portable digitizer at terminal velocity inside the I/O beam core.",
        'MCP_CoreEscape', "", 5000);

    if (ExistingCount > 5 && ExistingCount <= 16)
        NumRegisteredQuests = ExistingCount;
    else
        NumRegisteredQuests = 5;

    Log("[UTronQuestManager] Canonical Tron Re-Digitized storyline online (" $ string(NumRegisteredQuests) $ " stages).");
}

function RegisterStoryQuest(int Index, string QID, string Title, string Objective, name Target, string NextID, int RewardVal)
{
    if (Index >= 0 && Index < 16)
    {
        QuestRegistry[Index].QuestID = QID;
        QuestRegistry[Index].QuestTitle = Title;
        QuestRegistry[Index].QuestObjective = Objective;
        QuestRegistry[Index].TargetTag = Target;
        QuestRegistry[Index].NextQuestID = NextID;
        QuestRegistry[Index].Reward = RewardVal;
    }
}

function UTronQuestInventory EnsureQuestTracker(Pawn Player)
{
    local UTronQuestInventory QI;

    if (Player == None)
        return None;

    QI = UTronQuestInventory(Player.FindInventoryType(class'UTron.UTronQuestInventory'));
    if (QI == None)
    {
        QI = Spawn(class'UTron.UTronQuestInventory');
        if (QI != None)
            QI.GiveTo(Player);
    }
    return QI;
}

function int FindQuestIndex(string QID)
{
    local int i;

    for (i = 0; i < NumRegisteredQuests && i < 16; i++)
    {
        if (QuestRegistry[i].QuestID ~= QID)
            return i;
    }
    return -1;
}

function UTronQuest StartQuest(Pawn Player, string QID)
{
    local int Idx, Slot;
    local UTronQuest NewQ;
    local UTronQuestInventory QI;

    if (Player == None)
        return None;

    Idx = FindQuestIndex(QID);
    if (Idx < 0)
        return None;

    QI = EnsureQuestTracker(Player);
    if (QI != None)
    {
        QI.ActiveQuestID = QuestRegistry[Idx].QuestID;
        QI.ActiveQuestTitle = QuestRegistry[Idx].QuestTitle;
        QI.ActiveQuestObjective = QuestRegistry[Idx].QuestObjective;
        QI.ActiveTargetTag = QuestRegistry[Idx].TargetTag;
    }

    NewQ = Spawn(class'UTron.UTronQuest');
    if (NewQ != None)
    {
        NewQ.QuestID = QuestRegistry[Idx].QuestID;
        NewQ.QuestTitle = QuestRegistry[Idx].QuestTitle;
        NewQ.QuestObjective = QuestRegistry[Idx].QuestObjective;
        NewQ.TargetActorTag = QuestRegistry[Idx].TargetTag;
        NewQ.NextQuestID = QuestRegistry[Idx].NextQuestID;
        NewQ.RewardScore = QuestRegistry[Idx].Reward;
        NewQ.ActivateQuest(Player);

        // Reuse any completed/empty slot so ActiveQuests[32] never leaks or overflows
        for (Slot = 0; Slot < 32; Slot++)
        {
            if (ActiveQuests[Slot] == None || !ActiveQuests[Slot].bActive || ActiveQuests[Slot].bDeleteMe)
            {
                if (ActiveQuests[Slot] != None && !ActiveQuests[Slot].bDeleteMe)
                    ActiveQuests[Slot].Destroy();
                ActiveQuests[Slot] = NewQ;
                if (Slot >= NumActiveQuests)
                    NumActiveQuests = Slot + 1;
                break;
            }
        }
    }
    return NewQ;
}

function ResumeOrStartCampaign(Pawn Player)
{
    local UTronQuestInventory QI;

    if (Player == None || Player.IsA('Spectator'))
        return;

    QI = EnsureQuestTracker(Player);
    if (QI != None && QI.ActiveQuestID != "")
        StartQuest(Player, QI.ActiveQuestID);
    else
        StartQuest(Player, "REDIG_01");
}

function NotifyObjectiveReached(Pawn Player, name ObjectiveTag)
{
    local int i, QIdx;
    local string NextQ;
    local UTronQuestInventory QI;

    if (Player == None || ObjectiveTag == '')
        return;

    QI = EnsureQuestTracker(Player);
    if (QI != None && QI.ActiveTargetTag == ObjectiveTag && QI.ActiveQuestID != "")
    {
        QIdx = FindQuestIndex(QI.ActiveQuestID);
        if (QIdx >= 0)
        {
            NextQ = QuestRegistry[QIdx].NextQuestID;
            QI.CompletedQuestMask = QI.CompletedQuestMask | (1 << QIdx);
            QI.TotalQuestsCompleted++;

            // Complete matching active quest actor if present
            for (i = 0; i < 32; i++)
            {
                if (ActiveQuests[i] != None && ActiveQuests[i].bActive
                    && (ActiveQuests[i].QuestOwner == Player || ActiveQuests[i].QuestOwner == None)
                    && ActiveQuests[i].TargetActorTag == ObjectiveTag)
                {
                    ActiveQuests[i].CompleteQuest(Player);
                    ActiveQuests[i].Destroy();
                    ActiveQuests[i] = None;
                    break;
                }
            }

            if (NextQ != "")
                StartQuest(Player, NextQ);
            else
            {
                QI.ActiveQuestID = "";
                QI.ActiveTargetTag = '';
                if (PlayerPawn(Player) != None)
                    PlayerPawn(Player).ClientMessage("=== CAMPAIGN COMPLETE: ESCAPED THE GAME GRID TO THE USER WORLD! ===");
            }
            return;
        }
    }
}

defaultproperties
{
    bAlwaysRelevant=False
    RemoteRole=ROLE_None
}
