# status-board — Claude Code plugins

[한국어 README](README.ko.md)

Keep a long project's memory in files inside the project folder, not in the conversation.
A small board (`_admin/status/board.md`) holds the current state, a journal holds what was done, and each sub-session keeps its own file.
Any conversation can then be cleared or replaced at any time — the next session reads the board and carries on.

This repository is a plugin marketplace with two editions. **Install one, not both.**

| Plugin | Language | Status folder |
|---|---|---|
| `status-board-en` | English | `_admin/status/` (`board.md`, `journal.md`, `session-{title}.md`, `closed/`) |
| `status-board-ko` | Korean | `_admin/현황/` (`현황판.md`, `일지.md`, `세션-{제목}.md`, `종료/`) |

Each plugin contains a SessionStart hook and two skills: `status-board` and `session-backup`.

## Install

In Claude Code:

```
/plugin marketplace add honeydogmusic/claude-status-board
/plugin install status-board-en@status-board
```

Typing the install command inside a session may open the `/plugin` panel instead of installing right away; finish the install there. [not verified]

## Usage

* **First time** — just work. The first time you do something in a project folder that changes its state, Claude creates `_admin/status/` with the `status-board-en:status-board` skill. Or ask for it: "set up the status board".
* **Sub-sessions** (Claude desktop app) — the session you opened is the main session. When it hands work to a sub-session, it gives it a session file path; the sub-session writes only that file and the main session logs its reports in the journal.
* **"back up this session"** — exports the conversation and saves it as `_admin/session/{session title}-{8-char ID}.zip`. One zip per session; later backups replace it.
* **"archive this session"** — backup → update the status files → turn off Remote Control → archive.

If the folder is a git repository, Claude will suggest adding `_admin/` to `.gitignore`.

## Requirements and limits

* Sub-sessions, session export, session search and archiving use session tools from the **Code tab of the Claude desktop app**. Without them (e.g. the terminal CLI), the skills fall back to the board and journal only, back up by zipping the raw transcript files, and leave closing the session to you.
* Several numbers and behaviors in the skills (export limit of 6 per hour, how app sessions map to transcript files, zip layout) were observed in the author's setup and may change between versions. The skills mark them as such.
* The hook uses a `powershell` field next to `command` for Windows machines without Git Bash. **This field is not in the official hooks documentation** (only `shell: "bash" | "powershell"` is); it follows the pattern used by an existing published plugin. If Claude Code ignores it and Git Bash is missing, the hook fails silently and only the skills remain.

What was checked:

| Item | Result |
|---|---|
| `claude plugin validate` on the marketplace and both plugins (Windows 11, Claude Code 2.1.286) | [verified] passes, with warnings only for the missing `author` field |
| Hook scripts run directly: bash (Git Bash), Windows PowerShell 5.1, PowerShell 7 — folder with a board, subfolder up to 3 levels below it, folder without one, Korean and `[ ]` characters in the path | [verified] valid JSON, non-ASCII text intact |
| Loading with `claude --plugin-dir` on Windows: hook runs (through Git Bash) and its output is returned; both skills appear in the skill list | [verified] |
| Claude actually reading the injected text in a conversation | [not verified] — the test run stopped at an authentication error before the model answered |
| The `powershell` field path inside Claude Code (Windows without Git Bash) | [not verified] |
| macOS, Linux | [not verified] |
| Installing through `/plugin marketplace add` / `/plugin install` | [not verified] |
| Desktop app session tools (sub-sessions, export, archive) as used by the skills | [not verified] in this packaged form |

## What the hook does

On session start, resume, `/clear` and compaction, the hook looks for `_admin/status/board.md` in the project folder and up to three folders above it. It adds one of these two texts to Claude's context. It reads nothing else, writes nothing, and never blocks the session.

When a board is found (`{{BOARD}}` is replaced with the board's absolute path):

```
[status-board plugin] This project's memory lives in `_admin/status/`, not in the conversation. Board: {{BOARD}}
- At session start, read only the board. Read the journal and session files when you need them
- A session the user opened directly is the main session. It writes the board and the journal
- A session whose brief gave it a session file path is a sub-session. It writes only its own session file. One writer per file
- When a sub-session reports back, log it in the journal in that same turn. If the status changed, update the board too. When the user says something is done or sent, log it right then
- Status ("now at stage X", "what's left") goes on the board only, never in CLAUDE.md or planning docs
- Before asking the user about status, check the status files → docs in linked folders → output files → other sessions' conversations, in that order
- Format and procedures: skill `status-board-en:status-board`. Backup and archiving: `status-board-en:session-backup`
```

When there is no board:

```
[status-board plugin] Installed, but this folder has no status board yet (`_admin/status/board.md`).
The first time you do work here that changes the project's state, create `_admin/status/` with the `status-board-en:status-board` skill. Don't create it for simple questions or lookups.
```

## Privacy

A session backup zip contains the full conversation, including originals of files Claude viewed during it (PDFs, images, documents). Check what's inside before sharing a backup, and keep `_admin/` out of public repositories.

## License

MIT
