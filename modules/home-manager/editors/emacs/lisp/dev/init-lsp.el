;;; init-lsp.el -*- lexical-binding: t; -*-

(defvar my/eglot-servers
  '((:modes (c-mode c-ts-mode c++-mode c++-ts-mode)
            :command ("clice" "serve"))

    (:modes cmake-ts-mode :command ("neocmakelsp" "stdio"))

    (:modes nix-mode :command ("nixd"))

    (:modes (rust-mode rust-ts-mode))

    (:modes (lua-mode lua-ts-mode))

    (:modes (verilog-mode verilog-ts-mode) :command ("slang-server")))
  "List of LSP server configurations for Eglot.")

(use-package eglot
  :ensure nil
  :custom
  (eglot-autoshutdown t)
  (eglot-sync-connect 0)
  (eglot-cache-session-completions nil)
  (eglot-send-changes-idle-time 0.1)
  (eglot-code-action-indications nil)
  (eglot-inlay-hints-mode 1)
  :config
  (setq eglot-events-buffer-config '(:size 0)
        jit-lock-context-time 0.1)

  (setq eglot-ignored-server-capabilities
        '(:documentOnTypeFormattingProvider))

  ;; Configure rust-analyzer to run clippy for diagnostics
  (setq-default eglot-workspace-configuration
                '(:rust-analyzer
                  (:check (:command "clippy"))))

  ;; Register servers and auto-attach eglot-ensure to each mode's hook
  (dolist (spec my/eglot-servers)
    (let* ((modes (plist-get spec :modes))
           (command (plist-get spec :command))
           (mode-list (if (listp modes) modes (list modes))))
      (when command
        (add-to-list 'eglot-server-programs (cons modes command)))
      (dolist (mode mode-list)
        (add-hook (intern (format "%s-hook" mode)) #'eglot-ensure))))

  ;; Allow subproject markers (e.g. .luarc.json) to scope Eglot without changing project.el roots
  (defun my/eglot-project-root (dir)
    (when (bound-and-true-p eglot-lsp-context)
      (when-let* ((root (locate-dominating-file dir ".luarc.json")))
        (cons 'transient root))))
  (add-hook 'project-find-functions #'my/eglot-project-root))

;; Defer server shutdown by 3s to prevent churn during rapid buffer switching
(defvar my/eglot-defer-shutdown-timer-alist nil
  "Alist mapping live Eglot servers to deferred shutdown timers.")

(defun my/eglot-deferred-shutdown-a (orig-fn server &rest args)
  "Defer killing LSP server for 3 seconds to avoid restart churn across buffer switches."
  (when-let* ((timer (alist-get server my/eglot-defer-shutdown-timer-alist)))
    (cancel-timer timer)
    (setq my/eglot-defer-shutdown-timer-alist (assq-delete-all server my/eglot-defer-shutdown-timer-alist)))
  (let ((timer (run-at-time 3 nil
                            (lambda (s)
                              (setq my/eglot-defer-shutdown-timer-alist
                                    (assq-delete-all s my/eglot-defer-shutdown-timer-alist))
                              (when (and (jsonrpc-running-p s)
                                         (null (eglot--managed-buffers s)))
                                (apply orig-fn s args)))
                            server)))
    (push (cons server timer) my/eglot-defer-shutdown-timer-alist)))

(advice-add #'eglot-shutdown :around #'my/eglot-deferred-shutdown-a)

;; Workspace symbol navigation with Consult
(use-package consult-eglot
  :after (consult eglot)
  :bind (:map eglot-mode-map
              ([remap xref-find-apropos] . consult-eglot-symbols)))

;; Completion & Cape integration
(with-eval-after-load 'eglot
  (when (require 'cape nil t)
    (advice-add #'eglot-completion-at-point :around #'cape-wrap-buster)
    (advice-add #'eglot-completion-at-point :around #'cape-wrap-noninterruptible)
    (advice-add #'eglot-completion-at-point :around #'cape-wrap-nonexclusive)))

(defun my/eglot-managed-setup ()
  "Configure CAPFs and signature ElDoc for Eglot-managed buffers."
  (when (bound-and-true-p eglot--managed-mode)
    (let* ((mode-capfs (cl-remove-if
                        (lambda (fn)
                          (or (not (symbolp fn))
                              (memq fn '(eglot-completion-at-point
                                         yasnippet-capf
                                         cape-file
                                         cape-dabbrev
                                         tags-completion-at-point-function
                                         t))))
                        completion-at-point-functions))
           (eglot-capf (if (and (require 'cape nil t) (fboundp 'yasnippet-capf))
                           (cape-capf-super #'eglot-completion-at-point #'yasnippet-capf)
                         #'eglot-completion-at-point)))
      (setq-local completion-at-point-functions
                  `(cape-file ,eglot-capf ,@mode-capfs)))
    (setq-local eldoc-documentation-functions
                (cons #'eglot-signature-eldoc-function
                      (remove #'eglot-signature-eldoc-function eldoc-documentation-functions)))))

(add-hook 'eglot-managed-mode-hook #'my/eglot-managed-setup)

;; ElDoc & Hover Documentation
(defun my/eldoc-message-command-p-a (orig-fn command)
  "Allow ElDoc messages during insert mode and for Evil/electric commands."
  (or (and (bound-and-true-p evil-mode)
           (evil-insert-state-p))
      (and (symbolp command)
           (let ((name (symbol-name command)))
             (or (string-prefix-p "evil-" name)
                 (string-prefix-p "c-electric-" name))))
      (funcall orig-fn command)))

(with-eval-after-load 'eldoc
  (advice-add #'eldoc--message-command-p :around #'my/eldoc-message-command-p-a)
  (eldoc-add-command-completions "evil-"))

(with-eval-after-load 'corfu
  (advice-remove #'eldoc-display-message-no-interference-p #'corfu--eldoc-advice))

(defun my/eldoc-doc-buffer-focus-a (&optional interactive)
  "Focus the ElDoc documentation window when opened interactively."
  (when interactive
    (when-let* ((win (and (bound-and-true-p eldoc--doc-buffer)
                          (buffer-live-p eldoc--doc-buffer)
                          (get-buffer-window eldoc--doc-buffer))))
      (select-window win))))

(advice-add #'eldoc-doc-buffer :after #'my/eldoc-doc-buffer-focus-a)

(defun my/eldoc-doc-and-focus ()
  "Open ElDoc documentation for symbol at point and jump focus directly into that window.
If already inside the documentation window, close it and return."
  (interactive)
  (if (and (bound-and-true-p eldoc--doc-buffer)
           (eq (current-buffer) eldoc--doc-buffer))
      (quit-window)
    (eldoc-print-current-symbol-info t)))

(with-eval-after-load 'eglot
  (evil-define-key 'normal eglot-mode-map
    (kbd "K")  #'my/eldoc-doc-and-focus
    (kbd "gy") #'eglot-find-typeDefinition))

;; Code action helper
(defun my/eglot-code-actions-always-prompt ()
  "Show the code actions menu even if there is only one candidate."
  (interactive)
  (let ((eglot--suggestion-overlay nil))
    (call-interactively #'eglot-code-actions)))

;; Auto-connect Eglot when async direnv finishes
(with-eval-after-load 'envrc
  (defun my/envrc-connect-eglot-a (status)
    "Auto-connect Eglot when direnv completes in the background."
    (when (eq status 'success)
      (dolist (buf (envrc--mode-buffers))
        (when (string= default-directory (buffer-local-value 'envrc--env-dir buf))
          (with-current-buffer buf
            (if (bound-and-true-p eglot--managed-mode)
                (eglot-reconnect (eglot-current-server))
              (when (and buffer-file-name (derived-mode-p 'prog-mode))
                (condition-case nil
                    (apply #'eglot--connect (eglot--guess-contact))
                  (error nil)))))))))
  (advice-add #'envrc--direnv-set-status :after #'my/envrc-connect-eglot-a))

;; Evil LSP Keybindings
(evil-define-key '(normal visual motion) 'global
  (kbd "<leader> c a") #'my/eglot-code-actions-always-prompt
  (kbd "<leader> c s") #'consult-eglot-symbols
  (kbd "<leader> r n") #'eglot-rename)

(provide 'init-lsp)
