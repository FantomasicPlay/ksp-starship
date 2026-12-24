using System;
using System.Collections.Generic;
using System.Globalization;
using System.Text;
using UnityEngine;

namespace OverlayLink
{
    public class Paint
    {
        public Color32[] Px;
        public Vector2[] Uv;
        public Vector2 K = Vector2.one, O;
        public Color Tint = Color.white;
        public bool Tile;

        public Vector3 At(Vector2 uv)
        {
            if (Tile) return new Vector3(38f, 38f, 38f);
            Color c = Tint;
            if (Px != null && Uv != null)
            {
                int n = Capture.Tex, x = Math.Min(n - 1, (int)(Frac(uv.x * K.x + O.x) * n)), y = Math.Min(n - 1, (int)(Frac(uv.y * K.y + O.y) * n));
                var q = Px[y * n + x];
                return new Vector3(c.r * q.r, c.g * q.g, c.b * q.b);
            }
            return new Vector3(c.r, c.g, c.b) * 255f;
        }

        static float Frac(float v) { return v - (float)Math.Floor(v); }
    }

    public class Raw
    {
        public Transform Mover;
        public Matrix4x4 Rest;
        public List<Vector3[]> Verts = new List<Vector3[]>();
        public List<Paint> Paints = new List<Paint>();
        public List<int[]> Tris = new List<int[]>();
        public List<Matrix4x4> To = new List<Matrix4x4>();
    }

    public class Chunk
    {
        public Transform Mover;
        public Matrix4x4 Rest;
        public Vector3[] V;
        public Color32[] C;
        public int[] T;
    }

    public static class Capture
    {
        public const float Cell = 0.12f;

        public const int Tex = 64;
        const int Fine = 512;
        const float Edge = 0.4f;
        static readonly Dictionary<int, Color32[]> looks = new Dictionary<int, Color32[]>();

        static Color32[] Look(Texture t)
        {
            if (t == null) return null;
            if (looks.TryGetValue(t.GetInstanceID(), out var px)) return px;
            var rt = RenderTexture.GetTemporary(Fine, Fine, 0, RenderTextureFormat.ARGB32);
            var old = RenderTexture.active;
            Graphics.Blit(t, rt);
            RenderTexture.active = rt;
            var r = new Texture2D(Fine, Fine, TextureFormat.RGBA32, false);
            r.ReadPixels(new Rect(0, 0, Fine, Fine), 0, 0);
            var all = r.GetPixels32();
            int q = Fine / Tex;
            px = new Color32[Tex * Tex];
            for (int y = 0; y < Tex; y++)
                for (int x = 0; x < Tex; x++)
                {
                    int a = 0, b = 0, c = 0;
                    for (int j = 0; j < q; j++) for (int i = 0; i < q; i++) { var e = all[(y * q + j) * Fine + x * q + i]; a += e.r; b += e.g; c += e.b; }
                    px[y * Tex + x] = new Color32((byte)(a / (q * q)), (byte)(b / (q * q)), (byte)(c / (q * q)), 255);
                }
            RenderTexture.active = old;
            RenderTexture.ReleaseTemporary(rt);
            UnityEngine.Object.DestroyImmediate(r);
            looks[t.GetInstanceID()] = px;
            return px;
        }

        public static readonly StringBuilder Report = new StringBuilder();

        static bool IsTile(Transform t, Transform root)
        {
            for (; t != null && t != root; t = t.parent) if (t.name.IndexOf("tile", StringComparison.OrdinalIgnoreCase) >= 0) return true;
            return false;
        }

        static Vector3[] Lift(Mesh mesh)
        {
            var v = mesh.vertices;
            var n = mesh.normals;
            if (n.Length == v.Length) for (int i = 0; i < v.Length; i++) v[i] += n[i] * 0.15f;
            return v;
        }

