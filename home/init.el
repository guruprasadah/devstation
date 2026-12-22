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

(set-language-environment "UTF-8") ; UTF-8 by default

(set-face-attribute 'default nil :height 180) ; Bigger text

;; Enable maximum syntax decoration level (1 to 4)
(setq treesit-font-lock-level 4)

;; Automatically use tree-sitter modes
(setq major-mode-remap-alist
      '((c-mode          . c-ts-mode)
        (c++-mode        . c++-ts-mode)
        (python-mode     . python-ts-mode)
        (toml-mode       . toml-ts-mode)
        (json-mode       . json-ts-mode)
        (yaml-mode       . yaml-ts-mode)
        (typescript-mode . typescript-ts-mode)
        (js-mode         . js-ts-mode)
        (markdown-mode   . markdown-ts-mode)
        (cmake-mode      . cmake-ts-mode)
        (bash-mode       . bash-ts-mode)
        (lua-mode        . lua-ts-mode)))
