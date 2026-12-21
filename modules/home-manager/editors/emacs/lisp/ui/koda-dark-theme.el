;;; koda-dark-theme.el --- Koda Dark for Emacs -*- lexical-binding: t; -*-

;; Palette and highlight mappings adapted from oskarnurm/koda.nvim (f37326c).
;; The MIT License (MIT)
;;
;; Copyright (c) 2026 Karl Oskar Joosep Nurm
;;
;; Permission is hereby granted, free of charge, to any person obtaining a copy
;; of this software and associated documentation files (the "Software"), to deal
;; in the Software without restriction, including without limitation the rights
;; to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
;; copies of the Software, and to permit persons to whom the Software is
;; furnished to do so, subject to the following conditions:
;;
;; The above copyright notice and this permission notice shall be included in all
;; copies or substantial portions of the Software.
;;
;; THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
;; IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
;; FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
;; AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
;; LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
;; OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
;; SOFTWARE.

(deftheme koda-dark
  "The Koda Dark palette for GNU Emacs."
  :background-mode 'dark)

(let ((bg "#000000") (fg "#b0b0b0") (line "#272727")
      (dim "#474747") (comment "#687176") (keyword "#8c9093")
      (emphasis "#c4c6c8") (gold "#baa478") (info "#8ebeec")
      (sage "#9eb397") (green "#86cd82") (red "#ff7676"))
  ;; Group related faces so syntax and semantic tokens share a palette.
  (dolist (row
           `(;; Editor surfaces
             ((default corfu-default tooltip) :foreground ,fg :background ,bg)
             ((cursor corfu-bar) :background ,fg)
             ((fringe) :background ,bg :foreground ,dim)
             ((line-number) :background ,bg :foreground ,comment)
             ((line-number-current-line) :background ,bg :foreground ,emphasis :weight bold)
             ((hl-line region) :background ,line :extend t)
             ((highlight lazy-highlight eglot-highlight-symbol-face) :background ,line)
             ((mode-line mode-line-active) :foreground ,fg :background ,line :box nil)
             ((mode-line-inactive) :foreground ,comment :background ,line :box nil)
             ((window-divider vertical-border) :foreground ,dim)
             ((shadow eglot-inlay-hint-face) :foreground ,comment)
             ((minibuffer-prompt match) :foreground ,gold)
             ((link) :foreground ,info :underline t)
             ((show-paren-match) :foreground ,emphasis :weight bold)
             ((isearch) :foreground ,gold :background "#383223")

             ;; Font Lock, Tree-sitter and Eglot
             ((font-lock-keyword-face font-lock-type-face font-lock-operator-face
                                      font-lock-delimiter-face font-lock-punctuation-face
                                      eglot-semantic-keyword eglot-semantic-modifier eglot-semantic-operator
                                      eglot-semantic-type eglot-semantic-class eglot-semantic-interface
                                      eglot-semantic-enum eglot-semantic-typeParameter) :foreground ,keyword)
             ((font-lock-function-name-face font-lock-function-call-face
                                            eglot-semantic-function eglot-semantic-method) :foreground ,emphasis :weight semi-bold)
             ((font-lock-string-face eglot-semantic-string) :foreground ,sage)
             ((font-lock-comment-face font-lock-comment-delimiter-face font-lock-doc-face)
              :foreground ,comment)
             ((font-lock-variable-name-face font-lock-variable-use-face
                                            font-lock-property-name-face font-lock-property-use-face
                                            font-lock-bracket-face font-lock-preprocessor-face font-lock-escape-face
                                            eglot-semantic-variable eglot-semantic-parameter eglot-semantic-property
                                            eglot-semantic-namespace eglot-semantic-struct) :foreground ,fg)
             ((font-lock-builtin-face eglot-semantic-macro eglot-semantic-lifetime) :foreground ,fg)
             ;; Let the token type determine the color at declarations and uses.
             ((eglot-semantic-defaultLibrary eglot-semantic-readonly eglot-semantic-definition
                                             eglot-semantic-declaration eglot-semantic-modification eglot-semantic-static) :inherit nil)
             ((font-lock-constant-face font-lock-number-face
                                       eglot-semantic-enumMember eglot-semantic-number
                                       eglot-semantic-boolean) :foreground ,gold)

             ;; Completion, diagnostics and diffs
             ((corfu-border) :background ,dim)
             ((corfu-current vertico-current) :foreground ,fg :background ,line :weight bold)
             ((completions-common-part orderless-match-face-0 orderless-match-face-1
                                       orderless-match-face-2 orderless-match-face-3) :foreground ,gold)
             ((completions-annotations) :foreground ,comment)
             ((error) :foreground ,red)
             ((warning) :foreground ,gold)
             ((success) :foreground ,green)
             ((flymake-error) :underline (:style wave :color ,red))
             ((flymake-warning) :underline (:style wave :color ,gold))
             ((flymake-note) :underline (:style wave :color ,info))
             ((diff-added magit-diff-added magit-diff-added-highlight)
              :foreground ,green :background "#283628" :extend t)
             ((diff-removed magit-diff-removed magit-diff-removed-highlight)
              :foreground ,red :background "#402424" :extend t)
             ((diff-changed) :foreground ,gold :background "#383223" :extend t)
             ((diff-hl-insert) :foreground ,green :background ,green)
             ((diff-hl-delete) :foreground ,red :background ,red)
             ((diff-hl-change) :foreground ,gold :background ,gold)

             ;; Navigation and markup
             ((dired-directory) :foreground ,emphasis)
             ((dired-symlink) :foreground ,info)
             ((org-document-title org-level-1 org-level-2 org-level-3 org-level-4
                                  org-level-5 org-level-6 org-level-7 org-level-8 markdown-header-face)
              :foreground ,emphasis :weight bold)
             ((org-code org-verbatim markdown-inline-code-face) :foreground ,gold)

             ;; Magit
             ((magit-section-heading magit-section-heading-selection) :foreground ,gold :weight bold)
             ((magit-section-highlight magit-diff-file-heading-highlight magit-diff-context-highlight)
              :background ,line)
             ((magit-diff-file-heading) :foreground ,sage :weight semi-bold)
             ((magit-diff-hunk-heading) :foreground ,fg :background ,line)
             ((magit-diff-hunk-heading-highlight) :foreground ,emphasis :background ,dim)
             ((magit-diff-context) :foreground ,keyword)
             ((magit-diffstat-added) :foreground ,green)
             ((magit-diffstat-removed) :foreground ,red)
             ((magit-hash magit-log-date) :foreground ,comment)
             ((magit-log-graph) :foreground ,dim)
             ((magit-log-author magit-branch-remote magit-branch-remote-head) :foreground ,sage)
             ((magit-branch-local magit-branch-current magit-head) :foreground ,info)
             ((magit-tag) :foreground ,gold)))
    (dolist (face (car row))
      (custom-theme-set-faces 'koda-dark `(,face ((t ,(cdr row))))))))

(provide-theme 'koda-dark)
;;; koda-dark-theme.el ends here
