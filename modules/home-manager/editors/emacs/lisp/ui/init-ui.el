;;; init-ui.el -*- lexical-binding: t; -*-

(tool-bar-mode -1)
(menu-bar-mode -1)
(scroll-bar-mode -1)
(setq ring-bell-function 'ignore)

(set-face-attribute 'default nil :family "Iosevka Nerd Font Mono" :height 160)
(add-to-list 'default-frame-alist '(font . "Iosevka Nerd Font Mono-16"))

(set-frame-parameter nil 'alpha-background 65)
(add-to-list 'default-frame-alist '(alpha-background . 65))

(use-package nerd-icons)

(add-to-list 'custom-theme-load-path (expand-file-name "lisp/ui" user-emacs-directory))

(load-theme 'zenbones t)

(setq display-buffer-alist
      `(("\\`\\*\\(compilation\\|Help\\|Messages\\|Warnings\\|xref\\|eldoc.*\\)\\*.*"
         (display-buffer-reuse-mode-window display-buffer-at-bottom)
         (window-height . 0.3)
         (dedicated . t)
         (preserve-size . (nil . t)))))

(provide 'init-ui)
