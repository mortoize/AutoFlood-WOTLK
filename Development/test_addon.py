"""Offline Lua 5.1 behavior scenarios. No real chat or WoW process is contacted."""
import argparse,json,hashlib,zipfile,tempfile
from pathlib import Path
from harness import create_vm,SOURCE,ROOT,LUA_FILES

SCENARIOS=[
 ('city pause follows native client rather than interface selection',"function GetLocale()return 'ruRU'end;M.DocumentationLocale:SetSelection('deDE');M.conditions.cities='Stormwind City';M:BuildCitySet();M.conditions.pauseOutsideCities=true;zoneName='Штормград';assert(not M:AutomaticPauseReason());zoneName='Элвиннский лес';assert(M:AutomaticPauseReason()=='CITY');assert(#sent==0)"),

 ('cold login is stopped and idle',"assert(not M.running and not M.pump:GetScript('OnUpdate'));assert(M.char.draft.message=='');assert(#sent==0);assert(not M.window:IsShown())"),
 ('invalid intervals and text cannot send',"for _,n in ipairs({'','abc','0','-1','9','10.5','inf','1e309'}) do M.char.draft.interval=n;assert(not M:Start()) end;M.char.draft.interval=60;for _,s in ipairs({'','  ','hello\\nworld',string.rep('x',256),string.char(255)}) do M.char.draft.message=s;assert(not M:Start()) end;assert(#sent==0)"),
 ('UTF-8 byte budget and exact percent text',"M.char.draft.message=string.rep('á',127)..'x';assert(M:Start());assert(#sent[1].text==255);M:Stop();now=102;M.char.draft.message=string.rep('á',128);assert(not M:Start());M.char.draft.message='100%1 ready';assert(M:Start());assert(sent[2].text=='100%1 ready')"),
 ('invalid UTF-8 ranges rejected',"for _,s in ipairs({string.char(192,128),string.char(224,128,128),string.char(237,160,128),string.char(240,128,128,128),string.char(244,144,128,128),string.char(226,130)}) do M.char.draft.message=s;assert(not M:Start()) end;assert(#sent==0)"),
 ('immediate start and stop have one scheduler',"M.char.draft.message='one';assert(M:Start());assert(M:Start());assert(#sent==1);Advance(59);assert(#sent==1);Advance(1);assert(#sent==2);M:Stop();assert(not M.pump:GetScript('OnUpdate'));Advance(999);assert(#sent==2)"),
 ('delayed first request',"M.char.draft.message='one';M.char.draft.immediate=false;assert(M:Start());Advance(59);assert(#sent==0);Advance(1);assert(#sent==1)"),
 ('large lag never catches up',"M.char.draft.message='one';assert(M:Start());Advance(900);assert(#sent==2);M:Tick();assert(#sent==2);assert(M.nextAt==1060)"),
 ('active text uses a frozen snapshot',"M.char.draft.message='old';assert(M:Start());M:SetDraft('message','new');M:SetDraft('interval','20');Advance(60);assert(sent[2].text=='old');assert(M:IsDirty());assert(M:Apply());assert(not M:IsDirty());Advance(19);assert(#sent==2);Advance(1);assert(sent[3].text=='new')"),
 ('manual and automatic dispatch cannot duplicate',"M.char.draft.message='one';M:Start();now=160;assert(M:SendNow());M:Tick();assert(#sent==2 and M.nextAt==220);assert(not M:SendNow());Advance(60);assert(#sent==3)"),
 ('manual while running sends active text',"M.char.draft.message='old';M:Start();M:SetDraft('message','new');now=102;assert(M:SendNow());assert(sent[2].text=='old');M:Stop();now=104;assert(M:SendNow());assert(sent[3].text=='new');assert(not M.pump:GetScript('OnUpdate'))"),
 ('channel renumber follows exact name',"M.char.draft.message='one';M:SetDraft('target',{kind='CHANNEL',name='Trade'});M:Start();assert(sent[1].id==2);joined={{2,'General'},{7,'Trade'}};Advance(60);assert(sent[2].id==7)"),
 ('missing channel waits without SAY fallback',"M.char.draft.message='one';M:SetDraft('target',{kind='CHANNEL',name='Trade'});M:Start();joined={{2,'General'}};Advance(60);assert(#sent==1 and M.phase=='WAITING');Advance(500);assert(#sent==1);joined={{5,'Trade'}};M:CheckContext();assert(M.nextAt==now+60);Advance(59);assert(#sent==1);Advance(1);assert(sent[2].kind=='CHANNEL' and sent[2].id==5)"),
 ('ambiguous and mismatched channels fail closed',"M.char.draft.message='one';M:SetDraft('target',{kind='CHANNEL',name='Trade'});joined={{2,'Trade'},{3,'Trade'}};assert(not M:Start());joined={{2,'Trade'}};GetChannelName=function() return 2,'Other' end;assert(not M:Start());assert(#sent==0)"),
 ('group context and original battleground token',"M.char.draft.message='one';for _,kind in ipairs({'GUILD','PARTY','RAID','BATTLEGROUND','INSTANCE_CHAT'}) do M.char.draft.target={kind=kind};guild=false;party=0;raid=0;instanceType='none';assert(not M:Start()) end;M.char.draft.target={kind='BATTLEGROUND'};instanceType='pvp';assert(M:Start());assert(sent[1].kind=='BATTLEGROUND');instanceType='arena';M:CheckContext();assert(M.phase=='WAITING')"),
 ('changing target stops active work',"M.char.draft.message='one';M:Start();M:SetDraft('target',{kind='GUILD'});assert(not M.running and not M.pump:GetScript('OnUpdate'));Advance(100);assert(#sent==1)"),
 ('world loading suspends and reschedules',"M.char.draft.message='one';M:Start();M.frame.scripts.OnEvent(M.frame,'PLAYER_LEAVING_WORLD');Advance(200);assert(#sent==1);M.frame.scripts.OnEvent(M.frame,'PLAYER_ENTERING_WORLD');assert(M.nextAt==now+60);Advance(60);assert(#sent==2)"),
 ('chat error waits and Apply cannot bypass',"M.char.draft.message='one';M:Start();M:ObserveError(ERR_CHAT_THROTTLED);assert(M.phase=='WAITING');local hold=M.holdUntil;M:SetDraft('interval',10);M:Apply();assert(M.holdUntil==hold);assert(not M:SendNow());Advance(59);assert(#sent==1);Advance(1);assert(M.phase=='RUNNING' and #sent==1);Advance(10);assert(#sent==2)"),
 ('own echo needs matching text author and channel',"M.char.draft.message='one';M:SetDraft('target',{kind='CHANNEL',name='Trade'});M:Start();M:ObserveEcho('CHAT_MSG_CHANNEL','one','Other',nil,nil,nil,nil,nil,2,'Trade');assert(not M.lastRequest.echo);M:ObserveEcho('CHAT_MSG_CHANNEL','one','Mortoize',nil,nil,nil,nil,nil,3,'Trade');assert(not M.lastRequest.echo);M:ObserveEcho('CHAT_MSG_CHANNEL','one','Mortoize',nil,nil,nil,nil,nil,2,'Trade');assert(M.lastRequest.echo);M:ObserveError(ERR_CHAT_THROTTLED);assert(M.phase=='RUNNING')"),
 ('stale echo does not confirm later text',"M.char.draft.message='old';M:Start();M:SetDraft('message','new');M:Apply();assert(not M.lastRequest);now=102;M:SendNow();M:ObserveEcho('CHAT_MSG_SAY','old','Mortoize');assert(not M.lastRequest.echo);M:ObserveEcho('CHAT_MSG_SAY','new','Mortoize');assert(M.lastRequest.echo)"),
 ('API errors do not raise through timer',"M.char.draft.message='one';failSend=true;assert(M:Start());assert(#sent==0 and M.lastRequest.failed and M.phase=='WAITING');Advance(5);assert(#sent==0)"),
 ('commands preserve links and do not claim old aliases',"M:Command('message 100% |Hitem:123:0:0:0:0:0:0:0|h[Item]|h');assert(M.char.draft.message:find('100%',1,true));M:Command('channel 4');assert(M.char.draft.target.name=='World');M:Command('rate 10');assert(M.char.draft.interval==10);assert(#sent==0);assert(not SLASH_AUTOFLOOD1);assert(SLASH_MORTOIZESAUTOFLOOD1=='/maf')"),
 ('real UI callbacks update drafts without Enter',"M:ToggleUI(true);M.window.editor:SetText('typed');M.window.rate:SetText('12');assert(M.char.draft.message=='typed' and M.char.draft.interval=='12');Click(M.window.start);assert(sent[1].text=='typed' and M.active.interval==12);M.window:Hide();assert(M.running);Click(M.window.start);assert(not M.running)"),
 ('focused input preserves native caret and profile border',"M:ToggleUI(true);local e=M.window.editor;local border=e.backdrop;local r,g,b,a=border:GetBackdropBorderColor();e:SetFocus();assert(e:GetBlinkSpeed()==.5);assert(select(1,border:GetBackdropBorderColor())==M.blue[1]);M:RefreshTheme();assert(select(1,border:GetBackdropBorderColor())==M.blue[1]);e:ClearFocus();assert(select(1,border:GetBackdropBorderColor())==r);assert(e:GetBlinkSpeed()==0);assert(border:GetParent()==M.window.editorHost and e:GetFrameLevel()>border:GetFrameLevel())"),
 ('link handler is scoped and keeps original return values',"local a,b=ChatEdit_InsertLink('outside');assert(a=='original' and b=='outside');M:ToggleUI(true);M.window.editor:SetFocus();ChatEdit_InsertLink('|Hitem:1|h[Item]|h');assert(M.char.draft.message=='|Hitem:1|h[Item]|h');assert(originalLinkCalls==1);M.window.editor:SetText(string.rep('x',250));ChatEdit_InsertLink('|Hitem:1|h[Item]|h');assert(#M.char.draft.message==250);M.window:Hide();ChatEdit_InsertLink('other');assert(originalLinkCalls==2)"),
 ('dropdown has eight visible rows and paged native controls',"M:ToggleUI(true);for n=1,20 do joined[n]={n,'Channel'..n} end;M:ChooseChannel();assert(#M.choices.rows==8);Click(M.choices.next);assert(M.choices.offset==8);local t=M.choices.rows[1].choice.target;Click(M.choices.rows[1]);assert(M:TargetEqual(M.char.draft.target,t));assert(not M.choices:IsShown())"),
 ('configuration opens once and combat defers',"M:OpenConfiguration('help');M:OpenConfiguration('help');assert(M.E.toggleCount==1);assert(M.E.lastGroup[2]=='mortoizesAutoFlood' and M.E.lastGroup[3]=='help');combat=true;M:OpenConfiguration('appearance');assert(M.pendingConfig=='appearance');combat=false;M.frame.scripts.OnEvent(M.frame,'PLAYER_REGEN_ENABLED');assert(not M.pendingConfig and M.E.lastGroup[3]=='appearance')"),
 ('all ten help languages share search without changing chat data',"local L=M.DocumentationLocale;for _,language in ipairs({'enUS','huHU','deDE','frFR','esES','esMX','ruRU','koKR','zhCN','zhTW'}) do assert(L:SetSelection(language));for _,id in ipairs(L.guide.order)do assert(#M:HelpText(id)>100)end end;L:SetSelection('enUS');L.query='zzyyxx';assert(M:HelpText():find('No matching'));L.query='%';assert(type(M:HelpText())=='string')"),
 ('fallback launcher does not send and dragging suppresses clicks',"assert(M.fallbackButton and M.launcherButton==M.fallbackButton);local b=M.fallbackButton;M:LauncherClick(b,'LeftButton');assert(M.window:IsShown());b.mafSuppressUntil=now+1;M:LauncherClick(b,'LeftButton');assert(M.window:IsShown());assert(#sent==0);M:SetLauncherVisible(false);assert(not b:IsShown());M:SetLauncherVisible(true);assert(b:IsShown())"),
 ('addon logout clears active state',"M.char.draft.message='one';M:Start();M.frame.scripts.OnEvent(M.frame,'PLAYER_LOGOUT');assert(not M.running and not M.active and not M.pump:GetScript('OnUpdate'));assert(M.char.draft.message=='one')"),
 ('resizing persists dimensions and keeps actions inside',"M:ToggleUI(true);local f=M.window;f:SetSize(750,768);f.resize.scripts.OnMouseUp(f.resize);assert(M.char.uiWidth==750 and M.char.uiHeight==768);assert(f.editorHost:GetHeight()==170);assert(f.help:GetRight()<f:GetRight() and f.receipt:GetBottom()>f:GetBottom());f:SetSize(520,648);assert(f.help:GetRight()<f:GetRight())"),
 ('saved draft never activates on login',"M:Stop();M.initialized=nil;MortoizesAutoFloodCharDB={schema=1,draft={message='saved message',interval=15,target={kind='GUILD'},immediate=true},minimap={hide=true}};M:Initialize();assert(M.char.draft.message=='saved message');assert(not M.running and not M.pump:GetScript('OnUpdate') and #sent==0)"),
 ('unknown and stale chat errors cannot pause a run',"M.char.draft.message='one';M:Start();M:ObserveError('Unrelated failure');assert(M.phase=='RUNNING');now=104;M:ObserveError(ERR_CHAT_THROTTLED);assert(M.phase=='RUNNING');Advance(300);assert(#sent==2)"),
 ('unconfirmed echo does not trigger retries',"M.char.draft.message='one';M:Start();Advance(30);assert(#sent==1 and not M.lastRequest.echo);Advance(29);assert(#sent==1);Advance(1);assert(#sent==2)"),
 ('opaque workspace blocks clicks through empty areas',"M:ToggleUI(true);assert(M.window:IsMouseEnabled());assert(not M.window.messageSection:IsMouseEnabled());assert(not M.window.channelSection:IsMouseEnabled());assert(not M.window.timingSection:IsMouseEnabled())"),
 ('quick menu captures pointer without starting chat',"M:QuickMenu(M.fallbackButton);assert(M.quickMenu:IsShown() and M.quickMenu:IsMouseEnabled());assert(#sent==0);M:CloseChoices();assert(not M.quickMenu:IsShown())"),
]

