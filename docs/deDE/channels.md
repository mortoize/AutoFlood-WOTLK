# Kanäle

Verfügbare Zieltypen sind Say, Guild, Party, Raid, Battleground und verbundene nummerierte Kanäle. Gilde braucht Mitgliedschaft. Die Partei benötigt Parteimitglieder, die von der ursprünglichen Client-API gemeldet werden. Raid erfordert eine Raid-Gruppe; Battleground benötigt eine PvP-Instanz. Nicht verfügbare Einträge erklären ihre Anforderung.

Nummerierte Ziele werden nach dem genauen Kanalnamen gespeichert. Die aktuelle Nummer wird vor jedem Senden erneut aufgelöst. Die Umnummerierung folgt daher dem gleichen Kanal und nicht einem anderen Kanal im alten Slot. Wenn ein Ziel verschwindet, wartet das Senden, ohne zu Say zurückzukehren. Wenn das gleiche Ziel zurückkehrt, wird ein vollständiges neues Intervall geplant. Die Auswahl eines anderen Ziels stoppt den alten Lauf. Dieses Addon tritt niemals automatisch einem Kanal bei. Original 3.3.5a hat kein modernes Instance Chat-Ziel.
