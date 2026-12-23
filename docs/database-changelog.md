# Buff Database — Change Log

Every change to the buff database (`src/kazbars/assets/kazbars/Database.json`) — buffs
**added, renamed, reclassified, or with corrected spell IDs**. Newest first.

## How to maintain it

**Scope:** the **shipped stock catalog** at `src/kazbars/assets/kazbars/Database.json` only.
Per-user deltas in `userdata/database_user.json` are per-machine and not logged
(`architecture.md` → "Buff database"). A stock change also needs its OTA manifest
regenerated in the same commit — `architecture.md` → "Reference content / OTA". The
manifest's `min_app_version` floor is preserved by the regeneration; pass `--min-app X.Y.Z`
only when the new content needs a newer app, and say why in the notes.

Add a bullet under a `## YYYY-MM-DD` heading at the top (reuse today's if it exists):

- **Added:** `Buff Name` — `<spell id>`, #Category type.
- **Renamed:** `Old Name` → `New Name` (`<spell id>`).
- **Reclassified:** `Buff Name` — debuff → misc (etc.).
- **Fixed:** `Buff Name` spell ID `<old>` → `<new>` (and any profile whitelist that referenced the old ID).

Always include the **spell ID** — it's the canonical identifier grids and profiles bind to.

**When this file passes ~20 KB,** move the oldest whole `## YYYY-MM-DD` sections into
`docs/database-changelog-<YYYY>.md` until it's back under ~14 KB, and add a row for the
new file in `docs/README.md`. Look an ID up across all of them with
`grep -n "<id>" docs/database-changelog*.md`; new entries always go in this file.

---

## 2026-12-23
- **Added:** `Dread Shadow` — `791546`, Dark Templar buff. Also in the stock profile's `We_Survive` grid.
- Stock profile: `We_Survive` grid also lists `At Death's Door` (`4230433`), `Hex Marked Soul` (`4204200`), `Stone Hide` (`1126207`) and `Unstoppable` (`3539351`).

## 2026-11-08
- **Added:** `Frenzy` — `3675524`, Necromancer buff.
- **Added:** `Healing Radiance` — `5075612`, #Onslaught buff (the Onslaught mobs' heal).
- **Added:** `Ancient Ward` — `5074563`, #Onslaught buff (the Onslaught guards' magic ward).
- `#Onslaught` is a new shared category.
- **Added:** `Blood Pact` — `145538`, `145539`, Dark Templar buff.
- **Added:** `Soul of Mitra` — `197061`, Priest of Mitra buff.

## 2026-11-06
- **Added:** `Sacred Fire` — `3241838`, Priest of Mitra debuff.
- **Added:** `Purifying Light` — `198167`, Priest of Mitra debuff.
- **Added:** `Recently Struck by Grim Corruption` — `3910716`, Assassin debuff.
- **Added:** `Veil of the Unliving (Zaal)` (#Raid T3.5 debuff) alias spell ID `4752520` alongside `5064067` (entry IDs now `5064067`, `4752520`); primary ID unchanged, no whitelist affected.
- **Fixed:** `Corrupted Claws Wrack 1-4 (Yah Chieng)` (#Raid T4 debuff) stack order reversed — IDs now `4704447`, `4704446`, `4704445`, `4704444`, so stack 1 maps to `4704447`. Primary ID `4704444` → `4704447`; updated the matching `Default.json` whitelist + resynced the bundled `.default`.

## 2026-08-29
**Wrack and Torment lines — the later re-issue of the generic families.** Follows the 2026-07-25
Ruin pass. The three `#General` wrack debuffs only carried their original spell IDs and never matched
the second set the game issued for later content, so those IDs are now aliases. The three `#General`
torment entries are stacking rank lists (`Physical Torment 1-5` etc.), where every extra ID would read
as a further stack level, so their same-named re-issues go into three new non-stacking `(Generic)`
entries instead — one per element, holding every same-named ID outside the tracked rank set, so a copy
the game applies is caught whichever set it comes from. Names, categories, types, and each existing
entry's primary ID are unchanged, so no existing profile whitelist is affected. The stock `Default.json` and the `templates/Default.json` starter were resynced the same day (see the whitelist bullets below).
- **Added:** `Physical Wrack` (#General debuff) alias spell IDs `4244662`, `4244665`, `4244667`, `4244669`, `4244671`, `4244672`, `4244673` (entry IDs now `3963058`, `4244662`, `4244665`, `4244667`, `4244669`, `4244671`, `4244672`, `4244673`).
- **Added:** `Elemental Wrack` (#General debuff) alias spell IDs `4244589`, `4244597`, `4244598`, `4244599`, `4244600`, `4244601` (entry IDs now `3963061`, `4244589`, `4244597`, `4244598`, `4244599`, `4244600`, `4244601`).
- **Added:** `Spiritual Wrack` (#General debuff) alias spell IDs `4244735`, `4244736`, `4244737`, `4244738`, `4244739`, `4244740` (entry IDs now `3963068`, `4882958`, `4887864`, `4244735`, `4244736`, `4244737`, `4244738`, `4244739`, `4244740`).
- **Whitelists:** `templates/Default.json` (the New-from-template starter) — My Buffs 143 → 148 ids (adds the three Torment (Generic) primaries `3963165`, `3963247`, `3963274`, `Tome of Epithur (Necro)` `222609`, `Cover of Dusk (Sin)` `4484855` and `Sodabeh's Wrack (Ardashir Fort)` `4838302`; drops `4752009`, now an alias of `Crushed Armor Wrack (Dai Gang)`), Target Buffs 118 → 138 ids (adds 22 class buffs and debuffs, `Hand of Mitra` `146402` through `Stall the Advance 1-3` `4239176`, including the three generic Ruins; drops `Resistant to Bewilder` `1126127` and `Resistant to Warped Dread` `3964324`).
- **Whitelists:** stock `Default.json` — My Buffs and Target Buffs now carry the same lists as the starter template (148 / 138 ids); Raid Debuffs and Target Debuffs unchanged.
- **Added:** `Physical Torment (Generic)` — #General debuff, non-stacking: `3963274`, `3963275`, `3963276`, `3963277`, `3963278`, `3963279`, `3963280`, `3963281`, `3963283`, `3963284`, `3963285`, `3963286`, `3963287`, `3963289`, `3963290`, `3963291`, `3963292`, `3963293`, `3963294`, `3963298`, `4244619`, `4244626`, `4244627`, `4244628`, `4244629`, `4244630`. Companion to `Physical Torment 1-5`, which keeps its five rank IDs.
- **Added:** `Elemental Torment (Generic)` — #General debuff, non-stacking: `3963165`, `3963166`, `3963167`, `3963168`, `3963169`, `3963178`, `3963179`, `3963180`, `3963181`, `3963182`, `3963183`, `3963184`, `3963185`, `3963186`, `3963187`, `3963188`, `3963189`, `3963190`, `3963191`, `3963192`, `4244605`, `4244607`, `4244608`, `4244609`, `4244610`, `4244611`. Companion to `Elemental Torment 1-5`.
- **Added:** `Spiritual Torment (Generic)` — #General debuff, non-stacking: `3963247`, `3963248`, `3963249`, `3963250`, `3963251`, `3963252`, `3963253`, `3963254`, `3963255`, `3963256`, `3963257`, `3963258`, `3963259`, `3963260`, `3963261`, `3963262`, `3963263`, `3963264`, `3963267`, `3963273`, `4244729`, `4244730`, `4244731`, `4244732`, `4244733`, `4244734`. Companion to `Spiritual Torment 1-5`.

**New categories `#Dungeons` and `#World Bosses`.** Every `#General` debuff whose name carried a boss or
instance suffix moves out: dungeon-boss debuffs into `#Dungeons`, the two world-boss debuffs into `#World Bosses`,
and one raid-add debuff into `#Raid T4`, so `#General` keeps only the bare-named generic families. Dungeon entries
now name the **dungeon** in their suffix rather than the boss, so a grid reads by where you are. Spell IDs and
types are unchanged, so no grid or profile whitelist is affected.
- **Added category:** `#Dungeons` (34 buffs).
- **Added category:** `#World Bosses` (2 buffs).
- **Fixed:** `Nature's Wrath 1-10` (Bear Shaman buff) now tracks all ten stacks (`1126047`, `1126048`, `1126049`, `1126050`, `1126051`, `1126052`, `1126053`, `1126054`, `1126055`, `1126056`); it previously showed only the tenth.
- **Added:** `Sodabeh's Wrack (Ardashir Fort)` — `4838302`, #Dungeons debuff. Sodabeh applies it directly (confirmed in a full Ardashir Fort clear); the game stores it under her bare name.
- **Reclassified:** `Underworld Ruin 1-5 (Kun Whu)` — #General → #Dungeons (`4046208`, `4046209`, `4046210`, `4046211`, `4046215`).
- **Reclassified:** `Eldritch Ruin (Little Prince)` — #General → #Dungeons (`4866663`, `4866666`).
- **Reclassified:** `Mind Ruin (Necropolis)` — #General → #Dungeons (`4502966`, `4502998`, `4788836`).
- **Reclassified:** `Venomous Ruin (Kian Lai)` — #General → #Dungeons (`4283587`, `4515792`).
- **Reclassified:** `Malicious Ruin (Cavern of Malice)` — #General → #Dungeons (`4515827`).
- **Reclassified:** `Dulling Roar Ruin (Bhangi Khan)` — #General → #Dungeons (`4268087`).
- **Reclassified:** `Ravaging Howl Ruin (Bhangi Khan)` — #General → #Dungeons (`4549364`).
- **Reclassified:** `Netherfrost Nether Ruin (Yun Rau)` — #General → #Dungeons (`4226929`).
- **Reclassified:** `Demonic Ruin (Enigmata of Yag)` — #General → #Dungeons (`4507663`).
- **Reclassified:** `Capture Ruin (Sethik Bloodblade)` — #General → #Dungeons (`4826763`).
- **Reclassified:** `Batswarm Ruin (I-Po)` — #General → #Dungeons (`4051322`).
- **Reclassified:** `Fiery Ruin (Dimensionalist)` — #General → #Dungeons (`4932986`).
- **Reclassified:** `Aptitude Ruin (Grand Vizier)` — #General → #Dungeons (`4990471`).
- **Reclassified:** `Kian Lai's Ruin (Kian Lai)` — #General → #Dungeons (`4283403`, `4804225`, `4804226`).
- **Reclassified:** `Visions of Ruin (Omni-Prophet)` — #General → #Dungeons (`4991521`).
- **Reclassified:** `Advisor's Ruin (Argo-satha)` — #General → #Dungeons (`4732527`).
- **Reclassified:** `Poison Pincer Wrack (Sodabeh)` — #General → #Dungeons (`4838217`).
- **Reclassified:** `Scorching Torment (Devourer)` — #General → #Dungeons (`4935118`).
- **Reclassified:** `Scorching Wrack 1-4 (Abyssal Convoker)` — #General → #Dungeons (`4935086`, `4935087`, `4935088`, `4935089`).
- **Reclassified:** `Malicious Wrack 1-5 (Jing-Zhi)` — #General → #Dungeons (`4515806`, `4515807`, `4515818`, `4515819`, `4515820`).
- **Reclassified:** `Enslaving Torment (Kun Whu)` — #General → #Dungeons (`4049150`).
- **Reclassified:** `Slaughterer's Torment (Tetharos)` — #General → #Dungeons (`4490631`).
- **Reclassified:** `Advisor's Wrack (Argo-satha)` — #General → #Dungeons (`4732523`).
- **Reclassified:** `Advisor's Torment (Argo-satha)` — #General → #Dungeons (`4732526`).
- **Reclassified:** `Sonic Missile Elemental Wrack (I-Po)` — #General → #Dungeons (`4548156`).
- **Reclassified:** `Ghost Fangs Torment (Bhangi Khan)` — #General → #Dungeons (`4549368`).
- **Reclassified:** `Wrack Armor (Ironwright)` — #General → #Dungeons (`4707552`).
- **Reclassified:** `Tainted Claws Wrack (Craterspawn)` — #General → #Dungeons (`4752047`).
- **Reclassified:** `Mind Wrack (Necropolis)` — #General → #Dungeons (`4239687`, `4502967`).
- **Reclassified:** `Ghostly Torment (Necropolis)` — #General → #Dungeons (`4239695`).
- **Reclassified:** `Kian Lai's Wrack 1-5 (Kian Lai)` — #General → #Dungeons (`4043129`, `4043131`, `4043132`, `4043133`, `4043134`).
- **Reclassified:** `Bhangi Khan Wrack 1-5` — #General → #Dungeons (`4549463`, `4549505`, `4549506`, `4549507`, `4549508`).
- **Reclassified:** `Petrifying Ruin (Basilisk)` — #General → #World Bosses (`4989883`, `5056521`).
- **Reclassified:** `Corrupted Claws Wrack 1-4 (Bone Golems)` — #General → #Raid T4, and renamed `Corrupted Claws Wrack 1-4 (Yah Chieng)` — the golems are Yah Chieng's adds (`4704444`, `4704445`, `4704446`, `4704447`).
- **Reclassified:** `Lighter than Air Wrack (Air and Water)` — #General → #Dungeons, and renamed `Lighter than Air Wrack (Vortex of the Storm)` (`4550619`).
- **Reclassified:** `Drowned God's Wrack (Thrice Drowned)` — #General → #World Bosses (`4991713`).
- **Renamed:** `Underworld Ruin 1-5 (Kun Whu)` → `Underworld Ruin 1-5 (Abyss of Kun Whu)` (`4046208`, `4046209`, `4046210`, `4046211`, `4046215`).
- **Renamed:** `Eldritch Ruin (Little Prince)` → `Eldritch Ruin (Vile Nativity)` (`4866663`, `4866666`).
- **Renamed:** `Mind Ruin (Necropolis)` → `Mind Ruin (Celestial Necropolis)` (`4502966`, `4502998`, `4788836`).
- **Renamed:** `Venomous Ruin (Kian Lai)` → `Venomous Ruin (Den of the Crowmen)` (`4283587`, `4515792`).
- **Renamed:** `Dulling Roar Ruin (Bhangi Khan)` → `Dulling Roar Ruin (Pillars of Heaven)` (`4268087`).
- **Renamed:** `Ravaging Howl Ruin (Bhangi Khan)` → `Ravaging Howl Ruin (Pillars of Heaven)` (`4549364`).
- **Renamed:** `Netherfrost Nether Ruin (Yun Rau)` → `Netherfrost Nether Ruin (Palace of Yun Rau)` (`4226929`).
- **Renamed:** `Capture Ruin (Sethik Bloodblade)` → `Capture Ruin (Caravan Raider's Hideout)` (`4826763`).
- **Renamed:** `Batswarm Ruin (I-Po)` → `Batswarm Ruin (Pillars of Heaven)` (`4051322`).
- **Renamed:** `Fiery Ruin (Dimensionalist)` → `Fiery Ruin (Amphitheater of Karutonia)` (`4932986`).
- **Renamed:** `Aptitude Ruin (Grand Vizier)` → `Aptitude Ruin (Coils of Ubah Kan)` (`4990471`).
- **Renamed:** `Kian Lai's Ruin (Kian Lai)` → `Kian Lai's Ruin (Den of the Crowmen)` (`4283403`, `4804225`, `4804226`).
- **Renamed:** `Visions of Ruin (Omni-Prophet)` → `Visions of Ruin (Coils of Ubah Kan)` (`4991521`).
- **Renamed:** `Advisor's Ruin (Argo-satha)` → `Advisor's Ruin (Vile Nativity)` (`4732527`).
- **Renamed:** `Poison Pincer Wrack (Sodabeh)` → `Poison Pincer Wrack (Ardashir Fort)` (`4838217`).
- **Renamed:** `Scorching Torment (Devourer)` → `Scorching Torment (Amphitheater of Karutonia)` (`4935118`).
- **Renamed:** `Scorching Wrack 1-4 (Abyssal Convoker)` → `Scorching Wrack 1-4 (Amphitheater of Karutonia)` (`4935086`, `4935087`, `4935088`, `4935089`).
- **Renamed:** `Malicious Wrack 1-5 (Jing-Zhi)` → `Malicious Wrack 1-5 (Cavern of Malice)` (`4515806`, `4515807`, `4515818`, `4515819`, `4515820`).
- **Renamed:** `Enslaving Torment (Kun Whu)` → `Enslaving Torment (Abyss of Kun Whu)` (`4049150`).
- **Renamed:** `Slaughterer's Torment (Tetharos)` → `Slaughterer's Torment (Enigmata of Yag)` (`4490631`).
- **Renamed:** `Advisor's Wrack (Argo-satha)` → `Advisor's Wrack (Vile Nativity)` (`4732523`).
- **Renamed:** `Advisor's Torment (Argo-satha)` → `Advisor's Torment (Vile Nativity)` (`4732526`).
- **Fixed:** `Crushed Armor Wrack (T4 adds)` → `Crushed Armor Wrack (Dai Gang)`, now `4553214`, `5064099`, `4752009`. The debuff is Dai Gang's — one of the three bosses fought alongside General Sheng in the Jade Citadel Courtyard — not the adds'. The later copy `5064099` was untracked, and the former `Crushed Armor Wrack (Kamangir)` (`4752009`) was a mis-attributed third copy of the same wrack, so it is folded in here rather than kept as a dungeon entry. Grids that whitelisted `4752009` need the entry's primary id `4553214`.
- **Renamed:** `Sonic Missile Elemental Wrack (I-Po)` → `Sonic Missile Elemental Wrack (Pillars of Heaven)` (`4548156`).
- **Renamed:** `Ghost Fangs Torment (Bhangi Khan)` → `Ghost Fangs Torment (Pillars of Heaven)` (`4549368`).
- **Renamed:** `Wrack Armor (Ironwright)` → `Wrack Armor (T'ian'an District Sewers)` (`4707552`).
- **Renamed:** `Tainted Claws Wrack (Craterspawn)` → `Tainted Claws Wrack (Celestial Necropolis)` (`4752047`).
- **Renamed:** `Mind Wrack (Necropolis)` → `Mind Wrack (Celestial Necropolis)` (`4239687`, `4502967`).
- **Renamed:** `Ghostly Torment (Necropolis)` → `Ghostly Torment (Celestial Necropolis)` (`4239695`).
- **Renamed:** `Kian Lai's Wrack 1-5 (Kian Lai)` → `Kian Lai's Wrack 1-5 (Den of the Crowmen)` (`4043129`, `4043131`, `4043132`, `4043133`, `4043134`).
- **Renamed:** `Bhangi Khan Wrack 1-5` → `Bhangi Khan Wrack 1-5 (Pillars of Heaven)` (`4549463`, `4549505`, `4549506`, `4549507`, `4549508`).

## 2026-08-15
**Player crowd control — the remaining seven classes.** Completes the pass begun on 2026-08-14,
covering Conqueror, Dark Templar, Priest of Mitra, Bear Shaman, Herald of Xotli, Barbarian and
Assassin. Every entry for those classes was cast in game and its spell ID read off the live
effect, then missing ranks and untracked abilities were added. Only player-applied crowd control
is in scope. Two entries that were filed under their class turned out to be crowd control and
have moved into `#Crowd Control`; several fear entries also apply a snare on the same ID and are
renamed to say so. `Default.json` referenced none of the changed IDs, so no profile whitelist
changed.
- **Added:** `Hinder Movement (Slow)` — `149422`, `149423`, `4239837`, #Crowd Control misc. A bear shaman snare; the third ID is the rank granted by an alternate advancement ability, which the game names separately but which is the same snare.
- **Added:** `Grim Weakness (Slow)` — #Crowd Control misc, stacking (5 ranks): `4350137`, `4350136`, `4350135`, `4350134`, `4350133`. An assassin snare that lands at full strength and **decays** one stack at a time, so the ranks count down rather than up.
- **Added:** `Concussion (Slow)` — `1093905`, `1093913`, `1093921`, #Crowd Control misc. The snare a barbarian feat adds to the stunning punch combos; the three IDs are its three feat ranks, which change only its duration.
- **Added:** `Repudiate (Slow)` — `198393`, #Crowd Control misc. A priest of Mitra ground-target snare.
- **Added:** `Repudiate Evil (Fear)` — `198391`, #Crowd Control misc. The same cast fears undead instead of slowing them; this is that branch.
- **Added:** `Avatar of Mitra (Fear)` — `3766764`, #Crowd Control misc. Undead, demons and minions flee from this spell instead of being stunned by it.
- **Added:** `Dark Burden (Slow)` — `792747`, #Crowd Control misc. A dark templar snare.
- **Added:** `Crushing Onslaught (Slow)` — `4332487`, #Crowd Control misc. The snare half of a conqueror proc; its damage half is the existing `Crushing Onslaught` entry under Conqueror.
- **Added:** `Crippling Laceration (Slow)` — `893047`, #Crowd Control misc. The snare a conqueror feat adds to two of its combos.
- **Added:** `Arctic Slumber (Slow)` — `4188307`, #Crowd Control misc. A bear shaman snare; one ID covers both its unfeated and feated strength.
- **Added:** `Staggering Voice (Slow)` — `3536860`, #Crowd Control misc. The snare a tempest of Set feat adds to its silence.
- **Fixed:** `Stunning Punch (Stun)` now tracks all fifteen IDs — five ranks across three feat tiers: `3542742`, `149195`, `149196`, `149197`, `4501845`; `3542743`, `1093765`, `1093780`, `1093782`, `4501844`; `3542744`, `1093766`, `1093781`, `1093783`, `4501847`. Investing in the feat that lengthens the stun switches the ability to an entirely different set of IDs, so an entry holding only one tier stopped matching as soon as a player specced into the next.
- **Fixed:** `Overwhelm (Fear+Slow)` now tracks all six ranks: `156681`, `156682`, `156683`, `156684`, `156685`, `4501889` (previously rank 6 only).
- **Fixed:** `Eye of Judgment (Fear+Slow)` now tracks all four ranks: `3663585`, `198385`, `198386`, `198387` (previously rank 4 only).
- **Fixed:** `Condemn (Stun)` now tracks all three ranks: `198397`, `198398`, `4309208` (previously rank 2 only). The third rank comes from an alternate advancement ability the game names separately.
- **Fixed:** `Cripple (Root)` now tracks rank 3 as well: `710440`, `710441`, `4502108`.
- **Fixed:** `Avert Thine Eyes (Miss)` now tracks all three ranks: `4892126`, `4892127`, `4892128` (previously rank 3 only).
- **Reclassified:** `Avert Thine Eyes` — Priest of Mitra debuff → #Crowd Control misc, and renamed `Avert Thine Eyes (Miss)` (`4892126`, `4892127`, `4892128`). It is a crowd control effect and belongs with the rest.
- **Reclassified:** `Ursine Brawl` — Bear Shaman debuff → #Crowd Control misc, and renamed `Ursine Brawl (Miss)` (`149410`, `149411`, `149412`, `4501853`). Same reason.
- **Renamed:** `Overwhelm (Fear)` → `Overwhelm (Fear+Slow)` (`156681`). The one effect both fears and snares, so the old name described only half of it.
- **Renamed:** `Overwhelming Shout (Fear)` → `Overwhelming Shout (Fear+Slow)` (`3487052`). Same reason.
- **Renamed:** `Dooming Presence (Fear)` → `Dooming Presence (Fear+Slow)` (`792735`). Same reason.
- **Renamed:** `Eye of Judgment (Fear)` → `Eye of Judgment (Fear+Slow)` (`3663585`). Same reason.
- **Renamed:** `Dread Visage (Fear)` → `Dread Visage (Fear+Slow)` (`196430`). Same reason.
- **Renamed:** `Death's Gaze (Fear)` → `Death's Gaze (Fear+Slow)` (`3675546`). Same reason.
- **Renamed:** `Curse of the Lotus (Fear)` → `Curse of the Lotus (Fear+Slow)` (`3784874`). Same reason.
- **Renamed:** `Lotus Toxin: Grim Essence (Fizzle)` → `Lotus Toxin: Grim Essence (Silence)` (`4350347`). It removes casting entirely rather than only making spells more likely to fail, which is what the other `(Fizzle)` entries do.
- **Renamed:** `Poison Blades (Fizzle)` → `Poisoned Blades (Fizzle)` (`3727070`). Matches the name the game uses.

**Follow-up — durations and strengths confirmed in game.** A second pass re-cast the demonologist
and necromancer crowd control to check every entry's duration and magnitude against the live
effect. Nearly all were already correct; the changes below are the exceptions. `Default.json`
referenced none of the IDs involved, so no profile whitelist changed.
- **Added:** `Gate of Hell (Stun)` — `1148638`, #Crowd Control misc. The spell has two mutually exclusive halves: it stuns demons for 6 seconds and roots everything else for 8. Only the root half was tracked, so the case the spell is named for lit up nothing.
- **Fixed:** `Tome of Epithur` now tracks both IDs: `222609`, `222610`. The buff grants the caster one effect and the rest of the party another, under separate IDs, and only the caster's was tracked — so a grouped player saw nothing when a necromancer cast it.
- **Renamed:** `Tome of Epithur` → `Tome of Epithur (Necro)` (`222609`, `222610`). Every class-specific entry in #Group Buffs carries its class this way.
- **Reclassified:** `Tome of Epithur (Necro)` — Necromancer → #Group Buffs (`222609`, `222610`). It buffs the whole party, not only the caster.
- **Removed:** `Charged Storm Chains (Slow)` — `1139366`. The feat of that name adds a snare to `Storm Chains` without producing an effect of its own: the spell IDs are identical whether or not it is specced, so this ID could never appear and the entry could never light up.
- **Added:** `Touch of Winter (Slow)` — `1376440`, #Crowd Control misc. A necromancer feat adds this snare to `Gelid Bones`; one ID covers every rank of the spell, since the snare does not change with rank.
- **Renamed:** `Double Tap (Stun)` → `Momentum (Stun)` (`3130398`). The ability is called Momentum; nothing in game is named Double Tap. The ID, category and duration were already right.

## 2026-08-14
**Player crowd control — five classes re-verified in game.** A pass over `#Crowd Control`
covering Demonologist, Necromancer, Tempest of Set, Ranger and Guardian: every entry for those
classes was cast in game and its spell ID read off the live effect, then missing ranks and
untracked abilities were added. Only player-applied crowd control is in scope, so effects a
monster applies are not included. One entry's ID was wrong and never matched anything in game;
it is corrected below. `Default.json` referenced none of the corrected IDs, so no profile
whitelist changed.
- **Added:** `Pin Down (Slow)` — #Crowd Control misc: `3156306`, `3156578`, `3156620`, `3234178`, `4620950`, `4620951`, `4620952`, `4620953`. A ranger snare with two parallel rank ladders — the ordinary version and the stronger one applied when the combo's power bonus lands.
- **Added:** `Hands of the Underworld (Slow)` — `217127`, `217128`, `217129`, #Crowd Control misc. All three ranks slow; the spell's own tooltip calls rank 1 a root, but in game it is a slow like the other two.
- **Added:** `Improved Shield Bash (Slow)` — `872911`, `872913`, #Crowd Control misc. The snare a guardian feat adds to the shield sweep combo; the two IDs are its two feat ranks.
- **Added:** `Skewered (Slow)` — `4056369`, #Crowd Control misc. A guardian pole-arm snare. One ID covers all three feat ranks, which change only its duration.
- **Added:** `Shield Bash (Slow)` — `3184165`, #Crowd Control misc. The snare version of the shield combo.
- **Added:** `Constriction (Slow)` — `4309904`, #Crowd Control misc. The slow that lands when the tempest's stun of the same name expires.
- **Added:** `Cyclone (Slow)` — `4930599`, #Crowd Control misc. The slow from the tempest's summoned cyclone.
- **Added:** `Chill (Slow)` — `3666157`, #Crowd Control misc. Applied by the necromancer's fatality pet, not by the necromancer.
- **Added:** `Ice Shackle (Slow)` — `3816130`, #Crowd Control misc.
- **Added:** `Charged Storm Chains (Slow)` — `1139366`, #Crowd Control misc.
- **Added:** `Agonizing Jolts (Slow)` — `1136432`, #Crowd Control misc.
- **Added:** `Black Ashes debuff` — `1148644`, Demonologist debuff. The damage debuff left by a firestorm.
- **Fixed:** `Incendiary Shot (Fear)` spell ID `4646965` → `4646963`. The tracked ID is a same-named twin that never fires, so the entry could never light up; `4646963` is the one the game applies. No profile whitelist referenced the old ID.
- **Fixed:** `Storm Chains (Root)` now tracks all five ranks: `1148666`, `217111`, `217112`, `217113`, `217114` (previously rank 5 only).
- **Fixed:** `Fiery Torment (Stun)` now tracks all three ranks: `217104`, `217105`, `217106` (previously rank 3 only).
- **Fixed:** `Freeze (Stun)` now tracks rank 1 as well: `223235`, `223236`, `223248`. The third ID is a longer-lasting variant of rank 2, not a duplicate.
- **Fixed:** `Unimaginable Terror (Fear)` now tracks rank 1 as well: `223495`, `223496`.
- **Fixed:** `Possession (Stun)` now tracks both stun IDs: `1148380`, `1148381`.
- **Renamed:** `Hunting Hawk (Silence)` → `Hunting Hawk (Silence/Stun)` (`4268126`). The same effect silences a player but stuns a monster, so the old name described only half of it.

## 2026-08-09
**Wrack and torment lines — four more boss debuffs.** Continues the previous day's pass, same
sourcing: confirmed against observed in-game application data and cross-checked with the boss
rosters. No existing entry changed, so no profile whitelist is affected (`Default.json`
untouched).
- **Added:** `Kian Lai's Wrack 1-5 (Kian Lai)` — #General debuff, stacking (5 ranks): `4043129`, `4043131`, `4043132`, `4043133`, `4043134`. The boss's stacking armor debuff, and the wrack counterpart to `Kian Lai's Ruin (Kian Lai)`; the game data stores it under the bare name `Kian Lai`. Also applied by the encounter's second boss.
- **Added:** `Bhangi Khan Wrack 1-5` — #General debuff, stacking (5 ranks): `4549463`, `4549505`, `4549506`, `4549507`, `4549508`. Completes that boss's tracked set alongside his two ruins and his torment.
- **Added:** `Mind Wrack (Necropolis)` — `4239687`, `4502967`, #General debuff. A lightning-resistance debuff applied by an add in that instance. Distinct from `Mind Wrack (Stun)`, which is a player ability.
- **Added:** `Ghostly Torment (Necropolis)` — `4239695`, #General debuff. Applied by an add in that instance; a delayed debuff that deals area damage when it expires.

## 2026-08-08
**Wrack and torment lines — sixteen boss debuffs.** The wrack and torment counterparts to the
ruin line, confirmed against observed in-game application data and cross-checked with the boss
rosters. Several encounters that previously had only their ruin tracked now carry the full
dispel set. No existing entry changed, so no profile whitelist is affected (`Default.json`
untouched).
- **Added:** `Corrupted Claws Wrack 1-4 (Bone Golems)` — #General debuff, stacking (4 ranks): `4704444`, `4704445`, `4704446`, `4704447`. Named for the applying add; the parent encounter is not identified.
- **Added:** `Scorching Wrack 1-4 (Abyssal Convoker)` — #General debuff, stacking (4 ranks): `4935086`, `4935087`, `4935088`, `4935089`.
- **Added:** `Malicious Wrack 1-5 (Jing-Zhi)` — #General debuff, stacking (5 ranks): `4515806`, `4515807`, `4515818`, `4515819`, `4515820`. The wrack half of the pair whose ruin is `Malicious Ruin (Cavern of Malice)`.
- **Added:** `Lighter than Air Wrack (Air and Water)` — `4550619`, #General debuff.
- **Added:** `Poison Pincer Wrack (Sodabeh)` — `4838217`, #General debuff. Applied by the boss's two offspring adds.
- **Added:** `Scorching Torment (Devourer)` — `4935118`, #General debuff.
- **Added:** `Enslaving Torment (Kun Whu)` — `4049150`, #General debuff. A charm effect, dispel-classed as a torment.
- **Added:** `Slaughterer's Torment (Tetharos)` — `4490631`, #General debuff.
- **Added:** `Drowned God's Wrack (Thrice Drowned)` — `4991713`, #General debuff. A second spell ID exists for the arena variant of this encounter and is deliberately not tracked pending verification.
- **Added:** `Advisor's Wrack (Argo-satha)` — `4732523`, #General debuff.
- **Added:** `Advisor's Torment (Argo-satha)` — `4732526`, #General debuff. With `Advisor's Ruin (Argo-satha)`, this completes the boss's hard-mode proc set.
- **Added:** `Crushed Armor Wrack (Kamangir)` — `4752009`, #General debuff. A separate encounter's copy of the debuff tracked as `Crushed Armor Wrack (T4 adds)`; the two share a display name but not a spell ID.
- **Added:** `Sonic Missile Elemental Wrack (I-Po)` — `4548156`, #General debuff.
- **Added:** `Ghost Fangs Torment (Bhangi Khan)` — `4549368`, #General debuff.
- **Added:** `Wrack Armor (Ironwright)` — `4707552`, #General debuff.
- **Added:** `Tainted Claws Wrack (Craterspawn)` — `4752047`, #General debuff.

## 2026-07-27
**Ruin line — four entries withdrawn.** Removed from the catalog after observed
application data showed their source encounters are well represented yet never apply
them; two also had incorrect attribution. Held aside for in-game verification and
re-added if confirmed. No profile whitelisted any of these IDs.
- **Removed:** `Flying Daggers Ruin` — `4256152`, #General debuff.
- **Removed:** `Soul Ruin` — `4257775`, #General debuff. Its game-data note reads as an unfinished developer instruction rather than shipped behaviour.
- **Removed:** `Viscous Ruin (Rocknoses)` — `5054617`, #Raid T6 debuff. The Rocknoses apply Elemental Ruin; this spell belongs to the Ethram set.
- **Removed:** `Splinter Ruin (T4 adds)` — `4552688`, #Raid T4 debuff.

## 2026-07-26
**Ruin line — five more boss ruins.** Debuffs confirmed against observed in-game
application data, cross-checked with the boss rosters.
- **Added:** `Capture Ruin (Sethik Bloodblade)` — #General debuff: `4826763`. A 10-second root, dispel-classed as a ruin.
- **Added:** `Batswarm Ruin (I-Po)` — #General debuff: `4051322`.
- **Added:** `Fiery Ruin (Dimensionalist)` — #General debuff: `4932986`. A 15-second stun, dispel-classed as a ruin.
- **Added:** `Aptitude Ruin (Grand Vizier)` — #General debuff: `4990471`.
- **Added:** `Kian Lai's Ruin (Kian Lai)` — #General debuff: `4283403`, `4804225`, `4804226`. A received-healing debuff; the game data classes it as a spiritual ruin for dispel purposes. Distinct from the boss's stacking armor debuff, which is a wrack.
- **Added:** `Visions of Ruin (Omni-Prophet)` — #General debuff: `4991521`. Applied by the adds in that encounter.
- **Added:** `Advisor's Ruin (Argo-satha)` — #General debuff: `4732527`. The ruin member of the boss's wrack/torment/ruin proc set; the game data stores it under the bare name `Advisor`.

**Ruin line — applier attribution.** Eleven ruin debuffs gained the boss/encounter that
applies them as a name suffix, matching the catalog's existing boss-source convention.
Display only — no IDs, categories, or types changed, so no grid or profile is affected.
- **Renamed:** `Broken Armor Ruin (T4 adds)` → `Broken Armor Ruin (Sheng)` (`4552633`, `5064100`) — the applying add belongs to that boss's encounter.
- **Renamed:** `Malicious Ruin` → `Malicious Ruin (Cavern of Malice)` (`4515827`) — applied by an add in that instance.
- **Renamed:** `Petrifying Ruin` → `Petrifying Ruin (Basilisk)` (`4989883`, `5056521`).
- **Renamed:** `Netherfrost Nether Ruin` → `Netherfrost Nether Ruin (Yun Rau)` (`4226929`).
- **Renamed:** `Eldritch Ruin` → `Eldritch Ruin (Little Prince)` (`4866663`, `4866666`).
- **Renamed:** `Dulling Roar Ruin` → `Dulling Roar Ruin (Bhangi Khan)` (`4268087`).
- **Renamed:** `Demonic Ruin` → `Demonic Ruin (Enigmata of Yag)` (`4507663`) — the three appliers are the one randomised boss of that encounter.
- **Renamed:** `Underworld Ruin 1-5` → `Underworld Ruin 1-5 (Kun Whu)` (`4046208`, `4046209`, `4046210`, `4046211`, `4046215`).
- **Renamed:** `Venomous Ruin` → `Venomous Ruin (Kian Lai)` (`4283587`, `4515792`).
- **Renamed:** `Ravaging Howl Ruin` → `Ravaging Howl Ruin (Bhangi Khan)` (`4549364`).
- **Renamed:** `Mind Ruin` → `Mind Ruin (Necropolis)` (`4502966`, `4502998`, `4788836`) — applied by an add in that instance.

`Physical Ruin`, `Elemental Ruin`, and `Spiritual Ruin` keep bare names — they are generic
debuffs with hundreds of distinct appliers each, so no single source applies.

**Ruin line — catalog expansion.** Fourteen ruin debuffs added and two existing entries
corrected. No existing entry's primary ID changed, so no profile whitelist is affected
(`Default.json` untouched).
- **Added:** `Petrifying Ruin` — #General debuff: `4989883`, `5056521`.
- **Added:** `Viscous Ruin (Rocknoses)` — #Raid T6 debuff: `5054617`.
- **Added:** `Underworld Ruin 1-5` — #General debuff, stacking (5 ranks): `4046208`, `4046209`, `4046210`, `4046211`, `4046215`.
- **Added:** `Splinter Ruin (T4 adds)` — #Raid T4 debuff: `4552688`.
- **Added:** `Eldritch Ruin` — #General debuff: `4866663`, `4866666`.
- **Added:** `Mind Ruin` — #General debuff: `4502966`, `4502998`, `4788836`.
- **Added:** `Venomous Ruin` — #General debuff: `4283587`, `4515792`.
- **Added:** `Malicious Ruin` — #General debuff: `4515827`.
- **Added:** `Soul Ruin` — #General debuff: `4257775`.
- **Added:** `Dulling Roar Ruin` — #General debuff: `4268087`.
- **Added:** `Ravaging Howl Ruin` — #General debuff: `4549364`.
- **Added:** `Flying Daggers Ruin` — #General debuff: `4256152`.
- **Added:** `Netherfrost Nether Ruin` — #General debuff: `4226929`.
- **Added:** `Demonic Ruin` — #General debuff: `4507663`.
- **Added:** `Broken Armor Ruin (T4 adds)` (#Raid T4 debuff) alias spell ID `5064100` — the re-issued copy of the same esoteric ruin (entry IDs now `4552633`, `5064100`).
- **Renamed:** `Derketo's Ruin (Yothians)` → `Derketo's Ruin (Zelandra)` (`5064042`) — corrected boss attribution; spell ID unchanged.
- **Renamed:** `Hopeless Reality Ruin (Shadur)` → `Hopeless Reality Ruin (Saddur)` (`4857485`) — corrected boss-name spelling; spell ID unchanged.
- **Renamed:** `Shackles (Shadur)` → `Shackles (Saddur)` (`4857484`) — same boss, same spelling correction; spell ID unchanged.
- **Fixed:** `Symbiotic Idol of Set 1-5` → `Symbiotic Idol of Set 1-6` (Tempest of Set stacking buff). Rank 1 spell ID `3776175` → `3776171`: the old ID does not exist in the game, so rank 1 never resolved. Rank 6 `3776180` was missing and is now tracked, so the entry covers the buff's full 1-6 range (entry IDs now `3776171`, `3776176`, `3776177`, `3776178`, `3776179`, `3776180`). No profile whitelisted the old ID, so none needed updating.

Ruins filed under `#General` carry the bare debuff name — no boss/instance suffix. Source
suffixes are kept only where the entry sits in a raid-tier category.

## 2026-07-25
**Ruin line — alias spell IDs for the later re-issue of the generic Ruin family.** The three
`#General` ruin debuffs only carried their original spell IDs, so they never matched the second
set the game issued for later content. Names, categories, types, and each entry's primary ID are
unchanged, so no grid or profile whitelist is affected (`Default.json` untouched).
- **Added:** `Elemental Ruin` (#General debuff) alias spell IDs `4244576`, `4244577`, `4244578`, `4244579`, `4244580`, `4244581` (entry IDs now `3963062`, `4244576`, `4244577`, `4244578`, `4244579`, `4244580`, `4244581`).
- **Added:** `Physical Ruin` (#General debuff) alias spell IDs `4244715`, `4244716`, `4244717`, `4244718`, `4244719`, `4244720` (entry IDs now `3963059`, `4743743`, `4244715`, `4244716`, `4244717`, `4244718`, `4244719`, `4244720`).
- **Added:** `Spiritual Ruin` (#General debuff) alias spell IDs `4244721`, `4244722`, `4244723`, `4244724`, `4244725`, `4244726` (entry IDs now `3963070`, `4244721`, `4244722`, `4244723`, `4244724`, `4244725`, `4244726`).

## 2026-06-22
- **Added:** `Seal of Yog (Crit)` — Dark Templar stacking buff (10 stack ranks): `4204058`, `4204059`, `4204060`, `4204061`, `4204062`, `4204063`, `4204064`, `4204065`, `4204066`, `4204067`.
- **Added:** `Seal of Yog (Mana)` — Dark Templar stacking buff (5 stack ranks): `4203944`, `4203945`, `4203946`, `4203947`, `4203948`.

## 2026-06-15
- **Fixed:** `Veil of the Unliving (Zaal)` (#Raid T3.5 debuff) spell ID `4752520` → `5064067`; updated the matching `Default.json` whitelist + resynced the bundled `.default`.
- **Added:** `Spellweaving 1-6` stacking buffs (6 stack ranks each, type `buff`) for the four caster classes — each routed to its class category so the stack counter shows ranks 1–6:
  - `Priest of Mitra` — `3761196`, `3761198`, `3761224`, `3761231`, `3761232`, `3761233`.
  - `Necromancer` — `3663272`, `3663273`, `3663274`, `3663275`, `3663276`, `3663277`.
  - `Tempest of Set` — `3761193`, `3761197`, `3761199`, `3761200`, `3761201`, `3761202`.
  - `Demonologist` — `3663649`, `3663648`, `3663647`, `3663646`, `3663645`, `3663643`.
- **Renamed:** spelled out the `SW ` (Spellweaving) abbreviation in 9 buff names — display only, IDs unchanged:
  - `SW Arcane Renewal` → `Spellweaving Arcane Renewal` (`3762921`), `SW Arcane Surge` → `Spellweaving Arcane Surge` (`3762648`).
  - `SW Parasite Host` → `Spellweaving Parasite Host` (`3663577`), `SW Death God` → `Spellweaving Death God` (`3762722`).
  - `SW Benevolence of Mitra` → `Spellweaving Benevolence of Mitra` (`3763853`), `SW Mitra's Thunder` → `Spellweaving Mitra's Thunder` (`3763855`), `SW Mitra's Grace` → `Spellweaving Mitra's Grace` (`3763852`).
  - `SW Set's Rebuke` → `Spellweaving Set's Rebuke` (`3764133`), `SW Power Surge` → `Spellweaving Power Surge` (`3764495`).

## 2026-06-14
**Category reorganization** for the first public release — display grouping only. No buff IDs, names, or types changed, so no grid/profile whitelist is affected (`Default.json` untouched).
- **New category `#Protections`** — 15 group damage-mitigation buffs reclassified out of `#Group Buffs`: `Fierce Aegis (Poison)` `5017458`, `Rune of Resilience (BS)` `146124`, `Rune of Resistance (BS)` `146103`, `Mystic Suppression (Demo)` `145782`, `Arcane Abatement (HoX)` `145790`, `Quell the Ether (Necro)` `145626`, `Holy Cleansing (PoM)` `3202863`, `Radiant Aegis (Unholy)` `5017456`, `Damnation of Set (ToS)` `146099`, `Glorification of Set (ToS)` `146122`, `Litany of Protection (PoM)` `4922964`, `Spirit of Yggdrasil (BS)` `4239993`, `Emissary of Elysium (PoM)` `4244612`, `Eyes of Set (ToS)` `4471707`, `Vitalizing Aegis (Fire)` `5017457`.
- **Renamed category:** `#Resistances` → `#Immunities` (21 buffs) — contents are CC-immunity / diminishing-returns flags, not gear resistances.
- **Renamed category:** `#Global` → `#General` (20 buffs).
- **Renamed category:** `#Group HoT` → `#Group Heals` (9 buffs).
- **Renamed category:** `#T3` → `#Raid T3` (8), `#T3.5` → `#Raid T3.5` (13), `#T4` → `#Raid T4` (25), `#T5` → `#Raid T5` (17), `#T6` → `#Raid T6` (20) — the five raid tiers now cluster under `#Raid`.

## 2026-06-07
- **Added:** `Spiritual Wrack` (#Global debuff) alias spell ID `4887864` (entry IDs now `3963068`, `4882958`, `4887864`).

## 2026-05-25
- **Fixed:** `Affliction (Ethram)` (#T6 debuff) spell ID `5054120` → `5054121`; updated the matching `Default.json` whitelist + resynced the bundled fallback.

## 2026-05-24
- **Added:** `Focus of the Masochis (Honorguard)` — `5014793`, #T5 debuff.

## 2026-05-23
- **Added:** `Ice Cloak E (Slow)` — `5077888`, #Crowd Control misc. Part of the custom-icon pass for icon-less buffs (baked `IcoSlow*` symbols + the shared `IcoNull` fallback).

## 2026-05-22
- **Added:** `Ice Strike E (Slow)` — `5077873`, #Crowd Control misc.

## 2026-05-08
- **Added:** `Irritating (Strom)` — `4857492`, #T4 debuff.
- **Added:** `Vivifier Wrack (Entity)` — `4924714`, #T4 debuff.
- **Added:** `Poison Blades (Fizzle)` — `3727070`, #Crowd Control misc.
- **Reclassified:** one debuff → misc.

## 2026-05-04
- **Added:** `Tactic: Provoke (Strom)` `4857489`, `Tactic: Defense (Strom)` `4857488`, `Tactic: Frenzy (Strom)` `4857490` — all #T4 buffs.
- **Added:** `Hopeless Reality Ruin (Shadur)` — `4857485`, #T4 debuff.
- **Renamed:** `Predatory Torment (T4 adds)` → `Predatory Torment (Mithrelle)` (`4857503`); reclassified debuff → buff.

## 2026-05-02
- **Renamed:** `Hands of Corruption` → `Hands of Corruption (Entity)` (`4924718`); reclassified debuff → misc.
- **Renamed:** `Shackles (Basilisk)` → `Shackles (Shadur)` (`4857484`).
- **Added:** `Watchful Eye of Yun (LuZhi)` — `4857536`, #T4.

## 2026-04-27
- **Renamed:** `Concentrated Lotus Miasma (Levi-Ethram)` → `Concentrated Lotus Miasma (Zelandra)` (`5052368`); reclassified debuff → misc.

## 2026-04-24
- **Added:** `Zaal's Wrack (Zaal)` — `4836737`, #T3.5 debuff. Aligned `Veil of the Unliving (Zaal)` ID across profile + database.

## 2026-04-22 — v1.1.0
- **Added:** `Sickness (Zodiac)`, `Withering (Zodiac)`, `Mortal Affliction (Emperor)`, `Targetted Strikes (Sheng)`, `Acid Bite (Basilisk)` (#T4 debuffs); `Aflame Cleanse (Sheng)` (#T4 misc); `Wail of Chaos (Cetriss)` (#T6 misc).
- **Renamed** (added boss-source suffixes): `Acid Decay` → `(Basilisk)`, `Aflame` → `(Sheng)`, `Broken Armor Ruin` → `(T4 adds)`, `Crushed Armor Wrack` → `(T4 adds)`, `Open Wound Wrack` → `(T4 adds)`, `Petrify` → `(Basilisk)`, `Predatory Torment` → `(T4 adds)`, `Shackles` → `(Basilisk)`, `Tainted Blood` → `(Basilisk)`, `Pollen Cloud` → `(Imp)`.

## 2026-04-18 — v1.0.0 (first KazBars-repo release)
- **Database carried over from Kaz Grids v3.x** — the KazBars repo started fresh here with the existing catalog (`Ethereal Lash`, `Human Prey`, `Impel`, and the rest). Earlier per-change history is in the *Pre-KazBars era* below.

---

---

*Entries are reconstructed from `git log` on `Database.json` (this repo) and the predecessor
`KzBuilder-public` repo; spell IDs reflect the current database, which holds **439 buffs**.
Going forward, log changes here as they happen.*
