# Channels

Available target types are Say, Guild, Party, Raid, Battleground and joined numbered channels. Guild requires membership. Party requires party members reported by the original client API. Raid requires a raid group; Battleground requires a PvP instance. Unavailable entries explain their requirement.

Numbered targets are stored by exact channel name. The current number is resolved again before every send. Renumbering therefore follows the same channel, rather than a different channel in the old slot. If a target disappears, sending waits without falling back to Say. When the same target returns, a full new interval is scheduled. Selecting a different target stops the old run. This addon never joins a channel automatically. Original 3.3.5a has no modern Instance Chat target.
