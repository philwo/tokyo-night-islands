# Tokyo Night Islands

Agent and maintainer guide for this repository.

## Architecture

- Master theme files live under `src/main/resources/themes/`:
  - `tokyo-night.theme.json`: Night UI theme (`parentTheme: "Islands Dark"`).
    Overrides only colors and lets JetBrains maintain structural Islands
    styling (rounded islands, spacing, component geometry).
  - `tokyo-night.xml`: Night editor color scheme (`parent_scheme="Darcula"`),
    mapped from Tokyo Night by enkia (VS Code) and `tokyonight.nvim` by folke.
- Derived variants (`tokyo-night-storm.*`, `tokyo-night-moon.*`,
  `tokyo-night-day.*`, `tokyo-night-light.*`) are generated from the Night
  master files by `scripts/gen_variants.py`.
  - Always edit the Night master files and/or `scripts/gen_variants.py`, then
    run `python3 scripts/gen_variants.py`. Never hand-edit generated variants.
  - CI runs `python3 scripts/gen_variants.py && git diff --exit-code` to
    enforce that generated files stay in sync.
  - `gen_variants.py` uses single-pass regex substitution anchored after `#`
    or `value="` so replacement values cannot cascade into later keys.
  - `FileColor.*` and diff overlay backgrounds are derived via `blend()`
    (rounding half-up to match `tokyonight.nvim` 4.0) instead of hand-mapped
    hexes.

## JetBrains platform constraints and gotchas

- **Islands compatibility:** Islands child themes require 2025.3+ (`sinceBuild
  = "253"`, open-ended `untilBuild`). Dark variants inherit from
  `Islands Dark` / `Darcula`; light variants (Day, Light) inherit from
  `Islands Light` / `Default`.
- **Wildcard `"*"` background trap:** Setting `"background"` under `"*"` in
  `ui` overrides explicit parent keys whose names end in `background`. Any
  chrome key that should use the frame color (such as
  `ToolWindow.Stripe.background`, `MainWindow.background`,
  `MainToolbar.background`, `StatusBar.background`) must be overridden
  explicitly or the island margins and rounded corners disappear.
- **Frame vs. island contrast:** Night uses `#101014` for the window frame
  against `#1a1b26` islands (~1.11:1, below the 1.20:1 Islands guideline).
  This is an intentional tradeoff for Tokyo Night palette fidelity.
- **Selected tab pills:** `EditorTabs.underlinedTabBackground` (`bgSelection`)
  and `inactiveUnderlinedTabBackground` (`bgHighlight`) provide visible pill
  fills matching the bundled Islands themes.
- **Default scheme `SELECTION_FOREGROUND`:** The bundled `Default` scheme sets
  `SELECTION_FOREGROUND` to `ffffff`, which paints selected text white in
  `Default`-parented light schemes and strips syntax colors. Keep the explicit
  empty-value reset `<option name="SELECTION_FOREGROUND" value=""/>` in
  `tokyo-night.xml` so all five schemes inherit it.
- **Attribute overrides replace, not merge:** Overriding an entry under
  `<attributes>` in an XML color scheme replaces the parent's entire
  `TextAttributes` object.
  - Always specify `ERROR_STRIPE_COLOR` on overridden diagnostic, TODO,
    search, caret-usage, diff, and breakpoint attributes, or their scrollbar
    ticks disappear.
  - Always specify `BACKGROUND` alongside `FOREGROUND` on `CONSOLE_*_OUTPUT`
    ANSI keys, and keep the 16 `BLOCK_TERMINAL_*` keys plus
    `BLOCK_TERMINAL_DEFAULT_FOREGROUND`/`BACKGROUND` in sync for the reworked
    2025+ terminal engine.
- **Editor scroll bars:** UI theme `ScrollBar.*` keys only style scroll bars
  outside the editor. Editor scroll bars resolve `ScrollBar.*` `ColorKey`s
  from the editor XML scheme and fall back to a hardcoded neutral gray if
  omitted, so both `.theme.json` and `.xml` must define the `ScrollBar.*`
  key sets.
