"""Native fallback dispatch opens settings without creating a launcher menu."""
import unittest
from harness import create_vm,SOURCE
class MinimapDesignTests(unittest.TestCase):
    def test_retained_hungarian_and_english_help_describe_settings(self):
        vm=create_vm(SOURCE)
        vm.execute('''local p;for _,chapter in ipairs(M.chapters)do if chapter.key=='troubleshooting'then p=chapter end end
        assert(p and p.english:find('right click opens settings',1,true))
        assert(p.hungarian:find('jobb: beállítások',1,true) and not p.hungarian:find('gyorsmenü',1,true))''')
    def test_fallback_right_click_opens_settings_without_sending_or_menu(self):
        vm=create_vm(SOURCE)
        vm.execute('''local b=M.fallbackButton;b.scripts.OnClick(b,'RightButton')
        assert(M.E.lastGroup[2]=='mortoizesAutoFlood' and M.E.lastGroup[3]=='general')
        assert(not M.quickMenu and #sent==0)
        M:QuickMenu(b);assert(not M.quickMenu and #sent==0)
        b.scripts.OnClick(b,'LeftButton');assert(M.window:IsShown() and #sent==0)''')
    def test_drag_and_multi_modifier_clicks_do_not_open_settings(self):
        vm=create_vm(SOURCE)
        vm.execute('''local b=M.fallbackButton;b.mafDragging=true;M:LauncherClick(b,'RightButton');assert(not M.E.lastGroup)
        b.mafDragging=nil;b.mafSuppressUntil=now+1;M:LauncherClick(b,'RightButton');assert(not M.E.lastGroup)
        b.mafSuppressUntil=0;ctrl=true;M:LauncherClick(b,'RightButton');assert(not M.E.lastGroup)
        ctrl=false;alt=true;M:LauncherClick(b,'LeftButton');assert(M.E.lastGroup[3]=='general' and #sent==0)''')
if __name__=='__main__':unittest.main()
