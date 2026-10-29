//=============================================================================
// Tron.
//=============================================================================

class FlynnBot extends UTronMaleBotPlus;

function ForceMeshToExist()
{
    Spawn(class'Flynn');
}

static function SetMultiSkin(Actor SkinActor, string SkinName, string FaceName, byte TeamNum)
{
    local string MeshName, SkinItem, SkinPackage;

    MeshName = SkinActor.GetItemName(string(SkinActor.Mesh));

    SkinItem = SkinActor.GetItemName(SkinName);
    SkinPackage = Left(SkinName, Len(SkinName) - Len(SkinItem));

    if(SkinPackage == "")
    {
        SkinPackage="FlynnSkins.";
        SkinName=SkinPackage$SkinName;
    }

    if( TeamNum != 255 )
    {
        if(!SetSkinElement(SkinActor, 0, SkinName$"1T_"$String(TeamNum), default.DefaultSkinName$"1T_"$String(TeamNum)))
        {
            if(!SetSkinElement(SkinActor, 0, SkinName$"1", default.DefaultSkinName$"1"))
            {
                SetSkinElement(SkinActor, 0, default.DefaultSkinName$"1T_"$String(TeamNum), default.DefaultSkinName$"1T_"$String(TeamNum));
                SkinName=default.DefaultSkinName;
            }
        }
        SetSkinElement(SkinActor, 1, SkinName$"2T_"$String(TeamNum), SkinName$"2T_"$String(TeamNum));
        SetSkinElement(SkinActor, 2, SkinName$"3T_"$String(TeamNum), SkinName$"3T_"$String(TeamNum));
        SetSkinElement(SkinActor, 3, SkinName$"4T_"$String(TeamNum), SkinName$"4T_"$String(TeamNum));
    }
    else
    {
        if(!SetSkinElement(SkinActor, 0, SkinName$"1", default.DefaultSkinName))
            SkinName=default.DefaultSkinName;

        SetSkinElement(SkinActor, 1, SkinName$"2", SkinName$"2");
        SetSkinElement(SkinActor, 2, SkinName$"3", SkinName$"3");
        SetSkinElement(SkinActor, 3, SkinName$"4", SkinName$"4");
    }
//no face stuff
//    if( Pawn(SkinActor) != None )
//        Pawn(SkinActor).PlayerReplicationInfo.TalkTexture = Texture(DynamicLoadObject(SkinName$"flyn5", class'Texture'));
}

defaultproperties
{
      FixedSkin=3
      TeamSkin1=2
      TeamSkin2=1
      DefaultSkinName="FlynnSkins.flyn"
      DefaultPackage="FlynnSkins."
      SelectionMesh="UTron.FlynnSelect"
      Mesh=LodMesh'UTron.Flynn'
      DrawScale=1.200000
}
