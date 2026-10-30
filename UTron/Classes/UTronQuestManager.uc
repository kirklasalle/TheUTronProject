// ====================================================================
//  Class:  UTron.UTronQuestManager
//  Parent: Engine.Info
//
//          -=ViRTUAL INTERACTiVE=-
//  Modular Quest Manager & Storyline Engine for UTron
//  Manages the canonical "Tron Re-Digitized" storyline
//  and extensible quest tables for modders & AI/LLM narrative generation.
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

var UTronQuest ActiveQuests[8];
var int NumActiveQuests;

event PostBeginPlay()
{
    Super.PostBeginPlay();
    InitializeStoryline();
}

function InitializeStoryline()
{
    // Canonical Short Film Storyline: "Tron Re-Digitized"
    RegisterStoryQuest(0, "REDIG_01", "The Portable Digitizer", "Locate and secure the prototype handheld digitizer device in Sector 4.", 'Sector4_Lab', "REDIG_02", 250);
    RegisterStoryQuest(1, "REDIG_02", "Securing The Apex Digitron", "Acquire the high-performance Digitron pursuit vehicle from the vehicle depot.", 'Vehicle_Depot', "REDIG_03", 500);
    RegisterStoryQuest(2, "REDIG_03", "Corridor Transit", "Navigate through the outer grid sectors, evading MCP Recon sentinels.", 'Outer_Highway', "REDIG_04", 750);
    RegisterStoryQuest(3, "REDIG_04", "I/O Pipeline Breach", "Breach the primary I/O transmission conduit while MCP forces pursue.", 'IOPipeline_Entrance', "REDIG_05", 1000);
    RegisterStoryQuest(4, "REDIG_05", "Escape to the Real World", "Engage the portable digitizer at terminal velocity inside the I/O beam core.", 'MCP_CoreEscape', "", 5000);
    NumRegisteredQuests = 5;
    Log("[UTronQuestManager] Initialized canonical Tron Re-Digitized storyline (" $ string(NumRegisteredQuests) $ " stages).");
}

function RegisterStoryQuest(int Index, string QID, string Title, string Objective, name Target, string NextID, int RewardVal)
{
    if (Index < 16)
    {
        QuestRegistry[Index].QuestID = QID;
        QuestRegistry[Index].QuestTitle = Title;
        QuestRegistry[Index].QuestObjective = Objective;
        QuestRegistry[Index].TargetTag = Target;
        QuestRegistry[Index].NextQuestID = NextID;
        QuestRegistry[Index].Reward = RewardVal;
    }
}

function UTronQuest StartQuest(pawn Player, string QID)
{
    local int i;
    local UTronQuest NewQ;

    for (i = 0; i < NumRegisteredQuests; i++)
    {
        if (QuestRegistry[i].QuestID ~= QID)
        {
            NewQ = Spawn(class'UTron.UTronQuest');
            if (NewQ != None)
            {
                NewQ.QuestID = QuestRegistry[i].QuestID;
                NewQ.QuestTitle = QuestRegistry[i].QuestTitle;
                NewQ.QuestObjective = QuestRegistry[i].QuestObjective;
                NewQ.TargetActorTag = QuestRegistry[i].TargetTag;
                NewQ.NextQuestID = QuestRegistry[i].NextQuestID;
                NewQ.RewardScore = QuestRegistry[i].Reward;
                NewQ.ActivateQuest(Player);

                if (NumActiveQuests < 8)
                {
                    ActiveQuests[NumActiveQuests] = NewQ;
                    NumActiveQuests++;
                }
                return NewQ;
            }
        }
    }
    return None;
}

function NotifyObjectiveReached(pawn Player, name ObjectiveTag)
{
    local int i;
    local string NextQ;

    for (i = 0; i < NumActiveQuests; i++)
    {
        if (ActiveQuests[i] != None && ActiveQuests[i].bActive)
        {
            if (ActiveQuests[i].TargetActorTag == ObjectiveTag)
            {
                NextQ = ActiveQuests[i].NextQuestID;
                ActiveQuests[i].CompleteQuest(Player);

                if (NextQ != "")
                    StartQuest(Player, NextQ);
                break;
            }
        }
    }
}

defaultproperties
{
    bAlwaysRelevant=True
    RemoteRole=ROLE_SimulatedProxy
}
