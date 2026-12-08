-- Generated help index. Body strings are in the optional documentation addon.
local L=_G["Mortoizes_AutoFlood_DocumentationLocale"]
L.guide={order={"installation","start","message","channels","timing","commands","troubleshooting","templates","controls","localization"},locales={}}
L.guideDataAddon="Mortoizes_AutoFlood_Documentation"
L.guideState="not-ready"
function L:EnsureGuide()
 if self.guideDataReady then self.guideState="ready";return true end
 if self.guideState=="loading"or self.guideState=="error"then return false end
 if InCombatLockdown and InCombatLockdown()then return false end
 self.guideState="loading"
 local ok,reason
 if LoadAddOn then
  local success,value,err=pcall(LoadAddOn,self.guideDataAddon)
  ok=success and value;reason=success and err or value
 end
 if ok and self.guideDataReady then self.guideState="ready";self.guideError=nil;return true end
 self.guideState="error";self.guideError=tostring(reason or"MISSING");return false
end
local function page(code,id,title)
 return setmetatable({title=title},{__index=function(t,key)
  if key~="text"then return end
  if not L:EnsureGuide()then
   return (L.TextID and L:TextID("HELP")or"Help")..": "..L.guideDataAddon.." ("..tostring(L.guideError or"combat")..")"
  end
  local selected=L.guideBodies[code]or{}
  local value=selected[id]or(L.guideBodies.enUS or{})[id]or""
  rawset(t,"text",value);return value
 end})
