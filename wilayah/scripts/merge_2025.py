"""Merge Kemendagri 2025 codes (cahyadsn wilayah.sql) with the SUMBAv2 seed into one complete table.

Reads both files as text/JSON only. Writes:
  <out>/wilayah_2025_lengkap.csv   one row per 2025 code (PRO/KAB/KEC/DES)
  <out>/wilayah_bps_saja.csv        seed rows with a BPS code but no Dagri code in 2025
  <out>/wilayah_2025_ringkasan.json counts and coverage
Usage: python -I merge_2025.py seed.json wilayah.sql outdir [coord_overrides.json]
"""
import csv
import json
import re
import sys
from collections import Counter
from pathlib import Path

seed_path, sql_path, out_dir = sys.argv[1:4]
overrides = json.load(open(sys.argv[4], encoding="utf-8")) if len(sys.argv) > 4 else {}
out = Path(out_dir)
rows = json.load(open(seed_path, encoding="utf-8"))
sql = open(sql_path, encoding="utf-8").read()
edition = re.search(r"Kepmendagri No\s*([0-9.\-]+ Tahun \d{4})", sql[:1200]).group(1)

ref: dict[str, str] = {}
for code, name in re.findall(r"\(\s*'([0-9]{2}(?:\.[0-9]{2,4}){0,3})'\s*,\s*'((?:[^'\\]|\\.|'')*)'", sql):
    ref.setdefault(code.replace(".", ""), name.replace("''", "'").replace("\\'", "'").strip())
LEVEL = {2: "PRO", 4: "KAB", 6: "KEC", 10: "DES"}
PARENT_LEN = {"KAB": 2, "KEC": 4, "DES": 6}
assert Counter(LEVEL[len(c)] for c in ref) == Counter(PRO=38, KAB=514, KEC=7285, DES=83762), "unexpected reference counts"

seed = {r["kd_dagri"]: r for r in rows if r.get("kd_dagri")}


def norm(s: str | None) -> str:
    return re.sub(r"[^a-z0-9]", "", (s or "").lower())


# old seed codes absent in 2025 -> candidate new code (same province, same normalized name, unique)
new_codes = [c for c in ref if c not in seed]
recode: dict[str, str] = {}
for old, r in seed.items():
    if old in ref:
        continue
    cands = [c for c in new_codes if len(c) == len(old) and c[:2] == old[:2] and norm(ref[c]) == norm(r["nama_dagri"])]
    if len(cands) == 1:
        recode[cands[0]] = old

fields = ["kd_dagri", "nama_dagri", "type", "kd_induk_dagri", "kd_bps", "nama_bps", "latitude", "longitude",
          "kelas_koordinat", "sumber_koordinat", "status_2025", "kd_dagri_seed", "seed_id"]
stats = Counter()
with open(out / "wilayah_2025_lengkap.csv", "w", encoding="utf-8", newline="") as fh:
    w = csv.DictWriter(fh, fieldnames=fields)
    w.writeheader()
    for code in sorted(ref, key=lambda c: (len(c), c)):
        lvl = LEVEL[len(code)]
        src = seed.get(code)
        status = "tetap"
        if src is None and code in recode:
            src, status = seed[recode[code]], "kode_baru_dari_seed"
        elif src is None:
            status = "baru_2025"
        elif norm(src["nama_dagri"]) != norm(ref[code]):
            status = "ganti_ejaan"
        lat = lng = None
        kelas = sumber = ""
        if src and src.get("latitude") is not None:
            lat, lng, kelas, sumber = src["latitude"], src["longitude"], "pusat_pemerintahan", "seed_sumbav2"
        elif code in overrides:
            o = overrides[code]
            lat, lng, kelas, sumber = o["lat"], o["lng"], o["kelas"], o["sumber"]
        row = {
            "kd_dagri": code, "nama_dagri": ref[code], "type": lvl,
            "kd_induk_dagri": code[: PARENT_LEN[lvl]] if lvl in PARENT_LEN else "",
            "kd_bps": (src or {}).get("kd_bps") or "", "nama_bps": (src or {}).get("nama_bps") or "",
            "latitude": lat if lat is not None else "", "longitude": lng if lng is not None else "",
            "kelas_koordinat": kelas, "sumber_koordinat": sumber, "status_2025": status,
            "kd_dagri_seed": (src or {}).get("kd_dagri") or "", "seed_id": (src or {}).get("id") or "",
        }
        w.writerow(row)
        stats[(lvl, "rows")] += 1
        stats[(lvl, status)] += 1
        stats[(lvl, "with_bps")] += bool(row["kd_bps"])
        stats[(lvl, "with_coord")] += lat is not None

with open(out / "wilayah_bps_saja.csv", "w", encoding="utf-8", newline="") as fh:
    w = csv.DictWriter(fh, fieldnames=["kd_bps", "nama_bps", "type", "latitude", "longitude", "seed_id", "catatan"])
    w.writeheader()
    for r in rows:
        if not r.get("kd_dagri") and r.get("kd_bps"):
            w.writerow({"kd_bps": r["kd_bps"], "nama_bps": r["nama_bps"], "type": r["type"],
                        "latitude": r.get("latitude") or "", "longitude": r.get("longitude") or "", "seed_id": r["id"],
                        "catatan": "Tidak ada kode Kemendagri pada seed maupun edisi 2025; wilayah kerja statistik BPS"})
            stats[("BPS_ONLY", r["type"])] += 1

orphans = [old for old in seed if old not in ref and old not in recode.values()]
summary = {
    "edisi_referensi": f"Kepmendagri No {edition}",
    "sumber_referensi": "https://github.com/cahyadsn/wilayah db/wilayah.sql (MIT License, (c) 2025 cahya dsn)",
    "per_tingkat": {lvl: {k: v for (l, k), v in sorted(stats.items()) if l == lvl} for lvl in ("PRO", "KAB", "KEC", "DES")},
    "bps_saja": {k: v for (l, k), v in stats.items() if l == "BPS_ONLY"},
    "kode_seed_tanpa_padanan_2025": [{"kd_dagri": c, "nama": seed[c]["nama_dagri"], "seed_id": seed[c]["id"]} for c in sorted(orphans)],
}
json.dump(summary, open(out / "wilayah_2025_ringkasan.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print(json.dumps(summary["per_tingkat"], ensure_ascii=False))
print("bps_saja:", summary["bps_saja"], "| orphans:", len(orphans))
