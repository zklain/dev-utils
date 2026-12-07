---
name: visualize
description: Like /show-me, but builds one local HTML page and serves it in the browser with live reload.
disable-model-invocation: true
---

Help the user understand the current topic of conversation visually, in one local HTML page served in their browser. The page stays a local file; publish it as an artifact only when the user asks (then `publish_files` with the page as `index.html`).

## Steps

1. **Pick the views.** Choose the smallest set that makes the key point clear:
   - **pseudocode** for logic or an algorithm
   - **call tree** for runtime control flow
   - **component tree** for UI structure, with the state and module boundaries that matter
   - **file tree** (shallow) for file responsibility or a broad refactor
   - **Mermaid** for component interaction, control flow, or data flow
   - **diff** when the point is what changes and the surrounding shape already exists; match its shape to the topic (component, file layout, call tree, state)
   - **full code block** when most of it is new, when omitted context would hide ownership or order, or when the user needs a copyable target shape
   - **mockup, side-by-side state comparison, infographic, or short slide deck** when the point is visual or too dense for Mermaid

   Done when every chosen view answers part of the user's current question or resolves the current discussion point, and any view that only decorates is cut.

2. **Write the page** to `~/.cache/visualize/<project>-<topic>.html` (kebab-case; `<project>` is the repo's directory name). One self-contained file: inline CSS and JS, CDN scripts allowed.
   - Place each view next to the short text it supports. Lead with the visual; keep prose brief.
   - Keep only the calls, files, props, states, and boundaries the question needs.
   - Use real labels, names, paths, and data from the conversation and codebase.
   - When the topic is the product's UI, match its colors, type, spacing, and components. Otherwise use a clean neutral style with light and dark via `prefers-color-scheme`.
   - Lay out for both desktop and mobile widths.
   - Trees, pseudocode, and code go in `<pre>` blocks. Diffs get a tinted background per line: green for `+`, red for `-`.
   - Mermaid: put each diagram in `<pre class="mermaid">` and load it with
     ```html
     <script type="module">
       import mermaid from 'https://cdn.jsdelivr.net/npm/mermaid@11/dist/mermaid.esm.min.mjs'
       mermaid.initialize({ startOnLoad: true, theme: matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'default' })
     </script>
     ```

   Done when the file holds every view from step 1.

3. **Serve and open it:**
   ```
   python3 ~/.claude/skills/visualize/serve.py ~/.cache/visualize/<project>-<topic>.html
   ```
   This starts a server on `http://127.0.0.1:4747` (once; later calls reuse it), opens the page in the browser, and prints the URL. The open tab reloads itself whenever the file changes. Done when the URL is printed.

4. **Check it renders** when the page uses Mermaid or other JS: take one agent-browser screenshot of the URL into the scratchpad. Fix any Mermaid parse error, blank region, or overflow; the user's tab picks up each fix by itself.

5. **Reply** with the URL and one or two lines on what the page shows. For follow-up questions on the same topic, edit the same file in place rather than starting a new page.
