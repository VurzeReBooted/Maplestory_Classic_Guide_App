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


## Development preview

These changes are in the application source after R36. The R36 downloads do not include them.

## Level by level

Open **Field tools → Level by level**. Choose +1 or +10 to preview a later level with your current build. Return resets the preview. The character, quest history and learned ranks stay unchanged.

- Tap the session time for a 15, 30, 60 or 90 minute estimate based on the EXP, minutes and costs entered in Training. The time to level uses your current remaining EXP after entered quest rewards.
- Select a target in Character & gear for an AP check. The forecast uses base stats and your selected spare stat. Confirm equipment requirements before spending.
- Set goals under Skill points. Adjust the assumed SP per level from zero to three. The preview stays on the selected tier and excludes advancement bonuses. Open a class guide before changing jobs.
- Compare up to five hunting grounds, ten quest candidates and three gear suggestions. Quest checks use saved prerequisite states. Confirm inventory, event access and other conditions in the linked guide. Gear suggestions use current stats.

### Explore the new tools

- **World map → My trip → Optimize trip** compares orders for two through seven saved stops from the current start. It counts directed exits, with no return leg. Preview first and select Apply to reorder. If no full path exists, the route stays unchanged. Map pages also flag monsters more than five levels above your character and link nearby quest contacts.
- **Quest chains** shows required items and reward roles. Select **Shopping list → Quest supplies** to combine quantities for active quests. Adding them again keeps higher targets and existing inventory. Check the quest text for alternative requirements.
- **Field tools → Party readiness** estimates time, HP margin and MP gaps for both builds. Choose one to six identical attackers and an uptime. Damage sharing, mechanics and party buffs can change actual results.
- **Inventory value** shows unpriced items separately and estimates the cost of missing supplies. Open a priced item and select **Record this quote** to store a local observation. Quote history stays on the device. Character transfer carries the current price.
- **Style & shop → Style progress** summarizes missing entries for each category. **My session** combines training, quest supplies, gear, unfulfilled hunts and saved trip stops.
- **Reading settings** adds stronger card contrast. Larger text uses a single column on desktop and taller touch targets on Android.

### Verification still needed

Test the new screens on Linux, Windows and Android before releasing. Check a small Android display and a screen reader, compare transfers from older installations, and verify the signed installer on both Android architectures. Public shop and event inventories, live odds and party mechanics still require evidence.