def run(source,native=False):
    passed=[]
    for name,code in SCENARIOS:
        vm=create_vm(source,native=native)
        try: vm.execute(code)
        except Exception as error: raise AssertionError(name+'\n'+str(error)) from error
        passed.append(name)
    vm=create_vm(source,initialize=False)
    vm.execute("MortoizesAutoFloodDB={schema=99,language='enUS',keep='future'};MortoizesAutoFloodCharDB={schema=99,draft={message='future'},minimap={hide=false}};M:Initialize();assert(M.readOnly);assert(MortoizesAutoFloodDB.schema==99 and MortoizesAutoFloodDB.keep=='future');assert(MortoizesAutoFloodCharDB.draft.message=='future' and MortoizesAutoFloodCharDB.minimap.hide==false);assert(not M:Start())")
    passed.append('future schema preserved without activation')
    vm=create_vm(source,initialize=False)
    vm.execute("M.InitializeTemplates=nil;M:Initialize();assert(not M.initialized and #printed==1 and not MortoizesAutoFloodCharDB and #sent==0)")
    passed.append('cached TOC missing modules requests restart before touching saved data')
    return passed

def main():
    p=argparse.ArgumentParser();p.add_argument('--archive',type=Path);p.add_argument('--native',action='store_true');args=p.parse_args()
    with tempfile.TemporaryDirectory(prefix='maf-test-') as tmp:
        source=SOURCE
        if args.archive:
            with zipfile.ZipFile(args.archive) as z:
                assert z.testzip() is None
                for member in z.namelist():
                    assert not member.startswith(('/', '\\')) and '..' not in Path(member).parts
                z.extractall(tmp)
            source=Path(tmp)/'Mortoizes_AutoFlood'
        passed=run(source,args.native)
        report={'runtime':'Lua 5.1','source':str(source) if not args.archive else str(args.archive),'native_elvui_functions':args.native,'groups_passed':passed,'group_count':len(passed),'live_client_tested':False}
        destination=ROOT/'Development'/('ZIP_TEST_RESULTS.json' if args.archive else 'NATIVE_TEST_RESULTS.json' if args.native else 'TEST_RESULTS.json')
        destination.write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
        print(json.dumps({'groups_passed':len(passed),'native_elvui_functions':args.native,'archive':bool(args.archive)}))

if __name__=='__main__':main()
