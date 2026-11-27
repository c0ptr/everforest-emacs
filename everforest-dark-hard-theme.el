;;; everforest-dark-hard-theme.el --- Everforest dark, hard contrast -*- lexical-binding: t; -*-

;; Copyright (C) 2026  Everforest Emacs contributors

;; Author: Everforest Emacs contributors
;; Maintainer: Everforest Emacs contributors
;; Keywords: faces, theme
;; Version: 0.1.0
;; Package-Requires: ((emacs "29.1"))

;; This file is not part of GNU Emacs.

;;; Commentary:

;; Everforest for Emacs: dark family, hard contrast.
;;
;; Load it with M-x load-theme RET everforest-dark-hard RET, or with
;; (load-theme 'everforest-dark-hard t).  To cycle through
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
(deftheme everforest-dark-hard
  "Everforest color scheme, dark family with hard contrast.
The palette is the upstream Everforest palette; see
`everforest-themes.el' for the face definitions."
  :family 'everforest
  :kind 'color-scheme
  :background-mode 'dark)

(everforest-theme--define 'everforest-dark-hard 'dark 'hard)

(provide-theme 'everforest-dark-hard)

;;; everforest-dark-hard-theme.el ends here