end
L.guide.locales["enUS"]={
 ["installation"]=page("enUS","installation","Installation and updates"),
 ["start"]=page("enUS","start","Getting started"),
 ["message"]=page("enUS","message","Message and links"),
 ["channels"]=page("enUS","channels","Channels"),
 ["timing"]=page("enUS","timing","Timing and drafts"),
 ["commands"]=page("enUS","commands","Commands"),
 ["troubleshooting"]=page("enUS","troubleshooting","Appearance and troubleshooting"),
 ["templates"]=page("enUS","templates","Saved message templates"),
 ["controls"]=page("enUS","controls","Control strip and pause rules"),
 ["localization"]=page("enUS","localization","Languages and the EC guide"),
}
L.guide.locales["huHU"]={
 ["installation"]=page("huHU","installation","Telepítés és frissítés"),
 ["start"]=page("huHU","start","Kezdés"),
 ["message"]=page("huHU","message","Üzenet és linkek"),
 ["channels"]=page("huHU","channels","Csatornák"),
 ["timing"]=page("huHU","timing","Időzítés és vázlatok"),
 ["commands"]=page("huHU","commands","Parancsok"),
 ["troubleshooting"]=page("huHU","troubleshooting","Megjelenés és hibaelhárítás"),
 ["templates"]=page("huHU","templates","Mentett üzenetsablonok"),
 ["controls"]=page("huHU","controls","Vezérlőcsík és szüneteltetés"),
 ["localization"]=page("huHU","localization","Nyelvek és az EC súgó"),
}
L.guide.locales["deDE"]={
 ["installation"]=page("deDE","installation","Installation und Aktualisierungen"),
 ["start"]=page("deDE","start","Angefangen haben"),
 ["message"]=page("deDE","message","Nachrichten und Links"),
 ["channels"]=page("deDE","channels","Kanäle"),
 ["timing"]=page("deDE","timing","Zeitplan und Entwürfe"),
 ["commands"]=page("deDE","commands","Befehle"),
 ["troubleshooting"]=page("deDE","troubleshooting","Aussehen und Fehlerbehebung"),
 ["templates"]=page("deDE","templates","Gespeicherte Nachrichtenvorlagen"),
 ["controls"]=page("deDE","controls","Kontrollstreifen und Pausenregeln"),
 ["localization"]=page("deDE","localization","Sprachen und der EG-Leitfaden"),
}
L.guide.locales["frFR"]={
 ["installation"]=page("frFR","installation","Installation et mises à jour"),
 ["start"]=page("frFR","start","Commencer"),
 ["message"]=page("frFR","message","Message et liens"),
 ["channels"]=page("frFR","channels","Canaux"),
 ["timing"]=page("frFR","timing","Calendrier et projets"),
 ["commands"]=page("frFR","commands","Commandes"),
 ["troubleshooting"]=page("frFR","troubleshooting","Apparence et dépannage"),
 ["templates"]=page("frFR","templates","Modèles de messages enregistrés"),
 ["controls"]=page("frFR","controls","Règles de la bande de contrôle et de la pause"),
 ["localization"]=page("frFR","localization","Les langues et le guide de la CE"),
}
L.guide.locales["esES"]={
 ["installation"]=page("esES","installation","Instalación y actualizaciones"),
 ["start"]=page("esES","start","Comenzar"),
 ["message"]=page("esES","message","Mensaje y enlaces"),
 ["channels"]=page("esES","channels","Canales"),
 ["timing"]=page("esES","timing","Calendario y proyectos"),
 ["commands"]=page("esES","commands","Comandos"),
 ["troubleshooting"]=page("esES","troubleshooting","Apariencia y solución de problemas"),
 ["templates"]=page("esES","templates","Plantillas de mensajes guardadas"),
 ["controls"]=page("esES","controls","Reglas de tira y pausa de control"),
 ["localization"]=page("esES","localization","Idiomas y guía de la CE"),
}
L.guide.locales["esMX"]={
 ["installation"]=page("esMX","installation","Instalación y actualizaciones"),
 ["start"]=page("esMX","start","Comenzar"),
 ["message"]=page("esMX","message","Mensaje y enlaces"),
 ["channels"]=page("esMX","channels","Canales"),
 ["timing"]=page("esMX","timing","Calendario y proyectos"),
 ["commands"]=page("esMX","commands","Comandos"),
 ["troubleshooting"]=page("esMX","troubleshooting","Apariencia y solución de problemas"),
 ["templates"]=page("esMX","templates","Plantillas de mensajes guardadas"),
 ["controls"]=page("esMX","controls","Reglas de tira y pausa de control"),
 ["localization"]=page("esMX","localization","Idiomas y guía de la CE"),
}
L.guide.locales["ruRU"]={
 ["installation"]=page("ruRU","installation","Установка и обновления"),
 ["start"]=page("ruRU","start","Начало работы"),
 ["message"]=page("ruRU","message","Сообщение и ссылки"),
 ["channels"]=page("ruRU","channels","каналы"),
 ["timing"]=page("ruRU","timing","Сроки и проекты"),
 ["commands"]=page("ruRU","commands","Командование"),
 ["troubleshooting"]=page("ruRU","troubleshooting","Внешний вид и устранение неполадок"),
 ["templates"]=page("ruRU","templates","Сохраненные шаблоны сообщений"),
 ["controls"]=page("ruRU","controls","Контрольная полоса и правила паузы"),
 ["localization"]=page("ruRU","localization","Языки и руководство ЕС"),
}
L.guide.locales["koKR"]={
 ["installation"]=page("koKR","installation","설치 및 업데이트"),
 ["start"]=page("koKR","start","시작하기"),
 ["message"]=page("koKR","message","메시지 및 링크"),
 ["channels"]=page("koKR","channels","채널:"),
 ["timing"]=page("koKR","timing","타이밍과 초안"),
 ["commands"]=page("koKR","commands","의 명령"),
 ["troubleshooting"]=page("koKR","troubleshooting","외관 및 문제 해결"),
 ["templates"]=page("koKR","templates","Saved 메시지 템플릿"),
 ["controls"]=page("koKR","controls","통제 지구 및 일시 정지 규칙"),
 ["localization"]=page("koKR","localization","언어 및 EC 가이드"),
}
L.guide.locales["zhCN"]={
 ["installation"]=page("zhCN","installation","安装和更新"),
 ["start"]=page("zhCN","start","开始"),
 ["message"]=page("zhCN","message","信件和链接"),
 ["channels"]=page("zhCN","channels","频道"),
 ["timing"]=page("zhCN","timing","时间安排和草案"),
 ["commands"]=page("zhCN","commands","图标"),
 ["troubleshooting"]=page("zhCN","troubleshooting","外观和排除出问题"),
 ["templates"]=page("zhCN","templates","已保存信件模板"),
 ["controls"]=page("zhCN","controls","控制条和暂停规则"),
 ["localization"]=page("zhCN","localization","语文和欧共体指南"),
}
L.guide.locales["zhTW"]={
 ["installation"]=page("zhTW","installation","安裝和更新"),
 ["start"]=page("zhTW","start","開始"),
 ["message"]=page("zhTW","message","信件和連結"),
 ["channels"]=page("zhTW","channels","頻道"),
 ["timing"]=page("zhTW","timing","時間安排和草案"),
 ["commands"]=page("zhTW","commands","圖示"),
 ["troubleshooting"]=page("zhTW","troubleshooting","外觀和排除出問題"),
 ["templates"]=page("zhTW","templates","已儲存信件模板"),
 ["controls"]=page("zhTW","controls","控制條和暫停規則"),
 ["localization"]=page("zhTW","localization","語文和歐共體指南"),
}
