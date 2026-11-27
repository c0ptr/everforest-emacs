;;; everforest-themes.el --- Core of the Everforest theme family -*- lexical-binding: t; -*-

;; Copyright (C) 2026  Everforest Emacs contributors

;; Author: Everforest Emacs contributors
;; Maintainer: Everforest Emacs contributors
;; Keywords: faces, theme, convenience
;; Version: 0.1.0
;; Package-Requires: ((emacs "29.1"))

;; This file is not part of GNU Emacs.

;;; Commentary:

;; This library is the engine behind the Emacs port of Sainnhe Park's
;; Everforest color scheme <https://github.com/sainnhe/everforest>.
;;
;; Everforest is a green-based, warm-toned palette with deliberately
;; soft contrast.  It is not a "high contrast" theme: many of its
;; syntax and UI colors sit below WCAG AA on purpose, so that long
;; editing sessions under warm or dimmed displays stay comfortable.
;; The port keeps the upstream colors untouched; contrast data and the
;; rationale are documented in the project README.
;;
;; The package follows the usual Emacs theme architecture:
;;
;;   * This file owns the palette, the user options, and the single
;;     source of truth for every face specification.
;;
;;   * `everforest-dark-hard-theme.el' and its siblings are thin
;;     declarations.  Each one calls `deftheme' (with `:family' and
;;     `:kind' properties, so `M-x theme-choose-variant' can cycle the
;;     six variants), delegates the face work to
;;     `everforest-theme--define', and ends with `provide-theme'.
;;
;;   * Faces inherit from core faces wherever possible instead of
;;     hard-coding colors twice.  This is what makes the theme compose
;;     with packages that follow Emacs' face conventions: `org-level-N'
;;     inherits `outline-N', `compilation-error' inherits `error',
;;     `term-color-red' inherits `ansi-color-red', and so on.  Only the
;;     foundational face is given a color here.
;;
;; Rendering notes (see README for the long version):
;;
;;   * Face specs use the plain `(t ...)' display class, so Emacs can
;;     degrade the 24-bit palette to whatever the terminal supports.
;;     Emacs' `tty-color-approximate' does a better job than a hard-coded
;;     256-color table, and it adapts to a user's terminal palette.
;;
;;   * `:extend' is used for faces that paint a stripe across a window
;;     (region, hl-line, diff lines, org blocks, magit sections), which
;;     avoids the "background stops at the last character" artefact.
;;
;;   * `:distant-foreground' is set on the selection face so that text
;;     whose syntax color happens to be close to the selection background
;;     stays readable.
;;
;;   * No face sets `:inverse-video', which renders badly on terminals,
;;     and no face sets a font family or height except where the Emacs
;;     default already does (`tab-line', `help-key-binding', ...).
;;
;; The palette is defined exactly once, below, as data.  Face specs refer
;; to palette keys, not to hex strings, so a color can never drift.

;;; Code:

