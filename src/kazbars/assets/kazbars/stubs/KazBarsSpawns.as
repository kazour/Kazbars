// KazBarsSpawns.as - New creatures, found as they spawn. The engine tells Flash of none, and KazBarsRelations meets one
// only at its first hit or effect, seconds after it is out. Spawns of a zone take rising ids, so the ids just above
// the highest one known are asked for a name: NEAR of them every NEAR_MS, WIDE of them every WIDE_MS (a gap other
// spawns out of view left). seen(id) takes every id the owner meets, which starts the search and carries it over a
// wider gap; each creature found raises the highest and goes to the owner once, onSpawn(id).
//
// An id is asked through DynelBase on one reused ID32 (measured in game: 0.007 ms, 0.054 for a fresh Character). That
// way of asking is checked against Character on the first ids met, and until it passes nothing is searched. A run
// stops at about a millisecond and goes on next frame, so the search never costs a frame more than that; in all it is
// some 560 ids a second, 4 ms of each second, however many characters are around.
class KazBarsSpawns {
    public static var NEAR:Number = 64;
    public static var NEAR_MS:Number = 250;
    public static var WIDE:Number = 1500;
    public static var WIDE_MS:Number = 5000;
    private static var TRIES:Number = 10;
    private var w:KazBarsWorld;
    private var to:Object;        // the owner: onSpawn(id)
    private var kS:Object;
    private var DB:Function;      // DynelBase, undefined where this client has none
    private var rid:Object;       // the reused ID32
    private var ok:Boolean;       // DynelBase on rid answered like Character
    private var tries:Number;
    private var live:Boolean;
    private var top:Number;       // the highest id known
    private var nx:Number;        // the ids being asked: nx..hi
    private var hi:Number;
    private var nearDue:Number;
    private var wideDue:Number;

    public function KazBarsSpawns(world:KazBarsWorld, owner:Object) {
        w = world;
        to = owner;
        DB = _global["com"]["GameInterface"]["Game"]["DynelBase"];
        rid = new com.Utils.ID32(50000, 0);
        ok = false;
        kS = w.clock.add(run, this, 1, false, 0);
        live = false;
        stop();
    }

    // Ids do not outlive a zone: start again on a new one.
    public function start():Void {
        stop();
        live = true;
    }

    public function stop():Void {
        live = false;
        w.clock.off(kS);
        tries = 0;
        top = 0;
        nx = 1;
        hi = 0;
        nearDue = 0;
        wideDue = 0;
    }

    // An NPC id met elsewhere.
    public function seen(n:Number):Void {
        if (!live || !(n > 0 && n < KazBarsRelations.PLAYER)) return;
        if (!ok && tries < TRIES) check(n);
        if (n > top) top = n;
        if (ok) w.clock.go(kS);
    }

    // DynelBase on the reused id must give the name Character gives, and none for a free id. An id without a name
    // proves nothing, so the next one met is tried.
    private function check(n:Number):Void {
        tries++;
        try {
            var c:Object = new com.GameInterface.Game.Character(new com.Utils.ID32(50000, n));
            var a:String = c.GetName();
            ok = Boolean(a && ask(n) == a && !ask(KazBarsRelations.PLAYER - 1));
        } catch (e) {}
    }

    private function ask(n:Number):String {
        var D:Function = DB;
        rid.m_Instance = n;
        return (new D(rid)).GetName();
    }

    // Every frame. The time is read every 16 ids.
    public function run():Void {
        var now:Number = w.clock.now;
        if (nx > hi) {
            if (now < nearDue) return;
            nearDue = now + NEAR_MS;
            nx = top + 1;
            hi = top + NEAR;
            if (now >= wideDue) {
                wideDue = now + WIDE_MS;
                hi = top + WIDE;
            }
        }
        var D:Function = DB;
        var r:Object = rid;
        var n:Number = nx;
        var e:Number = hi;
        var lim:Number;
        var t0:Number = getTimer();
        nx = hi + 1;   // a fault ends this search, the next starts afresh
        do {
            lim = Math.min(n + 16, e + 1);
            while (n < lim) {
                r.m_Instance = n;
                if ((new D(r)).GetName()) {
                    if (n > top) top = n;
                    to.onSpawn(n);
                }
                n++;
            }
        } while (n <= e && getTimer() - t0 < 1);
        nx = n;
    }
}
