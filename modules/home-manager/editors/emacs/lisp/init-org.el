;;; init-org.el -*- lexical-binding: t; -*-

(setf (alist-get 'continuation fringe-indicator-alist) '(nil nil))
(setf (alist-get 'truncation   fringe-indicator-alist) '(nil nil))

(use-package org
  :ensure nil
  :custom
  (org-startup-indented t)
  (org-hide-emphasis-markers t)
  (org-pretty-entities t)
  (org-ellipsis " ▾")
  (org-src-fontify-natively t)
  (org-src-tab-acts-natively t)
  (org-edit-src-content-indentation 0)
  :hook
  (org-mode . visual-line-mode)
  :config
  (evil-define-key 'normal org-mode-map
    (kbd "<leader> P") #'org-present))

(use-package org-modern
  :commands (org-modern-mode))

(use-package olivetti
  :commands (olivetti-mode)
  :custom
  (olivetti-body-width 120)
  (olivetti-minimum-body-width 90)
  (olivetti-recall-visual-line-mode-entry-state t))

(use-package hide-mode-line
  :commands (hide-mode-line-mode))

(use-package org-present
  :commands (org-present)
  :config
  (defvar-local my/org-present--fringe-remap nil
    "Cookie for fringe face remapping.")

  (defun my/org-present--narrow-to-entry ()
    "Narrow buffer to the current heading and its direct body only.
Does NOT include child headings — each heading gets its own slide."
    (org-back-to-heading t)
    (let ((beg (point))
          (end (save-excursion (outline-next-heading) (point))))
      (narrow-to-region beg end)))

  (defun my/org-present-start ()
    (setq-local org-present-text-scale 2)
    (org-present-big)
    (display-line-numbers-mode -1)
    (fringe-mode 0)
    (set-window-fringes nil 0 0)
    (setq my/org-present--fringe-remap
          (face-remap-add-relative 'fringe :background (face-background 'default)))
    (setq-local olivetti-body-width 105)
    (olivetti-mode 1)
    (visual-line-mode 1)
    (org-modern-mode 1)
    (hide-mode-line-mode 1)
    (if (org-before-first-heading-p)
        (outline-next-heading))
    (my/org-present--narrow-to-entry)
    (org-fold-hide-drawer-all)
    (org-display-inline-images)
    (goto-char (point-min))
    (when (get-buffer-window nil t) (recenter 1))
    (evil-normalize-keymaps))

  (defun my/org-present-end ()
    (org-present-small)
    (widen)
    (display-line-numbers-mode 1)
    (olivetti-mode -1)
    (fringe-mode 0)
    (set-window-fringes nil 0 0)
    (kill-local-variable 'fringe-indicator-alist)
    (when my/org-present--fringe-remap
      (face-remap-remove-relative my/org-present--fringe-remap)
      (setq my/org-present--fringe-remap nil))
    (org-modern-mode -1)
    (hide-mode-line-mode -1)
    (org-remove-inline-images)
    (evil-normalize-keymaps))



  (defun my/org-present-next ()
    "Advance to the next slide (heading or subheading)."
    (interactive)
    (widen)
    (if (outline-next-heading)
        (progn
          (my/org-present--narrow-to-entry)
          (org-fold-hide-drawer-all)
          (org-display-inline-images)
          (goto-char (point-min))
          (when (get-buffer-window nil t) (recenter 1)))
      (message "End of presentation")))

  (defun my/org-present-prev ()
    "Return to the previous slide (heading or subheading)."
    (interactive)
    (widen)
    (forward-line -1)
    (if (outline-previous-heading)
        (progn
          (my/org-present--narrow-to-entry)
          (org-fold-hide-drawer-all)
          (org-display-inline-images)
          (goto-char (point-min))
          (when (get-buffer-window nil t) (recenter 1)))
      (message "Beginning of presentation")))


  (add-hook 'org-present-mode-hook #'my/org-present-start)
  (add-hook 'org-present-mode-quit-hook #'my/org-present-end)

  (define-key org-present-mode-keymap (kbd "<right>") #'my/org-present-next)
  (define-key org-present-mode-keymap (kbd "<left>")  #'my/org-present-prev)
  (define-key org-present-mode-keymap (kbd "q")       #'org-present-quit)
  (define-key org-present-mode-keymap (kbd "+")       #'org-present-big)
  (define-key org-present-mode-keymap (kbd "-")       #'org-present-small)
  (define-key org-present-mode-keymap (kbd ">")       #'olivetti-expand)
  (define-key org-present-mode-keymap (kbd "<")       #'olivetti-shrink)

  (evil-define-key '(normal motion) org-present-mode-keymap
    (kbd "<right>") #'my/org-present-next
    (kbd "<left>")  #'my/org-present-prev
    (kbd "q")       #'org-present-quit
    (kbd "+")       #'org-present-big
    (kbd "-")       #'org-present-small
    (kbd ">")       #'olivetti-expand
    (kbd "<")       #'olivetti-shrink)

  (evil-make-intercept-map org-present-mode-keymap))

(provide 'init-org)
