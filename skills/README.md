# skills

Skills for [Claude Code](https://claude.com/claude-code). Each folder is one skill, linked into `~/.claude/skills` by the installer.

| Skill | What it does |
| --- | --- |
| [daily-todo](daily-todo/) | Reads and edits today's todo checklist in your Obsidian daily note, from any project. Set up by [obsidian-daily-todo](../obsidian-daily-todo/), which it needs |
| [/visualize](visualize/) | Explains the current topic in one local HTML page (diagrams, trees, diffs, mockups) and opens it in your browser, live-reloading as Claude edits it |

## Install

From the root of dev-utils:

```sh
skills/install.sh             # links every skill
skills/install.sh visualize   # links only the skills named
```

Each skill folder is linked into `~/.claude/skills` (or `$CLAUDE_CONFIG_DIR/skills`), so a `git pull` updates it. Restart Claude Code to pick up a new skill.

It's safe to run again. A skill already linked from somewhere else, or installed as a plain folder with different files, is left alone with a warning. A plain folder whose files match this one exactly is replaced by the link. If you move this folder, run the installer again and it repoints the links.

## daily-todo

Edits your todo list for today, the checklist in your Obsidian daily note, from any project. Ask in plain words, with no slash command:

- "add *review Moka's PR* to my todos"
- "tick off the audit log"
- "move the YALE tasks to the top"
- "what's left today?" or "what did I have on Friday?"

Claude makes sure today's note exists, reads it, and changes only the lines you named, so the note can stay open in Obsidian while it works. Ticking a task off or adding one at the end is a single CLI call. Rewording, moving or removing rewrites the whole note.

It runs everything through `obsidian-daily-todo cli`, so install [obsidian-daily-todo](../obsidian-daily-todo/) first. Its installer links this skill too, so `skills/install.sh daily-todo` is only needed to relink it.

## visualize

Type `/visualize <topic>`. It's `/show-me` for the browser: Claude picks the views that explain the topic (pseudocode, call trees, Mermaid diagrams, diffs, mockups), writes them into one page, and opens it. It's never published anywhere unless you ask.

- Pages are saved in `~/.cache/visualize/<project>-<topic>.html`.
- `serve.py` serves them at `http://127.0.0.1:4747`. The first run starts the server in the background and later runs reuse it.
- An open tab reloads itself when its file changes, so follow-up questions update the page you're already looking at.
- Set `VISUALIZE_PORT` or `VISUALIZE_DIR` to change the port or the pages folder.
- Stop the server with `pkill -f visualize/serve.py`.

It needs `python3` (standard library only). The page loads Mermaid from a CDN.

## Adding a skill

Give it a folder named after the skill, with:

- `SKILL.md`, whose `name:` matches the folder name.
- Any scripts it uses. Refer to them as `~/.claude/skills/<name>/<file>`, the path the installer links.

Then add a row to the table above.
