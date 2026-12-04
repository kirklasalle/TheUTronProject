"""One-off migration: make Escape open the UTron menu bar in UTronConsole.uc.

Safe by default: importing does nothing, and running without --apply only
reports what would change. Paths must be passed explicitly.

    python update_console.py UTronMenu/Classes/UTronConsole.uc           # dry run
    python update_console.py --apply UTronMenu/Classes/UTronConsole.uc
"""

import argparse
import sys


def update_console(path, apply=False):
    """Returns True if the file needs (or received) the patch."""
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

    if replacement in content:
        print(f"Already patched: {path}")
        return False
    if content.count(target) != 1:
        print(f"Target not found exactly once in {path}; refusing to patch")
        return False

    if not apply:
        print(f"[dry run] Would patch {path}")
        return True

    content = content.replace(target, replacement)
    with open(path, 'w', encoding='latin1') as f:
        f.write(content)
    print(f"Successfully updated {path}")
    return True


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("paths", nargs="+", help="UTronConsole.uc files to patch")
    parser.add_argument("--apply", action="store_true", help="write changes (default is a dry run)")
    args = parser.parse_args(argv)
    for path in args.paths:
        update_console(path, apply=args.apply)
    return 0


if __name__ == "__main__":
    sys.exit(main())

