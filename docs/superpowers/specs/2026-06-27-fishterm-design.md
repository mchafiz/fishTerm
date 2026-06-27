# fishTerm — Design Spec
**Date:** 2026-06-27  
**Platform:** Flutter iOS only  
**Flutter:** 3.44.3 / Dart 3.12.2  
**Location:** `jarvis-project/2026/fishTerm`

---

## Overview

fishTerm adalah iOS SSH terminal client untuk DevOps/SysAdmin. Prioritas: keamanan, fungsi keyboard, dan multi-session. Sederhana tapi powerful.

---

## 1. Architecture

**Pattern:** Feature-first folders

```
lib/
  features/
    hosts/          # CRUD host list
    sessions/       # SSH session & terminal tabs
    credentials/    # Keychain storage & management
    keyboard/       # Custom key bar & macros
  core/
    ssh/            # dartssh2 wrapper
    security/       # Keychain (flutter_secure_storage) + biometric (local_auth)
  app/              # routing, theme, app entry
```

**State management:** Riverpod  
**SSH library:** dartssh2 (pure Dart, stable)  
**Terminal renderer:** xterm (Flutter)

---

## 2. Data Flow

```
App Launch → Face ID/Touch ID → Host List
    → tap host → fetch credential dari Keychain
    → open SSH PTY session (dartssh2)
    → Terminal tab (xterm) ← input dari keyboard + custom bar
```

---

## 3. Data Models

```dart
Host {
  id: String        // uuid
  alias: String     // "prod-server"
  hostname: String  // "192.168.1.1"
  port: int         // default 22
  username: String
  credentialId: String
}

Credential {
  id: String
  label: String
  password: String  // encrypted, stored in Keychain via flutter_secure_storage
}

Macro {
  id: String
  label: String     // "restart nginx"
  content: String   // "sudo systemctl restart nginx"
}

CustomKeybarLayout {
  keys: List<String>  // ordered list — key labels or macro IDs
}
```

**Storage:** semua data di `flutter_secure_storage` (iOS Keychain). Tidak ada database eksternal, tidak ada cloud sync.

---

## 4. Security

### Auth Flow
```
App Launch
    ↓
Face ID / Touch ID (local_auth)
    ↓ (fail 3x → iOS device passcode fallback)
App Unlocked
    ↓
Background > 30 detik → re-auth
```

### Rules
- Credential tidak disimpan di memory lebih dari durasi yang dibutuhkan
- No clipboard auto-copy untuk password
- Screenshot disabled di credential screen
- Keychain items dengan `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` — tidak sync ke iCloud, tidak ada di backup

---

## 5. Features

### Host Management
- CRUD: alias, hostname/IP, port, username, credential (pilih dari list)
- List view: card dengan alias + host + status badge (connected / disconnected)
- Swipe kiri → delete (dengan confirm dialog)

### Credential Management
- CRUD credential: label, username, password
- Satu credential bisa dipakai banyak host
- Accessible dari Settings screen
- Screenshot disabled di screen ini

### Multi-Tab Sessions
- Maksimal 5 tab simultan (ponytail: hardcap MVP)
- Tiap tab = satu `SSHClient` instance independent via dartssh2
- Tab default name = alias host, bisa di-rename
- Close tab = disconnect + dispose session

### Terminal View
- `xterm` Flutter package: full 256-color ANSI, warna otomatis sesuai konteks server
- Smooth scroll: swipe atas = lihat history, swipe balik bawah = ke output terbaru
- Auto-scroll ke bawah saat output baru masuk; pause auto-scroll saat user scroll ke atas
- Scroll history: 1000 baris
- Copy/paste: long-press → selection → context menu
- Fully interactive PTY — support vim, top, interactive prompts, AI agent sessions
- Font: JetBrains Mono (bundled), size adjustable via pinch-to-zoom

### Custom Keyboard Bar
- Sticky bar di atas iOS native keyboard
- Default keys: `Ctrl` `Alt` `Esc` `Tab` `↑` `↓` `←` `→` `|` `` ` `` `~`
- Customizable: long-press key → edit/delete; tombol `+` untuk tambah key atau macro
- Macro: simpan text snippet, tap = inject ke terminal stream
- Smart suggestion: input yang sama diketik 3x → banner "Simpan sebagai macro?" (Yes/No)
- Haptic feedback saat tap key bar

---

## 6. UI/UX

### Screens
1. **Launch** — Face ID prompt, logo fishTerm
2. **Host List** — list host, status badge, tombol Add + Settings
3. **Terminal** — tab bar atas, xterm output, custom KB bar bawah
4. **Add/Edit Host** — form: alias, hostname, port, username, pilih credential
5. **Settings** — sub-screens: Credentials, Macros, KB Layout, Font size, Lock timeout, Theme

### UI Rules
- Dark theme default
- Monospace font di terminal (JetBrains Mono)
- Navigation: stack sederhana, tidak ada bottom nav bar
- Haptic feedback pada custom key bar
- Semua form: simpan via tombol eksplisit, tidak ada auto-save

---

## 7. Dependencies (MVP)

| Package | Purpose |
|---------|---------|
| `dartssh2` | SSH client |
| `xterm` | Terminal emulator renderer |
| `flutter_secure_storage` | iOS Keychain wrapper |
| `local_auth` | Face ID / Touch ID |
| `riverpod` | State management |
| `uuid` | Generate host/credential IDs |
| `go_router` | Navigation |

---

## 8. Out of Scope (MVP)

- SSH key authentication (v2)
- Biometric master password (v2)
- Cloud sync / backup (v2)
- Export/import config (v2)
- Android support (v2)
- Port forwarding / tunneling (v2)
- SFTP file browser (v2)
