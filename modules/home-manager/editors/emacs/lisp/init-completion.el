;;; init-completion.el -*- lexical-binding: t; -*-

(use-package which-key
  :ensure nil
  :init
  (which-key-mode 1)
  :custom
  (which-key-idle-delay 0.4))

(use-package vertico
  :init
  (vertico-mode 1)
  :custom
  (vertico-cycle t)
  (vertico-count 12)
  :bind (:map vertico-map
	      ("C-j" . vertico-next)
	      ("C-k" . vertico-previous)))

(use-package vertico-directory
  :after vertico
  :ensure nil
  :bind (:map vertico-map
	      ("RET" . vertico-directory-enter)
	      ("DEL" . vertico-directory-delete-char))
  :hook (rfn-eshadow-update-overlay . vertico-directory-tidy))

(use-package hotfuzz)

(use-package orderless
  :custom
  (completion-styles '(orderless hotfuzz basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles orderless hotfuzz partial-completion))
                                   (eglot-capf (styles orderless basic))))
  (orderless-matching-styles '(orderless-literal
			       orderless-regexp)))

(use-package marginalia
  :init
  (marginalia-mode 1))

(use-package nerd-icons-completion
  :after marginalia
  :config
  (nerd-icons-completion-mode 1)
  (nerd-icons-completion-marginalia-setup))

(use-package consult
  :custom
  (consult-async-min-input 2)
  (xref-show-xrefs-function #'consult-xref)
  (xref-show-definitions-function #'consult-xref)
  :bind (("C-x b" . consult-buffer)
	 ("M-y" . consult-yank-pop)))

(defun my/project-find-file (&optional include-all)
  "Find a file in the current project with live Consult preview."
  (interactive "P")
  (require 'consult)
  (require 'project)
  (let* ((pr (project-current t))
         (root (project-root pr))
         (default-directory root)
         (prefix (expand-file-name root))
         (files (if include-all
                    (project--files-in-directory
                     root (mapcar (lambda (d) (concat d "/")) vc-directory-exclusion-list))
                  (project-files pr)))
         (rel-files (mapcar (lambda (f)
                              (if (string-prefix-p prefix f)
                                  (substring f (length prefix))
                                (file-relative-name f prefix)))
                            files)))
    (consult--read
     rel-files
     :prompt (format "Find file in %s: " (abbreviate-file-name root))
     :require-match t
     :category 'project-file
     :state (consult--file-state)
     :history 'my/project-find-file-history)))

(defun my/embark-export-write ()
  "Export current completion candidates, switching to writable mode when supported."
  (interactive)
  (require 'embark)
  (let* ((type (plist-get (embark--maybe-transform-candidates) :type))
         (mode-fn (pcase type
                    ('consult-grep (require 'wgrep) #'wgrep-change-to-wgrep-mode)
                    ('file #'wdired-change-to-wdired-mode)
                    ('consult-location #'occur-edit-mode)
                    ('consult-xref #'xref-change-to-xref-edit-mode))))
    (dlet ((embark-after-export-hook
            (if mode-fn
                (append embark-after-export-hook (list mode-fn))
              embark-after-export-hook)))
      (embark-export))))

(use-package embark
  :bind (("C-;" . embark-act)
	 ("C-h B" . embark-bindings)
	 :map minibuffer-local-map
	 ("C-c C-e" . my/embark-export-write)
	 ("C-c C-o" . embark-collect)))

(use-package embark-consult
  :after (embark consult)
  :demand t)

(use-package wgrep
  :custom
  (wgrep-auto-save-buffer t))

(provide 'init-completion)
