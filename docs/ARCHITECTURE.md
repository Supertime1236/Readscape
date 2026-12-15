# BL Reading Manager — Architecture

Local-first personal BL reading tracker. Priority: **correctness > privacy > reliability > performance > UI effects**.

## 1. What this product is

A manager for *your* reading list and chapter progress — not a scraper, not a hidden tab monitor, not a manga reader that hosts content.

Android app (Flutter) owns the library, daily limits, queue, history, and AI *context*.  
Chrome on PC talks to the same backend later via a Manifest V3 extension that only inspects the **current tab after an explicit user action**.  
Chrome on Android is supported through **Share**, **deep links**, and **open URL in Chrome** — never by reading Chrome’s process or Chrome Sync.

## 2. Technical limits (honest)

| Assumption | Reality |
|---|---|
| Android app reads all Chrome tabs | **No public API.** Do not use Accessibility Service to siphon Chrome. |
| Android app controls Chrome | **No.** App can only `VIEW` a URL (user may choose Chrome). |
| Chrome Sync API for third-party apps | **Does not exist** for listing synced tabs. Same Google Account ≠ our app can read Chrome. |
| Every site has the same HTML | **False.** Adapters are per-host; unknown hosts keep URL + manual chapter. |
| Opening a URL means the chapter was read | **False.** Read confirmation is explicit (user or extension dwell rules the *user* configured). |
| DOM parsing in Android WebView of third-party sites | Fragile, ToS-sensitive. Phase 1–2 parse **URL + title only**. DOM parsing is **desktop extension, user-initiated**, on the active tab. |

**Closest legal workflows we implement:**

1. Share URL (Android) → parse → save/update session.  
2. Deep link `blreader://open?url=...`.  
3. Chrome extension (desktop) → activeTab → user clicks Mark as read / Send to queue.  
4. Backend sync (Phase 4) for Android ↔ PC.  
5. Manual chapter entry when confidence is low.

## 3. Layers (Flutter)

```
presentation  →  Riverpod notifiers / screens
application   →  use-case services (library, reading, limit, queue, import)
domain        →  models, ports (repositories, AI, adapters), pure rules
data          →  Drift, JSON export, adapter registry, future remote API
```

UI never contains website parsers, AI HTTP, or SQL.

## 4. Directory structure

```
bl-reading-manager/
  docs/
    ARCHITECTURE.md
    API.md
  apps/
    mobile/                 # Flutter (Android + web for desktop UI testing)
      lib/
        main.dart
        app.dart
        core/
        domain/
        data/
        application/
        presentation/
      test/
    chrome-extension/       # Manifest V3 + TypeScript
  README.md
```

## 5. Database (Drift / SQLite)

All listed tables exist from schema v1 so later phases do not invent storage. Empty tables are fine.

- `stories` — library item + progress + source URL  
- `chapters` — known chapter rows (optional metadata)  
- `reading_sessions` — per-device in-progress session  
- `reading_history` — confirmed reads only  
- `daily_limits` — global + optional per-story  
- `daily_reading_records` — one row per local calendar day  
- `characters` / `character_events` — user/AI notes, scoped by spoiler chapter  
- `ai_summaries` — cached recaps with `up_to_chapter`  
- `reading_queue`  
- `devices`  
- `sync_state` — outbox / last pull cursor  
- `user_settings`

Migrations: Drift `schemaVersion`; v1 `onCreate` only. Never drop user tables without copy.

## 6. Data flow Android ↔ Backend ↔ Extension

```
[Android app]  <--offline SQLite-->  [Sync outbox]
       |                                    |
       |  HTTPS when signed in              |
       v                                    v
              [Backend API v1]
       ^                                    ^
       |  user click on toolbar             |
[Chrome extension]  --activeTab URL/title--> 
```

**Phase 1–3:** no live backend. Sync tables + conflict resolver run locally so Phase 4 plugs in without rewriting domain.

Conflict rule: newest **confirmed** `lastSeenAt` wins for *display of confirmed chapter*. Unconfirmed tab sightings **never** increment `currentChapter` / daily count.

## 7. APIs that exist vs do not

**Usable**

- Android `ACTION_SEND` / `ACTION_VIEW`  
- Custom scheme deep links  
- `url_launcher` to open https in the user’s browser  
- Chrome Extension `activeTab` + `scripting` **after user gesture**  
- Firebase Auth / Firestore **or** Supabase (chosen at Phase 4; not required to use the app)  
- User-provided AI HTTP APIs (OpenAI-compatible, Gemini, etc.) only if privacy toggles allow  

**Do not exist / will not use**

- Chrome Sync tab dump for third-party Android apps  
- Silent reading of all open Chrome tabs  
- A universal legal “get manga metadata” API for every BL site  
- Accessibility-based Chrome content capture  

## 8. Chrome on Android

Chrome Android cannot run our MV3 extension the way desktop Chrome does (extension install model is not the same; no `chrome.tabs` for our app).

Supported path: **Share page → BL Reader**. Optional: user copies URL. Optional: after parse, **Continue in Chrome** opens the stored URL.

## 9. AI

`AIService` → `AIProvider` (`LocalAIProvider` | `CloudAIProvider`).

Defaults:

- Analyze reading **metadata**: ON  
- Analyze **page text**: OFF  
- Cloud processing: OFF  

Every prompt includes `spoilerBoundary` / `USER_READ_UP_TO`. Providers must refuse chapters above the boundary.

Local provider only uses notes, titles, character rows with `lastSeenChapter <= boundary`. It never fetches page HTML.

## 10. Phased delivery

| Phase | Scope |
|---|---|
| 1 | App, DB, library, progress, daily limit, history |
| 2 | URL import, chapter detection, queue, stats |
| 3 | AI recap / characters / spoiler |
| 4 | Firebase or Supabase sync |
| 5 | Chrome extension |
| 6 | Polish, export/import, privacy, errors |

This repo implements **Phase 1 fully**, **Phase 2–3 domain + UI enough to use**, **Phase 4 resolver + settings stubs**, **Phase 5 extension skeleton that uses real Chrome APIs only**.