        static void Note(Transform root, Renderer r, Paint b)
        {
            Vector3 c = Vector3.zero;
            int k = b.Uv != null ? Math.Max(1, b.Uv.Length / 200) : 1, n = 0;
            if (b.Uv != null) for (int i = 0; i < b.Uv.Length; i += k) { c += b.At(b.Uv[i]); n++; } else { c = b.At(Vector2.zero); n = 1; }
            c /= n;
            var m = r.sharedMaterial;
            if (!b.Tile && c.x + c.y + c.z < 30f) { b.Px = null; b.Tint = new Color(0.8f, 0.8f, 0.8f); }
            Report.Append(root.name).Append('\t').Append(r.name).Append('\t').Append(m != null && m.shader != null ? m.shader.name + " " + m.renderQueue : "-").Append('\t')
                .Append(b.Tile ? "tile" : "").Append('\t').Append(b.Tint).Append('\t').Append((int)c.x).Append(' ').Append((int)c.y).Append(' ').Append((int)c.z).Append('\n');
        }

        static Paint Brush(Mesh mesh, Material m)
        {
            var b = new Paint();
            if (m == null) return b;
            if (m.HasProperty("_Color")) b.Tint = m.color;
            if (!m.HasProperty("_MainTex")) return b;
            b.Px = Look(m.mainTexture);
            b.K = m.mainTextureScale;
            b.O = m.mainTextureOffset;
            var uv = mesh.uv;
            if (uv.Length == mesh.vertexCount) b.Uv = uv;
            return b;
        }

        static bool Solid(Renderer r)
        {
            if (!r.enabled || !r.gameObject.activeInHierarchy || r.gameObject.layer != 0) return false;
            var m = r.sharedMaterial;
            if (m == null || m.shader == null) return true;
            if (m.renderQueue >= 3000) return false;
            string n = m.shader.name;
            return n.IndexOf("Waterfall", StringComparison.OrdinalIgnoreCase) < 0
                && n.IndexOf("Particle", StringComparison.OrdinalIgnoreCase) < 0
                && n.IndexOf("Additive", StringComparison.OrdinalIgnoreCase) < 0;
        }

        public static List<Raw> Read(Transform root, bool moving, Func<Transform, bool> own)
        {
            var res = new List<Raw>();
            var inv = root.worldToLocalMatrix;
            Raw common = null;
            foreach (var r in root.GetComponentsInChildren<Renderer>(false))
            {
                if (!Solid(r) || !own(r.transform)) continue;
                Mesh mesh = null, baked = null;
                if (r is MeshRenderer) { var f = r.GetComponent<MeshFilter>(); if (f != null) mesh = f.sharedMesh; }
                else if (r is SkinnedMeshRenderer s && s.sharedMesh != null) { baked = new Mesh(); s.BakeMesh(baked); mesh = baked; }
                if (mesh == null || !mesh.isReadable) continue;
                var to = inv * (baked != null ? Matrix4x4.TRS(r.transform.position, r.transform.rotation, Vector3.one) : r.transform.localToWorldMatrix);
                Raw raw;
                if (moving) { raw = new Raw { Mover = r.transform, Rest = Rigid(root, r.transform) }; res.Add(raw); }
                else { if (common == null) { common = new Raw(); res.Add(common); } raw = common; }
                var paint = Brush(mesh, r.sharedMaterial);
                paint.Tile = IsTile(r.transform, root);
                Note(root, r, paint);
                raw.Verts.Add(paint.Tile ? Lift(mesh) : mesh.vertices);
                raw.Paints.Add(paint);
                raw.Tris.Add(mesh.triangles);
                raw.To.Add(to);
                if (baked != null) UnityEngine.Object.Destroy(baked);
            }
            return res;
        }

        public static Matrix4x4 Rigid(Transform root, Transform t)
        {
            var q = Quaternion.Inverse(root.rotation);
            return Matrix4x4.TRS(q * (t.position - root.position), q * t.rotation, Vector3.one);
        }

