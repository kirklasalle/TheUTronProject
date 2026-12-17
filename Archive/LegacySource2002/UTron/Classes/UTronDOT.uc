// ====================================================================
//  Class:  UTron.UTronDOT
//  Parent: UTron.UTronTeamGamePlus
//
//  <Enter a description here>
// ====================================================================

class UTronDOT extends UTronArcadeGame
        config(UTronProject);

#exec AUDIO IMPORT FILE="Sounds\ARCADESFXSpawn.wav" NAME="Newlife" GROUP=vaders

var() int PointsPerKill;
var bool bscoreteamkills;
var config bool bHighDetailGhosts;
var int TotalKills, NumGhosts;
var localized string AltStartupMessage;
var PlayerPawn LocalPlayer;


//============================================================
function bool CheckReplacement(Actor Other, out byte bSuperRelevant)

{
     if(Other.IsA('ImpactHammer') || Other.IsA('Enforcer') || Other.Isa('Shockrifle')
      || Other.Isa('PulseGun') || Other.Isa('Ripper') || Other.Isa('Minigun2')
      || Other.Isa('UT_Eightball') || Other.IsA('Translocator'))
              return false;
     //return true;
}

function bool IsRelevant(actor Other)
{
    local Mutator M;
    local bool bArenaMutator;

    for (M = BaseMutator; M != None; M = M.NextMutator)
    {
        if (M.IsA('Arena'))
            bArenaMutator = True;
    }

    if ( bArenaMutator )
    {
        if ( Other.IsA('Inventory') && (Inventory(Other).MyMarker != None) && !Other.IsA('UT_Jumpboots') && !Other.IsA('Ammo'))
        {
            Inventory(Other).MyMarker.markedItem = None;
            return false;
        }
    } else {
        if ( Other.IsA('Inventory') && (Inventory(Other).MyMarker != None) && !Other.IsA('UT_Jumpboots'))
        {
            Inventory(Other).MyMarker.markedItem = None;
            return false;
        }
    }

    return Super.IsRelevant(Other);
}

function StartMatch()
{

	//play sound for start game Original Disc Of Tron start audio
        PlaySound(Sound'UTronMedia1.ARCADESarkGameStart',SLOT_Misc, 13.0, true,,);
	Super.Startmatch();
}

function AddDefaultInventory(pawn PlayerPawn)
{
    local Weapon NewWeapon;
    local Inventory Inv, NextInv;

    if (PlayerPawn.IsA('Spectator') || (bRequireReady && (CountDown > 0)))
        return;

    // Clear generic weapons
    for (Inv = PlayerPawn.Inventory; Inv != None; Inv = NextInv)
    {
        NextInv = Inv.Inventory;
        if (Inv.IsA('ImpactHammer') || Inv.IsA('Enforcer') || Inv.IsA('Translocator'))
        {
            PlayerPawn.DeleteInventory(Inv);
            Inv.Destroy();
        }
    }

    // Equip Discs of UTron Arcade signature weapons
    GiveWeapon(PlayerPawn, "UTron.DeadlyDisc");
    GiveWeapon(PlayerPawn, "UTron.JaiLai");

    NewWeapon = Weapon(PlayerPawn.FindInventoryType(class'UTron.DeadlyDisc'));
    if (NewWeapon != None)
    {
        PlayerPawn.Weapon = NewWeapon;
        PlayerPawn.PendingWeapon = None;
        NewWeapon.Instigator = PlayerPawn;
        NewWeapon.BringUp();
        if (PlayerPawn.IsA('PlayerPawn'))
            PlayerPawn(PlayerPawn).ChangedWeapon();
    }
}

function bool RestartPlayer(pawn aPlayer)
{
    local bool bSuccess;
    bSuccess = Super.RestartPlayer(aPlayer);
    if (bSuccess && aPlayer != None)
    {
        aPlayer.Health = aPlayer.Default.Health;
        aPlayer.bHidden = False;
        AddDefaultInventory(aPlayer);
    }
    return bSuccess;
}

defaultproperties
{
      PointsPerKill=100
      bScoreTeamKills=False
      bHighDetailGhosts=False
      TotalKills=0
      NumGhosts=0
      AltStartupMessage=""
      LocalPlayer=None
      maxcombatants=4
      WaitTimeout=10
      FriendlyFireScale=1.000000
      MaxTeams=4
      GoalTeamScore=10.000000
      FragLimit=3
      TimeLimit=5
      bUseTranslocator=True
      TourneyMessage="Greetings Program!"
      MaxCommanders=0
      bNoMonsters=True
      ScoreBoardType=Class'UTron.UTronDOTScoreBoard'
      BotMenuType="UTronMenu.UTronBotConfigSClient"
      RulesMenuType="UTronMenu.UTronRulesCWindow"
      MapListType=Class'UTron.DOTMaplist'
      GameName="Discs of UTron Arcade"
}
