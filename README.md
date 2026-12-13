# Dark Factory — Five-Agent Band (repo manual)

Paket repo generik untuk Dark Factory (Starfield × BAND).
Kick-off: 15 Dec 2026 00:00 WIB. Deadline: 22 Dec 2026 00:00 WIB.

Isi paket ini hanya desain band generik yang aman diunggah:
`FACTORY.md`, lima mandate generik di `mandates/`, template
`JOB-PROMPT.md` (blok task masih kosong sampai reveal resmi),
smoke service zero-dependency di `smoke/`, checker mandate di
`tools/`, dan `verify-clean-container.sh`. Tidak ada secret,
token, `.env`, atau `agent_config.yaml` di paket ini.

## Cara unggah manual dari HP

1. Unzip `dark-factory-repo-manual.zip` di HP.
2. Buat repo publik baru di GitHub dari browser HP (akun cadangan),
   nama bebas, tanpa README bawaan.
3. Unggah semua file hasil unzip ke root repo (folder `mandates/`,
   `smoke/`, dan `tools/` harus ikut, bukan hanya file lepas).
4. Pastikan `.gitignore` ikut terunggah; jangan pernah mengunggah
   `.env`, `agent_config.yaml`, API key, atau token apa pun.
5. Setelah kick-off dan task reveal resmi masuk, blok task di
   `JOB-PROMPT.md` diisi verbatim dari reveal, lalu run BAND
   dijalankan tanpa human steering. Mandate tetap generik —
   detail task hanya boleh ada di job prompt.

## Verifikasi lokal

- `python3 tools/mandate_check.py` — target TOTAL FINDINGS: 0.
- `./verify-clean-container.sh smoke` — secret scan 0 dan bukti
  start offline `--network=none` bila runtime container tersedia.
- Smoke service: `node smoke/server.js`, lalu `GET /health`
  membalas `{"ok":true,"service":"dark-factory-smoke"}`.

## Catatan submit final

Submission final Dark Factory membutuhkan PDF presentasi, video
demo (maks 5 menit, termasuk rekaman room), repo publik berisi
mandate tiap seat + `FACTORY.md` + room export. Paket ini adalah
fondasi repo; artefak run ditambahkan setelah kick-off.
