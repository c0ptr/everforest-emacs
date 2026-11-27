;;; everforest-light-hard-theme.el --- Everforest light, hard contrast -*- lexical-binding: t; -*-

;; Copyright (C) 2026  Everforest Emacs contributors

;; Author: Everforest Emacs contributors
;; Maintainer: Everforest Emacs contributors
;; Keywords: faces, theme
;; Version: 0.1.0
;; Package-Requires: ((emacs "29.1"))

;; This file is not part of GNU Emacs.

;;; Commentary:

;; Everforest for Emacs: light family, hard contrast.
;;
;; Load it with M-x load-theme RET everforest-light-hard RET, or with
;; (load-theme 'everforest-light-hard t).  To cycle through
;; all six variants, use M-x theme-choose-variant RET.
;;
;; This file is intentionally tiny: the palette and every face
;; specification live in everforest-themes.el.

;;; Code:

;; A manual installation may add only this directory to
;; `custom-theme-load-path'; make the core library reachable too.
(add-to-list 'load-path
             (file-name-directory (or load-file-name buffer-file-name
                                      default-directory)))
(require 'everforest-themes)

;;;###autoload
(deftheme everforest-light-hard
  "Everforest color scheme, light family with hard contrast.
The palette is the upstream Everforest palette; see
`everforest-themes.el' for the face definitions."
  :family 'everforest
  :kind 'color-scheme
  :background-mode 'light)

(everforest-theme--define 'everforest-light-hard 'light 'hard)

(provide-theme 'everforest-light-hard)

;;; everforest-light-hard-theme.el ends here
