// KazBarsRelations.as - The characters an overhead grid can float over, and whether each is friendly or hostile.
// KazBarsOverhead owns one and reads recs. Characters, your target, a held character's own target (follow), the team
// and the damage feed all come from KazBarsWorld.
//
// A character is known once something names it: you, your target, your group, a character your damage or heals land
// on, the caster of an effect on any held character, or the target of a character already held. The engine lists no
// one around you, so for a view with wears(Character) (the overhead grids) KazBarsSpawns finds what spawns, and a
// player's summon wearing an effect the view shows is held from then on instead of from its first hit; the other
// spawns take no place. At most MAX are held; a full roster evicts the dead first, then the unknown, then those with
// nothing on screen, and among equals the farthest from you (out of view counts as farthest), never you, your target
// or a group member. One nothing named for 30 s is dropped unless alive, near (100 m) and of a known relation: a
// corpse never keeps its place.
// The evidence: you, a group member and a player's summon (a pet, idol, banner or spirit, known by the game's own
// marks on it, see()) are friendly. A player (an id at or above PLAYER, Funcom's ID32.IsPlayer) is friendly too, except
// on a PvP map (PVP): there your damage makes them hostile and your heal friendly again. Anywhere else your damage on a
// player proves nothing: a raid's charms turn you on your raid and your raid on you. So an enemy in a duel off those
// maps reads friendly. Damage says nothing of a summon: a Necromancer
// drains their own pets, players' spirits hit each other, and the game leaves the owner blank, so an enemy player's
// summon reads friendly too. No effect marks a player or a summon: a friend's debuff on a friend reads as hostile, and
// one wrong mark spread through the raid's buffs. Any other NPC is unknown until evidence: your damage makes it
// hostile, your heal friendly, and an effect on a held character whose relation is known puts its caster on the other
// side when hostile, the same side when beneficial; with the caster's relation known and the subject's not, the subject
// is marked the same way; a self-cast effect says nothing. An NPC's hostile is never overturned. A summon without the
// marks is such an NPC; found out later, what was held against it no longer counts.
// All of it resets on a fresh SlotAlive (a new zone or character, not a resurrection). With no overhead grid built
// for your class it stays idle: no records, no evidence, no team or damage feed, no clock (need()). A record: id, ch,
// seen, vis (a name: in view), dead, d (m from you), cd (camera m, the view's), pt (its point, the view's, reused),
// plus the view's own fields. Each instance holds and taps under its own owner key (the overhead grids' and the
// Console's World tab's never release each other's).
// point(): GetScreenPosition() is a projected point that some contexts give as a fraction of the stage: a point
// outside -1.5..2.5 settles it as pixels at once, ten inside settle fractions, until then an inside one reads as one.
class KazBarsRelations {
    public static var PLAYER:Number = 16777216;   // 1 << 24: the first player instance id (ID32.IsPlayer)
    public static var MAX:Number = 32;
    public static var FRESH:Number = 10000;       // ms a spawn is looked at for an effect the view shows
    // The PvP maps, by playfield id: the game's own PvP tables (RDB 1000509 and 1000512), and 1044, the other half of
    // the Pit Master's Arena. No raid is among them.
    private static var PVP:Object = {
        p11040: 1, p12070: 1, p13050: 1,                    // Border Kingdoms: Cimmerian End, Aquilonian End, Border to Kush
        p1043: 1, p1044: 1,                                 // Field of the Dead: the Pit Master's Arena
        p5101: 1, p5102: 1,                                 // Khemi's Sparring Arena; Kheshatta's, Coils of the Serpent
        p2014: 1, p5301: 1, p5302: 1, p5303: 1,             // the Lion's Maw, Feast Hall, Council Forum, Ritual Chambers
        // The matches: Totem Torrent, Hallowed Vaults, The Call of Jhebbal Sag, Lost Temple, Blood Ravine.
        p5002: 1, p5005: 1, p5006: 1, p5012: 1, p5201: 1
    };
    public var recs:Array;
    public var byId:Object;
    public var tgt:Number;        // your target's instance id, 0 none
    public var tch:Object;        // its Character, for the preview samples
    public var norm:Number;       // screen points: -1 undecided, 0 pixels, 1 fractions
    private var normN:Number;     // fraction-looking points seen while undecided
    private var view:Object;      // KazBarsOverhead: wake(), release(rec)
    private var w:KazBarsWorld;
    private var rel:Object;       // id -> 1 friendly, 2 hostile: the evidence on an NPC
    private var foes:Object;      // player id -> true: an enemy on this PvP map
    private var pets:Object;      // id -> true: a player's summon
    private var mates:Object;     // id -> true while in your group
    private var tp:Object;        // id -> the Effects tapped for evidence (every record, and you)
    private var sp:KazBarsSpawns; // null for a view that shows no effects
    private var born:Array;       // the spawns looked at: {n id, t when found}
    private var live:Boolean;
    private var kP:Object;
    private var key:String;       // this instance's World hold and Effects tap owner

