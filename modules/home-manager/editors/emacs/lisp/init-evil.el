;;; init-evil.el -*- lexical-binding: t; -*-

(use-package evil
  :init
  (setq evil-want-integration t)
  (setq evil-want-keybinding nil)
  (setq evil-want-C-u-scroll t)
  (setq evil-undo-system 'undo-redo)

  :config
  (evil-mode 1)

  (define-key evil-motion-state-map (kbd "H") #'evil-first-non-blank)
  (define-key evil-motion-state-map (kbd "L") #'evil-end-of-line)

  (define-key evil-normal-state-map (kbd "C-s") #'save-buffer)
  (define-key evil-insert-state-map (kbd "C-s") #'save-buffer)
  (define-key evil-visual-state-map (kbd "C-s") #'save-buffer)
  (global-set-key (kbd "C-s") #'save-buffer)

  (evil-set-leader '(normal visual motion) (kbd "SPC"))
  (evil-define-key '(normal visual motion) 'global
    (kbd "<leader> SPC") #'my/project-find-file
    (kbd "<leader> ,")   #'consult-buffer
    (kbd "<leader> s b") #'consult-line
    (kbd "<leader> s g") #'consult-ripgrep

    (kbd "<leader> p p") #'project-switch-project
    (kbd "<leader> p f") #'my/project-find-file
    (kbd "<leader> p d") #'project-dired

    (kbd "<leader> w")   evil-window-map)

  (define-key evil-window-map (kbd "d") #'evil-window-delete)
  (define-key evil-window-map (kbd "m") #'delete-other-windows)
  (define-key evil-window-map (kbd "u") #'winner-undo)
  (define-key evil-window-map (kbd "U") #'winner-redo)

  (defvar-keymap evil-window-resize-repeat-map
    :doc "Repeat map for window resizing."
    ">" #'evil-window-increase-width
    "<" #'evil-window-decrease-width
    "+" #'evil-window-increase-height
    "-" #'evil-window-decrease-height
    "=" #'balance-windows
    "_" #'evil-window-set-height
    "|" #'evil-window-set-width)

  (dolist (cmd '(evil-window-increase-width
                 evil-window-decrease-width
                 evil-window-increase-height
                 evil-window-decrease-height
                 balance-windows
                 evil-window-set-height
                 evil-window-set-width))
    (put cmd 'repeat-map 'evil-window-resize-repeat-map))

  (with-eval-after-load 'winner
    (keymap-set winner-repeat-map "u" #'winner-undo)
    (keymap-set winner-repeat-map "U" #'winner-redo)))


(use-package evil-collection
  :after evil
  :config
  (evil-collection-init))


(use-package evil-escape
  :init
  (setq-default evil-escape-key-sequence "jk")
  (setq-default evil-escape-delay 0.15)
  (setq-default evil-escape-excluded-states '(visual))
  (setq evil-escape-excluded-major-modes '(eat-mode
                                           term-mode
                                           vterm-mode
                                           eshell-mode))
  :config
  (add-hook 'evil-escape-inhibit-functions #'evil-escape--is-magit-buffer)
  (evil-escape-mode 1))


;; Preserve cursor position when re-indenting with =
(defun my/evil-indent-preserve-cursor-a (orig-fn &rest args)
  "Preserve cursor position when indenting with =."
  (save-excursion (apply orig-fn args)))
(advice-add #'evil-indent :around #'my/evil-indent-preserve-cursor-a)

;; Insert blank lines without leaving normal mode
(defun my/evil-insert-newline-below (count)
  "Insert COUNT blank line(s) below current line without leaving normal mode."
  (interactive "p")
  (dotimes (_ count)
    (save-excursion (evil-insert-newline-below))))

(defun my/evil-insert-newline-above (count)
  "Insert COUNT blank line(s) above current line without leaving normal mode."
  (interactive "p")
  (dotimes (_ count)
    (save-excursion (evil-insert-newline-above))))

(define-key evil-normal-state-map (kbd "] SPC") #'my/evil-insert-newline-below)
(define-key evil-normal-state-map (kbd "[ SPC") #'my/evil-insert-newline-above)

;; Reselect last pasted region in visual mode
(defun my/evil-reselect-paste ()
  "Return to visual mode and reselect the last pasted region."
  (interactive)
  (when evil-last-paste
    (cl-destructuring-bind (_ _ _ beg end &optional _) evil-last-paste
      (evil-visual-make-selection
       (save-excursion (goto-char beg) (point-marker))
       end))))
(define-key evil-normal-state-map "gp" #'my/evil-reselect-paste)

;; Move visually selected lines up/down, re-indent, and keep selection
(defun my/evil-move-lines (n)
  "Move selected lines by N (down if > 0, up if < 0), re-indent, and keep selection."
  (let* ((beg (save-excursion (goto-char evil-visual-beginning) (line-beginning-position)))
         (end (save-excursion (goto-char evil-visual-end)
                              (if (and (> (point) beg) (bolp))
                                  (point)
                                (line-beginning-position 2))))
         (max-line (count-lines (point-min) (point-max)))
         (target (if (> n 0)
                     (+ (line-number-at-pos (1- end)) n)
                   (+ (line-number-at-pos beg) n -1))))
    (when (<= 0 target max-line)
      (evil-with-single-undo
        (evil-move beg end target)
        (save-excursion
          (indent-region evil-visual-mark
                         (progn (goto-char evil-visual-point) (line-end-position))))
        (evil-visual-make-selection evil-visual-mark evil-visual-point 'line)))))

(evil-define-command my/evil-move-lines-down (count)
  "Move visually selected lines down COUNT lines."
  :keep-visual t
  (interactive "<c>")
  (my/evil-move-lines (or count 1)))

(evil-define-command my/evil-move-lines-up (count)
  "Move visually selected lines up COUNT lines."
  :keep-visual t
  (interactive "<c>")
  (my/evil-move-lines (- (or count 1))))

(define-key evil-visual-state-map "J" #'my/evil-move-lines-down)
(define-key evil-visual-state-map "K" #'my/evil-move-lines-up)

;; Argument text objects: 'cia' (change inner argument), 'daa' (delete argument + comma)
(use-package evil-args
  :after evil
  :config
  (define-key evil-inner-text-objects-map "a" #'evil-inner-arg)
  (define-key evil-outer-text-objects-map "a" #'evil-outer-arg)
  (define-key evil-normal-state-map (kbd "]a") #'evil-forward-arg)
  (define-key evil-normal-state-map (kbd "[a") #'evil-backward-arg)
  (define-key evil-motion-state-map (kbd "]a") #'evil-forward-arg)
  (define-key evil-motion-state-map (kbd "[a") #'evil-backward-arg))

;; Indentation text objects: 'vii' (select at current indent), 'vai' (select current indent + header)
(use-package evil-indent-plus
  :after evil
  :config
  (evil-indent-plus-default-bindings))

(use-package evil-commentary
  :after evil
  :config
  ;; Keep 'gy' unbound here so Eglot's type-definition binding stays active
  (define-key (evil-get-auxiliary-keymap evil-commentary-mode-map 'normal) (kbd "gy") nil t)
  (evil-commentary-mode 1))

(use-package evil-mc
  :after evil
  :config
  (global-evil-mc-mode 1)
  (add-to-list 'evil-mc-incompatible-minor-modes 'evil-escape-mode))

(use-package evil-surround
  :after evil
  :config
  (global-evil-surround-mode 1))

(use-package evil-traces
  :after evil
  :config
  (evil-traces-mode 1))

(use-package evil-goggles
  :after evil
  :custom
  (evil-goggles-duration 0.1)
  (evil-goggles-pulse nil)
  (evil-goggles-enable-delete nil)
  (evil-goggles-enable-change nil)
  :config
  (evil-goggles-mode 1))

(use-package evil-numbers
  :after evil
  :config
  (define-key evil-normal-state-map (kbd "g=") #'evil-numbers/inc-at-pt)
  (define-key evil-normal-state-map (kbd "g-") #'evil-numbers/dec-at-pt)
  (define-key evil-visual-state-map (kbd "g=") #'evil-numbers/inc-at-pt-incremental)
  (define-key evil-visual-state-map (kbd "g-") #'evil-numbers/dec-at-pt-incremental)
  (define-key evil-visual-state-map (kbd "g+") #'evil-numbers/inc-at-pt))


(provide 'init-evil)
