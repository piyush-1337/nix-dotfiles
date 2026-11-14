;;; git-hunk-picker.el --- Pick Git hunks with Consult -*- lexical-binding: t; -*-
(require 'diff-mode)
(require 'consult)
(require 'vc-git)

(defun my/git-hunk-preview (header)
  "Show the body of the hunk at HEADER in the current patch buffer."
  (widen)
  (goto-char header)
  (let* ((body (line-beginning-position 2))
         (end (progn (diff-end-of-hunk) (point))))
    (font-lock-ensure header end)
    (narrow-to-region body end)
    (goto-char body)))

(defun my/git-hunk-path (header)
  "Return the repository-relative path in a Git patch file HEADER."
  (let ((path (string-trim-right (substring header 4) "\t+")))
    (unless (equal path "/dev/null")
      (substring (if (string-prefix-p "\"" path) (read path) path) 2))))

(defun my/git-hunk-label (path line status side)
  "Format a picker row for PATH at LINE with Git STATUS and SIDE."
  (concat (propertize status 'face
                      (pcase status ("A" 'success) ("D" 'error) (_ 'warning)))
          "  "
          (when (fboundp 'nerd-icons-icon-for-file)
            (concat (nerd-icons-icon-for-file path) " "))
          (propertize (or (file-name-directory path) "") 'face 'shadow)
          (propertize (file-name-nondirectory path) 'face 'bold)
          (propertize (format ":%d" line) 'face 'consult-line-number)
          "  " (propertize side 'face 'shadow)))

(defun my/git-hunk-picker ()
  "Preview working-tree and staged Git hunks with Consult."
  (interactive)
  (let ((root (or (vc-git-root default-directory) (user-error "Outside a Git repository")))
        (buf (generate-new-buffer "*Git hunks*"))
        entries)
    (unwind-protect
        (progn
          (with-current-buffer buf
            (setq default-directory root)
            (dolist (side '("unstaged" "staged"))
              (let ((start (point)) path status)
                (unless (zerop (apply #'process-file "git" nil t nil
                                      "-c" "core.quotePath=false" "diff" "--no-color" "--no-ext-diff"
                                      "--src-prefix=a/" "--dst-prefix=b/" "--diff-filter=u"
                                      (when (equal side "staged") '("--cached"))))
                  (user-error "Git diff failed for %s" side))
                (goto-char start)
                (while (re-search-forward "^diff --git .*\\|^@@ -[0-9,]+ +\\+\\([0-9]+\\)" nil t)
                  (if-let* ((line (match-string 1)))
                      (push (cons (my/git-hunk-label path (max 1 (string-to-number line)) status side)
                                  (line-beginning-position))
                            entries)
                    (setq status "M")
                    (while (and (zerop (forward-line 1))
                                (not (eobp))
                                (not (looking-at "^\\(?:diff --git \\|@@ \\|--- \\)")))
                      (cond ((looking-at "rename from ") (setq status "R"))
                            ((looking-at "copy from ") (setq status "C"))))
                    (when (looking-at "--- \\(.*\\)\n\\+\\+\\+ .*")
                      (let* ((headers (split-string (match-string 0) "\n"))
                             (old (my/git-hunk-path (car headers)))
                             (new (my/git-hunk-path (cadr headers))))
                        (setq path (or new old))
                        (cond ((null old) (setq status "A"))
                              ((null new) (setq status "D")))))))
                (goto-char (point-max))))
            (unless entries (user-error "No Git diff hunks"))
            (diff-mode)
            (setq buffer-read-only t)
            (setq entries (nreverse entries)))
          (pcase-let ((`(,source ,_ ,bounds ,variant . ,_)
                       (save-window-excursion
                         (switch-to-buffer buf)
                         (my/git-hunk-preview (cdar entries))
                         (let ((entry
                                (consult--read
                                 entries :prompt "Git hunk: " :category 'git-hunk
                                 :require-match t :sort nil :lookup #'consult--lookup-cons
                                 :state (lambda (action candidate)
                                          (when (and (eq action 'preview) candidate)
                                            (with-current-buffer buf
                                              (my/git-hunk-preview (cdr candidate))))))))
                           (widen)
                           (goto-char (cdr entry)))
                         (forward-line 1)
                         (while (looking-at " ") (forward-line 1))
                         (let ((diff-jump-to-old-file nil))
                           (unless (and-let* ((path (diff-find-file-name nil t)))
                                     (file-regular-p path))
                             (user-error "This hunk has no working-tree file"))
                           (diff-find-source-location nil nil t)))))
            (switch-to-buffer source)
            (goto-char (+ (car bounds) (cdr variant)))
            (beginning-of-line)))
      (when buf (kill-buffer buf)))))

(provide 'git-hunk-picker)
