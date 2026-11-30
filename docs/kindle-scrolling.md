# Vertical chapter lists

The Kindle fork replaces chapter-list pagination with vertical swipe/drag browsing and a right-side scrollbar. The title stays visible. Normal taps and long presses retain the upstream chapter actions; rebuilding download/read status retains the visible chapter and offset. Returning from the reader can reveal its chapter explicitly.

## Verification

- LuaJIT suite: 1,932 passing tests; lint: no warnings or errors; l10n and release payload checks passed.
- Kindle Colorsoft, KOReader runtime v2026.07.1: rendered a real 80-chapter list with no bottom page selector or overlapping rows.
- A synthesized north-swipe delivered through the menu's normal gesture dispatch changed its native scroll offset by the requested distance. Scrolled tap/hold targeting and status-refresh position were checked on the device without performing download/read mutations.
- Framebuffer captures were visually inspected. Personal manga names and screenshots remain outside the public repository.

This evidence covers synthetic gesture delivery and the actual device render. Physical finger motion quality is left for the user's hands-on check. Other menus retain their existing paging; this change does not redesign the reading view or modify server behavior.

## Upstream updates

Keep `upstream` pointed at `https://github.com/LK4D4/suwayomi.koplugin.git` and `origin` at this fork. Preserve the existing `suwayomi.koplugin` folder name so settings remain compatible. Re-run repository checks and the device gesture/refresh checks when updating KOReader or upstream menu APIs.
