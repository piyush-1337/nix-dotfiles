;;; init-dev.el -*- lexical-binding: t; -*-

(use-package envrc
  :custom
  (envrc-async t)
  ;; Shell commands inherit the caller's environment before their output mode starts.
  (envrc-global-modes '((not shell-command-mode) t))
  :hook (after-init . envrc-global-mode)
  :config
  ;; Activate envrc early before major mode hooks run
  (add-hook 'envrc-global-mode-hook
            (lambda ()
              (remove-hook 'after-change-major-mode-hook #'envrc-global-mode-enable-in-buffer)
              (add-hook 'change-major-mode-after-body-hook #'envrc-global-mode-enable-in-buffer 100))))

(use-package project
  :ensure nil
  :custom
  (project-switch-commands #'project-find-file)
  :config
  (when (file-directory-p "~/dev/projects/")
    (project-remember-projects-under "~/dev/projects/")))

(add-to-list 'trusted-content "~/dev/")
(add-to-list 'trusted-content "/etc/nixos-dotfiles/")

(use-package flymake
  :ensure nil
  :custom
  (flymake-show-diagnostics-at-end-of-line 'short)
  (flymake-suppress-zero-counters t))

;; Language Modes
(add-hook 'lisp-data-mode-hook
          (lambda ()
            (font-lock-add-keywords nil
                                    '(("(\\|)\\|\\[\\|\\]" 0 'font-lock-bracket-face)))))

(use-package nix-mode
  :mode "\\.nix\\'")

(use-package rust-mode
  :mode "\\.rs\\'")

(use-package kdl-mode
  :mode "\\.kdl\\'")

(use-package markdown-mode
  :mode (("README\\.md\\'" . gfm-mode)
         ("\\.md\\'" . markdown-mode)
         ("\\.markdown\\'" . markdown-mode))
  :custom
  (markdown-hide-markup t)
  (markdown-fontify-code-blocks-natively t)
  (markdown-header-scaling t)
  (markdown-header-scaling-values '(1.4 1.25 1.15 1.05 1.0 1.0))
  (markdown-enable-math t)
  (markdown-list-indent-width 2)
  :config
  (evil-define-key 'normal markdown-mode-map
    (kbd "<leader> m h") #'markdown-toggle-markup-hiding
    (kbd "<leader> m i") #'markdown-toggle-inline-images)
  (evil-define-key 'normal gfm-mode-map
    (kbd "<leader> m h") #'markdown-toggle-markup-hiding
    (kbd "<leader> m i") #'markdown-toggle-inline-images))

(use-package verilog-ts-mode
  :init
  (add-to-list 'major-mode-remap-alist '(verilog-mode . verilog-ts-mode))
  :custom
  (verilog-auto-newline nil)
  :hook
  (verilog-ts-mode . (lambda () (setq-local indent-tabs-mode nil)))
  :config
  ;; Replace verilog-mode's legacy electric bindings so treesit/electric-indent handles them
  (dolist (key '(";" ":" "`"))
    (define-key verilog-ts-mode-map key #'self-insert-command))
  (define-key verilog-ts-mode-map (kbd "RET") #'newline))

;; Tree-sitter Language Configuration
(setq treesit-font-lock-level 4)
(add-to-list 'major-mode-remap-alist '(rust-mode . rust-ts-mode))
(add-to-list 'major-mode-remap-alist '(c-mode . c-ts-mode))
(add-to-list 'major-mode-remap-alist '(c++-mode . c++-ts-mode))
(add-to-list 'major-mode-remap-alist '(c-or-c++-mode . c-or-c++-ts-mode))

(setq-default c-ts-common-list-indent-style 'simple)

(defun my/c++-ts-mode-setup-indent ()
  "Do not indent declarations inside namespaces (matches .clang-format NamespaceIndentation: None)."
  (setq-local treesit-simple-indent-rules
              `((cpp
                 ((n-p-gp nil "declaration_list" "namespace_definition") column-0 0)
                 ((match "}" "namespace_definition") column-0 0)
                 ,@(alist-get 'cpp treesit-simple-indent-rules)))))

(add-hook 'c++-ts-mode-hook #'my/c++-ts-mode-setup-indent)

;; Electric indent punctuation cleanup for C/C++
(dolist (hook '(c-ts-base-mode-hook c-mode-hook c++-mode-hook c-ts-mode-hook c++-ts-mode-hook))
  (add-hook hook (lambda () (setq-local electric-indent-chars '(?\n ?\})))))

;; C++ Module File Extensions
(add-to-list 'auto-mode-alist '("\\.\\(cppm\\|cxxm\\|ixx\\)\\'" . c++-ts-mode))

;; Compilation Buffer Settings
(setq compilation-scroll-output t
      compilation-always-kill t)

(use-package casebook
  :vc (:url "https://github.com/piyush-1337/casebook.el")
  :demand t
  :custom
  (casebook-case-directory ".test")
  (casebook-input-pattern "{stem}_input{id}.txt")
  (casebook-output-pattern "{stem}_output{id}.txt")
  (casebook-executable-pattern "/tmp/sol_{stem}")
  (casebook-compiler-flags '("-std=c++23" "-O2" "-Wall" "-Wextra" "-Wconversion" "-DLOCAL"))
  :config
  (evil-define-key '(normal visual motion) 'global
    (kbd "<leader> t r") #'casebook-run
    (kbd "<leader> t a") #'casebook-add-case
    (kbd "<leader> t e") #'casebook-edit-case
    (kbd "<leader> r t") #'casebook-receive))

;; Indentation & Formatting
(use-package dtrt-indent
  :hook (prog-mode . dtrt-indent-mode))

(use-package apheleia
  :config
  (setf (alist-get 'slang-format apheleia-formatters)
        '("slang-format" "--assume-filename"
          (or (apheleia-formatters-local-buffer-file-name)
              (apheleia-formatters-mode-extension) ".sv")))
  (setf (alist-get 'stylua apheleia-formatters)
        '("stylua" "--search-parent-directories" "-"))
  (setf (alist-get 'verilog-mode apheleia-mode-alist) 'slang-format)
  (setf (alist-get 'verilog-ts-mode apheleia-mode-alist) 'slang-format)
  (apheleia-global-mode 1))

(evil-define-key '(normal visual motion) 'global
  (kbd "<leader> c f") #'apheleia-format-buffer
  (kbd "<leader> c d") #'consult-flymake
  (kbd "<leader> c c") #'project-compile
  (kbd "<leader> c r") #'recompile
  "[d"                 #'flymake-goto-prev-error
  "]d"                 #'flymake-goto-next-error)

(provide 'init-dev)
