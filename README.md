# Everforest for Emacs

[![Emacs 29.1+](https://img.shields.io/badge/Emacs-29.1%2B-A7C080?logo=gnu-emacs&logoColor=2D353B)](#requirements)
[![License: MIT](https://img.shields.io/badge/license-MIT-A7C080.svg)](LICENSE)

**A six-variant, palette-faithful port of [Everforest](https://github.com/sainnhe/everforest) for Emacs 29.1+.**

Everforest is a green-based, warm-toned, intentionally low-contrast color scheme. This port treats it as an Emacs theme family rather than a Vim highlight translation: the palette lives in one place, faces are built through Emacs' inheritance model, and the display-specific details (`:extend`, TTY color approximation, transparency, italics) are handled explicitly.

![Everforest for Emacs — six variants](preview.png)

*Design preview generated from the real palette and face mapping; not an Emacs screenshot.*

## Highlights

- **Six first-class Custom themes** — `dark` / `light` × `hard` / `medium` / `soft`.
- **No hard-coded face colors** — a single 27-color palette per variant; every face spec references a palette key.
- **Emacs-native inheritance** — `org-level-N` inherits `outline-N`, `compilation-error` inherits `error`, `term-color-*` inherits `ansi-color-*`, `diff-hl-*` inherits `diff-*`.
- **Rendering-aware** — `:extend` for full-width stripes, `:distant-foreground` for selections, no `:inverse-video`, no font-family overrides; heights preserve Emacs defaults.
- **Nearly 500 faces** covering built-ins, Magit, Vertico/Corfu/Company, Consult, Markdown, Treemacs, Doom Modeline, and more.
- **Tested** — 16 ERT tests, palette values checked against upstream, zero byte-compile warnings.

## Requirements

- Emacs **29.1** or newer. Developed and tested on Emacs 31.1.
- No external packages at runtime.

## Installation

Clone the repository somewhere on your machine:

```sh
git clone <repo-url> ~/.emacs.d/site-lisp/everforest
```

### Manual

Option A — register the theme directory and load a variant:

```elisp
(add-to-list 'custom-theme-load-path
             (expand-file-name "~/.emacs.d/site-lisp/everforest"))
(load-theme 'everforest-dark-medium t)
```

Option B — load the entry point, which registers the theme directory for you:

```elisp
(add-to-list 'load-path (expand-file-name "~/.emacs.d/site-lisp/everforest"))
(require 'everforest)
(everforest-theme-load 'medium 'dark t)
```

### use-package

```elisp
(use-package everforest
  :load-path "~/.emacs.d/site-lisp/everforest"
  :init
  ;; Options are read when a theme is defined, so set them before loading.
  (setq everforest-theme-italic-comments t
        everforest-theme-italic-keywords nil)
  :config
  (load-theme 'everforest-dark-medium t))
```

### As a package

If you install the repository with `package-vc`, straight, or another package manager, its autoloads register the theme directory in `custom-theme-load-path`. No manual path setup is needed:

```elisp
(load-theme 'everforest-dark-medium t)
```

If your package manager does not generate autoloads, `(require 'everforest)` performs the same registration.

## Usage

```elisp
(load-theme 'everforest-dark-medium t)
```

| Command | Purpose |
| --- | --- |
| `M-x load-theme` | Load any of the six theme symbols directly. |
| `M-x everforest-theme-load` | Pick family and contrast interactively. Disables other Everforest variants first. |
| `M-x theme-choose-variant` | Cycle through the six variants using the themes' `:family` property. |
| `M-x everforest-theme-reload` | Re-read options and palette overrides, then re-apply the active variant. |

Themes are named `everforest-{dark,light}-{hard,medium,soft}`. All six are independent Custom themes and can also be selected from `M-x customize-themes`.

### Which variant?

| Variant | Background | Description |
| --- | --- | --- |
| `everforest-dark-hard` | `#272E33` | Deepest background, highest contrast |
| `everforest-dark-medium` | `#2D353B` | Upstream default; recommended starting point |
| `everforest-dark-soft` | `#333C43` | Lighter, softer dark background |
| `everforest-light-hard` | `#FFFBEF` | Brightest light background |
| `everforest-light-medium` | `#FDF6E3` | Upstream light default |
| `everforest-light-soft` | `#F3EAD3` | Softest light background |

## Configuration

| Option | Default | Description |
| --- | --- | --- |
| `everforest-theme-italic-comments` | `t` | Italicize comments and docstrings. |
| `everforest-theme-italic-keywords` | `nil` | Italicize keywords and preprocessor directives. |
| `everforest-theme-italic-strings` | `nil` | Italicize string literals. |
| `everforest-theme-transparent-background` | `nil` | Leave `default`, `fringe`, and `line-number` backgrounds unpainted. |
| `everforest-theme-override-colors` | `nil` | Alist of palette keys to color strings. |

### Example

```elisp
(setq everforest-theme-italic-keywords t
      everforest-theme-italic-strings t)

;; Warm the background up and use a different green.
(setq everforest-theme-override-colors
      '((bg0   . "#2b2f31")
        (green . "#9fbf73")))

(load-theme 'everforest-dark-soft t)
```

Override keys are palette symbols: `bg0`, `bg-dim`, `bg-visual`, `bg-red`, `fg`, `red`, `green`, `grey1`, `statusline1`, and so on. Unknown keys are ignored with a warning.

Options and palette overrides are read when a theme is defined. After changing them:

```text
M-x everforest-theme-reload RET
```

### Transparent background

```elisp
(setq everforest-theme-transparent-background t)
(load-theme 'everforest-dark-medium t)

;; For a translucent GUI frame (where supported):
(set-frame-parameter nil 'alpha-background 90)
```

`default`, `fringe`, and `line-number` stop painting their backgrounds; the mode line and tab bar keep theirs, matching upstream `g:everforest_transparent_background = 1`. In a terminal, transparency comes from the terminal emulator.

## Contrast

Contrast is computed with the WCAG 2.x relative-luminance formula. "Body" is `fg` on `bg0`, "comments" is `grey1` on `bg0`, "line numbers" is `grey0` on `bg0`, and "dimmest accent" is the lowest-contrast of the seven syntax accents.

| Variant | `bg0` | Body | Comments | Line numbers | Dimmest accent |
| --- | --- | ---: | ---: | ---: | ---: |
| `dark-hard` | `#272E33` | 8.15 | 4.24 | 3.54 | 5.02 |
| `dark-medium` | `#2D353B` | 7.38 | 3.84 | 3.21 | 4.55 |
| `dark-soft` | `#333C43` | 6.65 | 3.46 | 2.89 | 4.10 |
| `light-hard` | `#FFFBEF` | 5.40 | 2.67 | 2.17 | 2.21 |
| `light-medium` | `#FDF6E3` | 5.18 | 2.56 | 2.08 | 2.12 |
| `light-soft` | `#F3EAD3` | 4.66 | 2.30 | 1.88 | 1.91 |

**This is intentional.** Everforest is designed for comfortable long sessions, and the light family deliberately sits below WCAG AA for accents and comments. If you need higher contrast, start with `dark-hard` or override `grey0`/`grey1` (or the accent keys) through `everforest-theme-override-colors`.

## Design

### Palette as data

`everforest-themes.el` defines the background palette per family/contrast and the accent palette per family. Face specifications reference palette keys, never hex strings. The test suite walks every variant's `theme-settings` and fails if a face uses a color outside its palette.

### Inheritance instead of duplication

Emacs faces already form an inheritance graph; the theme only colors the base nodes:

- `org-level-1` … `org-level-8` inherit `outline-1` … `outline-8`, so Org headings follow without overriding Org's own height/font settings.
- `compilation-error` / `warning` / `info` inherit `error` / `warning` / `success`.
- `term-color-*` inherits `ansi-color-*`, so terminal ANSI colors are defined once.
- `diff-hl-insert` / `diff-hl-delete` inherit `diff-added` / `diff-removed`.
- `completions-annotations` gets the comment color plus italic; Marginalia and friends inherit it automatically.

### Emacs-specific rendering

- **`:extend t`** on `region`, `hl-line`, `diff-*`, `smerge-*`, `org-block`, Magit section highlights, `vertico-current`, and `corfu-current`, so backgrounds span the window instead of stopping at the last character.
- **`:distant-foreground`** on `region`: if a syntax color is too close to the selection background, Emacs falls back to the default foreground.
- **TTY colors**: face specs use the plain `(t ...)` display class. Emacs' `tty-color-approximate` maps the palette to the user's actual terminal, which is more reliable than hard-coding a 256-color table. Truecolor terminals use the values directly.
- **No `:inverse-video`** anywhere; `which-key-special-key-face` is red/bold instead of inverted.
- **Flat chrome**: no 3D `:box` on the mode line or tab bar. The only box is `help-key-binding`'s subtle outline.
- **No font overrides**: font families are untouched, and the `:height` values that remain preserve Emacs defaults (`tab-line` 0.9, Info titles 1.2, inlay hints 0.8).
- **Background mode** stays automatic (`frame-background-mode` nil); Emacs derives dark/light from the default face.

### Deliberate differences from the Vim theme

| Area | Upstream Vim | This port | Rationale |
| --- | --- | --- | --- |
| Strings | Classic green; tree-sitter aqua | Green | Emacs has one `font-lock-string-face`. |
| Variables | tree-sitter uses the default foreground | Blue | Matches classic `Identifier`; Emacs has a dedicated variable face. |
| Org headings | Not applicable | Accent ramp: orange → yellow → green → aqua → blue → purple → red → grey2 | Useful hierarchy for Org; override `outline-*` if you prefer one color. |
| PmenuSel / TabLineSel | Green background | Same | Faithful to upstream; override the faces if too loud. |

## Supported packages

**Built-in:** `font-lock`/tree-sitter, Org + outline + agenda, Dired, Eshell, Info, help, compilation, diff/smerge/ediff, Flymake, Eglot, Flyspell, hl-line, display-line-numbers, show-paren, isearch, tab-bar, tab-line, header-line, mode-line, minibuffer/completions, Customize/widget, term/ansi-color, whitespace.

**Third-party:** `magit`, `diff-hl`, `git-gutter`, `flycheck`, `vertico`, `corfu`, `company`, `consult`, `which-key`, `markdown-mode`, `treemacs`, `vundo`, `dashboard`, `doom-modeline`, `elfeed`, `vterm`, `rainbow-delimiters`, `highlight-indent-guides`, `helpful`.

Marginalia and Embark mostly inherit base faces (`completions-annotations`, `success`, `highlight`, `match`) and need no dedicated definitions.

## API

```elisp
;; Full palette for the current frame's family, medium contrast.
(everforest-theme-palette)

;; Specific variant.
(everforest-theme-palette 'light 'soft)

;; Single color.
(everforest-theme-color 'green 'dark 'medium)   ; => "#A7C080"

;; All six theme symbols, in palette order.
(everforest-theme-list)

;; Load with variant validation and sibling cleanup.
(everforest-theme-load 'medium 'dark t)

;; Re-apply the active variant after changing options.
(everforest-theme-reload)
```

`everforest-theme-palette` includes `everforest-theme-override-colors`. To read the untouched upstream palette, bind it to nil:

```elisp
(let ((everforest-theme-override-colors nil))
  (everforest-theme-color 'bg0 'dark 'hard))
```

## Development

```sh
make compile   # byte-compile; must be warning-free
make test      # 16 ERT tests
make all       # compile + test
```

The tests cover:

1. every upstream background/foreground value;
2. the documented contrast envelope;
3. every face color belonging to the variant's palette;
4. loading all six variants, correct default faces, no duplicate faces;
5. theme metadata, family discovery, `theme-choose-variant`, and sibling cleanup;
6. italic options, transparency, overrides, the public API, and reload behavior.

Regenerate the preview (requires Python + Pillow):

```sh
make preview PYTHON=/path/to/python-with-pillow
```

The renderer uses Menlo on macOS; adjust `FONT_MENLO` at the top of [`tools/render-preview.py`](tools/render-preview.py) elsewhere. The output is a design mockup, not a screenshot.

## FAQ

**Why is the light theme so low-contrast?**  
It is upstream's design goal, not a porting bug. See the [contrast table](#contrast); use `dark-hard` or color overrides if you need more separation.

**Why are strings green instead of tree-sitter's aqua?**  
Emacs uses one `font-lock-string-face` for both classic and tree-sitter highlighting. Green preserves the classic Everforest look; aqua stays reserved for constants and macros.

**My option changes have no effect.**  
Options are read at theme definition time. Run `M-x everforest-theme-reload`, or unload and reload the theme.

**Does it implement `g:everforest_dim_inactive_windows`?**  
No. Emacs has no per-window dimming face; packages such as `dimmer` provide that behavior.

**Can I use it without installing all the third-party packages?**  
Yes. Faces for absent packages are simply stored and applied when the package is loaded. There are no runtime dependencies.

## Contributing

- Keep face definitions palette-driven; do not introduce raw hex strings in `everforest-theme--face-specs`.
- If you change a palette value, update `everforest-theme-test--backgrounds` / `--foregrounds` and the README contrast table.
- `make compile` must be warning-free and `make test` must pass.
- Prefer `:inherit` over duplicating colors when a face already inherits the right base.

## Credits

- Palette, original design, and Vim/Neovim theme: [Sainnhe Park](https://github.com/sainnhe/everforest), MIT.
- Emacs port and tests: Everforest Emacs contributors.

## License

MIT. See [LICENSE](LICENSE).
