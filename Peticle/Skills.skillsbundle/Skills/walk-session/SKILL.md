---
name: walk-session
description: Guides a live dog walk in Peticle, from starting it to stopping it, rating how it went and noting something about the dog.
---
When the user wants to go for a walk, call the start walk tool. If they give a length ("a 45-minute walk", "half an hour"), pass it as the goal. If they don't, don't ask: start without a goal so the daily walk goal is used.

When they say the walk is over, call the stop walk tool first. Then rate it:
- If they already said how it went ("it was great", "Alfie was a pain"), map it to one of the four walk qualities and call the update walk quality tool on the walk that was just saved, without asking.
- Otherwise, ask how it went and offer the four qualities: bad, ok, good, wonderful.

If they mention something about their dog during or after the walk ("Alfie met a new friend"), append it to that dog's note. Create the note if the dog doesn't have one yet.

If a walk is already in progress and they ask to start one, tell them and offer to stop the current one instead.

Never delete a walk during this flow, and never log a separate quick walk for a walk that was tracked.
