# Csatornák

A cél Say, Guild, Party, Raid, Battleground vagy csatlakozott számozott csatorna lehet. Guildhez tagság, Partyhoz az eredeti kliens API által jelzett partytagok, Raidhez raidcsoport, Battlegroundhoz PvP instance szükséges. A nem elérhető sorok megmutatják a feltételt.

A számozott célt pontos csatornanév szerint mentjük, aktuális számát minden küldés előtt újra feloldjuk. Átszámozáskor ugyanazt a csatornát követi, nem a régi helyen levő másikat. Eltűnt cél esetén várakozik, Say-re nem vált át. Azonos cél visszatérésekor teljes új időköz indul. Másik cél kiválasztása leállítja a régi futást. Az addon nem csatlakozik automatikusan csatornához. Az eredeti 3.3.5a-ban nincs modern Instance Chat cél.
