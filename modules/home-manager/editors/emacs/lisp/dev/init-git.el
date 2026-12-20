;;; init-git.el -*- lexical-binding: t; -*-

(autoload 'my/git-hunk-picker "git-hunk-picker" nil t)

(use-package diff-hl
  :custom
  (diff-hl-flydiff-delay 0.1)
  (diff-hl-update-async t)
  (diff-hl-dired-extra-indicators nil)
  :init
  (global-diff-hl-mode 1)
  (diff-hl-flydiff-mode 1)

  :hook
  ((dired-mode . diff-hl-dired-mode)
   (magit-pre-refresh . diff-hl-magit-pre-refresh)
   (magit-post-refresh . diff-hl-magit-post-refresh)
   (evil-insert-state-exit . diff-hl-flydiff-update))

  :config
  (with-eval-after-load 'diff-hl-dired
    (advice-add 'diff-hl-dired-update :after
                (lambda (&rest _)
                  (when (buffer-live-p diff-hl-dired-process-buffer)
                    (let ((proc (get-buffer-process diff-hl-dired-process-buffer)))
                      (when proc (set-process-query-on-exit-flag proc nil)))))))

  (evil-define-key '(normal visual motion) 'global
    "]c"                 #'diff-hl-next-hunk
    "[c"                 #'diff-hl-previous-hunk
    (kbd "<leader> g p") #'diff-hl-show-hunk
    (kbd "<leader> g R") #'diff-hl-revert-hunk))

(use-package magit
  :custom
  (magit-display-buffer-function #'magit-display-buffer-fullframe-status-v1)
  (magit-bury-buffer-function #'magit-restore-window-configuration)
  :init
  (evil-define-key '(normal visual motion) 'global
    (kbd "<leader> g g") #'magit-status
    (kbd "<leader> g d") #'my/git-hunk-picker))

(provide 'init-git)
