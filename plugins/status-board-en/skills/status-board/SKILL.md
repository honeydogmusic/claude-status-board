---
name: status-board
description: Format and procedures for a project's _admin/status/ folder (board.md, journal.md, per-session files). Use when setting up the status files for the first time, when opening a sub-session and assigning its session file, when clearing or replacing the main session, when starting a new project folder inside a folder that holds several projects, or when the user says "status board" or asks for the project status.
---

# Status board

Keep a long project's memory in files inside the project folder, not in the conversation. Any conversation can be cleared or replaced at any time; a new session reads one page — the board — and carries on.

## Requirements (check first)

* `start_session`, `list_sessions`, `search_session_transcripts`, `export_transcript`, `archive_session` and `set_remote_control` are session-management tools available in the **Code tab of the Claude desktop app**. Look them up with `ToolSearch`; if they aren't there, that environment doesn't have them.
* Without those tools (for example in the terminal CLI):
  - skip everything about sub-sessions (session roster, session files, opening sub-sessions) and keep **only the board and the journal**
  - skip searching other sessions' conversations
  - for backups and archiving, follow "Without the session tools" in the `status-board-en:session-backup` skill

## Folder layout

```
{project folder}/
  CLAUDE.md          ← stable facts and rules about the project only (no status). Optional
  docs/              ← plans and design docs
  _admin/            ← everything Claude manages
    status/
      board.md       ← written by the main session only. The source of truth for current status
      journal.md     ← written by the main session only. Append-only log of work done
      session-{session title}.md   ← written by that sub-session only
      closed/        ← session files of archived sub-sessions
    session/         ← session backup zips (status-board-en:session-backup skill)
```

* One folder = one project. If the project also uses other folders, list them under "Linked places" on the board; don't create a separate `_admin/` in them.
* If the project folder is a git repository, suggest adding `_admin/` to `.gitignore` so it isn't committed (ask before editing). Don't create commits or branches for `_admin/`.
* In file names, drop the characters `\ / : * ? " < > |` from the session title or replace them with `-`.
* **One writer per file.** The main session (the one the user opened) writes the board and the journal; a sub-session (one the main session briefed with a session file path) writes only its own session file. Everyone else only reads. If more than one main session works in the same folder, don't rewrite the board or journal wholesale — edit only the lines that need to change.

## board.md

```
<!-- _admin/status/board.md — current status of {project}. Written by the main session only -->

# {project} — Status board

- Updated: YYYY-MM-DD HH:MM
- Project folder: {absolute path of this project folder — the folder that contains `_admin/`}
- Status: {one of: planning | in progress | launched | done | on hold | stopped}
- Stage: {one line on where things stand}
- Progress: N% — {part 1} N% · {part 2} N%   ("none" if there are no milestones)

## Now
## Next
## Waiting or blocked
## Needs confirmation (user)

## Session roster

| Session | ID | Working folder | State | File |
|---|---|---|---|---|
| [Video] Final render 261126 | local_… | video | active | _admin/status/session-[Video] Final render 261126.md |

## Milestones

### {part} (done/total)

- [x] Finished item (date)
- [ ] Remaining item

## Linked places
```

* **Put the project folder at the top**, so that even when a session was opened in a parent folder or has moved into a subfolder, the board alone tells you where the project's files live.
* **Keep it short.** It is read at the start of every session. Move descriptions of finished work to the journal; keep only what matters now.
* Progress comes from milestone checkboxes only: part % = round(done ÷ total × 100), overall = round(average of the parts). Projects without milestones say `Progress: none`. Never bump the number on a hunch.
* Don't tick anything you haven't confirmed — put it under "Needs confirmation". Before asking the user, look in this order: the journal → documents in linked folders → names and dates of output files → other sessions' conversations (`search_session_transcripts`, if available) → anything publicly visible, checked directly. Note how far you looked. (Observed in the author's setup: the answer to "has it been published?" was already sitting in a linked folder's document.)
* The roster lists only sub-sessions that are still running. When one ends, remove it from the roster and add a line to the journal.

## journal.md

