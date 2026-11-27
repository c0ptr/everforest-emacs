;;; export-palette.el --- Export the Everforest palette as JSON -*- lexical-binding: t; -*-

;; Copyright (C) 2026  Everforest Emacs contributors

;; This file is not part of GNU Emacs.

;;; Commentary:

;; Development helper for `tools/render-preview.py'.  Prints the six
;; palettes as a JSON object keyed by "FAMILY-CONTRAST":
;;
;;   emacs -Q --batch -L . -l tools/export-palette.el > preview-palette.json
;;
;; The exported values are the same ones the themes use, including any
;; `everforest-theme-override-colors' currently in effect.

;;; Code:

(require 'everforest-themes)
(require 'json)

(let (palettes)
  (dolist (family everforest-theme--families)
    (dolist (contrast everforest-theme--contrasts)
      (push (cons (format "%s-%s" family contrast)
                  (mapcar (lambda (pair)
                            (cons (symbol-name (car pair)) (cdr pair)))
                          (everforest-theme-palette family contrast)))
            palettes)))
  (princ (json-encode (nreverse palettes))))

;;; export-palette.el ends here
