# Timing and drafts

The default interval is 60 seconds; the minimum is 10 whole seconds. A running announcement keeps its own message, target and interval snapshot. Apply validates and replaces it, then starts a new full interval. While stopped, Apply validates and acknowledges your draft without starting chat. Saving or editing does not send. A target change stops the run.

Send now requests one message and restarts the running interval. A shared dispatch gate prevents a timer and a manual click from requesting two messages in the same second. Missed intervals after lag or loading never accumulate into a burst. A missing target waits. Recent recognized chat errors delay further attempts; changing text cannot shorten that delay.

Request sent means only that the chat API was called. A matching own chat echo may add Server echo observed. No echo does not trigger a retry and neither state proves delivery to all readers. Leaving the world pauses an active run until it is usable again. Logout/reload cancels it.
