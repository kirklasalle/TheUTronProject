// ====================================================================
//  UTron.UTronQuest
//  Modular Quest Entity for UTron Redigitized (v2.0, null-safe & player-bound).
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

var Pawn QuestOwner;
var bool bActive;
var bool bCompleted;

replication
{
    reliable if (Role == ROLE_Authority)
        QuestID, QuestTitle, QuestDescription, QuestObjective, ObjectiveType, bActive, bCompleted;
}

function ActivateQuest(Pawn Player)
{
    bActive = True;
    bCompleted = False;
    QuestOwner = Player;

    if (Player == None)
        return;

    Log("[UTronQuest] Activated Quest:" @ QuestTitle @ "(" $ QuestID $ ") for Player:" @ Player.GetHumanName());
    if (PlayerPawn(Player) != None)
    {
        PlayerPawn(Player).ClientMessage("NEW MISSION: " $ QuestTitle);
        PlayerPawn(Player).ClientMessage("OBJECTIVE: " $ QuestObjective);
    }
}

function CompleteQuest(Pawn Player)
{
    local class<Inventory> ItemClass;
    local Inventory NewInv;

    if (bCompleted)
        return;

    bActive = False;
    bCompleted = True;

    if (Player == None)
        return;

    Log("[UTronQuest] COMPLETED Quest:" @ QuestTitle @ "(" $ QuestID $ ") by Player:" @ Player.GetHumanName());

    if (RewardScore > 0 && Player.PlayerReplicationInfo != None)
        Player.PlayerReplicationInfo.Score += RewardScore;

    if (RewardItemClass != "")
    {
        ItemClass = class<Inventory>(DynamicLoadObject(RewardItemClass, class'Class'));
        if (ItemClass != None && Player.FindInventoryType(ItemClass) == None)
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

    if (PlayerPawn(Player) != None)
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
    bAlwaysRelevant=False
    RemoteRole=ROLE_SimulatedProxy
}
