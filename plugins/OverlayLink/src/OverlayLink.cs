using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using UnityEngine;

namespace OverlayLink
{
    [KSPAddon(KSPAddon.Startup.Instantly, true)]
    public class OknoFont : MonoBehaviour
    {
        static readonly List<Font> keep = new List<Font>();

        void Awake()
        {
            DontDestroyOnLoad(gameObject);
            foreach (var n in new[] { "Bahnschrift" })
            {
                var f = Font.CreateDynamicFontFromOSFont(n, 16);
                if (f == null) continue;
                f.name = n;
                f.hideFlags = HideFlags.DontUnloadUnusedAsset;
                DontDestroyOnLoad(f);
                keep.Add(f);
            }
        }
    }

    [KSPAddon(KSPAddon.Startup.Flight, false)]
    public class Link : MonoBehaviour
    {
        class Side
        {
            public string Who;
            public string[] Names;
            public Part Core;
            public int Id, Hash;
            public List<KeyValuePair<Part, Chunk>> Chunks = new List<KeyValuePair<Part, Chunk>>();
            public bool Busy;
        }

        const float Step = 0.05f;
        static int nextId = Environment.TickCount & 0xffffff;
        readonly Side booster = new Side { Who = "booster", Names = new[] { "BOOSTER.CORE" } };
        readonly Side ship = new Side { Who = "ship", Names = new[] { "SHIP.CORE", "SHIP.BODY", "SHIP.DEPOT", "BL2.LOX", "BL3.LOX" } };
        readonly Dictionary<uint, List<Chunk>> cache = new Dictionary<uint, List<Chunk>>();
        readonly object fileLock = new object();
        string dir;
        float nextAtt, nextScan;
        int writing;

        void Start()
        {
            dir = Path.Combine(KSPUtil.ApplicationRootPath, "Ships/Script");
            nextScan = Time.realtimeSinceStartup + 2f;
        }

        void LateUpdate()
        {
            if (!FlightGlobals.ready) return;
            float now = Time.realtimeSinceStartup;
            try
            {
                if (now >= nextScan) { nextScan = now + 0.5f; Scan(booster); Scan(ship); }
                if (now >= nextAtt) { nextAtt = now + Step; Send(); }
            }
            catch (Exception e)
            {
                Debug.LogException(e);
                nextScan = nextAtt = now + 5f;
            }
        }

        static bool Has(Part p, string[] names)
        {
            string n = p.partInfo != null ? p.partInfo.name : p.name;
            foreach (var s in names) if (n.IndexOf(s, StringComparison.OrdinalIgnoreCase) >= 0) return true;
            return false;
        }

        static bool Ground(Part p)
        {
            string u = p.partInfo != null ? p.partInfo.partUrl ?? "" : "";
            return u.StartsWith("StarshipLaunchExpansion") || u.StartsWith("StarshipGroundExtensions") || p.FindModuleImplementing<LaunchClamp>() != null;
        }

        static bool Cargo(Part p)
        {
            return p.ShieldedFromAirstream && p.FindModuleImplementing<ModuleEngines>() == null;
        }

        static bool Moves(Part p)
        {
            if (p.FindModuleImplementing<ModuleEngines>() != null) return false;
            foreach (PartModule m in p.Modules)
            {
                string n = m.moduleName ?? "";
                if (m is ModuleControlSurface || m is ModuleDeployablePart || n.Contains("ControlSurface") || n.Contains("Animate")) return true;
            }
            return false;
        }

