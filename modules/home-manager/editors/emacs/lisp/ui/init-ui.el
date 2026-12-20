;;; init-ui.el -*- lexical-binding: t; -*-

(tool-bar-mode -1)
(menu-bar-mode -1)
(scroll-bar-mode -1)
(setq ring-bell-function 'ignore)

(set-face-attribute 'default nil :family "Iosevka Nerd Font" :height 160)
(add-to-list 'default-frame-alist '(font . "Iosevka Nerd Font-16"))
(setq-default line-spacing 0.12)

(set-frame-parameter nil 'alpha-background 100)
(add-to-list 'default-frame-alist '(alpha-background . 100))

(use-package nerd-icons
  :custom
  (nerd-icons-font-family "Iosevka Nerd Font Mono"))

(add-to-list 'custom-theme-load-path (expand-file-name "lisp/ui" user-emacs-directory))

(load-theme 'koda-dark t)

(defun my/documentation-or-warnings-buffer-p (buffer _action)
  "Match the ElDoc or standard warnings buffer, both of which use special-mode."
  (let ((buf (get-buffer buffer)))
    (and buf (or (eq buf (bound-and-true-p eldoc--doc-buffer))
                 (eq buf (get-buffer "*Warnings*"))))))

(setq display-buffer-alist
      '(((major-mode . shell-command-mode)
         nil (body-function . select-window))
        ((or (derived-mode help-mode compilation-mode messages-buffer-mode xref--xref-buffer-mode)
             (category . warning)
             my/documentation-or-warnings-buffer-p)
         (display-buffer-reuse-mode-window display-buffer-at-bottom)
         (window-height . 0.3)
         (dedicated . t)
         (preserve-size . (nil . t)))))

(provide 'init-ui)
