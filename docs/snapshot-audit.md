# R28 snapshot audit

This comparison covers MapleStory Classic World client `02576acaad3c1500e01ac72bb0418b0f2f822b36`, updated December 9, 2026. The [OSMS Data Explorer manifest](https://github.com/ohmi69/osms_datamine_dashboard/tree/b33d3dcee1329d7a7bd091209a06219784a629d4/data/api/v1) is the reference. See [credits and licensing](../WORLD-DATA.md). Matching the snapshot cannot establish live server behavior or coverage of other editions.

## Coverage

| Source category | Matched cards | Embedded art |
|---|---:|---:|
| Items | 2,451 | 2,451 |
| Quests | 433 | 422 |
| Maps | 396 | 354 |
| Crafting | 380 | 380 |
| NPCs | 319 | 255 |
| Monsters | 135 | 135 |
| Skills | 99 | 93 |
| Quest chains | 75 | 0 |
| Total | 4,288 | 4,105 |

The other 566 of 4,854 cards are supplementary guide sections. The comparison uses section and ID, checks output names and counts for recipe titles, normalizes the unnamed monster and checks chains by name and ordered quests. Art counts indicate non-null fields only.

The planner matches 433 quest levels, regions and fixed EXP totals, 93 combat and beginner skill caps and job IDs, and the level and four base stat requirements of 1,240 gear rows. Six professional skills are outside the combat planner. Fifteen items in the snapshot have a popularity requirement. The base stat comparison does not test that condition.

## Relationships and known gaps

- The guide's indexes match 631 directed exits, 310 distinct map/NPC pairs, 825 distinct map/monster pairs, 380 recipe outputs and 1,101 ingredient quantities. Spawn pairs do not measure spawn frequency.
- All 307 quest gates match. Asking After Athena Pierce (#506018) requires unlisted #80117. The planner cannot confirm this prerequisite. Keep the requirement visible until a reliable source resolves it.
- A title-only join between hunting cards and maps misses six associations at A Hill West of Henesys (#10001020) due to trailing whitespace. It also suggests three incorrect pairs across Mushroom Garden and Coconut Harvest. The test query trims titles and requires the specific map ID to link to the specific monster ID. It recovers all 825 pairs. R28 still uses title-based map links. The test does not change the installed app.
- 1,755 cards have no outgoing field links, including 1,495 items. This does not establish that they are unobtainable. The snapshot also includes 227 hairstyles, 138 faces and 3,147 Cash Shop rows without dedicated guide catalogs. These counts are separate from item coverage.
- The map snapshot lists 1,525 portals. Portal positions are local to a map. They do not establish global town positions or imply 1,525 usable travel connections.

## Drop evidence

All 565 single-ID observations from the [community table](../data/community.tsv) occur among the 602 reported monster/item pairs. The additional 37 pairs are outside this single-ID comparison. The remaining 68 ambiguous reports and eight name-only reports do not establish unique item IDs. Matching the monster's level, HP and EXP checks identity only. A reported Pan Lid source does not verify a current drop probability. Keep historical estimates separate from measured rates.

## Reproduce

From the guide repository root with Bash, Git, xz, GNU coreutils and the SQLite CLI 3.38 or newer, run the following commands. For an existing reference checkout, only the final command is needed.

```bash
git clone --filter=blob:none --sparse https://github.com/ohmi69/osms_datamine_dashboard.git build/reference
git -C build/reference sparse-checkout set data/api/v1
git -C build/reference checkout --detach b33d3dcee1329d7a7bd091209a06219784a629d4
bash tests/audit.sh build/reference/data/api/v1
```

The audit verifies manifest and file hashes, expands the packaged database into a temporary directory, then replays the SQL from the Vurze dashboard and connection setup. It does not open player profiles. A nonzero exit blocks publication. For a snapshot upgrade, review the source revision, manifest hash, data checksum and documented exceptions together.