        void Scan(Side s)
        {
            if (s.Core == null || s.Core.vessel == null || s.Core.State == PartStates.DEAD)
            {
                s.Core = null;
                foreach (var v in FlightGlobals.VesselsLoaded)
                    foreach (var p in v.parts)
                        if (s.Core == null && Has(p, s.Names)) s.Core = p;
                if (s.Core == null) { s.Hash = 0; return; }
            }
            if (s.Busy) return;
            var list = new List<Part>();
            var seen = new HashSet<Part> { s.Core };
            var stack = new Stack<Part>();
            stack.Push(s.Core);
            int hash = 17;
            while (stack.Count > 0)
            {
                var p = stack.Pop();
                if (!Cargo(p)) { list.Add(p); }
                if (p.parent != null && !Ground(p.parent) && seen.Add(p.parent)) stack.Push(p.parent);
                foreach (var c in p.children) if (!Ground(c) && seen.Add(c)) stack.Push(c);
            }
            foreach (var p in list) hash ^= unchecked((int)(p.flightID * 2654435761u));
            if (hash == s.Hash) return;

            int budget = 6;
            foreach (var p in list)
            {
                if (cache.ContainsKey(p.flightID)) continue;
                if (budget-- == 0) { nextScan = 0; return; }
                var own = p;
                var root = p.transform;
                var raws = Capture.Read(root, Moves(p), t => FindPart(t) == own);
                var ready = new List<Chunk>();
                cache[p.flightID] = ready;
                foreach (var raw in raws)
                    Task.Run(() => { try { var c = Capture.Simplify(raw); if (c != null) lock (ready) ready.Add(c); } finally { Interlocked.Decrement(ref pending); } });
                Interlocked.Add(ref pending, raws.Count);
            }
            if (Thread.VolatileRead(ref pending) != 0) { nextScan = 0; return; }

            s.Hash = hash;
            File.WriteAllText(Path.Combine(KSPUtil.ApplicationRootPath, "GameData/OverlayLink/meshes.txt"), Capture.Report.ToString());
            s.Chunks.Clear();
            var items = new List<KeyValuePair<Matrix4x4, Chunk>>();
            var inv = s.Core.transform.worldToLocalMatrix;
            foreach (var p in list)
            {
                var to = inv * p.transform.localToWorldMatrix;
                lock (cache[p.flightID])
                    foreach (var c in cache[p.flightID]) { items.Add(new KeyValuePair<Matrix4x4, Chunk>(to, c)); s.Chunks.Add(new KeyValuePair<Part, Chunk>(p, c)); }
            }
            int id = ++nextId;
            s.Busy = true;
            string path = Path.Combine(dir, "telemetry_model_" + s.Who + ".json");
            Task.Run(() =>
            {
                try { string json = Capture.Model(id, s.Who, items); lock (fileLock) File.WriteAllText(path, json); s.Id = id; }
                catch (Exception e) { Debug.LogException(e); }
                finally { s.Busy = false; }
            });
        }

        int pending;

        static Part FindPart(Transform t)
        {
            while (t != null) { var p = t.GetComponent<Part>(); if (p != null) return p; t = t.parent; }
            return null;
        }

        void Send()
        {
            if (writing != 0) return;
            var sb = new StringBuilder("{\"t\":").Append(Capture.F(Planetarium.GetUniversalTime(), "0.00"));
            Add(sb, "b", booster);
            Add(sb, "s", ship);
            sb.Append('}');
            string json = sb.ToString(), path = Path.Combine(dir, "telemetry_att.json");
            writing = 1;
            Task.Run(() => { try { File.WriteAllText(path, json); } catch (IOException) { } finally { writing = 0; } });
        }

        static void Add(StringBuilder sb, string key, Side s)
        {
            if (s.Core == null || s.Core.vessel == null) return;
            var v = s.Core.vessel;
            var body = v.mainBody;
            Vector3 up = ((Vector3)(v.CoMD - body.position)).normalized;
            Vector3 north = Vector3.ProjectOnPlane(body.transform.up, up).normalized;
            Vector3 east = Vector3.Cross(up, north);
            var t = s.Core.transform;
            sb.Append(",\"").Append(key).Append("\":{\"id\":").Append(s.Id).Append(",\"lat\":").Append(Capture.F(v.latitude, "0.####"))
              .Append(",\"lon\":").Append(Capture.F(v.longitude, "0.####")).Append(",\"alt\":").Append(Capture.F(v.altitude, "0")).Append(",\"m\":[");
            var ax = new[] { t.right, t.up, t.forward };
            var w = new[] { east, north, up };
            for (int r = 0; r < 3; r++) for (int c = 0; c < 3; c++) { if (r + c > 0) sb.Append(','); sb.Append(Capture.F(Vector3.Dot(w[r], ax[c]), "0.#####")); }
            sb.Append("],\"mv\":[");
            bool first = true;
            for (int i = 0; i < s.Chunks.Count; i++)
            {
                var c = s.Chunks[i].Value;
                var p = s.Chunks[i].Key;
                if (c.Mover == null || p == null) continue;
                var d = Capture.Rigid(p.transform, c.Mover) * c.Rest.inverse;
                if (Quaternion.Angle(Quaternion.identity, d.rotation) < 1f && ((Vector3)d.GetColumn(3)).magnitude < 0.05f) continue;
                var to = Capture.Rigid(t, p.transform);
                if (!first) sb.Append(',');
                first = false;
                sb.Append('[').Append(i);
                Capture.Row(sb, to * d * to.inverse);
                sb.Append(']');
            }
            sb.Append("]}");
        }
    }
}
