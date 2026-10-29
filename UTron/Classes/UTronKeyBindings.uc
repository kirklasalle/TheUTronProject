// ====================================================================
//  Class:  UTronMenu.UTronKeyBindings
//  Parent: UTronMenu.UTronExtraKeyBindings
//
//  <Enter a description here>
// ====================================================================

class UTronKeyBindings extends UTronExtrakeybindings;
/*
How to use this,

1) subclass UTExtraKeyBindings.
2) put the name of your mod in the SectionName variable
3) put the descriptions of the actions in the LabelList array.
4) put the exec functions to be bound in the AliasNames array.
5) make a PackageName.ini file with the following data in it:

[Public]
Object=(Name=MyPackage.UTronKeyBindings,Class=Class,MetaClass=UronMenu.UTronExtraKeyBindings)
*/

defaultproperties
{
}
