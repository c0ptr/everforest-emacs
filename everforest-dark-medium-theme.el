;;; everforest-dark-medium-theme.el --- Everforest dark, medium contrast -*- lexical-binding: t; -*-

;; Copyright (C) 2026  Everforest Emacs contributors

;; Author: Everforest Emacs contributors
;; Maintainer: Everforest Emacs contributors
;; Keywords: faces, theme
;; Version: 0.1.0
;; Package-Requires: ((emacs "29.1"))

;; This file is not part of GNU Emacs.

;;; Commentary:

;; Everforest for Emacs: dark family, medium contrast.
;;
;; Load it with M-x load-theme RET everforest-dark-medium RET, or with
;; (load-theme 'everforest-dark-medium t).  To cycle through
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
(deftheme everforest-dark-medium
  "Everforest color scheme, dark family with medium contrast.
The palette is the upstream Everforest palette; see
`everforest-themes.el' for the face definitions."
  :family 'everforest
  :kind 'color-scheme
  :background-mode 'dark)

(everforest-theme--define 'everforest-dark-medium 'dark 'medium)

(provide-theme 'everforest-dark-medium)

;;; everforest-dark-medium-theme.el ends here
