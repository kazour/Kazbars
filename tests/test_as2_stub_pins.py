"""Pins between the AS2 stubs and the Python that bakes their data.

A slot's text is sized twice: the floor, the caps and the box formula in
`overlay_size` (what the generator bakes and the grid card's hint states), and
the placement in `KazBarsGridView.createTexts` (what the game draws). The
compiler does no cross-check, so nothing else would notice one side moving
without the other. The constants both share are asserted against the stub.

AVM1 keeps fields and methods in one namespace: a field set on an instance hides
a method of the same name on any class up its chain, and every call to it then
fails at run time ("CallMethod - 'x' is not a method"). The panel chains are
checked for that, and for a subclass redeclaring a field its base already has.

Run: `pytest tests/test_as2_stub_pins.py` (from repo root).
"""

import re

import pytest

from kazbars.overlay_size import GUTTER, TIMER_DIGITS_EM_E4
from kazbars.paths import KAZBARS_ASSETS

STUBS = KAZBARS_ASSETS / "stubs"


def _stub(name):
    return (STUBS / f"{name}.as").read_text(encoding="utf-8").replace("\r\n", "\n")


def _slot_text():
    """The view's text section: `mkTF` and `createTexts`, up to the icon section."""
    src = _stub("KazBarsGridView")
    start = src.index("private function mkTF(")
    return src[start:src.index("// Icons:", start)]


def test_the_stub_states_the_geometry_the_size_model_measures():
    assert "NATIVE_SIZE:Number = 64;" in _stub("KazBarsGridView")
    src = _slot_text()
    for size in ("sp", "tp", "n"):
        assert f"Math.ceil({size} * 6 / 5) + {GUTTER}" in src, size
    # overlay_size.inset, the stack counter's inset from the top and right edges.
    assert "var ins:Number = Math.max(2, Math.round(sz / 12));" in src
    assert "var sX:Number = sz - sW - ins;" in src
    assert 'mkTF(s, "stk", 13, sX, ins, ' in src
    assert "if (tH <= sz - ins - sH) tY = Math.max(Math.min(tY, sz - tH), ins + sH);" in src
    digits = TIMER_DIGITS_EM_E4 / 10_000
    assert f"Math.ceil(tp * {digits}) + {GUTTER}" in src
    assert f"var sW:Number = Math.ceil(sp * {digits}) + {GUTTER};" in src  # "x" and three digits


def test_the_stack_counter_reads_x_and_the_count():
    src = _stub("KazBarsGridView")
    body = src[src.index("private function draw("):src.index("private function hide(")]
    assert 'var t:String = (k > 0) ? "x" + String(k) : "";' in body


def test_the_stub_reads_the_baked_keys_and_converts_once_to_native_units():
    src = _slot_text()
    for key in ("cfg.iconSize", "cfg.stackFont", "cfg.timerFont", "cfg.timerYOffset",
                "cfg.timerStyle"):
        assert key in src, key
    assert "K = NATIVE_SIZE / c.iconSize;" in _stub("KazBarsGridView")
    assert "Math.round(size * K)" in src
    assert "x * K, y * K, w * K" in src


def test_the_floor_and_the_caps_live_in_the_size_model_alone():
    src = _slot_text()
    for gone in ("least", "Math.floor(", "Math.min(cfg.", "Math.max(cfg."):
        assert gone not in src, gone


def test_one_function_makes_every_slot_from_the_grids_own_cfg():
    src = _stub("KazBarsGridView")
    start = src.index("private function slot(")
    body = src[start:src.index("\n    }\n", start)]
    assert "createTexts(s);" in body
    assert "(cfg.iconSize / NATIVE_SIZE) * 100" in body
    assert src.count("createTexts(") == 2


def test_the_onslaught_heads_its_guards_guard_and_sizes_its_alerts_from_the_bake():
    src = _stub("KazBarsOnslaught")
    assert '"GUARD");' in src and '"GUARDS"' not in src, "one header word per tier, like SKULL"
    assert "ALF = Number(cfg.alertFontSize);" in src
    assert 'makeTF(m, "t", FX[1], 0, AW, ALH, ALF,' in src, "the banners take the baked size"


def _parent(src):
    m = re.search(r"^class \w+ extends (\w+)", src, re.M)
    return m.group(1) if m else None


def _members(src, marker):
    """Class members (4-space indent, not a function's locals) declared with `marker`."""
    out = set()
    for line in src.splitlines():
        if not line.startswith("    ") or line.startswith("     "):
            continue
        t = line[4:]
        for prefix in ("public ", "private "):
            t = t.removeprefix(prefix)
        t = t.removeprefix("static ")
        if t.startswith(marker):
            name = re.match(r"\w+", t[len(marker):])
            if name:
                out.add(name.group(0))
    return out


def _chain(cls):
    chain = [cls]
    while (parent := _parent(_stub(chain[-1]))) is not None:
        chain.append(parent)
    return chain


