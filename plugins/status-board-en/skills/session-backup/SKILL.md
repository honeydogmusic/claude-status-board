---
name: session-backup
description: Back up the current conversation (session) as a zip in the project folder, and archive a session. Run when the user says "back up this session", "back up this conversation" or "archive this session". Archiving goes backup → status update → archive. One zip per session, replaced on each backup. Covers save location and file naming, bulk backup of many sessions, and how to read a backup later (never load it whole; grep, extract, or summarize with a subagent).
---

# Session backup

## Requirements (check first)

* `export_transcript`, `list_sessions`, `archive_session` and `set_remote_control` are session-management tools in the **Code tab of the Claude desktop app**. Look them up with `ToolSearch`; if they aren't there, that environment doesn't have them.
* **Without the session tools** (for example in the terminal CLI):
  - back up only by **zipping the raw transcript files directly**, as in "Backing up many sessions" below (the same method works for a single session)
  - for archiving, do steps 1–4 (backup, status update, report) and leave closing the session to the user

## Triggers

* "back up this session", "back up this conversation"
* "archive this session" → the **archive procedure** below (backup comes first)
* If the user names another session ("back up the X session"), export that session's id

## File naming (applies to every save in this skill)

`{session title}-{first 8 chars of ID}.zip` — e.g. `[Video] Edit main 261109-6dc7c59f.zip`

* The **session title** is for humans. Drop `\ / : * ? " < > |` or replace them with `-`.
* The **8-character ID** is for finding the same session again — the first 8 characters of the uuid in the transcript file name (`<sessionId>.jsonl`). It is not the app's `local_…` session ID (don't look up a zip by the `local_` ID in the roster). For your own session, take it from the `<sessionId>.jsonl` name inside the exported zip, or from the file name in the transcript folder.
* **One zip per session.** If the save folder already has a zip with the same 8-character ID, move the new zip into the folder completely first, then delete the old one. Transcripts only grow, so the new zip contains everything the old one had. If the title changed, save under the new title.

## Archive procedure

Archiving stops the session's process, so it comes **last**. In order:

1. **Back up the session** — follow "Procedure" below. If it fails, stop and report (never archive without a backup).
2. **Update your own status files** (format in the `status-board-en:status-board` skill)
   - Sub-session: finish "Done" and "Remaining / handoff" in your session file, set `State: closed (date)`, and move the file to `_admin/status/closed/`.
   - Main session: add a final entry to `journal.md` and bring `board.md` (status, next steps, session roster) in line with reality. If sub-sessions are still running, tell the user before archiving.
3. **Other trackers (main session only, optional)** — if the user keeps project status in a separate tool, update it here.
4. **Final report** — a sub-session ends its turn with a report that leads with the conclusion and states what it hands off. The main session tells the user the backup path and what changed on the board.
5. **Archive** — load `archive_session` and `set_remote_control` with `ToolSearch`. **Turn Remote Control off first** — call `set_remote_control` on the target session to turn it off (`session_id: "self"` for your own). With Remote Control on, the archive is refused (observed in the author's setup). Then call `archive_session`; the app may ask for approval. Turning Remote Control off cuts the remote view, so send the final report (step 4) before that.
   - If told to archive another session, have that session do steps 1, 2 and 4 first, confirm they're done, then archive it.
   - When archiving a main session together with its sub-sessions, archive the sub-sessions first and the main session last.

**Picking an archived session back up**: if a session restored from the archive starts working again, a sub-session moves its file from `closed/` back to `_admin/status/` and sets `State: active` before continuing. The main session adds it back to the roster. The next backup replaces the same zip.

## Procedure

1. **Load the tool** — find `export_transcript` with `ToolSearch` (plus `list_sessions` for another session).
2. **Export** — call `export_transcript` with `session_id: "self"`. It writes `session-export-<epoch>.zip` to your downloads folder (Windows `%USERPROFILE%\Downloads`, macOS/Linux `~/Downloads`) and returns the path and size. Nothing is uploaded.
3. **Move it somewhere permanent** — the downloads folder is a temporary spot, so always move the file to
   `{project folder}/_admin/session/{session title}-{first 8 chars of ID}.zip` (naming rules above)
   - Project folder = the session's working folder. If the work's `_admin/status/` lives in another folder, or the main session's brief named a folder, that folder wins.
   - If the working folder isn't a project folder (the desktop, an app's temporary workspace, etc.), don't pick a destination yourself — ask the user.
   - Create `_admin/session/` if it doesn't exist.
   - Replace any zip with the same 8-character ID.
   - In Windows PowerShell, session titles contain `[ ]`, so use `-LiteralPath`. In bash, wrap paths in quotes.
4. **Report** — the saved path, the size (zip bytes), the file count (entries in the zip), and the fact that **the backup only covers the conversation up to the moment of export**. Add one line saying the zip can contain originals of files viewed during the conversation (contracts, ID scans, etc.), so take care when sharing it.

## Limits (observed in the author's setup; may differ by version)

* `export_transcript` can be used 6 times per hour.
* It is refused for sessions started by a remote orchestrator, when an organization policy blocks export, and when the transcript is gone from disk.
* App logs are not included.

