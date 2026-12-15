# API v1 (Phase 4 contract)

Base: `https://<project>/v1`  
Auth: Bearer token from Firebase Auth or Supabase Auth. No keys in the client binary.

The app works **without** this API (offline SQLite). Clients enqueue mutations in `sync_state`.

## Resources

### Library

- `GET /stories` — full library for the user  
- `PUT /stories/{id}` — upsert story (idempotent)  
- `DELETE /stories/{id}`  

### Progress (confirmed only)

- `POST /stories/{id}/progress`  
  Body: `{ "chapter": 27, "confirmed": true, "deviceId": "...", "at": "ISO-8601", "url": "optional" }`  
  Server **rejects** `{ "confirmed": false }` as a progress bump. Unconfirmed sightings go to sessions only.

### Sessions

- `PUT /sessions/{id}` — reading session heartbeat  
- `GET /sessions?storyId=` — for conflict UI (“PC: 28 / Android: 27”)

### Queue

- `GET /queue`  
- `PUT /queue` — replace ordered list  

### Daily record

- `PUT /daily/{yyyy-mm-dd}` — merge by max(chaptersRead) only when both sides are confirmed counts; if diverge, client shows conflict, no silent max-up without user.

### AI (optional)

- No server-side “send the webpage” endpoint unless `allowCloudAi` and `allowPageText` are both true.  
- Preferred: client calls the user-configured provider directly.

## Extension

Extension calls the same progress/session endpoints with the user’s token stored in `chrome.storage.local` (not web page cookies).  
Permissions: `activeTab`, `storage`. Host permissions: **none** by default; user may add optional host access later for DOM adapters.