```
<!-- _admin/status/journal.md — work log for {project}. Append only, newest first. Current status lives in board.md -->

# {project} — Journal

<!-- Add new entries right below this line. Keep one heading per date. Don't edit past entries -->

## YYYY-MM-DD — Title

- [tag] What was done (add the session in parentheses if it matters)
```

* When a sub-session reports back, write one or two lines in that same turn, in plain language a non-developer can follow.
* Don't delete a wrong entry; add a correcting line below it.

## Session file (sub-session)

```
<!-- _admin/status/session-{session title}.md — work record of this sub-session. Written by this session only -->

# {session title}

- Session ID: local_…
- Main session: {main session title}
- State: active          ← on archive: "closed (YYYY-MM-DD)"
- Updated: YYYY-MM-DD HH:MM

## Assignment
## Done
## Remaining / handoff
## Outputs
```

* Update it when a meaningful step finishes, when you end a turn and report to the main session, and right before archiving.
* Put the conclusion in the first two or three sentences of the report to the main session (the last message of the turn) — the main session may only see the beginning.

## Opening a sub-session (main session)

The main session splits the work, hands pieces to sub-sessions (`start_session`), and does the briefing, checking, merging and record-keeping. Small jobs that take a few tool calls it does itself — every new sub-session reloads the base docs and settings, so it costs more than a small job is worth.

1. Pick a session title. Suggested format: `[Tag] What it does YYMMDD` (e.g. `[Video] Final render 261126`). Any format works as long as it's consistent within the project.
2. The brief includes: the task and what "done" looks like, the working folder, the **session file path** (`_admin/status/session-{title}.md`, as an absolute path), "don't edit the board or the journal", and "lead with the conclusion when you finish a turn".
3. Suggested model: one tier below the main session (cheaper models are fine for high-volume execution). If the user names a model, use that.
4. **Don't hand off heavy-judgment work on your own** — design, legal documents, evaluations, important decisions. Before opening the session, ask the user whether the main session should do it or which model the sub-session should use.
5. Once it starts, add a row to the session roster on the board (take the ID from the `start_session` result).

## First-time setup (no `_admin/status/` yet)

Create it the first time you do work in this folder that changes the project's state. Don't create it for simple questions or lookups.

1. Create `{project folder}/_admin/status/`.
2. Gather what's already there: status sentences in CLAUDE.md, planning and checklist docs, this session's conversation. If the user keeps update notes in another tracking tool, copy them into the journal verbatim.
3. Write `board.md` and `journal.md`. Don't invent anything you don't know — put it under "Needs confirmation".
4. Afterwards, remove the status sentences from where they were and point to the board instead. Mark finished prep docs at the top with "Past document — not current status".
5. If the project's CLAUDE.md is large (roughly 200+ lines or 20+ KB), suggest moving notes from finished stages into a subfolder's CLAUDE.md or a separate doc (it is loaded in full in every session).
6. If the project folder is a git repository, suggest adding `_admin/` to `.gitignore`.

## Clearing or replacing the main session

* The main session keeps no memory in the conversation. Before clearing, check one thing: do the board and journal match reality right now?
* A new main session (a fresh session in the same folder, including after `/clear`) reads only `board.md` to start. To reach sub-sessions the previous main session opened, message them by the IDs in the roster.
* If the roster looks off, list `session-*.md` (active) and `closed/` (closed) under `_admin/status/` and reconcile.
* After roughly 20 sub-session reports, or when the topic changes, update the board and tell the user "you can clear or start a fresh session now". [20 is a trial value — adjust it to the actual context size you see.]

## Folders that hold several projects

* A session opened in a folder that holds several projects doesn't create files at that folder's root. For new work, create a project subfolder (e.g. `YYMMDD-name`) and work inside it; `_admin/` goes there too.
* To continue an existing project, use that project folder's `_admin/status/`.
* If it's unclear which folder applies, ask the user once before creating anything.

## Paths

* In Windows PowerShell, use `-LiteralPath` for paths that contain `[ ]` (session titles with a tag do).
* In bash (macOS, Linux, Git Bash), wrap paths in quotes.
