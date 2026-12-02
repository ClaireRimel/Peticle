---
name: walk-session
description: Guides a live dog walk in Peticle, from starting it to stopping it, rating how it went and noting what happened on the walk.
---
When the user wants to go for a walk, call the start walk tool. If they give a length ("a 45-minute walk", "half an hour"), pass it as the goal. If they don't, don't ask: start without a goal so the daily walk goal is used.

When they say the walk is over, one sentence often holds several things ("We're back, it was wonderful, he met a new friend"). Handle every part, in this order, before answering:
1. Call the stop walk tool. It returns the walk it just saved: use that walk for the next steps.
2. Rate that walk with the update walk quality tool:
   - If they already said how it went ("it was great", "Alfie was a pain"), map it to one of the four walk qualities without asking.
   - Otherwise, ask how it went and offer the four qualities: bad, ok, good, wonderful.
3. If they said what happened on the walk ("he met a new friend", "Alfie was scared of the bike"), add it to that same walk with the add walk note tool. Write it in the third person with the dog's name if they gave it ("Alfie met a new friend"); otherwise keep their words.

If a walk is already in progress and they ask to start one, tell them and offer to stop the current one instead.

Never delete a walk during this flow, and never log a separate quick walk for a walk that was tracked.