PANELS = ("KazBarsOnslaught", "KazBarsInspect", "KazBarsConsole", "KazBarsPreviewPanel",
          "KazBarsStopwatch")


@pytest.mark.parametrize("cls", PANELS)
def test_no_field_shares_a_name_with_a_method_up_or_down_its_chain(cls):
    chain = _chain(cls)
    assert len(chain) > 1, f"{cls} no longer extends anything"
    fields = set().union(*(_members(_stub(c), "var ") for c in chain))
    methods = set().union(*(_members(_stub(c), "function ") for c in chain))
    assert not fields & methods, f"{' < '.join(chain)} declare {sorted(fields & methods)}"


@pytest.mark.parametrize("cls", PANELS)
def test_no_subclass_redeclares_a_field_of_its_base(cls):
    chain = _chain(cls)
    own = _members(_stub(chain[0]), "var ")
    inherited = set().union(*(_members(_stub(c), "var ") for c in chain[1:]))
    assert not own & inherited, f"{cls} redeclares {sorted(own & inherited)}"


def test_the_preview_panel_has_a_row_group_per_kind_of_grid():
    """Overhead grids get their own rows, between the target grids and the tools."""
    src = _stub("KazBarsPreviewPanel")
    begin = src[src.index("public function begin()"):src.index("public function addGrid(")]
    labels = re.findall(r'label: "([^"]+)"', begin)
    assert labels == ["Player Grids", "Target Grids", "Overhead Grids", "Tools"]
    assert "groups[3].rows.push" in src
    tpl = (KAZBARS_ASSETS / "KazBars.as.template").read_text(encoding="utf-8")
    assert re.search(r"//#if PLATE\n\s+for \(i = 0; i < overhead\.smp\.length; i\+\+\) "
                     r"ppanel\.addGrid\(overhead\.smp\[i\]\);\n//#end", tpl.replace("\r\n", "\n"))


def test_overhead_and_screen_grids_share_one_archive_key():
    """Both grid stubs persist a grid's switch as gk_<key>_v (keys are unique
    across all grids), and the overhead stub only ever touches its own
    friendly/hostile cfgs — a rename on one side, or a dropped filter, would
    silently stop the round-trip or stomp a floating grid's key."""
    key = r'"gk_" \+ [\w.\[\]]+\.key \+ "_v"'
    assert re.search(key, _stub("KazBarsGrids"))
    oh = _stub("KazBarsOverhead")
    assert len(re.findall(key, oh)) == 2          # loadState + saveState
    seed = oh[oh.index("public function configure("):oh.index("public function onClass(")]
    assert 'if (g.type != "friendly" && g.type != "hostile") continue;' in seed
    assert "all.push(g);" in seed
    for fn in ("loadState", "saveState"):
        body = oh[oh.index(f"public function {fn}("):]
        body = body[:body.index("\n    }\n")]
        assert "all.length" in body and "d.CFG.grids" not in body, fn


def _fn_body(src, fn):
    start = src.index(f" function {fn}(")
    return src[start:src.index("\n    }\n", start)]


@pytest.mark.parametrize("cls, loads, seats", [
    ("KazBarsGrids", ("loadState",), "previewOn"),
    ("KazBarsCastTimer", ("loadState", "applyPos"), "dressForDrag"),
    ("KazBarsOnslaught", ("loadState",), "previewOn"),
])
def test_loading_never_clamps_a_hud_position(cls, loads, seats):
    """The stage can read short when the archive loads; a clamp there would pull
    a spot inward and the next save would keep it. Entering preview seats it."""
    src = _stub(cls)
    for fn in loads:
        assert "clampPos" not in _fn_body(src, fn), (cls, fn)
    assert "clampPos" in _fn_body(src, seats), (cls, seats)


def test_records_left_on_the_character_at_logout_are_not_read_again():
    """The game keeps your Character and its buff records through a logout, so
    World marks them as it stops and every read of the list skips the marked."""
    stop = _fn_body(_stub("KazBarsWorld"), "stop")
    assert stop.index("markLeftovers();") < stop.index("ch = null;")
    assert "bl[k].kbOff = true;" in _fn_body(_stub("KazBarsWorld"), "markLeftovers")
    for cls, fn in (("KazBarsEffects", "onAdd"), ("KazBarsEffects", "seed"),
                    ("KazBarsConBuffs", "found")):
        assert "b.kbOff" in _fn_body(_stub(cls), fn), (cls, fn)