    public function KazBarsRelations(v:Object, world:KazBarsWorld, owner:String) {
        view = v;
        w = world;
        key = owner;
        recs = [];
        byId = {};
        rel = {};
        foes = {};
        pets = {};
        mates = {};
        tp = {};
        born = [];
        sp = (view.wears != null) ? new KazBarsSpawns(w, this) : null;
        tgt = 0;
        live = false;
        kP = w.clock.add(poll, this, 250, true, 125);
        w.onPlayer(start, this);
        w.onTarget(onTarget, this);
    }

    // A fresh SlotAlive (World: a new zone or character): evidence and records start over, you are the first record
    // and the target you already have the second. A resurrection keeps them.
    public function start(ch:Object, id:Number, fresh:Boolean):Void {
        if (live && !fresh) return;
        stop();
        if (!(view.cfgs.length > 0)) return;
        live = true;
        norm = -1;
        normN = 0;
        if (sp != null) sp.start();
        acquire(id);
        w.tm.onDamage(onDmg, this);
        w.tm.onTeam(readTeam, this);
        readTeam(w.tm.team);
        if (w.tn > 0) onTarget(w.tgt);
    }

    // Overhead, on a class change: whether any overhead grid is built.
    public function need(b:Boolean):Void {
        if (!b) stop();
        else if (!live && w.ch != null) start(w.ch, w.myId, true);
    }

    public function stop():Void {
        live = false;
        if (sp != null) sp.stop();
        born.length = 0;
        w.tm.off(this);
        var i:Number = recs.length;
        while (i--) drop(recs[i]);   // each drop lets its tap go
        byId = {};
        rel = {};
        foes = {};
        pets = {};
        mates = {};
        tgt = 0;
        tch = null;
        w.clock.off(kP);
    }

    // A character's projected point in stage pixels (s: KazBarsPanel.stage(), a fraction's frame) into o (x, y, and
    // with cd its camera distance d, else d kept), o back, or null when unreadable. o is the caller's, reused: a
    // frame of plates allocates nothing.
    public function point(ch:Object, s:Object, o:Object, cd:Boolean):Object {
        var p:Object = null;
        try { p = ch.GetScreenPosition(); } catch (e) {}
        if (p == null) return null;
        var x:Number = Number(p.x);
        var y:Number = Number(p.y);
        if (!(x == x) || !(y == y)) return null;
        var inside:Boolean = x >= -1.5 && x <= 2.5 && y >= -1.5 && y <= 2.5;
        if (norm < 0) {
            if (!inside) norm = 0;
            else if (++normN >= 10) norm = 1;
        }
        if (inside && norm != 0) {
            x = s.x + x * s.w;
            y = s.y + y * s.h;
        }
        o.x = x;
        o.y = y;
        if (cd) {
            try { o.d = ch.GetCameraDistance(); } catch (e2) {}
        }
        return o;
    }

    // How far over the point a stack's bottom edge sits: the anchor is d.PF.up x H / 1440 / cd px above the point
    // (a world distance, so it projects as 1 / cd; cd floored at 2 m; -13 by default, the head's centre a touch
    // below the point at 1440p), and the stack starts off px of nameplate room above that.
    public function lift(off:Number, cd:Number, H:Number):Number {
        return off + w.d.PF.up * H / 1440 / ((cd > 2) ? cd : 2);
    }

    // How far right of the head's centre the point sits: d.PF.side x H / 1440 / cd px (389 by default, measured
    // at 1440p over 10-20 m, whichever way the character faces); a stack is centred that far left of it.
    public function side(cd:Number, H:Number):Number {
        return w.d.PF.side * H / 1440 / ((cd > 2) ? cd : 2);
    }

