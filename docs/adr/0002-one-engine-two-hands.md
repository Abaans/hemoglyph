# 2. One engine under the command and the studio

Status: accepted, 2026-12

The command and the studio both call `engine/` and `store/`. Neither has drawing code of its own, and the studio saves nothing the command cannot read.

The engine has no capabilities: it cannot open a file, read a clock or start a thread. The same recipe therefore gives the same bytes on every machine.

The studio watches its files. When an agent applies a recipe, the window follows. That needs no server and no protocol. When there is unsaved work in the window, it says so instead of reloading.
