# Question bank: repeating questions across sessions

Missed questions come back in later sessions. That doubles as informal spacing, with no scheduler.

- **What goes in:** in `/quiz`, `/drill` and `/probe`, any question that was a miss, right at <=50% confidence, needed R2 or higher hints, or was surrendered. In `/probe`, also one that was right from a guess, partial knowledge or a wrong belief, whatever the confidence, but never one marked `cued`: that question gave itself away. Store stem, options, key, one-line why, each distractor's wrong model, verified date, and the objective IDs.
- **When it comes back:** at the start of a later `/quiz` practice session (and as a warm-up in `/drill` for the same objective), re-ask up to 3 eligible items for the in-scope rows, verbatim. Eligible means last asked on an earlier date. Oldest first, misses before shaky ones. Do not announce that it is a repeat unless asked.
- **Interpreting a repeat:** a right answer on a repeat only shows the learner remembers the question, not the concept. So a repeat hit never promotes a row to `holding` or `solid`. It counts toward the item's `streak`. After the learner gets the same item right at >=70% confidence in 2 separate sessions, ask a **fresh-surface variant** of the same concept once. If that is also right, retire the item and let the ledger row move up. A miss resets the streak.
- **Same session:** never repeat a question within the session it was asked. Closing retests stay fresh variants.
- **Hygiene:** cap 40 active items per track; when over, retire the oldest item whose row is `holding` or better. Re-verify an item's facts against an authoritative source if its verified date is older than 6 months or the objective changed in the source, and update or drop it. `/refresh` does this in bulk.
- **Full assessments stay clean:** they use only new questions, so scores aren't inflated by memory. Bank items are excluded from the score math.
