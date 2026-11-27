;;; everforest-theme-test.el --- Tests for the Everforest theme -*- lexical-binding: t; -*-

;; Copyright (C) 2026  Everforest Emacs contributors

;; This file is not part of GNU Emacs.

;;; Commentary:

;; ERT tests for the Everforest Emacs port.  They check three things:
;;
;;   1. the palette is byte-for-byte the upstream palette;
;;   2. the contrast ratios stay within the documented envelope;
;;   3. every color used in a face specification comes from the
;;      palette, so a typo cannot silently introduce an off-palette
;;      color.
;;
;; Run with: make test

;;; Code:

(require 'ert)
(require 'cl-lib)
(require 'seq)
(require 'everforest-themes)
(require 'everforest)

;;;; Helpers

(defun everforest-theme-test--luminance (hex)
  "Return the relative luminance of HEX."
  (cl-labels ((linear (c)
                (if (<= c 0.04045)
                    (/ c 12.92)
                  (expt (/ (+ c 0.055) 1.055) 2.4))))
    (let ((r (/ (float (string-to-number (substring hex 1 3) 16)) 255))
          (g (/ (float (string-to-number (substring hex 3 5) 16)) 255))
          (b (/ (float (string-to-number (substring hex 5 7) 16)) 255)))
      (+ (* 0.2126 (linear r))
         (* 0.7152 (linear g))
         (* 0.0722 (linear b))))))

(defun everforest-theme-test--contrast (a b)
  "Return the WCAG contrast ratio between colors A and B."
  (let ((la (everforest-theme-test--luminance a))
        (lb (everforest-theme-test--luminance b)))
    (/ (+ (max la lb) 0.05)
       (+ (min la lb) 0.05))))

(defun everforest-theme-test--attrs (face &optional family contrast)
  "Return the attribute plist for FACE in FAMILY/CONTRAST."
  (let* ((family (or family 'dark))
         (palette (everforest-theme--palette family (or contrast 'medium)))
         (specs (everforest-theme--face-specs palette family))
         (entry (assq face specs)))
    (unless entry
      (error "Face %S is not specified by the theme" face))
    (nth 1 (car (cadr entry)))))

(defun everforest-theme-test--settings (theme)
  "Return the face settings recorded for THEME."
  (seq-filter (lambda (setting) (eq (car setting) 'theme-face))
              (get theme 'theme-settings)))

(defun everforest-theme-test--face-spec (settings face)
  "Return the spec for FACE in SETTINGS."
  (nth 3 (seq-find (lambda (setting) (eq (nth 1 setting) face)) settings)))

(defun everforest-theme-test--spec-attrs (spec)
  "Return the plist of the first display spec in SPEC."
  (nth 1 (car spec)))

(defun everforest-theme-test--colors (object)
  "Return all hex color strings found in OBJECT."
  (let (colors)
    (named-let walk ((x object))
      (cond
       ((stringp x)
        (when (string-match-p "\\`#[0-9A-Fa-f]\\{6\\}\\'" x)
          (push (upcase x) colors)))
       ((consp x)
        (walk (car x))
        (walk (cdr x)))))
    colors))

(defun everforest-theme-test--family+contrast (theme)
  "Return (FAMILY CONTRAST) for THEME."
  (let ((parts (split-string (symbol-name theme) "-")))
    (list (intern (nth 1 parts)) (intern (nth 2 parts)))))

;;;; The upstream palette
;;
;; Transcribed from
;; <https://github.com/sainnhe/everforest/blob/master/palette.md>.
;; This table is deliberately duplicated here: the theme must not be
;; able to "fix" itself by changing the palette.

(defconst everforest-theme-test--backgrounds
  '((dark hard
     (bg-dim . "#1E2326") (bg0 . "#272E33") (bg1 . "#2E383C")
     (bg2 . "#374145") (bg3 . "#414B50") (bg4 . "#495156")
     (bg5 . "#4F5B58") (bg-visual . "#4C3743") (bg-red . "#493B40")
     (bg-yellow . "#45443C") (bg-green . "#3C4841")
     (bg-blue . "#384B55") (bg-purple . "#463F48"))
    (dark medium
     (bg-dim . "#232A2E") (bg0 . "#2D353B") (bg1 . "#343F44")
     (bg2 . "#3D484D") (bg3 . "#475258") (bg4 . "#4F585E")
     (bg5 . "#56635F") (bg-visual . "#543A48") (bg-red . "#514045")
     (bg-yellow . "#4D4C43") (bg-green . "#425047")
     (bg-blue . "#3A515D") (bg-purple . "#4A444E"))
    (dark soft
     (bg-dim . "#293136") (bg0 . "#333C43") (bg1 . "#3A464C")
     (bg2 . "#434F55") (bg3 . "#4D5960") (bg4 . "#555F66")
     (bg5 . "#5D6B66") (bg-visual . "#5C3F4F") (bg-red . "#59464C")
     (bg-yellow . "#55544A") (bg-green . "#48584E")
     (bg-blue . "#3F5865") (bg-purple . "#4E4953"))
    (light hard
     (bg-dim . "#F2EFDF") (bg0 . "#FFFBEF") (bg1 . "#F8F5E4")
     (bg2 . "#F2EFDF") (bg3 . "#EDEADA") (bg4 . "#E8E5D5")
     (bg5 . "#BEC5B2") (bg-visual . "#F0F2D4") (bg-red . "#FFE7DE")
     (bg-yellow . "#FEF2D5") (bg-green . "#F3F5D9")
     (bg-blue . "#ECF5ED") (bg-purple . "#FCECED"))
    (light medium
     (bg-dim . "#EFEBD4") (bg0 . "#FDF6E3") (bg1 . "#F4F0D9")
     (bg2 . "#EFEBD4") (bg3 . "#E6E2CC") (bg4 . "#E0DCC7")
     (bg5 . "#BDC3AF") (bg-visual . "#EAEDC8") (bg-red . "#FDE3DA")
     (bg-yellow . "#FAEDCD") (bg-green . "#F0F1D2")
     (bg-blue . "#E9F0E9") (bg-purple . "#FAE8E2"))
    (light soft
     (bg-dim . "#E5DFC5") (bg0 . "#F3EAD3") (bg1 . "#EAE4CA")
     (bg2 . "#E5DFC5") (bg3 . "#DDD8BE") (bg4 . "#D8D3BA")
     (bg5 . "#B9C0AB") (bg-visual . "#E1E4BD") (bg-red . "#FADBD0")
     (bg-yellow . "#F1E4C5") (bg-green . "#E5E6C5")
     (bg-blue . "#E1E7DD") (bg-purple . "#F1DDD4")))
  "Upstream background palettes.")

(defconst everforest-theme-test--foregrounds
  '((dark
     (fg . "#D3C6AA") (red . "#E67E80") (orange . "#E69875")
     (yellow . "#DBBC7F") (green . "#A7C080") (aqua . "#83C092")
     (blue . "#7FBBB3") (purple . "#D699B6") (grey0 . "#7A8478")
     (grey1 . "#859289") (grey2 . "#9DA9A0")
     (statusline1 . "#A7C080") (statusline2 . "#D3C6AA")
     (statusline3 . "#E67E80"))
    (light
     (fg . "#5C6A72") (red . "#F85552") (orange . "#F57D26")
     (yellow . "#DFA000") (green . "#8DA101") (aqua . "#35A77C")
     (blue . "#3A94C5") (purple . "#DF69BA") (grey0 . "#A6B0A0")
     (grey1 . "#939F91") (grey2 . "#829181")
     (statusline1 . "#93B259") (statusline2 . "#708089")
     (statusline3 . "#E66868")))
  "Upstream foreground palettes.")

;;;; Palette fidelity

(ert-deftest everforest-theme-test-palette-matches-upstream ()
  "Every palette value must equal the upstream palette."
  (dolist (row everforest-theme-test--backgrounds)
    (pcase-let ((`(,family ,contrast . ,colors) row))
      (let ((palette (everforest-theme--palette family contrast)))
        (dolist (pair colors)
          (should (equal (alist-get (car pair) palette)
                         (cdr pair)))))))
  (dolist (row everforest-theme-test--foregrounds)
    (let ((family (car row))
          (colors (cdr row)))
      (let ((palette (everforest-theme--palette family 'medium)))
        (dolist (pair colors)
          (should (equal (alist-get (car pair) palette)
                         (cdr pair))))))))

;;;; Contrast envelope

(ert-deftest everforest-theme-test-contrast-envelope ()
  "The palette must stay inside its documented contrast envelope.
Everforest is a soft theme, so these thresholds are lower than WCAG
AA; they exist to catch accidental palette edits, not to certify
accessibility."
  (dolist (family everforest-theme--families)
    (dolist (contrast everforest-theme--contrasts)
      (let* ((palette (everforest-theme--palette family contrast))
             (bg (alist-get 'bg0 palette))
             (fg (alist-get 'fg palette)))
        ;; Body text is comfortable in both families.
        (should (>= (everforest-theme-test--contrast fg bg) 4.5))
        ;; Comments are intentionally quieter, but still legible.
        (should (>= (everforest-theme-test--contrast
                     (alist-get 'grey1 palette) bg)
                    2.2))
        ;; Every syntax accent remains distinguishable from the
        ;; background.  The light-soft yellow is the limiting case at
        ;; 1.91:1, which is intentional in the upstream palette.
        (dolist (accent '(red orange yellow green aqua blue purple))
          (should (>= (everforest-theme-test--contrast
                       (alist-get accent palette) bg)
                      1.9)))))))

;;;; Theme definitions

(ert-deftest everforest-theme-test-list-and-files ()
  "All six variants exist, in order, and their files are discoverable."
  (let ((themes (everforest-theme-list)))
    (should (equal themes
                   '(everforest-dark-hard everforest-dark-medium
                     everforest-dark-soft everforest-light-hard
                     everforest-light-medium everforest-light-soft)))
    (dolist (theme themes)
      (should (locate-file (concat (symbol-name theme) "-theme")
                           custom-theme-load-path
                           '("" ".el" ".elc"))))))

(ert-deftest everforest-theme-test-family-discovery ()
  "Family metadata is available before the theme files are loaded."
  (dolist (theme (everforest-theme-list))
    (should (eq (plist-get (get theme 'theme-properties) :family)
                'everforest)))
  (should (= (length (theme-list-variants 'everforest-dark-hard)) 5)))

(ert-deftest everforest-theme-test-no-phantom-theme ()
  "The package entry point must not masquerade as a seventh theme."
  (should-not (memq 'everforest (custom-available-themes))))

(ert-deftest everforest-theme-test-toggle-variant ()
  "`theme-choose-variant' can switch between the six variants."
  (unwind-protect
      (progn
        (everforest-theme-load 'hard 'dark t)
        (let ((completing-read-function
               (lambda (&rest _) "everforest-light-soft")))
          (theme-choose-variant t))
        (should (memq 'everforest-light-soft custom-enabled-themes))
        (should-not (memq 'everforest-dark-hard custom-enabled-themes)))
    (mapc #'disable-theme custom-enabled-themes)))

(ert-deftest everforest-theme-test-theme-properties ()
  "Each theme advertises itself as an Everforest color scheme."
  (dolist (theme (everforest-theme-list))
    (load-theme theme t t)
    (let ((properties (get theme 'theme-properties)))
      (should (eq (plist-get properties :family) 'everforest))
      (should (eq (plist-get properties :kind) 'color-scheme))
      (should (eq (plist-get properties :background-mode)
                  (car (everforest-theme-test--family+contrast theme))))))
  (mapc #'disable-theme custom-enabled-themes))

(ert-deftest everforest-theme-test-loads-every-variant ()
  "Each variant loads, defines its default face, and uses its own palette."
  (unwind-protect
      (dolist (theme (everforest-theme-list))
        (load-theme theme t t)
        (let* ((family+contrast (everforest-theme-test--family+contrast theme))
               (palette (apply #'everforest-theme--palette family+contrast))
               (settings (everforest-theme-test--settings theme))
               (default (everforest-theme-test--face-spec settings 'default)))
          (should (> (length settings) 300))
          (should default)
          (should (equal (plist-get (everforest-theme-test--spec-attrs default)
                                    :background)
                         (alist-get 'bg0 palette)))
          (should (equal (plist-get (everforest-theme-test--spec-attrs default)
                                    :foreground)
                         (alist-get 'fg palette)))))
    (mapc #'disable-theme custom-enabled-themes)))

(ert-deftest everforest-theme-test-no-duplicate-faces ()
  "A face must not be specified twice in one variant."
  (dolist (theme (everforest-theme-list))
    (load-theme theme t t)
    (let ((faces (mapcar (lambda (setting) (nth 1 setting))
                         (everforest-theme-test--settings theme))))
      (should (= (length faces) (length (delete-dups (copy-sequence faces)))))))
  (mapc #'disable-theme custom-enabled-themes))

(ert-deftest everforest-theme-test-all-colors-come-from-palette ()
  "Every hex color in a face spec must belong to that variant's palette."
  (dolist (theme (everforest-theme-list))
    (load-theme theme t t)
    (let* ((family+contrast (everforest-theme-test--family+contrast theme))
           (palette (apply #'everforest-theme--palette family+contrast))
           (allowed (mapcar (lambda (pair) (upcase (cdr pair))) palette)))
      (dolist (setting (everforest-theme-test--settings theme))
        (let ((colors (everforest-theme-test--colors (nth 3 setting))))
          (dolist (color colors)
            (should (member color allowed)))))))
  (mapc #'disable-theme custom-enabled-themes))

;;;; Options

(ert-deftest everforest-theme-test-italic-options ()
  "Italic options map onto the expected face attributes."
  (let ((everforest-theme-italic-comments t))
    (should (eq (plist-get (everforest-theme-test--attrs 'font-lock-comment-face)
                           :slant)
                'italic)))
  (let ((everforest-theme-italic-comments nil))
    (should (eq (plist-get (everforest-theme-test--attrs 'font-lock-comment-face)
                           :slant)
                'normal)))
  (let ((everforest-theme-italic-keywords t))
    (should (eq (plist-get (everforest-theme-test--attrs 'font-lock-keyword-face)
                           :slant)
                'italic)))
  (let ((everforest-theme-italic-keywords nil))
    (should (eq (plist-get (everforest-theme-test--attrs 'font-lock-keyword-face)
                           :slant)
                'normal)))
  (let ((everforest-theme-italic-strings t))
    (should (eq (plist-get (everforest-theme-test--attrs 'font-lock-string-face)
                           :slant)
                'italic))))

(ert-deftest everforest-theme-test-transparent-background ()
  "Transparent mode removes the painted backgrounds."
  (let ((everforest-theme-transparent-background t))
    (dolist (face '(default fringe))
      (should (eq (plist-get (everforest-theme-test--attrs face) :background)
                  'unspecified))))
  (let ((everforest-theme-transparent-background nil))
    (should (equal (plist-get (everforest-theme-test--attrs 'default)
                              :background)
                   "#2D353B"))))

(ert-deftest everforest-theme-test-color-overrides ()
  "Palette overrides are applied to the public API and to face specs."
  (let ((everforest-theme-override-colors '((bg0 . "#101010")
                                            (green . "#00FF00"))))
    (should (equal (everforest-theme-color 'bg0 'dark 'hard) "#101010"))
    (should (equal (everforest-theme-color 'green 'light 'soft) "#00FF00"))
    (should (equal (plist-get (everforest-theme-test--attrs 'default 'dark 'hard)
                              :background)
                   "#101010"))
    (should (equal (plist-get (everforest-theme-test--attrs
                               'font-lock-function-name-face 'dark 'hard)
                              :foreground)
                   "#00FF00"))))

(ert-deftest everforest-theme-test-public-api ()
  "The palette API returns usable values for every variant."
  (dolist (family everforest-theme--families)
    (dolist (contrast everforest-theme--contrasts)
      (let ((palette (everforest-theme-palette family contrast)))
        (should (= (length palette) 27))
        (should (equal (alist-get 'bg0 palette)
                       (alist-get 'bg0 (everforest-theme--palette family contrast))))
        (should (string-prefix-p "#" (everforest-theme-color 'fg family contrast))))))
  (should-error (everforest-theme-color 'not-a-color)))

(ert-deftest everforest-theme-test-load-helper ()
  "`everforest-theme-load' switches variants without stacking them."
  (unwind-protect
      (progn
        (everforest-theme-load 'hard 'dark t)
        (should (memq 'everforest-dark-hard custom-enabled-themes))
        (everforest-theme-load 'soft 'light t)
        (should (memq 'everforest-light-soft custom-enabled-themes))
        (should-not (memq 'everforest-dark-hard custom-enabled-themes))
        (should (= (length (seq-filter
                            (lambda (theme)
                              (eq (plist-get (get theme 'theme-properties)
                                              :family)
                                  'everforest))
                            custom-enabled-themes))
                   1)))
    (mapc #'disable-theme custom-enabled-themes)))

(ert-deftest everforest-theme-test-reload ()
  "`everforest-theme-reload' re-reads palette overrides and options."
  (unwind-protect
      (progn
        (everforest-theme-load 'hard 'dark t)
        (should (equal (face-background 'default) "#272E33"))
        (let ((everforest-theme-override-colors '((bg0 . "#101010"))))
          (everforest-theme-reload)
          (should (equal (face-background 'default) "#101010")))
        (should (memq 'everforest-dark-hard custom-enabled-themes)))
    (mapc #'disable-theme custom-enabled-themes)))

(provide 'everforest-theme-test)

;;; everforest-theme-test.el ends here