    // 1 friendly, 2 hostile, 0 unknown. You, your group and players' summons beat evidence.
    public function eff(n:Number):Number {
        if (n == w.myId || mates[n] || pets[n]) return 1;
        if (n >= PLAYER) return foes[n] ? 2 : 1;
        return (rel[n] > 0) ? rel[n] : 0;
    }

    // A player or a player's summon.
    private function kin(n:Number):Boolean {
        return n >= PLAYER || pets[n] == true;
    }

    // Reads whether NPC n is a player's summon: its nameplate set (stat 205) is 16, or its monster type (stat 455: 254
    // or 255 a class's, 486 a social pet) and bit 21 of its NPC flags (stat 179) are on together; a few critters and
    // arena objects have the bit alone. A Dark Templar's Dread Shadow has the 16 and neither of the others.
    private function see(n:Number, c:Object):Void {
        if (!(n > 0) || kin(n) || c == null) return;
        try {
            var t:Number = Number(c.GetStat(455, 2));
            if (Number(c.GetStat(205, 2)) == 16 || ((t == 254 || t == 255 || t == 486)
                    && (Number(c.GetStat(179, 2)) & 2097152) != 0)) pets[n] = true;
        } catch (e) {}
    }

    // =========================================================================
    // Sources and evidence
    // =========================================================================

    public function onTarget(c:Object):Void {
        if (!live) return;
        tgt = 0;
        tch = null;
        var n:Number = w.tn;
        if (!(n > 0) || n == w.myId) return;
        tgt = n;
        tch = c;
        acquire(n);
    }

    public function readTeam(team:Array):Void {
        if (!live) return;
        mates = {};
        var i:Number;
        var n:Number;
        for (i = 0; i < team.length; i++) {
            n = Number(team[i].m_CharacterId.m_Instance);
            if (n > 0 && n != w.myId) {
                mates[n] = true;
                delete foes[n];
                acquire(n);
            }
        }
    }

    private function tap(n:Number):Void {
        if (tp[n] != null) return;
        var e:KazBarsEffects = w.effects(n);
        if (e == null) return;
        e.tap(key, onBuff, this);
        tp[n] = e;
    }

    // An effect applied to a held character: the side its NPC caster is on, from the subject's relation, or the side
    // the subject is on, from the caster's. Hostile crosses sides, beneficial keeps them. A player or summon caster
    // takes no mark from it, and a self-cast one says nothing; either still names the caster.
    public function onBuff(e:KazBarsEffects, b:Object):Void {
        if (!live) return;
        var c:Number = Number(b.m_CasterId);
        if (c > 0 && byId[c] == null) see(c, w.get(c, null));   // before its first effect is judged
        var h:Boolean = (b.m_Hostile == true);
        var s:Number = (c == e.id) ? 0 : eff(e.id);
        var k:Number = (c == e.id) ? 0 : eff(c);
        mark(c, (s > 0 && !kin(c)) ? (h ? 3 - s : s) : 0);
        if (s == 0 && k > 0) mark(e.id, h ? 3 - k : k);
    }

    // A number over anyone but you is your damage (2-8 a hit, 9 a dodge of your attack) or your heal (0-1).
    public function onDmg(n:Number, txt:Object, pts:Number, cl:Boolean, ft:Number):Void {
        if (cl || !live) return;
        var v:Number = (ft >= 2 && ft <= 9) ? 2 : ((ft == 0 || ft == 1) ? 1 : 0);
        if (v == 0) return;
        if (n >= PLAYER && !mates[n]) foes[n] = (v == 2 && PVP["p" + w.zone] == 1);
        mark(n, v);
    }

    // v 1 friendly, 2 hostile, 0 named only (acquired, no evidence).
    private function mark(n:Number, v:Number):Void {
        if (!(n > 0) || n == w.myId || mates[n]) return;
        if (v > 0 && rel[n] != 2) rel[n] = v;
        acquire(n);
    }

    // A creature that just spawned (KazBarsSpawns).
    public function onSpawn(n:Number):Void {
        var b:Object = {n: n, t: getTimer()};
        if (!settled(b, b.t)) born.push(b);
    }

