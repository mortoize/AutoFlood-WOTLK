-- Original WotLK city names, from MIT LibBabble-Zone-3.0.
-- UI locale choices do not affect native zone recognition.
local M=MortoizesAutoFlood
local cities={}
cities["enUS"]={
["stormwind city"]="Stormwind City",
["orgrimmar"]="Orgrimmar",
["ironforge"]="Ironforge",
["darnassus"]="Darnassus",
["thunder bluff"]="Thunder Bluff",
["undercity"]="Undercity",
["silvermoon city"]="Silvermoon City",
["the exodar"]="The Exodar",
["shattrath city"]="Shattrath City",
["dalaran"]="Dalaran",
}
cities["deDE"]={
["stormwind city"]="Sturmwind",
["orgrimmar"]="Orgrimmar",
["ironforge"]="Eisenschmiede",
["darnassus"]="Darnassus",
["thunder bluff"]="Donnerfels",
["undercity"]="Unterstadt",
["silvermoon city"]="Silbermond",
["the exodar"]="Die Exodar",
["shattrath city"]="Shattrath",
["dalaran"]="Dalaran",
}
cities["frFR"]={
["stormwind city"]="Hurlevent",
["orgrimmar"]="Orgrimmar",
["ironforge"]="Forgefer",
["darnassus"]="Darnassus",
["thunder bluff"]="Les Pitons du Tonnerre",
["undercity"]="Fossoyeuse",
["silvermoon city"]="Lune-d'argent",
["the exodar"]="L'Exodar",
["shattrath city"]="Shattrath",
["dalaran"]="Dalaran",
}
cities["esES"]={
["stormwind city"]="Ciudad de Ventormenta",
["orgrimmar"]="Orgrimmar",
["ironforge"]="Forjaz",
["darnassus"]="Darnassus",
["thunder bluff"]="Cima del Trueno",
["undercity"]="Entrañas",
["silvermoon city"]="Ciudad de Lunargenta",
["the exodar"]="El Exodar",
["shattrath city"]="Ciudad de Shattrath",
["dalaran"]="Dalaran",
}
cities["esMX"]={
["stormwind city"]="Ciudad de Ventormenta",
["orgrimmar"]="Orgrimmar",
["ironforge"]="Forjaz",
["darnassus"]="Darnassus",
["thunder bluff"]="Cima del Trueno",
["undercity"]="Entrañas",
["silvermoon city"]="Ciudad de Lunargenta",
["the exodar"]="El Exodar",
["shattrath city"]="Ciudad de Shattrath",
["dalaran"]="Dalaran",
}
cities["ruRU"]={
["stormwind city"]="Штормград",
["orgrimmar"]="Оргриммар",
["ironforge"]="Стальгорн",
["darnassus"]="Дарнас",
["thunder bluff"]="Громовой Утес",
["undercity"]="Подгород",
["silvermoon city"]="Луносвет",
["the exodar"]="Экзодар",
["shattrath city"]="Шаттрат",
["dalaran"]="Даларан",
}
cities["koKR"]={
["stormwind city"]="스톰윈드",
["orgrimmar"]="오그리마",
["ironforge"]="아이언포지",
["darnassus"]="다르나서스",
["thunder bluff"]="썬더 블러프",
["undercity"]="언더시티",
["silvermoon city"]="실버문",
["the exodar"]="엑소다르",
["shattrath city"]="샤트라스",
["dalaran"]="달라란",
}
cities["zhCN"]={
["stormwind city"]="暴风城",
["orgrimmar"]="奥格瑞玛",
["ironforge"]="铁炉堡",
["darnassus"]="达纳苏斯",
["thunder bluff"]="雷霆崖",
["undercity"]="幽暗城",
["silvermoon city"]="银月城",
["the exodar"]="埃索达",
["shattrath city"]="沙塔斯城",
["dalaran"]="达拉然",
}
cities["zhTW"]={
["stormwind city"]="暴風城",
["orgrimmar"]="奧格瑪",
["ironforge"]="鐵爐堡",
["darnassus"]="達納蘇斯",
["thunder bluff"]="雷霆崖",
["undercity"]="幽暗城",
["silvermoon city"]="銀月城",
["the exodar"]="艾克索達",
["shattrath city"]="撒塔斯城",
["dalaran"]="達拉然",
}
function M:NativeCityAlias(name)
 local locale=GetLocale and GetLocale()or"enUS"
 local values=cities[locale]or cities.enUS
 return values[name]
end
