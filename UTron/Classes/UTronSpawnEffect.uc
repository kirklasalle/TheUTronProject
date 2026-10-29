// ====================================================================
//  Class:  UTron.UTronSpawnEffect
//  Parent: Engine.Projectile
//
//  <Enter a description here>
// ====================================================================

class UTronSpawnEffect extends ForceFieldProj;

#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax PACKAGE=UTronMedia1

#exec OBJ LOAD FILE=..\Textures\Belt_fx.utx PACKAGE=Unrealshare.Belt_fx

var texture TeamSpawnSkins[5];

function PostBeginPlay()
{
		Local Pawn P;
		Super.PostBeginPlay();
		
    		P = Pawn(Owner);
        	Multiskins[1] = TeamSpawnSkins[pawn(owner).PlayerReplicationInfo.Team];
		SetCollision(True,True,True);
		PlayAnim('Grow',3.0); 
		if (Charge<10) Charge = 10;
		if (Level.Game.bTeamGame);
		
		//Only do this once.
        	//if (Initialized)
                //return;
        	//Initialized = True;
				    		
}		

function Initialize(pawn Other, bool bOut)
{

}

defaultproperties
{
      TeamSpawnSkins(0)=FireTexture'UnrealShare.Belt_fx.ShieldBelt.RedShield'
      TeamSpawnSkins(1)=FireTexture'UnrealShare.Belt_fx.ShieldBelt.BlueShield'
      TeamSpawnSkins(2)=FireTexture'UnrealShare.Belt_fx.ShieldBelt.Greenshield'
      TeamSpawnSkins(3)=FireTexture'UnrealShare.Belt_fx.ShieldBelt.N_Shield'
      TeamSpawnSkins(4)=Texture'Botpack.LadrStatic.Static.Static_A00'
      DrawScale=2.500000
      CollisionRadius=60.000000
      CollisionHeight=100.000000
}