    // Whether spawn b needs no more looking at: held (by now, or from here on as a summon with something to show), or
    // out for FRESH ms.
    private function settled(b:Object, now:Number):Boolean {
        if (byId[b.n] != null || now - b.t > FRESH) return true;
        var c:Object = w.get(b.n, null);
        see(b.n, c);
        return pets[b.n] == true && view.wears(c) && acquire(b.n) != null;
    }

    // =========================================================================
    // Records
    // =========================================================================

    private function acquire(n:Number):Object {
        if (sp != null && view.fr != null) sp.seen(n);
        var now:Number = getTimer();
        var r:Object = byId[n];
        if (r != null) {
            r.seen = now;
            return r;
        }
        if (recs.length >= MAX && !evict()) return null;
        var ch:Object = w.hold(n, key);
        if (ch == null) return null;
        r = {id: n, ch: ch, seen: now, vis: true, dead: false, d: 0, cd: 0, pt: {x: 0, y: 0, d: 0}, vs: [], rk: 0, n: 0, mx: 0};
        byId[n] = r;
        recs.push(r);
        see(n, ch);
        tap(n);
        w.follow(n, onHeld, this);   // after the record exists: it hands onHeld the current target at once
        view.wake();
        w.clock.go(kP);
        return r;
    }

    // A held character's target is known too.
    public function onHeld(h:Number, t:Object):Void {
        if (!live || t == null || byId[h] == null) return;
        var n:Number = Number(t.m_Instance);
        if (n > 0 && n != w.myId) acquire(n);
    }

    // Dead first, then unknown, then with nothing on screen, then the farthest; never you, your target or a group
    // member.
    private function evict():Boolean {
        var b:Object = null;
        var r:Object;
        var i:Number = recs.length;
        while (i--) {
            r = recs[i];
            if (r.id != tgt && r.id != w.myId && !mates[r.id]) {
                if (b == null || rank(r) < rank(b) || (rank(r) == rank(b) && dist(r) > dist(b))) b = r;
            }
        }
        if (b == null) return false;
        drop(b);
        return true;
    }

    // Who goes first from a full roster: 0 dead, 1 unknown, 2 known, 3 known with something on screen.
    private function rank(r:Object):Number {
        if (r.dead) return 0;
        if (eff(r.id) == 0) return 1;
        var i:Number = r.vs.length;
        while (i--) {
            if (r.vs[i] != null && r.vs[i].shown && r.vs[i].n > 0) return 3;
        }
        return 2;
    }

    // Metres from you; out of view counts as the farthest.
    private function dist(r:Object):Number {
        return r.vis ? r.d : 1e9;
    }

    private function drop(r:Object):Void {
        if (tp[r.id] != null) {
            tp[r.id].unwatch(key);
            delete tp[r.id];
        }
        w.unfollow(r.id, this);
        view.release(r);
        w.release(r.id, key);

        r.ch = null;
        delete byId[r.id];
        var i:Number = recs.length;
        while (i--) {
            if (recs[i] == r) recs.splice(i, 1);
        }
    }

    // Four times a second while any is held: the spawns looked at; then of each record in view (a name), dead (stat 27
    // at 0), metres from you, and the 30 s TTL.
    public function poll():Void {
        var now:Number = getTimer();
        var mp:Object = null;
        try { mp = w.ch.GetPosition(); } catch (e) {}
        var i:Number = born.length;
        while (i--) {
            if (settled(born[i], now)) born.splice(i, 1);
        }
        i = recs.length;
        var r:Object;
        var p:Object;
        var x:Number;
        var y:Number;
        var z:Number;
        while (i--) {
            r = recs[i];
            r.ch = w.get(r.id, null);     // World's, renewed when it read blank
            try {
                r.vis = Boolean(r.ch.GetName());
                if (r.vis) {
                    see(r.id, r.ch);
                    r.dead = !(r.ch.GetStat(27, 2) > 0);
                    p = r.ch.GetPosition();
                    x = p.x - mp.x;
                    y = p.y - mp.y;
                    z = p.z - mp.z;
                    r.d = Math.sqrt(x * x + y * y + z * z);
                    if (!r.dead && r.d <= 100 && eff(r.id) != 0) r.seen = now;
                }
            } catch (e2) { r.vis = false; }
            if (now - r.seen > 30000 && r.id != tgt && r.id != w.myId && !mates[r.id]) drop(r);
        }
        if (recs.length == 0) w.clock.off(kP);
    }
}
