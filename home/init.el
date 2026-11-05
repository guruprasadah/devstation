;; Initialize evil mode
(require 'evil)
(evil-mode 1)

(setq inhibit-startup-screen t)  ; Disable the welcome screen
(menu-bar-mode -1)                ; Hide the top menu bar
(tool-bar-mode -1)                ; Hide the icon tool bar
(scroll-bar-mode -1)              ; Hide the window scroll bar

(global-display-line-numbers-mode 1) ; Enable line numbers globally
(setq display-line-numbers-type 'relative) ; Optional: Use relative line numbers

(setq make-backup-files nil)     ; Don't clutter folders with backup~ files
(setq auto-save-default nil)     ; Disable #auto-save# files
(electric-pair-mode 1)           ; Automatically close brackets/quotes: (), {}, []

(setq create-lockfiles nil)

(set-language-environment "UTF-8")
