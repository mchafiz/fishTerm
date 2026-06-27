# fishTerm

iOS SSH terminal client untuk DevOps & SysAdmin. Multi-tab, aman, dan punya keyboard bar yang bisa dikustomisasi.

## Features

- **Multi-tab SSH sessions** — hingga 5 sesi paralel
- **Terminal penuh** — ANSI 256-color, scroll history 1000 baris, copy/paste, interactive PTY (vim, top, AI agent, dll)
- **Host management** — simpan banyak host dengan alias
- **Credential management** — password tersimpan di iOS Keychain, terenkripsi
- **Face ID / Touch ID** — gate sebelum masuk app, re-auth otomatis setelah 30 detik background
- **Custom keyboard bar** — Ctrl, Alt, Esc, arrow keys, dan karakter khusus; bisa reorder/tambah/hapus
- **Macro support** — simpan command yang sering dipakai, tap sekali untuk inject ke terminal
- **Smart suggestion** — input yang diketik 3x otomatis ditawarkan untuk disimpan sebagai macro

## Stack

| Layer | Library |
|-------|---------|
| Framework | Flutter 3.44+ / Dart 3.12+ |
| SSH | dartssh2 |
| Terminal renderer | xterm |
| Secure storage | flutter_secure_storage (iOS Keychain) |
| Biometric | local_auth |
| State | Riverpod |
| Navigation | go_router |

## Security

- Semua data (host, credential, macro) disimpan di **iOS Keychain** dengan `unlocked_this_device` — tidak sync iCloud, tidak masuk backup
- Face ID / Touch ID wajib saat buka app
- Re-auth otomatis jika app di background > 30 detik

## Build

Butuh Mac + Xcode 15+.

```bash
git clone https://github.com/mchafiz/fishTerm.git
cd fishTerm
flutter pub get
flutter build ios
```

## Project Structure

```
lib/
  app/          # theme, router, app entry
  core/         # Keychain, biometric, SSH service
  features/
    auth/       # Face ID gate
    credentials/# CRUD credential
    hosts/      # CRUD host
    sessions/   # SSH session, terminal, multi-tab
    keyboard/   # custom key bar, macro, smart suggestion
    settings/   # settings screens
```

## Roadmap (v2)

- SSH key authentication (Ed25519/RSA)
- Export/import config backup
- SFTP file browser
- Port forwarding / tunneling
- Android support
