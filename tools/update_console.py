import sys

def update_console(path):
    with open(path, 'r', encoding='latin1') as f:
        content = f.read()

    target = """\tif( Key == IK_Escape )
\t{
\t\tif ( (Viewport.Actor.Level.NetMode == NM_Standalone)
\t\t\t && Viewport.Actor.Level.Game.IsA('TrophyGame') )
\t\t{
\t\t\tbQuickKeyEnable = False;
\t\t\tLaunchUWindow();
\t\t\tbLocked = True;
\t\t\tUMenuRootWindow(Root).MenuBar.HideWindow();
\t\t\tManagerMenu = ManagerWindowStub(Root.CreateWindow(class<UWindowWindow>(DynamicLoadObject(ManagerWindowClass, Class'Class')), 100, 100, 200, 200, Root, True));
\t\t\treturn true;
\t\t}
\t}"""

    replacement = """\tif( Key == IK_Escape )
\t{
\t\tif ( (Viewport.Actor.Level.NetMode == NM_Standalone)
\t\t\t && Viewport.Actor.Level.Game.IsA('TrophyGame') )
\t\t{
\t\t\tbQuickKeyEnable = False;
\t\t\tLaunchUWindow();
\t\t\tbLocked = True;
\t\t\tUMenuRootWindow(Root).MenuBar.HideWindow();
\t\t\tManagerMenu = ManagerWindowStub(Root.CreateWindow(class<UWindowWindow>(DynamicLoadObject(ManagerWindowClass, Class'Class')), 100, 100, 200, 200, Root, True));
\t\t\treturn true;
\t\t}

\t\tbLocked = False;
\t\tbQuickKeyEnable = False;
\t\tLaunchUWindow();
\t\tif (UTronRootWindow(Root) != None && UTronRootWindow(Root).MenuBar != None)
\t\t\tUTronRootWindow(Root).MenuBar.ShowWindow();
\t\treturn true;
\t}"""

    if target not in content:
        print(f"Target not found in {path}")
        return

    content = content.replace(target, replacement)
    with open(path, 'w', encoding='latin1') as f:
        f.write(content)
    print(f"Successfully updated {path}")

update_console('G:/UnrealTournament/UTronMenu/Classes/UTronConsole.uc')
update_console('D:/Projects/GameDevelopment/TheUTronProject/UTronMenu/Classes/UTronConsole.uc')