## Backing up many sessions

Because `export_transcript` is limited to 6 per hour, it can't handle many sessions. Zip the raw transcripts directly instead (observed in the author's setup: 13 sessions, 739 MB → about 530 MB, under 2 minutes).

1. Go through the transcript folder `~/.claude/projects/<encoded path>/*.jsonl` (on Windows `%USERPROFILE%\.claude\projects\…`).
2. Read the **`cwd` field in the first few lines** of each file to find the original working folder. (Don't try to decode the folder name — the separators are ambiguous.)
3. Zip to `{project folder}/_admin/session/{session title}-{first 8 chars of sessionId}.zip` (`transcript.jsonl` plus the `<sessionId>/` folder if present). Take the title from `<sessionId>/custom-title.json` or the app's session list; if neither has one, use `untitled-{first 8 chars of sessionId}.zip`. Replace any zip with the same ID. Project folder = the first folder at or above `cwd` that contains `_admin/status`, otherwise `cwd`.
4. Sessions with no `cwd`, or whose folder no longer exists, are **skipped and listed in the report**. Don't put them anywhere arbitrary.
5. When done, report count and size per folder in a table. If the project folders are cloud-synced, point out that the synced size grows by that much.

The app can touch transcript files later, so don't filter by file mtime — use the last `timestamp` described below.

## Matching app sessions to transcript files (observed in the author's setup; may differ by version)

The `local_<uuid>` that `list_sessions` returns is **not** the transcript file name. To find the transcript of a given app session you have to build the match yourself.

- The app's internal storage (local-storage leveldb) has `{"local_…":{"uuid":…}}` entries — those uuids did not match transcript files (0 of 52 pairs). Where and how the app stores this may change between versions.
- File mtime — the app touched files later, so it didn't match the real last activity.
- **Match on `cwd` + the `timestamp` on the file's last line.** Compare against `cwd` and `lastActivityAt` from `list_sessions`; within 15 minutes counts as the same session. 64 of 67 matched.

Read the last timestamp by parsing only the final 200 KB of the file (some are hundreds of MB). Unmatched ones may be sessions whose transcripts were already cleaned up — list them in the report.

## "Back up this session" from a main session = include its sub-sessions

If the user says "back up this session" in a main session that opened sub-sessions with `start_session`, back up **this session plus every linked sub-session** in one go, including sub-sessions of sub-sessions.

1. The main session itself: `export_transcript(self)` → `{project folder}/_admin/session/`, as in "Procedure".
2. Sub-sessions: get the list (sessionId, title, cwd, lastActivityAt) with `list_sessions {"linked": true}`, then use the **"Backing up many sessions" method** — not the export tool, because of the 6-per-hour limit. Hand the zipping to a subagent on a lighter model and take back only the result table.
3. Save each one under **its own project folder's** `_admin/session/` (same rule as step 3 of the bulk backup). If the `cwd` folder has been renamed and no longer exists, use a sibling folder only if it is the single one with the same number prefix; otherwise skip and report.
4. Report one line per session (name, zip path, size, how it was matched) plus the list of failed matches. Match app sessions to transcript files by "`cwd` + last timestamp within 15 minutes" as above.

## Inside the zip (observed in the author's setup; may differ by version)

```
transcript.jsonl                     ← full conversation (same content as <sessionId>.jsonl)
<sessionId>.jsonl
<sessionId>/custom-title.json
<sessionId>/subagents/agent-*.jsonl  ← full transcript of each subagent
<sessionId>/subagents/agent-*.meta.json
<sessionId>/tool-results/…           ← originals of PDFs, images, etc. viewed during the conversation
metadata.json
local-session-state.json
```

## Reading a backup later (important)

**Never read `transcript.jsonl` whole.** Long sessions exceed 20 MB and will burn through the context.

Try these in order:

1. **Unzip into a temporary folder** — keep the project folder clean.
   `unzip -o "<zip>" -d "<temp folder>/restore"`
2. **Get the shape from metadata** — `metadata.json`, `custom-title.json`, `*.meta.json` first.
3. **Find specifics with grep** — it's JSON Lines, so line-based search works.
   `grep -n "keyword" transcript.jsonl | head`
   Dates and times are in each line's `timestamp` field.
4. **For a broad overview, use a subagent** — give a subagent on a lighter model the file path and the question, and take back **only the summary**. Don't pull the raw text into the main context.
5. **For an exact reconstruction, extract with Python** — each line looks like `{"type":"user"|"assistant", "message":{...}, "timestamp":…}`. Pull out only the range you need as text and read that.

So "open this zip and catch me up on that conversation" is possible — but only by searching, extracting and summarizing, never by reading the whole thing. Decide what you're looking for before you go in.

## Notes

* Even without a backup, the original stays at `~/.claude/projects/{encoded path}/{sessionId}.jsonl` (old transcripts may be cleaned up). The zip is a copy kept in the project folder for safekeeping and sharing.
* Earlier session files remain after `/clear`. To back up another session, find its id with `list_sessions`.
