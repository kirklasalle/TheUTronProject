class DiscRecoveryTest extends UTronRecovery.BetaRestoration;

var PlayerPawn TestPlayer;
var DeadlyDisc TestDisc;
var DiscFlying Projectile;
var int Phase, Checks, Failures, Waits, Cycles;
var string LoginError;
var vector FirstLocation;

function Check(bool Passed, string Description)
{
    Checks++;
    if (!Passed)
    {
        Failures++;
        Log("[DISC TEST] FAIL: " $ Description $ "; cycle=" $ Cycles
            $ "; player-state=" $ TestPlayer.GetStateName() $ "; weapon=" $ TestPlayer.Weapon
            $ "; disc-state=" $ TestDisc.GetStateName());
    }
}

function Timer()
{
    local JaiLai Basket;
    local Inventory I;
    local int DiscCount, BasketCount;

    switch (Phase)
    {
        case 0:
            Log("[DISC TEST] BASELINE PlayerViewMesh=" $ class'UTron.DeadlyDisc'.Default.PlayerViewMesh);
            TestPlayer = Level.Game.Login("", "?Name=DiscTest?Class=UTron.Tron?Team=0",
                LoginError, class'UTron.Tron');
            Check(TestPlayer != None && LoginError == "", "actual DOT Login");
            if (TestPlayer == None)
            {
                Phase = 9;
                break;
            }
            // Start before throwing so the net-ready timeout cannot restart a pawn mid-trial.
            DeathMatchPlus(Level.Game).bNetReady = False;
            DeathMatchPlus(Level.Game).bRequireReady = False;
            DeathMatchPlus(Level.Game).CountDown = 0;
            DeathMatchPlus(Level.Game).StartMatch();
            TestPlayer.SetPhysics(PHYS_None);
            TestPlayer.GotoState('PlayerWalking');
            Level.Game.AddDefaultInventory(TestPlayer);
            RestorePlayer(TestPlayer);
            TestDisc = DeadlyDisc(TestPlayer.FindInventoryType(class'UTron.DeadlyDisc'));
            Basket = JaiLai(TestPlayer.FindInventoryType(class'UTron.JaiLai'));
            Check(TestDisc != None, "disc granted");
            Check(Basket != None, "Jai-Lai granted on DOT");
            if (TestDisc == None)
            {
                Phase = 9;
                break;
            }
            Check(TestDisc.PlayerViewMesh == LodMesh'UTronRecovery.BetaDisc',
                "recovered first-person mesh bound");
            Check(TestDisc.ThirdPersonMesh == LodMesh'UTronRecovery.BetaDiscPickup',
                "world mesh bound");
            Check(TestDisc.HasAnim('Attack1') && TestDisc.HasAnim('Attack4')
                && TestDisc.HasAnim('Catch1') && TestDisc.HasAnim('Catch4')
                && TestDisc.HasAnim('Hold_Block') && TestDisc.HasAnim('Select1'),
                "throw/catch/block/select animations exist");
            Check(TestDisc.AmmoType != None, "disc ammo initialized");
            Check(Texture'UTronDiscs.Base.metalDisc_01' != None
                && Texture'UTronDiscs.Base.BlueArm_01' != None, "mesh materials resolved");
            Check(TestDisc.TeamArmSkins[0] != None && TestDisc.TeamArmSkins[1] != None
                && TestDisc.TeamArmSkins[2] != None && TestDisc.TeamArmSkins[3] != None
                && TestDisc.TeamProjSkins[0] != None && TestDisc.TeamProjSkins[1] != None
                && TestDisc.TeamProjSkins[2] != None && TestDisc.TeamProjSkins[3] != None,
                "all four team arm/projectile materials resolve");
            Log("[DISC TEST] JAILAI Mesh=" $ Basket.Mesh $ " view=" $ Basket.PlayerViewMesh
                $ " attack=" $ Basket.HasAnim('Attack1') $ " catch=" $ Basket.HasAnim('Catch1'));
            RestorePlayer(TestPlayer);
            for (I = TestPlayer.Inventory; I != None; I = I.Inventory)
            {
                if (I.Class == class'UTron.DeadlyDisc')
                    DiscCount++;
                if (I.Class == class'UTron.JaiLai')
                    BasketCount++;
            }
            Check(DiscCount == 1 && BasketCount == 1, "repeated grant has no duplicates");
            TestPlayer.Weapon = TestDisc;
            Phase = 1;
            Waits = 0;
            break;
        case 1:
            Waits++;
            if (Waits < 20)
                break;
            Check(TestDisc.IsInState('Idle'), "restored selection reaches ready state");
            TestPlayer.bFire = 1;
            TestDisc.Fire(0);
            Phase = 2;
            Waits = 0;
            break;
        case 2:
            Waits++;
            if (Waits < 5)
                break;
            TestPlayer.bFire = 0;
            Phase = 3;
            Waits = 0;
            break;
        case 3:
            Waits++;
            Projectile = TestDisc.Disc;
            if (Projectile == None && Waits < 50)
                break;
            Check(Projectile != None, "natural throw animation creates projectile");
            if (Projectile == None)
            {
                Phase = 9;
                break;
            }
            Check(Projectile.Class == class'UTronRecovery.RestoredDiscFlying',
                "recovered projectile class");
            Check(Projectile.Mesh == LodMesh'UTronRecovery.BetaDiscProj'
                && !Projectile.bHidden && Projectile.DrawType == DT_Mesh,
                "projectile is mesh-rendered and visible");
            FirstLocation = Projectile.Location;
            Phase = 4;
            break;
        case 4:
            Check(Projectile != None && VSize(Projectile.Location - FirstLocation) > 0,
                "projectile moves");
            if (Projectile != None)
            {
                if (Cycles == 5)
                    TestPlayer.Weapon = Weapon(TestPlayer.FindInventoryType(class'UTron.JaiLai'));
                Projectile.GotoState('Returning');
            }
            Phase = 5;
            Waits = 0;
            break;
        case 5:
            Waits++;
            if (TestDisc.Disc != None && !TestDisc.Disc.bDeleteMe && Waits < 400)
                break;
            Check(TestDisc.Disc == None || TestDisc.Disc.bDeleteMe,
                "return/catch removes flying projectile");
            Phase = 6;
            Waits = 0;
            break;
        case 6:
            Waits++;
            if (!TestDisc.IsInState('Idle') && Waits < 100)
                break;
            Check(TestDisc.IsInState('Idle') && !TestDisc.bDiscAway,
                "catch animation restores ready weapon");
            if (Cycles == 5)
                Check(TestPlayer.Weapon != TestDisc, "catch restores disc while another weapon is selected");
            TestPlayer.Weapon = TestDisc;
            TestPlayer.bAltFire = 1;
            TestDisc.AltFire(0);
            Phase = 7;
            break;
        case 7:
            Check(TestDisc.IsInState('Blocking'), "alt-fire enters block");
            TestPlayer.bAltFire = 0;
            Phase = 8;
            Waits = 0;
            break;
        case 8:
            Waits++;
            if (!TestDisc.IsInState('Idle') && Waits < 100)
                break;
            Check(TestDisc.IsInState('Idle'), "release exits block");
            Cycles++;
            Waits = 0;
            if (Cycles < 20)
                Phase = 1;
            else
                Phase = 9;
            break;
        case 9:
            if (TestPlayer != None && TestDisc != None)
            {
                TestPlayer.Weapon = None;
                TestPlayer.DeleteInventory(TestDisc);
                TestDisc.Destroy();
                TestPlayer.Health = 0;
                RestorePlayer(TestPlayer);
                Check(TestPlayer.FindInventoryType(class'UTron.DeadlyDisc') == None,
                    "dead player is not granted weapons");
                TestPlayer.Health = 100;
                RestorePlayer(TestPlayer);
                TestDisc = DeadlyDisc(TestPlayer.FindInventoryType(class'UTron.DeadlyDisc'));
                Check(TestDisc != None && TestPlayer.Weapon == TestDisc,
                    "live player missing disc is re-equipped");
                RestorePlayer(TestPlayer);
                DiscCount = 0;
                for (I = TestPlayer.Inventory; I != None; I = I.Inventory)
                    if (I.Class == class'UTron.DeadlyDisc')
                        DiscCount++;
                Check(DiscCount == 1, "regrant remains duplicate-free");
            }
            Log("[DISC TEST] RESULT: checks=" $ Checks $ "; failures=" $ Failures $ "; cycles=" $ Cycles);
            SetTimer(0, False);
            break;
    }
}

function PostBeginPlay()
{
    Super.PostBeginPlay();
    SetTimer(0.05, True);
}
