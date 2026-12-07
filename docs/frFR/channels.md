# Canaux

Les types de cibles disponibles sont Say, Guild, Party, Raid, Battleground et les chaînes numérotées jointes. La guilde exige l'adhésion.  Partie exige les membres du parti déclarés par l'API client original. Raid nécessite un groupe de raid; Battleground nécessite une instance PvP. Les entrées non disponibles expliquent leur exigence.

Les cibles numérotées sont stockées par le nom exact du canal. Le numéro actuel est résolu à nouveau avant chaque envoi. La numérotation suit donc le même canal, plutôt qu'un autre canal dans l'ancienne fente. Si une cible disparaît, l'envoi attend sans retomber à Say.  Lorsque la même cible revient, un nouvel intervalle complet est programmé. La sélection d'une cible différente arrête l'ancienne course.  Cet addon ne rejoint jamais automatiquement un canal. L'original 3.3.5a n'a pas de cible de discussion d'instance moderne.