def test_overhead_views_move_once_a_rendered_frame_not_on_the_clock():
    """The shared clock ticks at 60 Hz, under the client's frame rate: KazBarsOverhead moves its shown views from an
    interval, and its clock task places one only when the stack changed, so nothing moves them twice."""
    oh = _stub("KazBarsOverhead")
    place = _fn_body(oh, "place")
    assert "if (fresh) v.to(x, y);" in place
    assert place.count("v.to(") == 1
    follow = _fn_body(oh, "follow")
    assert "ros.point(r.ch, S, r.pt, false)" in follow and "v.to(" in follow
    assert "placeSamples();" in follow
    assert "placeSamples" not in _fn_body(oh, "frame")
    # positions alone: what a view shows, its timers and the camera distance stay on the clock
    for work in ("sync(", "pk.pick(", ".show(", ".tick(", "GetStat", "GetCameraDistance"):
        assert work not in follow, work


def test_the_overhead_interval_never_outlives_its_views():
    """An interval is no child of the module's clip: it is cleared with nothing on screen, on cleanup, and by itself
    once the clip is gone."""
    oh = _stub("KazBarsOverhead")
    assert "setFollow(shown);" in _fn_body(oh, "frame")
    assert "setFollow(false);" in _fn_body(oh, "cleanup")
    assert re.search(r"if \(!\(clip\._x == 0\)\) \{\s*setFollow\(false\);\s*return;", _fn_body(oh, "follow"))
    assert "clearInterval(iv);" in _fn_body(oh, "setFollow")


def test_no_effect_marks_a_player_or_a_players_summon():
    """A friend's debuff on a friend once read as hostile and spread through a raid. Players and their summons (by
    the game's marks on the creature, never a name) take no mark from one; a caster is looked at before its first
    effect is judged, and a held creature until its marks have loaded."""
    src = _stub("KazBarsRelations")
    eff = _fn_body(src, "eff")
    assert eff.index("mates[n] || pets[n]) return 1;") < eff.index("rel[n]")
    assert "n >= PLAYER || pets[n] == true" in _fn_body(src, "kin")
    see = _fn_body(src, "see")
    assert re.search(r"\(t == 254 \|\| t == 255 \|\| t == 486\)\s+&& ", see)
    assert f"& {0x200000}) != 0" in see
    assert "Number(c.GetStat(205, 2)) == 16 || " in see     # a Dark Templar's Dread Shadow has this one alone
    buff = _fn_body(src, "onBuff")
    assert buff.index("see(c, ") < buff.index("eff(e.id)")
    assert "!kin(c)" in buff and "foes[" not in buff
    assert "see(n, ch);" in _fn_body(src, "acquire")
    assert "see(r.id, r.ch);" in _fn_body(src, "poll")
    for reset in ("foes = {};", "pets = {};"):
        assert reset in _fn_body(src, "stop"), reset


def test_only_a_pvp_map_makes_a_player_hostile():
    """A Necromancer drains their own pets and players' spirits hit each other: neither is a fight. A charmed player
    hits the raid and is hit by it: your damage on a player counts only on a PvP map."""
    src = _stub("KazBarsRelations")
    eff = _fn_body(src, "eff")
    assert eff.index("pets[n]) return 1;") < eff.index("if (n >= PLAYER) return foes[n] ? 2 : 1;")
    assert 'if (n >= PLAYER && !mates[n]) foes[n] = (v == 2 && PVP["p" + w.zone] == 1);' in _fn_body(src, "onDmg")
    pvp = set(re.findall(r"\bp(\d+): 1", src))
    assert pvp == {"11040", "12070", "13050", "1043", "1044", "5101", "5102", "2014", "5301", "5302", "5303",
                   "5002", "5005", "5006", "5012", "5201"}
    assert src.count("foes[n] =") == 1


def test_a_spawn_is_found_and_held_only_for_an_effect_a_friendly_grid_shows():
    """The engine announces no creature: a Dread Shadow's icon once waited for its first hit. Spawns are found by id,
    at most about a millisecond a frame, and only a summon with something to show takes a place in the roster."""
    src = _stub("KazBarsSpawns")
    run = _fn_body(src, "run")
    assert "} while (n <= e && getTimer() - t0 < 1);" in run
    assert "new com.Utils.ID32" not in run and "Character" not in run   # one reused id, no Character per id
    assert "if (ok) w.clock.go(kS);" in _fn_body(src, "seen")           # nothing searched before the check passes
    rel = _stub("KazBarsRelations")
    settled = _fn_body(rel, "settled")
    assert settled.index("see(b.n, c);") < settled.index("pets[b.n] == true && view.wears(c) && acquire(b.n) != null")
    assert "born.length = 0;" in _fn_body(rel, "stop") and "sp.stop();" in _fn_body(rel, "stop")
    assert "fr = KazBarsGridPick.union(KazBarsGridPick.sel(cfgs, \"friendly\"" in _fn_body(
        _stub("KazBarsOverhead"), "onClass")


def test_a_full_roster_lets_go_of_a_character_with_an_icon_up_last():
    rank = _fn_body(_stub("KazBarsRelations"), "rank")
    assert rank.index("return 0;") < rank.index("return 1;") < rank.index("return 3;") < rank.index("return 2;")
    assert "r.vs[i].shown && r.vs[i].n > 0" in rank
