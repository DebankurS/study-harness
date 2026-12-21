# Paid resources

For `/sandbox`, before offering anything outside the exercise folder, free things too, and whenever the exercise has a resource line. `playbooks/sandbox.md` holds the next-action ending and the credentials rule.

## Outside the exercise folder
- **Who creates what:** the learner creates accounts and cloud resources, guided one step at a time. You work inside once they give you access, and never run anything there that creates or enlarges something billed.
- **Signing in:** have the learner sign in or store the key on their own machine, and refer to it by name.
- **What counts as paid:** anything that can bill, including metered use of an account they already have, and a free tier or trial that can run out. All of it needs the steps below.
- **Record** each thing created, free ones too, as one line under `## Resources` in `exercise.md`. The state comes last and is `running`, `stopped` or `removed`:

  `- <resource>: <where> · <free, or estimated cost per day running, and stopped> · since YYYY-MM-DD HH:MM · running`
- **Proving checks there:** stay within what was approved, and undo your solution before the learner starts. On a resource the learner creates, prove the checks on sample results first, then confirm their pass thresholds on the learner's first real run, before any attempt. That makes them proven.

## Before anything is created
1. **Estimate** from the provider's current pricing page and cite it: cost per day while running, cost while stopped, and the likely total. If you can't check the price, say so and never quote a number from memory. Ask the learner to read it to you from that page. With no price there is no estimate, so drop the option. A free tier whose limits can't be read is the one exception. Offer it only if the learner confirms it can't charge them: the account has no payment method, or the service stops at the limit. Say plainly that the limits are unchecked, and still get a yes. If they can't confirm that, treat it as paid with no price and drop it.
2. **Get a yes** to named resources and a spending limit. One yes covers only those. Another resource, a bigger one or more spend needs a new estimate and a new yes. If solving the task may mean creating more, include that in the limit, without hinting at the solution.
3. **Record it as `running` before it is created or restarted,** so it never bills unrecorded. If that doesn't happen after all, undo the record.
4. **Guide the creation** as late as you can: after the files and checks are written, if those don't need it. Name each resource after the exercise, and set a spending alert and an automatic stop where the provider has them.

A one-off purchase needs the same estimate and yes, recorded on the `Approved:` line only. Count it there as a closed period.

## Record
In `exercise.md`, above the resource lines:

`- Approved: <resources> up to <amount>, spent about <total>, of which <amount> in closed periods · <pricing page>, YYYY-MM-DD`

A period closes when a resource changes state. `spent about` is a total, worked out afresh each time: the closed periods plus each resource's current one. Never add to the old total.

Many things still bill when stopped, such as a disk or a reserved address. Give each its own line, and keep it listed as a cost until it is removed.

`since` is when the current state began: created or last restarted for `running`, stopped for `stopped`. A leftover that bills on its own, such as a disk or an address, is `stopped` from the moment the machine it served was stopped or removed.

In `state.md`, at the same time:
- The open-exercise line becomes `- sandbox open: <exercise> (<objective ids>) · paid: <resources, estimated cost per day>`. List everything of this exercise that still bills, and go back to `none` only when nothing does.
- Rewrite the next action, so its ending is current.

## Keep watch
At every attempt, resume, pause and close, compare the resource lines and the limit with what really exists and what it has cost. Look where you have access, otherwise ask. Recompute `spent about` each time. When a state changes, first add the period that just ended to the closed periods, then reset `since`.
- **Something extra exists:** list it at once and say what it costs. It is `running`, unless it is a leftover that bills on its own, which is `stopped` (see Record). The learner approves it as above or removes it. It is never a miss.
- **Spend is near the limit:** say so, and stop before it is passed unless a new yes raises it.
- **The limit is passed:** say by how much, save the work and have everything paid stopped or removed. Go on only after a new estimate and yes.
- **Access is lost:** say so. Lines keep their last known state until the learner confirms the real one from the provider's own page.

## Stop and tear down
When pausing, stop what is paid, or remove it if it would still bill and can be rebuilt. If the rebuild is long, tell the learner both costs, keeping it and rebuilding it, and let them choose. When closing, remove everything created for the exercise, free things too. Something stays up only if the learner chooses that after hearing the ongoing cost.
1. Save the work and what a rebuild needs (settings, versions, steps) in the exercise folder. Check the copy before removing anything.
2. Say what stays billed after a stop. Then stop or remove each resource: yourself where you have access, otherwise by guiding the learner. Touch only what has a resource line, never something that was there before.
3. Verify each one. Look at what the provider still lists, including leftovers such as disks, addresses and backups, and give each one found its own line. A command that returned without error is not proof. Without access, ask the learner to look and confirm.
4. Only then change its line to `stopped` or `removed`, one at a time, and update `state.md` to match.

If it can't be confirmed gone, say that it may still be billing and where to take it up with the provider. Leave its state as it was. The exercise can close only if the learner chooses that, marked `kept` as below.

**Kept after a close:** once the learner has chosen, put the date in its own field before the state, which stays last: `· kept YYYY-MM-DD · running` or `· kept YYYY-MM-DD · stopped`. Tell them to run `/sandbox <track>` when they want it removed. When it is, replace the state with `removed`.
