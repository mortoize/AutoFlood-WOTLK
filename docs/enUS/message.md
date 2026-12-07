# Message and links

The outgoing message is one line, up to 255 UTF-8 bytes including hyperlink markup. The editor wraps for reading; Enter removes focus and does not send. Empty text, control characters, invalid UTF-8 and longer messages are rejected without truncation. Hungarian accented characters use more than one byte.

Focus the message field, then Shift-click an item, spell, craft or achievement link. Only this addon's focused visible editor receives the link; other chat/link handlers keep their original behavior. A link that would exceed the limit is rejected in full. The preview shows the draft. While running, edits remain a draft until Apply. Send now uses the active message while running, or the draft while stopped. Percent signs remain literal. Text is submitted through the chat API, never executed as a macro or slash command.