        public static Chunk Simplify(Raw raw)
        {
            var map = new Dictionary<long, int>();
            var sum = new List<Vector3>();
            var cnt = new List<int>();
            var ink = new List<Vector3>();
            var tile = new List<bool>();
            var tris = new List<int>();
            var seen = new HashSet<long>();
            for (int k = 0; k < raw.Verts.Count; k++)
            {
                var to = raw.To[k];
                var paint = raw.Paints[k];
                var src = raw.Verts[k];
                var ps = new Vector3[src.Length];
                for (int i = 0; i < src.Length; i++) ps[i] = to.MultiplyPoint3x4(src[i]);
                Func<Vector3, Vector2, int> put = (p, uv) =>
                {
                    long x = (long)Math.Round(p.x / Cell) + 100000, y = (long)Math.Round(p.y / Cell) + 100000, z = (long)Math.Round(p.z / Cell) + 100000;
                    long key = (paint.Tile ? 1L << 61 : 0L) | (x << 40) | (y << 20) | z;
                    if (!map.TryGetValue(key, out int n)) { n = sum.Count; map[key] = n; sum.Add(Vector3.zero); ink.Add(Vector3.zero); cnt.Add(0); tile.Add(paint.Tile); }
                    sum[n] += p; ink[n] += paint.At(uv); cnt[n]++;
                    return n;
                };
                Action<Vector3, Vector3, Vector3, Vector2, Vector2, Vector2, int> cut = null;
                cut = (a, b, c, ua, ub, uc, depth) =>
                {
                    float ab = (a - b).sqrMagnitude, bc = (b - c).sqrMagnitude, ca = (c - a).sqrMagnitude;
                    float top = Math.Max(ab, Math.Max(bc, ca));
                    if (top > Edge * Edge && depth < 14)
                    {
                        if (top == ab) { var m = (a + b) / 2; var um = (ua + ub) / 2; cut(a, m, c, ua, um, uc, depth + 1); cut(m, b, c, um, ub, uc, depth + 1); }
                        else if (top == bc) { var m = (b + c) / 2; var um = (ub + uc) / 2; cut(a, b, m, ua, ub, um, depth + 1); cut(a, m, c, ua, um, uc, depth + 1); }
                        else { var m = (c + a) / 2; var um = (uc + ua) / 2; cut(a, b, m, ua, ub, um, depth + 1); cut(m, b, c, um, ub, uc, depth + 1); }
                        return;
                    }
                    int ia = put(a, ua), ib = put(b, ub), ic = put(c, uc);
                    if (ia == ib || ib == ic || ia == ic) return;
                    long lo = Math.Min(ia, Math.Min(ib, ic)), hi = Math.Max(ia, Math.Max(ib, ic)), mid = (long)ia + ib + ic - lo - hi;
                    if (!seen.Add((lo << 42) | (mid << 21) | hi)) return;
                    tris.Add(ia); tris.Add(ib); tris.Add(ic);
                };
                var ts = raw.Tris[k];
                var no = Vector2.zero;
                var t2 = paint.Uv;
                for (int i = 0; i + 2 < ts.Length; i += 3)
                    cut(ps[ts[i]], ps[ts[i + 1]], ps[ts[i + 2]], t2 != null ? t2[ts[i]] : no, t2 != null ? t2[ts[i + 1]] : no, t2 != null ? t2[ts[i + 2]] : no, 0);
            }
            if (tris.Count == 0) return null;
            var used = new Dictionary<int, int>();
            var outV = new List<Vector3>();
            var outC = new List<Color32>();
            for (int i = 0; i < tris.Count; i++)
            {
                if (!used.TryGetValue(tris[i], out int n)) { n = outV.Count; used[tris[i]] = n; outV.Add(sum[tris[i]] / cnt[tris[i]]); var q = ink[tris[i]] / cnt[tris[i]]; outC.Add(new Color32((byte)q.x, (byte)q.y, (byte)q.z, (byte)(tile[tris[i]] ? 0 : 255))); }
                tris[i] = n;
            }
            if (raw.Mover == null) Skin(outV, outC);
            return new Chunk { Mover = raw.Mover, Rest = raw.Rest, V = outV.ToArray(), C = outC.ToArray(), T = tris.ToArray() };
        }

