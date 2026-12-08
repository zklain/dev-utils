# obsidian-daily-todo

Starts each day's todo list in Obsidian for you. Every morning it creates today's daily note and copies in every task you didn't finish in your last daily note, so Monday picks up Friday's leftovers.

```sh
obsidian-daily-todo/install.sh                              # asks for your vault and a time, then sets it all up
obsidian-daily-todo/install.sh --vault NOTUM --time 07:30   # the same, without asking
```

After that it runs on its own: at login, and every day at the time you picked (06:00 by default). A Mac that's asleep then runs it when it wakes. It goes through the [Obsidian CLI](https://help.obsidian.md/cli), and starts Obsidian in the background if it's closed.

## What gets copied

From your most recent earlier daily note, each open task (a checklist line whose box isn't `[x]`, `[-]` or `[>]`) with everything indented under it:

```markdown
- [x] YALE: H5 fix                         not copied
- [ ] YALE: Versionning                    copied

- [ ] 1 Password:                          copied, with its sub-bullets
    - docs for connecting op to terminal
- [ ] Time tracking - some cli tool, ...   copied, with the wrapped line
  task
```

Blank lines between groups are kept. Done tasks, headings and other text stay behind. Nothing is removed from the earlier note.

If today's note already has anything in it, it's left alone, so running it again is safe. An empty one, e.g. made by opening today's daily note in Obsidian first, is filled in.

## Commands

```sh
obsidian-daily-todo                 # create today's note (same as `new`)
obsidian-daily-todo new --dry-run   # show what it would write, change nothing
obsidian-daily-todo cli <args>      # run `obsidian <args>` against your vault
```

## Editing from Claude Code

The installer also links the `daily-todo` skill. In any project, ask Claude things like "add *review Moka's PR* to my todos", "tick off the audit log" or "what's left today?", and it edits the note through the CLI.

## Settings and logs

- Settings: `~/.config/obsidian-daily-todo/config` (`vault=`, `time=`). Run `install.sh` again to change them; `OBSIDIAN_DAILY_TODO_VAULT` overrides the vault for one run.
- Log of the morning runs: `~/Library/Logs/obsidian-daily-todo.log`.
- Stop the morning runs with `install.sh --uninstall`.

It needs macOS, `python3`, and Obsidian 1.12 or later with the CLI turned on (Settings → General → Command line interface). Daily notes must be named `YYYY-MM-DD`, Obsidian's default.