(defgroup everforest-theme nil
  "Everforest color scheme for Emacs."
  :group 'faces
  :prefix "everforest-theme-"
  :link '(url-link "https://github.com/sainnhe/everforest"))

;;;; User options

(defcustom everforest-theme-italic-comments t
  "Whether comments and docstrings are italicized.
The Vim port italicizes comments by default (and offers
`g:everforest_disable_italic_comment' to turn that off).  Set this
to nil if your font or terminal renders slanted text badly."
  :type 'boolean
  :group 'everforest-theme)

(defcustom everforest-theme-italic-keywords nil
  "Whether keywords and preprocessor directives are italicized.
This mirrors `g:everforest_enable_italic' in the Vim port, which is
disabled by default."
  :type 'boolean
  :group 'everforest-theme)

(defcustom everforest-theme-italic-strings nil
  "Whether string literals are italicized.
Disabled by default; some users like it for prose-heavy buffers."
  :type 'boolean
  :group 'everforest-theme)

(defcustom everforest-theme-transparent-background nil
  "Whether to leave the frame background unpainted.
When non-nil, the `default', `fringe', and `line-number' faces do
not set a background, so a terminal emulator's transparency (or a
GUI frame's `alpha-background' frame parameter) shows through.
Other UI elements, such as the mode line and the tab bar, keep
their backgrounds, mirroring `g:everforest_transparent_background'
set to 1 in the Vim port.

For a translucent GUI frame, combine this with something like:

  (set-frame-parameter nil \\='alpha-background 90)"
  :type 'boolean
  :group 'everforest-theme)

(defcustom everforest-theme-override-colors nil
  "Alist of Everforest palette colors to override.
Keys are palette symbols such as `bg0', `fg' or `green'; values are
color strings.  Overrides apply to every variant, like
`g:everforest_colors_override' in the Vim port.

For example, to warm the background up a little:

  (setq everforest-theme-override-colors
        \\='((bg0 . \"#2b2f31\") (bg1 . \"#34383a\")))"
  :type '(alist :key-type (symbol :tag "Palette key")
                :value-type (color :tag "Color"))
  :group 'everforest-theme)

;;;; Palette

;; The six variants are the Cartesian product of two families (dark,
;; light) and three contrast levels (hard, medium, soft).  Only the
;; background palette varies with the contrast level; the accent
;; foreground colors are shared by all three variants of a family.
;;
;; Values below are transcribed from
;; <https://github.com/sainnhe/everforest/blob/master/palette.md>.
;; Keep them in sync with the upstream table; the test suite checks a
;; representative sample of every row.

(defconst everforest-theme--contrasts '(hard medium soft)
  "Contrast levels supported by Everforest, from strongest to weakest.")

(defconst everforest-theme--families '(dark light)
  "Color families supported by Everforest.")

(defconst everforest-theme--variants
  '((dark hard) (dark medium) (dark soft)
    (light hard) (light medium) (light soft))
  "The six Everforest variants, as (FAMILY CONTRAST) pairs.")

(defconst everforest-theme--background-palettes
  '((dark
     (hard
      (bg-dim    . "#1E2326")
      (bg0       . "#272E33")
      (bg1       . "#2E383C")
      (bg2       . "#374145")
      (bg3       . "#414B50")
      (bg4       . "#495156")
      (bg5       . "#4F5B58")
      (bg-visual . "#4C3743")
      (bg-red    . "#493B40")
      (bg-yellow . "#45443C")
      (bg-green  . "#3C4841")
      (bg-blue   . "#384B55")
      (bg-purple . "#463F48"))
     (medium
      (bg-dim    . "#232A2E")
      (bg0       . "#2D353B")
      (bg1       . "#343F44")
      (bg2       . "#3D484D")
      (bg3       . "#475258")
      (bg4       . "#4F585E")
      (bg5       . "#56635F")
      (bg-visual . "#543A48")
      (bg-red    . "#514045")
      (bg-yellow . "#4D4C43")
      (bg-green  . "#425047")
      (bg-blue   . "#3A515D")
      (bg-purple . "#4A444E"))
     (soft
      (bg-dim    . "#293136")
      (bg0       . "#333C43")
      (bg1       . "#3A464C")
      (bg2       . "#434F55")
      (bg3       . "#4D5960")
      (bg4       . "#555F66")
      (bg5       . "#5D6B66")
      (bg-visual . "#5C3F4F")
      (bg-red    . "#59464C")
      (bg-yellow . "#55544A")
      (bg-green  . "#48584E")
      (bg-blue   . "#3F5865")
      (bg-purple . "#4E4953")))
    (light
     (hard
      (bg-dim    . "#F2EFDF")
      (bg0       . "#FFFBEF")
      (bg1       . "#F8F5E4")
      (bg2       . "#F2EFDF")
      (bg3       . "#EDEADA")
      (bg4       . "#E8E5D5")
      (bg5       . "#BEC5B2")
      (bg-visual . "#F0F2D4")
      (bg-red    . "#FFE7DE")
      (bg-yellow . "#FEF2D5")
      (bg-green  . "#F3F5D9")
      (bg-blue   . "#ECF5ED")
      (bg-purple . "#FCECED"))
     (medium
      (bg-dim    . "#EFEBD4")
      (bg0       . "#FDF6E3")
      (bg1       . "#F4F0D9")
      (bg2       . "#EFEBD4")
      (bg3       . "#E6E2CC")
      (bg4       . "#E0DCC7")
      (bg5       . "#BDC3AF")
      (bg-visual . "#EAEDC8")
      (bg-red    . "#FDE3DA")
      (bg-yellow . "#FAEDCD")
      (bg-green  . "#F0F1D2")
      (bg-blue   . "#E9F0E9")
      (bg-purple . "#FAE8E2"))
     (soft
      (bg-dim    . "#E5DFC5")
      (bg0       . "#F3EAD3")
      (bg1       . "#EAE4CA")
      (bg2       . "#E5DFC5")
      (bg3       . "#DDD8BE")
      (bg4       . "#D8D3BA")
      (bg5       . "#B9C0AB")
      (bg-visual . "#E1E4BD")
      (bg-red    . "#FADBD0")
      (bg-yellow . "#F1E4C5")
      (bg-green  . "#E5E6C5")
      (bg-blue   . "#E1E7DD")
      (bg-purple . "#F1DDD4"))))
  "Everforest background palettes, indexed by family and contrast.")

(defconst everforest-theme--foreground-palettes
  '((dark
     (fg         . "#D3C6AA")
     (red        . "#E67E80")
     (orange     . "#E69875")
     (yellow     . "#DBBC7F")
     (green      . "#A7C080")
     (aqua       . "#83C092")
     (blue       . "#7FBBB3")
     (purple     . "#D699B6")
     (grey0      . "#7A8478")
     (grey1      . "#859289")
     (grey2      . "#9DA9A0")
     (statusline1 . "#A7C080")
     (statusline2 . "#D3C6AA")
     (statusline3 . "#E67E80"))
    (light
     (fg         . "#5C6A72")
     (red        . "#F85552")
     (orange     . "#F57D26")
     (yellow     . "#DFA000")
     (green      . "#8DA101")
     (aqua       . "#35A77C")
     (blue       . "#3A94C5")
     (purple     . "#DF69BA")
     (grey0      . "#A6B0A0")
     (grey1      . "#939F91")
     (grey2      . "#829181")
     (statusline1 . "#93B259")
     (statusline2 . "#708089")
     (statusline3 . "#E66868")))
  "Everforest foreground palettes, indexed by family.")

(eval-and-compile
  (defconst everforest-theme--color-keys
    '(bg-dim bg0 bg1 bg2 bg3 bg4 bg5
      bg-visual bg-red bg-yellow bg-green bg-blue bg-purple
      fg red orange yellow green aqua blue purple
      grey0 grey1 grey2 statusline1 statusline2 statusline3)
    "Palette keys bound as local variables while building face specs."))

;;;; Palette access

(defun everforest-theme--all-themes ()
  "Return the symbols of all six Everforest themes, in palette order."
  (mapcar (lambda (variant)
            (intern (format "everforest-%s-%s"
                            (car variant) (cadr variant))))
          everforest-theme--variants))

