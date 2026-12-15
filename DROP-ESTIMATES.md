# R11 drop-rate estimates and recipe status

Estimate rows are individual numeric reference facts for previously documented Global creature/item pairs, not a replica of an older drop table and not current Global measurements. The value from an old edition is a low-confidence proxy, not the probability of a current kill and not evidence of a new source. No numerical guess where a relevant comparison is missing. All 118 historical sample rows remain distinct.

The Cosmic checks use P0nk/Cosmic commit fec53bc7714dc0f1ae3f50b2986cdf2727e0912a; the 152-drop-data.sql file and the MapleMap.java roll logic. Only three factual base values had a unique matching creature name in both snapshots, identical item ID and normalized name, and exactly one positive non-quest row. Cosmic weights use 999,999 outcomes under the displayed 1× assumption. No Cosmic source code, art, or full data table is bundled. NiaDB references point to OSMLib; MapleSEA tags are kept verbatim only as source classification.

| Global creature/item | Reference basis |
| --- | --- |
| Green Mushroom #13 → Pan Lid #1092002 | NiaDB monster record #13 (OSMLib reference), legacy MapleSEA, 0.0050% |
| Zombie Mushroom #21 → Charm of the Undead #4000020 | NiaDB monster record #21 (OSMLib reference), legacy source, 40.0000% |
| Fire Boar #30 → Fire Boar's Tooth #4000026 | NiaDB monster record #30 (OSMLib reference), legacy MapleSEA, 40.0000% |
| Copper Drake #40 → Blue Potion #2000003 | Cosmic v83 legacy monster #4130100, weight 20000 |
| Copper Drake #40 → Drake Skull #4000036 | NiaDB monster record #40 (OSMLib reference), legacy MapleSEA, 50.0000% |
| Malady #47 → Black Crystal Ore #4020008 | NiaDB monster record #47 (OSMLib reference), legacy source, 0.2000% |
| Dark Stone Golem #49 → Tobi Throwing Stars #2070004 | NiaDB monster record #49 (OSMLib reference), legacy MapleSEA, 0.0100% |
| Dark Stone Golem #49 → Tobi Throwing Stars #2070004 | Cosmic v83 legacy monster #5130102, weight 500 |
| Red Drake #50 → Steely Throwing Knives #2070005 | NiaDB monster record #50 (OSMLib reference), legacy source, 0.0040% |
| Red Drake #50 → Drake Skull #4000036 | NiaDB monster record #50 (OSMLib reference), legacy MapleSEA, 70.0000% |
| Red Drake #50 → Dragon Skin #4000050 | NiaDB monster record #50 (OSMLib reference), legacy MapleSEA, 5.0000% |
| Red Drake #50 → Flaming Feather #4001008 | NiaDB monster record #50 (OSMLib reference), legacy MapleSEA, 0.0100% |
| Tauromacis #52 → Steely Throwing Knives #2070005 | NiaDB monster record #52 (OSMLib reference), legacy source, 0.0050% |
| Taurospear #53 → Taurospear Horn #4000047 | NiaDB monster record #53 (OSMLib reference), legacy MapleSEA, 50.0000% |
| Skeleton Soldier #67 → Blue Potion #2000003 | Cosmic v83 legacy monster #5150001, weight 20000 |


No averaging across conflicting sources: Tobi / Dark Stone Golem has a 0.0100% OSMLib reference and a 0.0500% Cosmic base value. Neither measures Classic World. Some bestiary drops or item names have no eligible comparison.

Rank-10 client recipes remain visible, but are tagged inactive at the documented Global rank-9 cap (Nexon notices 48255 and 49578). This is a profession limit, not a claim that the item cannot drop or be traded.