        static void Skin(List<Vector3> v, List<Color32> col)
        {
            const float R = 0.5f;
            var grid = new Dictionary<long, List<int>>();
            Func<int, int, int, long> key = (x, y, z) => ((long)(x + 100000) << 40) | ((long)(y + 100000) << 20) | (long)(z + 100000);
            Func<float, int> at = f => (int)Math.Floor(f / R);
            var d = new float[v.Count];
            for (int i = 0; i < v.Count; i++)
            {
                d[i] = (float)Math.Sqrt(v[i].x * v[i].x + v[i].z * v[i].z);
                long k = key(at(v[i].x), at(v[i].y), at(v[i].z));
                if (!grid.TryGetValue(k, out var l)) grid[k] = l = new List<int>();
                l.Add(i);
            }
            var res = new Color32[v.Count];
            var near = new List<int>();
            for (int i = 0; i < v.Count; i++)
            {
                res[i] = col[i];
                if (col[i].a == 0) continue;
                near.Clear();
                float top = 0;
                int x = at(v[i].x), y = at(v[i].y), z = at(v[i].z);
                for (int a = -1; a <= 1; a++) for (int b = -1; b <= 1; b++) for (int c = -1; c <= 1; c++)
                {
                    if (!grid.TryGetValue(key(x + a, y + b, z + c), out var l)) continue;
                    foreach (int j in l) if (col[j].a != 0 && (v[j] - v[i]).sqrMagnitude < R * R) { near.Add(j); if (Math.Abs(v[j].y - v[i].y) < 0.2f) top = Math.Max(top, d[j]); }
                }
                if (d[i] < 0.3f || d[i] < top - 0.3f) continue;
                Vector3 dark = Vector3.zero, light = Vector3.zero;
                int nd = 0, nl = 0;
                foreach (int j in near)
                {
                    if (d[j] < top - 0.12f) continue;
                    var c = new Vector3(col[j].r, col[j].g, col[j].b);
                    if (c.x * 0.3f + c.y * 0.59f + c.z * 0.11f < 115f) { dark += c; nd++; } else { light += c; nl++; }
                }
                if (nd + nl == 0) continue;
                var q = nd > nl ? dark / nd : light / nl;
                res[i] = new Color32((byte)q.x, (byte)q.y, (byte)q.z, 255);
            }
            for (int i = 0; i < res.Length; i++) col[i] = res[i];
        }

        public static string Model(int id, string who, List<KeyValuePair<Matrix4x4, Chunk>> parts)
        {
            int nv = 0, nt = 0;
            float max = 0.01f;
            foreach (var p in parts)
            {
                nv += p.Value.V.Length; nt += p.Value.T.Length;
                foreach (var v in p.Value.V) { var w = p.Key.MultiplyPoint3x4(v); max = Mathf.Max(max, Mathf.Abs(w.x), Mathf.Max(Mathf.Abs(w.y), Mathf.Abs(w.z))); }
            }
            float k = 32000f / max;
            var vb = new byte[nv * 6];
            var ib = new byte[nt * 4];
            var cb = new byte[nv * 3];
            int ic = 0;
            var sb = new StringBuilder();
            int iv = 0, it = 0;
            foreach (var p in parts)
            {
                if (sb.Length > 0) sb.Append(',');
                sb.Append('[').Append(it).Append(',').Append(p.Value.T.Length).Append(']');
                foreach (int i in p.Value.T) { Buffer.BlockCopy(BitConverter.GetBytes((uint)(i + iv)), 0, ib, it * 4, 4); it++; }
                foreach (var c in p.Value.C) { cb[ic++] = c.r; cb[ic++] = c.g; cb[ic++] = c.b; }
                foreach (var v in p.Value.V)
                {
                    var w = p.Key.MultiplyPoint3x4(v) * k;
                    for (int c = 0; c < 3; c++) { short q = (short)Mathf.RoundToInt(w[c]); vb[iv * 6 + c * 2] = (byte)q; vb[iv * 6 + c * 2 + 1] = (byte)(q >> 8); }
                    iv++;
                }
            }
            return "{\"id\":" + id + ",\"who\":\"" + who + "\",\"k\":" + F(1 / k, "G6") + ",\"parts\":[" + sb + "],\"v\":\"" + Convert.ToBase64String(vb) + "\",\"c\":\"" + Convert.ToBase64String(cb) + "\",\"i\":\"" + Convert.ToBase64String(ib) + "\"}";
        }

        public static string F(double v, string f) { return v.ToString(f, CultureInfo.InvariantCulture); }

        public static void Row(StringBuilder sb, Matrix4x4 m)
        {
            for (int r = 0; r < 3; r++) for (int c = 0; c < 4; c++) { sb.Append(',').Append(F(m[r, c], "0.####")); }
        }
    }
}
