[status-board plugin] This project's memory lives in `_admin/status/`, not in the conversation. Board: {{BOARD}}
- At session start, read only the board. Read the journal and session files when you need them
- A session the user opened directly is the main session. It writes the board and the journal
- A session whose brief gave it a session file path is a sub-session. It writes only its own session file. One writer per file
- When a sub-session reports back, log it in the journal in that same turn. If the status changed, update the board too. When the user says something is done or sent, log it right then
- Status ("now at stage X", "what's left") goes on the board only, never in CLAUDE.md or planning docs
- Before asking the user about status, check the status files → docs in linked folders → output files → other sessions' conversations, in that order
- Format and procedures: skill `status-board-en:status-board`. Backup and archiving: `status-board-en:session-backup`