(defun everforest-theme--register-variants ()
  "Record family metadata for variants that are not loaded yet.
`theme-choose-variant' inspects a theme's `theme-properties' before
loading it.  Generated autoloads provide this metadata for package
installs; this function covers manual installs, where only the
theme files themselves are loaded."
  (dolist (theme (everforest-theme--all-themes))
    (unless (get theme 'theme-properties)
      (put theme 'theme-properties
           (list :family 'everforest
                 :kind 'color-scheme
                 :background-mode (if (string-prefix-p "everforest-light-"
                                                       (symbol-name theme))
                                      'light
                                    'dark))))))

(defun everforest-theme--family-for-frame (&optional frame)
  "Return the Everforest family appropriate for FRAME.
FRAME defaults to the selected frame.  The result is `light' when
the frame's background mode is light, and `dark' otherwise.  Fall
back to the global `frame-background-mode' when the frame has no
explicit background mode."
  (let ((mode (or (frame-parameter frame 'background-mode)
                  frame-background-mode)))
    (if (eq mode 'light) 'light 'dark)))

(defun everforest-theme--palette (family contrast)
  "Return the Everforest palette for FAMILY and CONTRAST.
The result is an alist of palette key to hex string.  User
overrides from `everforest-theme-override-colors' are applied."
  (unless (memq family everforest-theme--families)
    (error "Unknown Everforest family: %S" family))
  (unless (memq contrast everforest-theme--contrasts)
    (error "Unknown Everforest contrast: %S" contrast))
  (let* ((backgrounds (alist-get contrast
                                 (alist-get family
                                            everforest-theme--background-palettes)))
         (foregrounds (alist-get family everforest-theme--foreground-palettes))
         (palette (copy-tree (append backgrounds foregrounds))))
    (dolist (override everforest-theme-override-colors palette)
      (let ((key (car override))
            (value (cdr override)))
        (if (assq key palette)
            (setf (alist-get key palette) value)
          (display-warning 'everforest-theme
                           (format "Ignoring unknown palette key: %S" key)))))))

(defun everforest-theme-palette (&optional family contrast)
  "Return the Everforest palette as an alist.
FAMILY is `dark' or `light' and defaults to the background mode of
the selected frame.  CONTRAST is `hard', `medium', or `soft' and
defaults to `medium'.  Values are hex strings such as \"#2D353B\".

This function is part of the public API: packages can build their
own faces from the same palette, and users can inspect it with
\\[eval-expression]."
  (everforest-theme--palette (or family (everforest-theme--family-for-frame))
                             (or contrast 'medium)))

(defun everforest-theme-color (color &optional family contrast)
  "Return the hex string for palette COLOR.
FAMILY and CONTRAST are as in `everforest-theme-palette'.  Signal
an error when COLOR is not part of the palette."
  (or (alist-get color (everforest-theme-palette family contrast))
      (error "Unknown Everforest color: %S" color)))

;;;; Face specification machinery

(defmacro everforest-theme--with-palette (palette &rest body)
  "Evaluate BODY with every Everforest color bound to its hex value.
PALETTE is evaluated once.  Inside BODY the symbols in
`everforest-theme--color-keys' are local variables, e.g. `bg0' and
`fg'.  This keeps the face specification table readable and makes
it impossible for a face to reference a color that is not in the
palette."
  (declare (indent 1) (debug t))
  (let ((pal (make-symbol "palette")))
    `(let ((,pal ,palette))
       (let ,(mapcar (lambda (color)
                       (list color `(alist-get ',color ,pal)))
                     everforest-theme--color-keys)
         ,@body))))

(defmacro everforest-theme--specs (&rest specs)
  "Expand SPECS into a list of face specifications.
Each SPEC has the form (FACE ATTRIBUTE VALUE ...), where values
are Lisp expressions evaluated at theme definition time.  The
result is suitable as the remaining arguments of
`custom-theme-set-faces'."
  (declare (indent 0) (debug t))
  (cons 'list
        (mapcar (lambda (spec)
                  `(list ',(car spec)
                         (list (list t (list ,@(cdr spec))))))
                specs)))

(defun everforest-theme--face-specs (palette family)
  "Return the face specifications for PALETTE of FAMILY.
PALETTE is an alist as returned by `everforest-theme--palette'."
  (everforest-theme--with-palette palette
    (let* ((comment-slant (if everforest-theme-italic-comments 'italic 'normal))
           (keyword-slant (if everforest-theme-italic-keywords 'italic 'normal))
           (string-slant  (if everforest-theme-italic-strings 'italic 'normal))
           (bg-default    (if everforest-theme-transparent-background
                              'unspecified
                            bg0))
           (term-black    (if (eq family 'dark) bg3 fg))
           (term-white    (if (eq family 'dark) fg bg3))
           (term-bright-black (if (eq family 'dark) grey1 term-black)))
        (ignore bg-purple)
      (everforest-theme--specs
       ;; Basic text and status faces.
       (default :background bg-default :foreground fg)
       (cursor :background fg :foreground bg0)
       (shadow :foreground grey1)
       (link :foreground blue :underline t)
       (link-visited :foreground purple :underline t)
       (button :inherit 'link)
       (error :foreground red :weight 'bold)
       (warning :foreground yellow :weight 'bold)
       (success :foreground green :weight 'bold)
       (escape-glyph :foreground yellow)
       (homoglyph :foreground orange)
       (nobreak-space :foreground grey1 :underline t)
       (nobreak-hyphen :foreground grey1)
       (glyphless-char :foreground grey0)
       (minibuffer-prompt :foreground green :weight 'bold)
       (help-key-binding :foreground orange
                         :background bg1
                         :box (list :line-width -1 :color bg3)
                         :inherit 'fixed-pitch)
       (help-argument-name :foreground aqua :inherit 'italic)

       ;; Selection, search, and matching.
       (region :background bg-visual :extend t :distant-foreground fg)
       (secondary-selection :background bg3 :extend t)
       (highlight :background bg3 :foreground fg :extend t)
       (hl-line :background bg1 :extend t)
       (isearch :background green :foreground bg0 :weight 'bold)
       (isearch-fail :background red :foreground bg0 :weight 'bold)
       (lazy-highlight :background bg-green :foreground fg)
       (match :background bg-yellow :foreground fg)

       ;; Whitespace, change tracking, and other transient highlights.
       (trailing-whitespace :background bg-red :foreground red)
       (whitespace-space :foreground bg4)
       (whitespace-hspace :foreground bg4)
       (whitespace-tab :foreground bg4)
       (whitespace-newline :foreground bg4)
       (whitespace-trailing :background bg-red :foreground red)
       (whitespace-line :background bg-yellow :foreground fg)
       (whitespace-indentation :background bg-yellow :foreground yellow)
       (whitespace-empty :background bg-yellow :foreground yellow :extend t)
       (whitespace-big-indent :background bg-red :foreground red)
       (whitespace-space-after-tab :background bg-red :foreground red)
       (highlight-changes :background bg-green)
       (highlight-changes-delete :background bg-red :strike-through t)
       (mouse :background bg3)
       (next-error-message :background bg3 :extend t)
       (isearch-group-1 :background bg-yellow :foreground fg)
       (isearch-group-2 :background bg-blue :foreground fg)
       (show-paren-match :background bg4)
       (show-paren-mismatch :background red :foreground bg0 :weight 'bold)

       ;; Frame chrome and window furniture.
       (fringe :background bg-default :foreground grey0)
       (line-number :foreground grey0)
       (line-number-current-line :background bg1 :foreground grey2)
       (line-number-major-tick :foreground orange :weight 'bold)
       (line-number-minor-tick :foreground grey2)
       (fill-column-indicator :foreground bg4)
       (vertical-border :foreground bg4)
       (window-divider :foreground bg4)
       (window-divider-first-pixel :foreground bg4)
       (window-divider-last-pixel :foreground bg4)
       (border :foreground bg3)
       (internal-border :background bg0)
       (scroll-bar :background bg1 :foreground bg4)
       (tool-bar :background bg2 :foreground fg)
       (menu :background bg2 :foreground fg)
       (tooltip :background bg2 :foreground fg :inherit 'variable-pitch)

       ;; Mode line, header line, tab bar, and tab line.
       (mode-line :background bg2 :foreground grey1)
       (mode-line-inactive :background bg1 :foreground grey0 :weight 'light)
       (mode-line-buffer-id :foreground statusline2 :weight 'bold)
       (mode-line-emphasis :foreground green :weight 'bold)
       (mode-line-highlight :background bg3 :foreground fg)
       (header-line :background bg1 :foreground grey1 :weight 'bold)
       (header-line-inactive :background bg0 :foreground grey0)
       (tab-bar :background bg1 :foreground grey1 :inherit 'variable-pitch)
       (tab-bar-tab :inherit 'tab-bar
                    :background statusline1
                    :foreground bg0
                    :weight 'bold)
       (tab-bar-tab-inactive :inherit 'tab-bar
                             :background bg3
                             :foreground grey2)
       (tab-line :background bg1
                 :foreground grey1
                 :height 0.9
                 :inherit 'variable-pitch)
       (tab-line-tab :inherit 'tab-line :background bg3 :foreground grey2)
       (tab-line-tab-current :inherit 'tab-line-tab
                             :background statusline1
                             :foreground bg0
                             :weight 'bold)
       (tab-line-tab-inactive :inherit 'tab-line-tab
                              :background bg3
                              :foreground grey2)
       (tab-line-highlight :background bg5)
       (tab-line-close-highlight :foreground red)
       ;; Font lock: the semantic core of the color scheme.
       ;;
       ;; Keywords take Everforest's red, types yellow, functions and
       ;; strings green, constants and macros aqua, identifiers blue,
       ;; preprocessor directives purple, operators orange.  These
       ;; assignments follow the upstream "Highlighting Semantics"
       ;; table so that a buffer looks familiar to a Vim/Neovim user.
       (font-lock-comment-face :foreground grey1 :slant comment-slant)
       (font-lock-comment-delimiter-face :foreground grey1 :slant comment-slant)
       (font-lock-doc-face :foreground grey1 :slant comment-slant)
       (font-lock-doc-markup-face :foreground orange)
       (font-lock-string-face :foreground green :slant string-slant)
       (font-lock-keyword-face :foreground red :slant keyword-slant)
       (font-lock-builtin-face :foreground green)
       (font-lock-function-name-face :foreground green)
       (font-lock-variable-name-face :foreground blue)
       (font-lock-type-face :foreground yellow)
       (font-lock-constant-face :foreground aqua)
       (font-lock-preprocessor-face :foreground purple :slant keyword-slant)
       (font-lock-negation-char-face :foreground orange)
       (font-lock-warning-face :foreground red :weight 'bold)
       (font-lock-regexp-grouping-backslash :foreground yellow)
       (font-lock-regexp-grouping-construct :foreground yellow)
       (font-lock-escape-face :foreground yellow)
       (font-lock-punctuation-face :foreground grey1)
       (font-lock-bracket-face :foreground fg)
       (font-lock-delimiter-face :foreground grey1)
       (font-lock-misc-punctuation-face :foreground grey1)
       (font-lock-number-face :foreground purple)
       (font-lock-operator-face :foreground orange)
       (font-lock-property-name-face :foreground blue)
       (font-lock-property-use-face :foreground blue)

       ;; Diagnostics.  Like the upstream default, errors and warnings
       ;; are marked with a colored wave underline instead of a full
       ;; background wash, which keeps the text itself readable.
       (flymake-error :underline (list :style 'wave :color red))
       (flymake-warning :underline (list :style 'wave :color yellow))
       (flymake-note :underline (list :style 'wave :color blue))
       (flymake-error-echo :foreground red :weight 'bold)
       (flymake-warning-echo :foreground yellow :weight 'bold)
       (flymake-note-echo :foreground blue :weight 'bold)
       (flymake-end-of-line-diagnostics-face :foreground grey1 :height 0.85)
       (flyspell-incorrect :underline (list :style 'wave :color red))
       (flyspell-duplicate :underline (list :style 'wave :color yellow))
       (flycheck-error :underline (list :style 'wave :color red))
       (flycheck-warning :underline (list :style 'wave :color yellow))
       (flycheck-info :underline (list :style 'wave :color blue))
       (flycheck-fringe-error :foreground red)
       (flycheck-fringe-warning :foreground yellow)
       (flycheck-fringe-info :foreground blue)
       (flycheck-error-list-error :foreground red)
       (flycheck-error-list-warning :foreground yellow)
       (flycheck-error-list-info :foreground blue)
       (flycheck-error-list-line-number :foreground grey0)
       (flycheck-error-list-column-number :foreground grey0)
       (flycheck-error-list-filename :foreground blue)
       (flycheck-error-list-highlight :background bg2 :extend t)
       (eglot-highlight-symbol-face :background bg3)
       (eglot-mode-line :foreground green :weight 'bold)
       (eglot-inlay-hint-face :foreground grey1 :height 0.8)
       (eglot-diagnostic-tag-unnecessary-face :foreground grey1)
       (eglot-diagnostic-tag-deprecated-face :foreground grey1 :strike-through t)
       (compilation-error :inherit 'error)
       (compilation-warning :inherit 'warning)
       (compilation-info :inherit 'success)
       (compilation-mode-line-exit :foreground green :weight 'bold)
       (compilation-mode-line-fail :foreground red :weight 'bold)
       (compilation-mode-line-run :foreground yellow :weight 'bold)

       ;; Diffs, merges, and version control.
       (diff-added :background bg-green :foreground green :extend t)
       (diff-removed :background bg-red :foreground red :extend t)
       (diff-changed :background bg-blue :foreground blue :extend t)
       (diff-header :background bg1 :foreground blue :extend t)
       (diff-file-header :background bg1 :foreground fg :weight 'bold :extend t)
       (diff-hunk-header :background bg1 :foreground purple :extend t)
       (diff-index :foreground grey1)
       (diff-function :foreground yellow)
       (diff-context :foreground grey1 :extend t)
       (diff-nonexistent :foreground red :weight 'bold)
       (diff-indicator-added :foreground green)
       (diff-indicator-removed :foreground red)
       (diff-indicator-changed :foreground blue)
       (diff-refine-added :background green :foreground bg0 :weight 'bold)
       (diff-refine-removed :background red :foreground bg0 :weight 'bold)
       (diff-refine-changed :background blue :foreground bg0 :weight 'bold)
       (smerge-upper :background bg-red :extend t)
       (smerge-lower :background bg-green :extend t)
       (smerge-base :background bg-yellow :extend t)
       (smerge-markers :background bg1 :foreground orange :extend t)
       (smerge-refined-added :background green :foreground bg0)
       (smerge-refined-removed :background red :foreground bg0)
       (smerge-refined-changed :background blue :foreground bg0)
       (ediff-current-diff-A :background bg-red)
       (ediff-current-diff-B :background bg-green)
       (ediff-current-diff-C :background bg-blue)
       (ediff-current-diff-Ancestor :background bg-yellow)
       (ediff-fine-diff-A :background red :foreground bg0)
       (ediff-fine-diff-B :background green :foreground bg0)
       (ediff-fine-diff-C :background blue :foreground bg0)
       (ediff-even-diff-A :background bg1)
       (ediff-even-diff-B :background bg1)
       (ediff-even-diff-C :background bg1)
       (ediff-odd-diff-A :background bg-dim)
       (ediff-odd-diff-B :background bg-dim)
       (ediff-odd-diff-C :background bg-dim)

       ;; Outline headings.  Org's `org-level-N' faces inherit
       ;; `outline-N' by default, so this one table also drives Org
       ;; headings, without touching Org's own face definitions.
       (outline-1 :foreground orange :weight 'bold)
       (outline-2 :foreground yellow :weight 'bold)
       (outline-3 :foreground green :weight 'bold)
       (outline-4 :foreground aqua :weight 'bold)
       (outline-5 :foreground blue :weight 'bold)
       (outline-6 :foreground purple :weight 'bold)
       (outline-7 :foreground red :weight 'bold)
       (outline-8 :foreground grey2 :weight 'bold)

       ;; Org.
       (org-document-title :foreground orange :weight 'bold)
       (org-document-info :foreground grey1)
       (org-document-info-keyword :foreground grey0)
       (org-block :background bg1 :extend t)
       (org-block-begin-line :background bg1 :foreground grey0 :extend t)
       (org-block-end-line :background bg1 :foreground grey0 :extend t)
       (org-code :foreground green)
       (org-verbatim :foreground aqua)
       (org-table :foreground fg)
       (org-formula :foreground yellow)
       (org-list-dt :foreground orange :weight 'bold)
       (org-quote :inherit '(org-block italic))
       (org-todo :foreground red :weight 'bold)
       (org-done :foreground green :weight 'bold)
       (org-headline-done :foreground grey1)
       (org-archived :foreground grey1)
       (org-checkbox :foreground fg :weight 'bold)
       (org-checkbox-statistics-todo :foreground red)
       (org-checkbox-statistics-done :foreground green)
       (org-date :foreground aqua)
       (org-link :inherit 'link)
       (org-footnote :foreground purple)
       (org-special-keyword :foreground grey0)
       (org-drawer :foreground grey0)
       (org-property-value :foreground grey2)
       (org-tag :foreground grey1)
       (org-priority :foreground orange :weight 'bold)
       (org-ellipsis :foreground grey0)
       (org-warning :inherit 'warning)
       (org-imminent-deadline :foreground red :weight 'bold)
       (org-upcoming-deadline :foreground yellow)
       (org-scheduled :foreground green)
       (org-scheduled-today :foreground green :weight 'bold)
       (org-scheduled-previously :foreground red)
       (org-sexp-date :foreground purple)
       (org-agenda-date :foreground blue)
       (org-agenda-date-today :foreground blue :weight 'bold)
       (org-agenda-date-weekend :foreground grey1)
       (org-agenda-structure :foreground purple :weight 'bold)
       (org-agenda-current-time :foreground grey1)
       (org-agenda-done :foreground green)
       (org-agenda-dimmed-todo-face :foreground grey1)
       (org-agenda-clocking :foreground yellow :weight 'bold)
       (org-time-grid :foreground grey0)
       ;; Dired, Eshell, Info, and Help.
       (dired-directory :foreground green :weight 'bold)
       (dired-symlink :foreground aqua)
       (dired-header :foreground purple :weight 'bold)
       (dired-broken-symlink :background red :foreground bg0 :weight 'bold)
       (eshell-prompt :foreground green :weight 'bold)
       (eshell-ls-directory :foreground green :weight 'bold)
       (eshell-ls-symlink :foreground aqua)
       (eshell-ls-executable :foreground yellow)
       (eshell-ls-archive :foreground purple)
       (eshell-ls-backup :foreground grey1)
       (eshell-ls-clutter :foreground grey1)
       (eshell-ls-missing :foreground red)
       (eshell-ls-product :foreground grey2)
       (eshell-ls-readonly :foreground grey1)
       (eshell-ls-special :foreground orange)
       (eshell-ls-unreadable :foreground red)
       (info-title-1 :foreground orange :height 1.2 :inherit 'info-title-2)
       (info-title-2 :foreground yellow :height 1.2 :inherit 'info-title-3)
       (info-title-3 :foreground green :height 1.2 :inherit 'info-title-4)
       (info-title-4 :foreground aqua :weight 'bold :inherit 'variable-pitch)
       (info-menu-header :foreground orange :weight 'bold :inherit 'variable-pitch)
       (info-node :foreground fg :weight 'bold :slant 'italic)
       (info-menu-star :foreground orange)
       (helpful-heading :foreground orange :weight 'bold)

       ;; Markdown.
       (markdown-header-face-1 :inherit 'markdown-header-face :foreground orange)
       (markdown-header-face-2 :inherit 'markdown-header-face :foreground yellow)
       (markdown-header-face-3 :inherit 'markdown-header-face :foreground green)
       (markdown-header-face-4 :inherit 'markdown-header-face :foreground aqua)
       (markdown-header-face-5 :inherit 'markdown-header-face :foreground blue)
       (markdown-header-face-6 :inherit 'markdown-header-face :foreground purple)
       (markdown-code-face :background bg1 :extend t :inherit 'fixed-pitch)
       (markdown-inline-code-face :foreground aqua :inherit 'markdown-code-face)
       (markdown-link-face :inherit 'link)
       (markdown-url-face :foreground blue :underline t)
       (markdown-list-face :foreground orange)
       (markdown-blockquote-face :foreground grey1 :inherit 'italic)
       (markdown-comment-face :foreground grey1 :inherit 'italic)
       (markdown-language-keyword-face :foreground yellow)
       (markdown-metadata-key-face :foreground grey1)
       (markdown-metadata-value-face :foreground grey2)
       (markdown-html-tag-name-face :foreground orange)
       (markdown-html-attr-name-face :foreground green)
       (markdown-html-attr-value-face :foreground yellow)
       (markdown-html-entity-face :foreground aqua)
       (markdown-reference-face :foreground grey1)
       (markdown-footnote-marker-face :foreground purple)
       (markdown-footnote-text-face :foreground grey1)
       (markdown-missing-link-face :foreground red :weight 'bold)
       (markdown-hr-face :foreground bg4)

       ;; Magit.
       (magit-section-heading :foreground orange :weight 'bold :extend t)
       (magit-section-heading-selection :foreground orange :background bg3 :extend t)
       (magit-section-secondary-heading :foreground fg :weight 'bold :extend t)
       (magit-section-highlight :background bg1 :extend t)
       (magit-section-child-count :foreground grey0)
       (magit-branch-local :foreground green)
       (magit-branch-remote :foreground aqua)
       (magit-branch-current :foreground green :weight 'bold)
       (magit-branch-remote-head :foreground aqua :weight 'bold)
       (magit-branch-upstream :foreground grey1)
       (magit-branch-warning :foreground yellow)
       (magit-tag :foreground yellow)
       (magit-head :foreground purple :weight 'bold)
       (magit-refname :foreground blue)
       (magit-refname-pullreq :foreground aqua)
       (magit-refname-stash :foreground grey1)
       (magit-refname-wip :foreground orange)
       (magit-hash :foreground grey1)
       (magit-dimmed :foreground grey0)
       (magit-filename :foreground fg)
       (magit-log-author :foreground orange)
       (magit-log-date :foreground grey1)
       (magit-log-graph :foreground grey0)
       (magit-process-ok :foreground green :weight 'bold)
       (magit-process-ng :foreground red :weight 'bold)
       (magit-mode-line-process :foreground green :weight 'bold)
       (magit-mode-line-process-error :foreground red :weight 'bold)
       (magit-signature-good :foreground green)
       (magit-signature-bad :foreground red)
       (magit-signature-untrusted :foreground yellow)
       (magit-signature-expired :foreground orange)
       (magit-signature-revoked :foreground red)
       (magit-signature-error :foreground red)
       (magit-cherry-equivalent :foreground green)
       (magit-cherry-unmatched :foreground red)
       (magit-bisect-good :foreground green)
       (magit-bisect-bad :foreground red)
       (magit-bisect-skip :foreground yellow)
       (magit-keyword :foreground aqua)
       (magit-keyword-squash :foreground purple)
       (magit-blame-heading :background bg1 :foreground orange :weight 'bold)
       (magit-blame-name :foreground blue)
       (magit-blame-date :foreground grey1)
       (magit-blame-hash :foreground grey1)
       (magit-blame-summary :foreground fg)
       (magit-blame-highlight :background bg1 :extend t)
       (magit-blame-dimmed :foreground grey1)
       (magit-diff-added :inherit 'diff-added)
       (magit-diff-added-highlight :background bg-green
                                   :foreground green
                                   :weight 'bold
                                   :extend t)
       (magit-diff-removed :inherit 'diff-removed)
       (magit-diff-removed-highlight :background bg-red
                                     :foreground red
                                     :weight 'bold
                                     :extend t)
       (magit-diff-context :foreground grey1 :extend t)
       (magit-diff-context-highlight :background bg1
                                     :foreground grey2
                                     :extend t)
       (magit-diff-file-heading :background bg1
                                :foreground fg
                                :weight 'bold
                                :extend t)
       (magit-diff-file-heading-highlight :background bg2
                                          :foreground fg
                                          :weight 'bold
                                          :extend t)
       (magit-diff-file-heading-selection :background blue
                                          :foreground bg0
                                          :weight 'bold
                                          :extend t)
       (magit-diff-hunk-heading :background bg1 :foreground purple :extend t)
       (magit-diff-hunk-heading-highlight :background bg2
                                          :foreground purple
                                          :weight 'bold
                                          :extend t)
       (magit-diff-hunk-heading-selection :background purple
                                          :foreground bg0
                                          :weight 'bold
                                          :extend t)
       (magit-diff-lines-heading :background bg1
                                 :foreground orange
                                 :weight 'bold
                                 :extend t)
       (magit-diff-lines-boundary :foreground orange)
       (magit-diff-conflict-heading :background bg1 :foreground yellow :extend t)
       (magit-diff-conflict-heading-highlight :background bg2
                                              :foreground yellow
                                              :weight 'bold
                                              :extend t)
       (magit-diff-base :background bg-yellow :foreground yellow :extend t)
       (magit-diff-base-highlight :background bg-yellow
                                  :foreground yellow
                                  :weight 'bold
                                  :extend t)
       (magit-diff-our :background bg-blue :foreground blue :extend t)
       (magit-diff-our-highlight :background bg-blue
                                 :foreground blue
                                 :weight 'bold
                                 :extend t)
       (magit-diff-their :background bg-green :foreground green :extend t)
       (magit-diff-their-highlight :background bg-green
                                   :foreground green
                                   :weight 'bold
                                   :extend t)
       (magit-diff-base-heading :background bg1 :foreground yellow :extend t)
       (magit-diff-our-heading :background bg1 :foreground blue :extend t)
       (magit-diff-their-heading :background bg1 :foreground green :extend t)
       (magit-diffstat-added :foreground green :weight 'bold)
       (magit-diffstat-removed :foreground red :weight 'bold)
       (magit-diff-whitespace-warning :background bg-red :extend t)
       (magit-diff-revision-summary :foreground fg :weight 'bold)
       (magit-diff-revision-summary-highlight :background bg2
                                              :foreground fg
                                              :weight 'bold
                                              :extend t)
       ;; Minibuffer and completion UIs.  Vertico, Corfu, and Company
       ;; all use a tinted background for the current candidate; the
       ;; strong green selection bar is Everforest's `PmenuSel'.
       (completions-common-part :foreground green)
       (completions-first-difference :foreground orange :weight 'bold)
       (completions-annotations :foreground grey1 :inherit 'italic)
       (completions-group-title :foreground grey1 :slant 'italic)
       (completions-group-separator :foreground grey0 :strike-through t)
       (vertico-current :background bg3 :foreground fg :extend t)
       (vertico-group-title :foreground grey1 :slant 'italic)
       (vertico-group-separator :foreground grey0 :strike-through t)
       (vertico-multiline :foreground grey1)
       (vertico-quick1 :foreground red :weight 'bold)
       (vertico-quick2 :foreground purple :weight 'bold)
       (corfu-default :background bg2 :foreground fg)
       (corfu-current :background statusline1 :foreground bg0 :extend t)
       (corfu-border :background bg3)
       (corfu-bar :background bg4)
       (corfu-annotations :inherit 'completions-annotations)
       (corfu-deprecated :foreground grey1 :strike-through t)
       (corfu-echo :foreground grey1)
       (corfu-quick1 :foreground red :weight 'bold)
       (corfu-quick2 :foreground purple :weight 'bold)
       (company-tooltip :background bg2 :foreground fg)
       (company-tooltip-selection :background statusline1 :foreground bg0)
       (company-tooltip-common :foreground green)
       (company-tooltip-common-selection :foreground bg0 :weight 'bold)
       (company-tooltip-annotation :foreground grey1)
       (company-tooltip-annotation-selection :foreground bg0)
       (company-tooltip-deprecated :foreground grey1 :strike-through t)
       (company-scrollbar-bg :background bg3)
       (company-scrollbar-fg :background bg4)
       (company-preview :foreground grey1)
       (company-preview-common :foreground green)
       (company-preview-search :background bg-yellow :foreground fg)
       (company-template-field :background bg3 :foreground fg)
       (consult-preview-line :background bg1 :extend t)
       (consult-preview-insertion :background bg3)
       (consult-highlight-match :background bg-yellow :foreground fg)
       (consult-highlight-mark :background bg3 :extend t)
       (consult-async-running :foreground yellow)
       (consult-async-finished :foreground green)
       (consult-async-failed :foreground red)
       (consult-async-option :foreground grey1)
       (consult-narrow-indicator :foreground purple)
       (consult-imenu-prefix :foreground grey1)
       (consult-key :foreground orange)
       (consult-help :foreground grey1)
       (which-key-special-key-face :foreground red :weight 'bold)

       ;; Terminal emulators.  The 16 ANSI colors follow the Vim
       ;; port's `g:terminal_ansi_colors': the accents become the
       ;; terminal palette, and black/white are derived from the
       ;; background palette so that TUI programs blend into the frame.
       (ansi-color-black :foreground term-black)
       (ansi-color-red :foreground red)
       (ansi-color-green :foreground green)
       (ansi-color-yellow :foreground yellow)
       (ansi-color-blue :foreground blue)
       (ansi-color-magenta :foreground purple)
       (ansi-color-cyan :foreground aqua)
       (ansi-color-white :foreground term-white)
       (ansi-color-bright-black :foreground term-bright-black)
       (ansi-color-bright-red :foreground red)
       (ansi-color-bright-green :foreground green)
       (ansi-color-bright-yellow :foreground yellow)
       (ansi-color-bright-blue :foreground blue)
       (ansi-color-bright-magenta :foreground purple)
       (ansi-color-bright-cyan :foreground aqua)
       (ansi-color-bright-white :foreground term-white)
       (vterm-color-black :foreground term-black)
       (vterm-color-red :foreground red)
       (vterm-color-green :foreground green)
       (vterm-color-yellow :foreground yellow)
       (vterm-color-blue :foreground blue)
       (vterm-color-magenta :foreground purple)
       (vterm-color-cyan :foreground aqua)
       (vterm-color-white :foreground term-white)
       (vterm-color-bright-black :foreground term-bright-black)
       (vterm-color-bright-red :foreground red)
       (vterm-color-bright-green :foreground green)
       (vterm-color-bright-yellow :foreground yellow)
       (vterm-color-bright-blue :foreground blue)
       (vterm-color-bright-magenta :foreground purple)
       (vterm-color-bright-cyan :foreground aqua)
       (vterm-color-bright-white :foreground term-white)

       ;; Misc packages.
       (rainbow-delimiters-depth-1-face :foreground red)
       (rainbow-delimiters-depth-2-face :foreground orange)
       (rainbow-delimiters-depth-3-face :foreground yellow)
       (rainbow-delimiters-depth-4-face :foreground green)
       (rainbow-delimiters-depth-5-face :foreground aqua)
       (rainbow-delimiters-depth-6-face :foreground blue)
       (rainbow-delimiters-depth-7-face :foreground purple)
       (rainbow-delimiters-depth-8-face :foreground grey2)
       (rainbow-delimiters-depth-9-face :foreground grey1)
       (rainbow-delimiters-unmatched-face :foreground red :weight 'bold)
       (rainbow-delimiters-mismatched-face :foreground orange :weight 'bold)
       (highlight-indent-guides-character-face :foreground bg3)
       (highlight-indent-guides-top-character-face :foreground bg4)
       (highlight-indent-guides-stack-character-face :foreground bg4)
       (diff-hl-insert :inherit 'diff-added)
       (diff-hl-delete :inherit 'diff-removed)
       (diff-hl-change :background bg-blue :foreground blue)
       (git-gutter:added :foreground green)
       (git-gutter:deleted :foreground red)
       (git-gutter:modified :foreground yellow)
       (git-gutter:unchanged :foreground grey1)
       (elfeed-search-title-face :foreground grey1)
       (elfeed-search-unread-title-face :foreground fg :weight 'bold)
       (elfeed-search-date-face :foreground grey0)
       (elfeed-search-feed-face :foreground blue)
       (elfeed-search-tag-face :foreground green)
       (elfeed-search-filter-face :foreground purple :weight 'bold)
       (elfeed-search-unread-count-face :foreground orange :weight 'bold)
       (treemacs-root-face :foreground orange :weight 'bold)
       (treemacs-root-unreadable-face :foreground red)
       (treemacs-directory-face :foreground green)
       (treemacs-directory-collapsed-face :foreground grey2)
       (treemacs-file-face :foreground fg)
       (treemacs-tags-face :foreground aqua)
       (treemacs-git-modified-face :foreground yellow)
       (treemacs-git-untracked-face :foreground green)
       (treemacs-git-added-face :foreground green)
       (treemacs-git-renamed-face :foreground blue)
       (treemacs-git-ignored-face :foreground grey1)
       (treemacs-git-unmodified-face :foreground grey1)
       (treemacs-marked-file-face :foreground purple :weight 'bold)
       (treemacs-hl-line-face :background bg1 :extend t)
       (treemacs-fringe-indicator-face :foreground green)
       (treemacs-async-loading-face :foreground grey1 :slant 'italic)
       (treemacs-header-button-face :foreground blue)
       (treemacs-help-title-face :foreground orange :weight 'bold)
       (treemacs-help-column-face :foreground grey1)
       (treemacs-window-background-face :background bg0)
       (vundo-default :foreground grey1)
       (vundo-highlight :background bg3 :foreground fg :weight 'bold)
       (vundo-saved :foreground green)
       (vundo-last-saved :foreground green :weight 'bold)
       (dashboard-banner-logo-title :foreground green :weight 'bold)
       (dashboard-text-banner :foreground green)
       (dashboard-heading :foreground orange :weight 'bold)
       (dashboard-footer-face :foreground grey1)
       (dashboard-no-items-face :foreground grey1 :slant 'italic)
       (doom-modeline-bar :background statusline1 :foreground bg0)
       (doom-modeline-bar-inactive :background bg3)
       (doom-modeline-panel :background statusline1 :foreground bg0 :weight 'bold)
       (doom-modeline-buffer-file :foreground fg :weight 'bold)
       (doom-modeline-buffer-path :foreground grey1 :weight 'bold)
       (doom-modeline-buffer-major-mode :foreground green :weight 'bold)
       (doom-modeline-buffer-modified :foreground yellow :weight 'bold)
       (doom-modeline-project-name :foreground aqua)
       (doom-modeline-info :foreground green)
       (doom-modeline-warning :foreground yellow)
       (doom-modeline-urgent :foreground statusline3)
       (doom-modeline-debug :foreground grey1)
       (doom-modeline-input-method :foreground purple)
       (doom-modeline-highlight :background bg3 :foreground fg)
       (doom-modeline-emphasis :foreground fg :weight 'bold)
       (custom-state :foreground green)
       (custom-changed :foreground blue)
       (custom-modified :foreground yellow)
       (custom-set :foreground green)
       (custom-invalid :foreground red)
       (custom-comment :foreground grey1)
       (custom-documentation :foreground fg)
       (custom-group-tag :foreground orange :weight 'bold)
       (custom-group-subtitle :foreground fg :weight 'bold)
       (custom-variable-tag :foreground aqua :weight 'bold)
       (custom-face-tag :foreground aqua :weight 'bold)
       (widget-field :background bg2 :foreground fg)
       (widget-single-line-field :background bg2 :foreground fg)
       (widget-inactive :foreground grey1)
       (widget-documentation :foreground grey1)
       ))))

(defun everforest-theme--define (theme family contrast)
  "Populate THEME with the faces for FAMILY and CONTRAST.
THEME must already have been declared with `deftheme'.  This is
the only function the six variant files need to call."
  (apply #'custom-theme-set-faces
         theme
         (everforest-theme--face-specs (everforest-theme--palette family contrast)
                                       family))
  (everforest-theme--register-variants))

(provide 'everforest-themes)

;;; everforest-themes.el ends here
