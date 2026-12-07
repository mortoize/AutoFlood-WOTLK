# Zeitplan und Entwürfe

Das Standardintervall beträgt 60 Sekunden, das Minimum 10 ganze Sekunden. Eine laufende Ankündigung behält ihre eigene Nachricht, Ziel und Intervall Snapshot. Anwenden validiert und ersetzt es, dann beginnt ein neues volles Intervall. Während sie angehalten werden, validiert und bestätigt sie ihren entwurf, ohne den chat zu starten. Speichern oder Bearbeiten wird nicht gesendet. Eine Zieländerung stoppt den Lauf.

Senden Sie jetzt eine Nachricht und starten Sie das laufende Intervall neu. Ein Shared Dispatch-Gate verhindert, dass ein Timer und ein manuelles Klicken zwei Nachrichten in derselben Sekunde anfordern. Verpasste Intervalle nach Verzögerung oder Belastung akkumulieren sich nie zu einem Burst. Ein fehlendes Ziel wartet. Kürzlich erkannte chat-fehler verzögern weitere versuche; das Ändern von text kann diese verzögerung nicht verkürzen.

Request sent bedeutet nur, dass die chat-api aufgerufen wurde. Ein passendes eigenes chat-echo kann das beobachtete server-echo hinzufügen. Kein Echo löst keinen Wiederholungsversuch aus und keiner der beiden Zustände beweist die Lieferung an alle Leser. Das Verlassen der Welt unterbricht einen aktiven Lauf, bis er wieder verwendbar ist. Logout/reload cancels es.
