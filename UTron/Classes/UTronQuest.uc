// ====================================================================
//  Class:  UTron.UTronQuest
//  Parent: Engine.Info
//
//          -=ViRTUAL INTERACTiVE=-
//  Modular Quest Entity for UTron Open World & Storylines
//  Designed for modders and AI/LLM narrative generation.
// ====================================================================

class UTronQuest extends Info
    config(UTronQuests);

enum EQuestObjectiveType
{
    OBJ_ReachLocation,
    OBJ_CollectItem,
    OBJ_DefeatBoss,
    OBJ_ActivateTerminal,
    OBJ_EscapeVehicle,
    OBJ_Custom
};

var(Quest) config string QuestID;
var(Quest) config string QuestTitle;
var(Quest) config string QuestDescription;
var(Quest) config string QuestObjective;
var(Quest) config EQuestObjectiveType ObjectiveType;
var(Quest) config name TargetActorTag;
var(Quest) config string NextQuestID;
var(Quest) config int RewardScore;
var(Quest) config string RewardItemClass;

var bool bActive;
var bool bCompleted;

replication
{
    reliable if (Role == ROLE_Authority)
        QuestID, QuestTitle, QuestDescription, QuestObjective, ObjectiveType, bActive, bCompleted;
}

function ActivateQuest(pawn Player)
{
    bActive = true;
    bCompleted = false;
    Log("[UTronQuest] Activated Quest:" @ QuestTitle @ "(" $ QuestID $ ") for Player:" @ Player.GetHumanName());
    if (Player.IsA('PlayerPawn'))
    {
        PlayerPawn(Player).ClientMessage("NEW MISSION: " $ QuestTitle);
        PlayerPawn(Player).ClientMessage("OBJECTIVE: " $ QuestObjective);
    }
}

function CompleteQuest(pawn Player)
{
    local class<Inventory> ItemClass;
    local Inventory NewInv;

    if (bCompleted)
        return;

    bActive = false;
    bCompleted = true;
    Log("[UTronQuest] COMPLETED Quest:" @ QuestTitle @ "(" $ QuestID $ ") by Player:" @ Player.GetHumanName());

    if (RewardScore > 0 && Player.PlayerReplicationInfo != None)
        Player.PlayerReplicationInfo.Score += RewardScore;

    if (RewardItemClass != "")
    {
        ItemClass = class<Inventory>(DynamicLoadObject(RewardItemClass, class'Class'));
        if (ItemClass != None)
        {
            NewInv = Spawn(ItemClass);
            if (NewInv != None)
            {
                NewInv.Instigator = Player;
                NewInv.BecomeItem();
                Player.AddInventory(NewInv);
            }
        }
    }

    if (Player.IsA('PlayerPawn'))
    {
        PlayerPawn(Player).ClientMessage("MISSION COMPLETE: " $ QuestTitle);
        if (RewardScore > 0)
            PlayerPawn(Player).ClientMessage("REWARD: +" $ string(RewardScore) $ " Cycles");
    }
}

defaultproperties
{
    QuestID="QUEST_DEFAULT"
    QuestTitle="Grid Infiltration"
    QuestDescription="Standard Grid Operation"
    QuestObjective="Proceed to the indicated Grid coordinates."
    ObjectiveType=OBJ_ReachLocation
    RewardScore=100
    bActive=False
    bCompleted=False
    bAlwaysRelevant=True
    RemoteRole=ROLE_SimulatedProxy
}
