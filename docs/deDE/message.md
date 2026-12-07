# Nachrichten und Links

Die ausgehende Nachricht ist eine Zeile, bis zu 255 UTF-8 Bytes einschließlich Hyperlink-Markup. Der Editor wickelt zum Lesen ein; Enter entfernt den Fokus und sendet nicht. Leerer Text, Steuerzeichen, ungültige UTF-8 und längere Nachrichten werden ohne Abkürzung abgelehnt. Ungarisch akzentuierte Zeichen verwenden mehr als ein Byte.

Fokussieren Sie das Nachrichtenfeld und klicken Sie dann auf einen Element-, Zauber-, Handwerks- oder Erfolgslink. Nur der fokussierte sichtbare Editor dieses Addons erhält den Link; andere chat/link-Handler behalten ihr ursprüngliches Verhalten bei. Ein Link, der das Limit überschreiten würde, wird vollständig abgelehnt. Die Vorschau zeigt den Entwurf. Während der Ausführung bleiben Edits ein Entwurf bis Apply. Send now verwendet die aktive Nachricht während des Laufens oder den Entwurf während des Stoppens. Prozentzeichen bleiben wörtlich. Text wird über die chat-api gesendet und niemals als makro- oder slash-befehl ausgeführt.
