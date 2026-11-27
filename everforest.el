;;; everforest.el --- Everforest color scheme for Emacs -*- lexical-binding: t; -*-

;; Copyright (C) 2026  Everforest Emacs contributors

;; Author: Everforest Emacs contributors
;; Maintainer: Everforest Emacs contributors
;; Keywords: faces, theme, convenience
;; Version: 0.1.0
;; Package-Requires: ((emacs "29.1"))

;; This file is not part of GNU Emacs.

;;; Commentary:

;; Everforest for Emacs is a port of Sainnhe Park's green-based,
;; warm-toned color scheme <https://github.com/sainnhe/everforest>.
;;
;; It ships six self-contained Custom themes:
;;
;;   everforest-dark-hard     everforest-light-hard
;;   everforest-dark-medium   everforest-light-medium
;;   everforest-dark-soft     everforest-light-soft
;;
;; The families use the upstream dark and light palettes; the contrast
;; levels are the upstream `hard', `medium' and `soft' background
;; variants.  All faces are defined in `everforest-themes.el'.
;;
;; Quick start:
;;
;;   M-x load-theme RET everforest-dark-medium RET
;;
;; or, to pick a variant interactively:
;;
;;   M-x everforest-theme-load RET
;;
;; Because each theme carries the `:family' property, `M-x
;; theme-choose-variant' (also bound to `toggle-theme') cycles through
;; the six variants that are available on `custom-theme-load-path'.
;;
;; Package authors can build on the palette without duplicating hex
;; strings:
;;
;;   (everforest-theme-color 'green)       ; => "#A7C080" (dark frame)
;;   (everforest-theme-palette 'light 'soft)
;;
;; See the README for the design notes, the contrast table, and the
;; list of supported packages.

;;; Code:

;; A manual installation may add only this directory to
;; `custom-theme-load-path'; make the core library reachable too.
(add-to-list 'load-path
             (file-name-directory (or load-file-name buffer-file-name
                                      default-directory)))
(require 'everforest-themes)
(require 'seq)

;; Make the six theme files discoverable when this package is loaded
;; from a package directory or from an autoloads file.  `load-theme'
;; searches `custom-theme-load-path', which does not include
;; `load-path', so this small form is what lets users say
;; (load-theme 'everforest-dark-medium t) straight after installing.
;;;###autoload
(when load-file-name
  (add-to-list 'custom-theme-load-path
               (file-name-as-directory (file-name-directory load-file-name))))

;;;###autoload
(defun everforest-theme-list ()
  "Return the symbols of all Everforest themes, in palette order."
  (everforest-theme--all-themes))

;;;###autoload
(defun everforest-theme-load (contrast &optional family no-confirm)
  "Load an Everforest theme variant.
CONTRAST is one of `hard', `medium' or `soft'.  FAMILY is `dark' or
`light' and defaults to the background mode of the selected frame.
NO-CONFIRM is passed to `load-theme'.

Any other Everforest variant that is currently enabled is disabled
first, so the six variants never stack.  Other themes are left
alone."
  (interactive
   (list (intern (completing-read "Contrast: "
                                  '("medium" "hard" "soft")
                                  nil t nil nil "medium"))
         (intern (completing-read "Family: "
                                  '("dark" "light")
                                  nil t nil nil
                                  (symbol-name
                                   (everforest-theme--family-for-frame))))))
  (let* ((family (or family (everforest-theme--family-for-frame)))
         (theme (intern (format "everforest-%s-%s" family contrast))))
    (unless (memq theme (everforest-theme-list))
      (user-error "Unknown Everforest variant: %s-%s" family contrast))
    (dolist (active custom-enabled-themes)
      (when (eq (plist-get (get active 'theme-properties) :family) 'everforest)
        (disable-theme active)))
    (load-theme theme no-confirm)
    (message "Loaded %s" theme)
    theme))

;;;###autoload
(defun everforest-theme-reload ()
  "Re-apply the currently active Everforest variant.
Theme options are read while a theme is being defined, so changing
`everforest-theme-italic-comments' (or any other Everforest option)
does not affect a theme that is already loaded.  This command
re-generates the face specifications from the current option values
and enables the variant again."
  (interactive)
  (let ((theme (seq-find (lambda (theme)
                           (eq (plist-get (get theme 'theme-properties) :family)
                               'everforest))
                         custom-enabled-themes)))
    (unless theme
      (user-error "No Everforest theme is active"))
    (let* ((parts (split-string (symbol-name theme) "-"))
           (family (intern (nth 1 parts)))
           (contrast (intern (nth 2 parts))))
      (disable-theme theme)
      (put theme 'theme-settings nil)
      (everforest-theme--define theme family contrast)
      (enable-theme theme)
      (message "Reloaded %s" theme))))

(everforest-theme--register-variants)

(provide 'everforest)

;;; everforest.el ends here
