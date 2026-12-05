;;; init-corfu.el -*- lexical-binding: t; -*-

(use-package corfu
  :custom
  (corfu-cycle t)
  (corfu-auto t)
  (corfu-auto-delay 0.1)
  (corfu-auto-prefix 2)
  (corfu-quit-at-boundary 'separator)
  (corfu-quit-no-match 'separator)
  ;; (corfu-preselect 'prompt)
  :bind (:map corfu-map
	      ("C-j" . corfu-next)
	      ("C-k" . corfu-previous)
	      ("<escape>" . corfu-quit))
  :init
  (global-corfu-mode 1)
  :config
  (add-to-list 'corfu--frame-parameters '(alpha-background . 80))
  (corfu-popupinfo-mode 1)
  (setq corfu-popupinfo-delay '(0.25 . 0.1)))

(use-package nerd-icons-corfu
  :after corfu
  :config
  (defun my/corfu-margin-formatter (_)
    (when-let* ((kindfunc (plist-get completion-extra-properties :company-kind)))
      (lambda (cand)
        (when-let* ((kind (funcall kindfunc cand))
                    (glyph (nerd-icons-corfu--get-by-kind kind cand)))
          (concat glyph " ")))))
  (add-to-list 'corfu-margin-formatters #'my/corfu-margin-formatter))

(use-package cape
  :init
  (add-to-list 'completion-at-point-functions #'cape-file)
  (add-to-list 'completion-at-point-functions #'cape-dabbrev))

(use-package yasnippet
  :config
  (add-to-list 'yas-snippet-dirs (expand-file-name "snippets" user-emacs-directory))
  ;; Expand snippets only via Corfu (`yasnippet-capf'), not bare TAB outside a popup
  (define-key yas-minor-mode-map (kbd "TAB") nil)
  (yas-global-mode 1))

(use-package yasnippet-capf
  :after (yasnippet cape)
  :init
  (add-to-list 'completion-at-point-functions #'yasnippet-capf))

(provide 'init-corfu)