- **Parent-scheme neutral-gray/green leaks:** Explicitly style
  `BREADCRUMBS_*`, `STICKY_LINES_*`, `DIFF_SEPARATORS_BACKGROUND`, and
  `INJECTED_LANGUAGE_FRAGMENT` in `tokyo-night.xml` so Darcula/Default
  surfaces do not bleed through.
- **Go plugin overrides:** The Go plugin's `GoDarcula.xml` takes precedence
  over `DEFAULT_*` when `parent_scheme="Darcula"`. Explicit `GO_*` overrides
  at the bottom of `tokyo-night.xml` prevent Darcula colors from leaking into
  Go function calls, packages, and builtins.
- **Inspecting parent themes:** Bundled Islands themes live at
  `themes/islands/ManyIslandsDark.theme.json` and `ManyIslandsLight.theme.json`
  inside the IDE's `lib/intellij.platform.ide.impl.jar`.

## Build and verification

```bash
python3 scripts/gen_variants.py
./gradlew buildPlugin verifyPluginProjectConfiguration verifyPluginStructure
./gradlew verifyPlugin
```

- `buildPlugin` writes the installable zip to `build/distributions/`. The jar
  bundles `LICENSE` (Apache 2.0) and `NOTICE` under `META-INF/`.
- `runIde` launches a sandboxed IntelliJ IDEA 2025.3 with the plugin loaded.
- Headless install into a local JetBrains IDE (while the IDE is stopped):
  unzip `build/distributions/tokyo-night-islands-<ver>.zip` into
  `~/.local/share/JetBrains/<Product><Version>/`.

## Marketplace checklist

- Required assets: 40x40 `pluginIcon.svg` and `pluginIcon_dark.svg` under
  `src/main/resources/META-INF/`, screenshots for all variants (uploaded in
  the Marketplace admin Media section), vendor URL, source repository link,
  and unofficial-port notice in `plugin.xml` and `README.md`.
- Tags: set `User Interface` and `Editor Color Schemes` (the `Theme` tag is
  assigned automatically from `themeProvider` extensions).
- Author-side signing is not required for Marketplace uploads; JetBrains signs
  published builds.

## Automated screenshots (KDE Plasma / KWin + GoLand)

Scripts under `scripts/screenshots/` recapture uniform 1920x1200 screenshots
for all five variants on Linux with KDE Plasma (`qdbus6`, `spectacle`,
ImageMagick `magick`):

```bash
./scripts/screenshots/capture-all.sh /path/to/sample-go-project
```

How it works and key IDE quirks it handles:

1. Backs up GoLand's `options/` (`window.state.xml`, `recentProjects.xml`,
   `colors.scheme.xml`, `laf.xml`, `settingsSync.xml`) and the target
   project's workspace files, restoring them automatically on exit.
2. Temporarily sets `syncEnabled="false"` in `settingsSync.xml` while cycling
   variants; otherwise JetBrains Settings Sync reverts `laf.xml` and
   `colors.scheme.xml` on startup and pushes temporary theme switches to the
   cloud.
3. Snapshots and replays both `<project>/.idea/workspace.xml` and
   `~/.config/JetBrains/<GoLandDir>/workspace/<ProjectId>.xml` (where GoLand
   2026.3 stores `FileEditorManager`, `ProjectView`, and `ToolWindowManager`
   state) so every variant has the exact same open file, scroll position, and
   Project tree state.
4. Pins the frame to `1280x800` in both `window.state.xml` and
   `recentProjects.xml`, launches GoLand with no arguments (passing a file
   opens light-edit mode), and waits for the project to finish loading in
   `idea.log` (`exit dumb mode [<project>]` / `Registered project '<project>'`).
5. Runs a KWin script via `qdbus6` to un-maximize, resize to `1280x800`
   logical pixels, and focus GoLand, then captures via `spectacle -a -b -n`
   and center-crops the window shadow to `1920x1200` (at 1.5x display scale).
