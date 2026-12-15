# Maple Field Atlas usability review · R26

This is a walkthrough of R25 screens and code paths, followed by task-based regression checks. No players were interviewed and no usage analytics were collected.

## Start with a returning player

A player finds the Amorian Relaxer and later wants its item number. In R25, the Android path from a cold start included Search, Browse groups, Chairs and the item. A player who saved it in R26 can open Saved and tap the entry. On desktop, the first saved result opens when the player clicks Saved. Recent also works when the player forgot to save.

A player who remembers a class name but forgets its punctuation can now find Ice / Lightning with Ice Lightning. A player checking a quest with no picture sees the title immediately. In the R25 snapshot, 749 entries have no picture. Previously the phone reserved the same 188-unit image area for every entry.

## What to test next

1. **Android upgrades and recovery.** Preview builds have separate identities. Before distributing a stable channel, arrange a persistent signing key outside the repository, add explicit import and export on mobile, and test an upgrade with two profiles. Verify progress, skills and saves against the originals. Keep earlier installations until the transfer is verified.
2. **A connected path through the atlas.** For a wanted item, link the evidence to its monster, map and nearby quests. Preserve the original result list and scroll position on Back. Link by verified IDs, label ambiguous names and keep unknown chances unknown.
3. **Mobile reading and accessibility.** Try a small phone, large text, a screen reader and a hardware keyboard. The custom Android canvas needs accessible names, actions and focus order. Test that interactive targets reach 48 dp at device density. Check long item names, keyboard rows and stat buttons first.
4. **Personal next steps.** Start with an Ice / Lightning player at level 17. Show which quest to do now, the next skill goal and the requirements for the next advancement. State the reason for each suggestion. Let the player dismiss a suggestion without changing quest completion.

## Player test script

Recruit both first-time and experienced players. Ask each to find a chair without typing its name, save it, reopen it after restarting, find a quest at level 17 and switch to a second character without losing the first. Avoid naming the controls in the prompts. Record independent completion, wrong turns, elapsed time and requests for help. Ask what they expected at the first hesitation. Compare the same tasks between builds. Treat a missing profile or an incorrect item association as a release blocker.

## Design references

- [Nielsen Norman Group on recognition over recall](https://media.nngroup.com/media/articles/attachments/Heuristic_6_A4_compressed.pdf)
- [Android accessibility guidance on touch targets](https://developer.android.com/guide/topics/ui/accessibility/views/apps-views)
