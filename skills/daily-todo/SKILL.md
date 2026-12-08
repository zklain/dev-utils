---
name: daily-todo
description: Read and edit the user's todo list for today, a checklist in their Obsidian daily note. Use when the user wants to add a todo, check one off, reword, move or remove todos, or see what's left today or on an earlier day.
---

The user's todos live in today's Obsidian daily note: a plain markdown checklist (`- [ ] task`, `- [x] done`), with blank lines between groups and sometimes indented lines under a task. Every change goes through the Obsidian CLI, wrapped by `obsidian-daily-todo cli <args>`, which targets the user's vault and starts Obsidian if it's closed. The user may have the note open in Obsidian while you work, so change only what they asked for and keep everything else as it is.

## Steps

1. **Make sure today's note exists**: run `obsidian-daily-todo new`. It does nothing when the note already has content; otherwise it creates it with the open tasks from the last daily note.

2. **Read the note with line numbers**: `obsidian-daily-todo cli daily:read | cat -n`. Read it again right before every change: line numbers shift when the user edits in Obsidian. Done when you have matched each task the user named to one line; if a name fits two lines, ask which.

3. **Make the change** with the narrowest command that does it:

   | Change | Command |
   | --- | --- |
   | Check off | `obsidian-daily-todo cli task daily line=<n> done` |
   | Reopen | `obsidian-daily-todo cli task daily line=<n> todo` |
   | Add at the end | `obsidian-daily-todo cli daily:append content="- [ ] <task>"` |
   | Anything else: reword, remove, move, add into a group, add sub-items | Rewrite the whole note, below |

   **Rewriting the note**: take the text from step 2, change only the lines the request is about, and write it back with `obsidian-daily-todo cli create path="$(obsidian-daily-todo cli daily:path)" overwrite content="<whole note>"`. Real newlines in the quoted content are fine. The CLI turns the two-character sequences `\n` and `\t` into a newline and a tab; if a line holds one literally (a Windows path, say), tell the user it can't be written back intact and leave that line as it is.

   New todos are `- [ ] <text>`, written the way the user put them.

4. **Check the result**: `obsidian-daily-todo cli daily:read`, and show the user the lines you changed. Done when every requested change is there and every other line matches step 2.

## Other days

Daily notes are `<folder>/YYYY-MM-DD.md`; `obsidian-daily-todo cli daily:path` shows the folder. Read one with `obsidian-daily-todo cli read path=<folder>/2026-12-04.md`, and edit it the same way, with `path=` in place of `daily`.
