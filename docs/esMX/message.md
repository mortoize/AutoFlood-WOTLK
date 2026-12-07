# Mensaje y enlaces

El mensaje saliente es una línea, hasta 255 bytes UTF-8 incluyendo el marcado hipervínculo. El editor envuelve para la lectura; Entra elimina el enfoque y no envía. Texto vacío, caracteres de control, UTF-8 inválido y mensajes más largos son rechazados sin truncación. Los caracteres con acento húngaro usan más de un byte.

Enfóquese el campo del mensaje, luego haga clic en un elemento, hechizo, manualidad o enlace de logro. Sólo el editor visible enfocado de este addon recibe el enlace; otros controladores chat/link mantienen su comportamiento original. Un vínculo que excedería el límite es rechazado en su totalidad. La vista previa muestra el borrador. Mientras se ejecuta, las ediciones siguen siendo un borrador hasta Apply. Enviar ahora utiliza el mensaje activo mientras se ejecuta, o el borrador mientras se detuvo. Los signos percentuales permanecen literales. El texto se presenta a través de la API de chat, nunca ejecutado como un comando macro o slash.
