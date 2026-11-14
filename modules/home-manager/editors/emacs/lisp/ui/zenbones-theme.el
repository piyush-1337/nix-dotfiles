;;; zenbones-theme.el --- Authentic port of Zenbones dark for Emacs -*- lexical-binding: t; no-byte-compile: t; -*-

(deftheme zenbones
  "Authentic Zenbones Dark color theme for GNU Emacs.")

(let ((class '((class color) (min-colors 89)))
      ;; Pure neutral black background & neutral surfaces (no brown tint)
      (bg            "#000000") ; Pure neutral black
      (fg            "#B4BDC3") ; Cool light stone
      (fg-dim        "#979FA4") ; Secondary stone
      (fg-muted      "#6E6763") ; Comments / muted stone
      (fg-subtle     "#4E4E4E") ; Faint text / line endings
      (bg-line       "#121212") ; Neutral subtle cursor line
      (bg-selection  "#5E6266") ; Neutral selection
      (bg-float      "#22201F") ; Floating menus (Corfu)
      (bg-float-sel  "#383330") ; Popup selection
      (border-float  "#554D48") ; Popup borders
      (border-win    "#242424") ; Neutral window dividers
      (modeline-bg   "#1C1C1C") ; Neutral active modeline
      (modeline-nc   "#121212") ; Neutral inactive modeline
      (cursor        "#C4CACF") ; Cursor
      (linum         "#4A4A4A") ; Neutral line numbers
      (type          "#A1938C") ; Types / classes
      (constant      "#868C91") ; Constants / numbers
      (string        "#868C91") ; Strings
      (delimiter     "#867A74") ; Brackets / punctuation
      (inlay-fg      "#6E6763") ; Inlay hint text
      (symbol-hl     "#835844") ; LSP reference / symbol highlight (ColorColumn)

      ;; Diagnostic & Diff Accents
      (rose          "#DE6E7C") ; Error / Deletion
      (rose-bg       "#272020")
      (rose-diff-bg  "#3E2225")
      (leaf          "#819B69") ; Success / Addition
      (leaf-bg       "#212220")
      (leaf-diff-bg  "#232D1A")
      (wood          "#B77E64") ; Warning / Notice
      (wood-bg       "#242120")
      (water         "#6099C0") ; Info / Modification
      (water-bg      "#202223")
      (water-diff-bg "#1D2C36")
      (blossom       "#B279A7") ; Hint / Search match
      (blossom-bg    "#252024")
      (search-bg     "#65435E") ; Search selection
      (search-inc    "#BF8FB5") ; IncSearch active
      (sky           "#66A5AD")) ; Links / Special UI

  (custom-theme-set-faces
   'zenbones

   ;; =========================================================================
   ;; Core Editor & Frame Faces
   ;; =========================================================================
   `(default ((,class (:foreground ,fg :background ,bg))))
   `(cursor ((,class (:background ,cursor :foreground ,bg))))
   `(region ((,class (:background ,bg-selection :extend t))))
   `(secondary-selection ((,class (:background ,bg-float-sel :extend t))))
   `(highlight ((,class (:background ,bg-line))))
   `(hl-line ((,class (:background ,bg-line :extend t))))
   `(fringe ((,class (:background nil :foreground ,linum))))
   `(line-number ((,class (:foreground ,linum :background nil))))
   `(line-number-current-line ((,class (:foreground ,fg :background ,bg-line :weight bold))))
   `(vertical-border ((,class (:foreground ,border-win))))
   `(window-divider ((,class (:foreground ,border-win))))
   `(window-divider-first-pixel ((,class (:foreground ,border-win))))
   `(window-divider-last-pixel ((,class (:foreground ,border-win))))
   `(minibuffer-prompt ((,class (:foreground ,type :weight bold))))
   `(shadow ((,class (:foreground ,fg-muted))))
   `(link ((,class (:foreground ,sky :underline t))))
   `(link-visited ((,class (:foreground ,water :underline t))))
   `(match ((,class (:foreground ,blossom :weight bold))))
   `(error ((,class (:foreground ,rose :weight bold))))
   `(warning ((,class (:foreground ,wood :weight bold))))
   `(success ((,class (:foreground ,leaf :weight bold))))
   `(escape-glyph ((,class (:foreground ,wood))))
   `(homoglyph ((,class (:foreground ,wood))))
   `(help-key-binding ((,class (:inherit nil :foreground ,type :background ,bg-float-sel :box nil :weight bold))))

   ;; =========================================================================
   ;; Modeline
   ;; =========================================================================
   `(mode-line ((,class (:foreground ,fg :background ,modeline-bg :box (:line-width 1 :color ,modeline-bg)))))
   `(mode-line-inactive ((,class (:foreground ,fg-dim :background ,modeline-nc :box (:line-width 1 :color ,modeline-nc)))))
   `(mode-line-buffer-id ((,class (:foreground ,fg :weight bold))))
   `(mode-line-emphasis ((,class (:foreground ,leaf :weight bold))))
   `(mode-line-highlight ((,class (:foreground ,blossom))))

   ;; =========================================================================
   ;; Syntax Highlighting (Font-Lock & Tree-sitter)
   ;; Strictly adheres to Zenbones typography-first rules:
   ;; Keywords & Builtins: Bold (same tone as text)
   ;; Functions: Same tone as text
   ;; Variables: Secondary stone tone
   ;; Strings & Constants: Ash stone italic
   ;; Comments: Warm muted gray italic
   ;; =========================================================================
   `(font-lock-comment-face ((,class (:foreground ,fg-muted :slant italic))))
   `(font-lock-comment-delimiter-face ((,class (:foreground ,fg-muted :slant italic))))
   `(font-lock-doc-face ((,class (:foreground ,fg-muted :slant italic))))
   `(font-lock-string-face ((,class (:foreground ,string :slant italic))))
   `(font-lock-doc-markup-face ((,class (:foreground ,type :slant italic))))
   `(font-lock-constant-face ((,class (:foreground ,fg :slant italic))))
   `(font-lock-number-face ((,class (:foreground ,constant))))
   `(font-lock-keyword-face ((,class (:foreground ,fg :weight bold))))
   `(font-lock-builtin-face ((,class (:foreground ,fg :weight bold))))
   `(font-lock-preprocessor-face ((,class (:foreground ,fg :weight bold))))
   `(font-lock-function-name-face ((,class (:foreground ,fg))))
   `(font-lock-function-call-face ((,class (:foreground ,fg))))
   `(font-lock-variable-name-face ((,class (:foreground ,fg-dim))))
   `(font-lock-variable-use-face ((,class (:foreground ,fg-dim))))
   `(font-lock-property-name-face ((,class (:foreground ,fg-dim))))
   `(font-lock-property-use-face ((,class (:foreground ,fg-dim))))
   `(font-lock-type-face ((,class (:foreground ,type))))
   `(font-lock-delimiter-face ((,class (:foreground ,delimiter))))
   `(font-lock-bracket-face ((,class (:foreground ,delimiter))))
   `(font-lock-punctuation-face ((,class (:foreground ,delimiter))))
   `(font-lock-misc-punctuation-face ((,class (:foreground ,delimiter))))
   `(font-lock-operator-face ((,class (:foreground ,fg :weight bold))))
   `(font-lock-escape-face ((,class (:foreground ,fg-dim :weight bold))))
   `(font-lock-negation-char-face ((,class (:foreground ,rose :weight bold))))
   `(font-lock-warning-face ((,class (:foreground ,wood :weight bold))))
   `(font-lock-regexp-grouping-backslash ((,class (:foreground ,blossom :weight bold))))
   `(font-lock-regexp-grouping-construct ((,class (:foreground ,blossom :weight bold))))

   ;; =========================================================================
   ;; Search & Delimiter Matching
   ;; =========================================================================
   `(isearch ((,class (:foreground ,bg :background ,search-inc :weight bold))))
   `(isearch-fail ((,class (:foreground ,rose :weight bold))))
   `(lazy-highlight ((,class (:foreground ,fg :background ,search-bg))))
   `(show-paren-match ((,class (:foreground ,type :background ,symbol-hl :weight bold))))
   `(show-paren-match-expression ((,class (:background ,bg-line))))
   `(show-paren-mismatch ((,class (:foreground ,rose :background ,rose-bg :weight bold))))

   ;; =========================================================================
   ;; Autocomplete Popup (Corfu)
   ;; =========================================================================
   `(corfu-default ((,class (:background ,bg-float :foreground ,fg))))
   `(corfu-current ((,class (:background ,bg-float-sel :foreground ,fg))))
   `(corfu-border ((,class (:background ,border-float))))
   `(corfu-bar ((,class (:background ,border-win))))
   `(corfu-annotations ((,class (:foreground ,fg-muted :slant italic))))
   `(corfu-popupinfo ((,class (:background ,bg-float :foreground ,fg))))

   ;; =========================================================================
   ;; Vertico & Consult (Minibuffer Completion)
   ;; =========================================================================
   `(vertico-current ((,class (:background ,bg-line :foreground ,fg :weight bold))))
   `(vertico-group-title ((,class (:foreground ,type :weight bold))))
   `(vertico-group-separator ((,class (:foreground ,border-win))))
   `(consult-highlight-match ((,class (:foreground ,blossom :weight bold))))
   `(consult-preview-line ((,class (:background ,bg-line))))

   ;; =========================================================================
   ;; Diagnostics (Flymake)
   ;; =========================================================================
   `(flymake-error ((,class (:underline (:style wave :color ,rose) :foreground ,rose))))
   `(flymake-warning ((,class (:underline (:style wave :color ,wood) :foreground ,wood))))
   `(flymake-note ((,class (:underline (:style wave :color ,water) :foreground ,water))))
   `(flymake-error-echo ((,class (:foreground ,rose))))
   `(flymake-warning-echo ((,class (:foreground ,wood))))
   `(flymake-note-echo ((,class (:foreground ,water))))

   ;; =========================================================================
   ;; Git & Diffs (diff-hl & Majutsu / Magit)
   ;; =========================================================================
   `(diff-hl-insert ((,class (:foreground ,leaf :background ,leaf))))
   `(diff-hl-delete ((,class (:foreground ,rose :background ,rose))))
   `(diff-hl-change ((,class (:foreground ,water :background ,water))))
   `(diff-added ((,class (:foreground ,leaf :background ,leaf-diff-bg :extend t))))
   `(diff-removed ((,class (:foreground ,rose :background ,rose-diff-bg :extend t))))
   `(diff-changed ((,class (:foreground ,water :background ,water-diff-bg :extend t))))
   `(diff-header ((,class (:foreground ,wood :weight bold))))
   `(diff-file-header ((,class (:foreground ,type :weight bold))))
   `(diff-hunk-header ((,class (:foreground ,blossom :weight bold))))
   `(diff-refine-added ((,class (:foreground ,leaf :background ,leaf-diff-bg :weight bold))))
   `(diff-refine-removed ((,class (:foreground ,rose :background ,rose-diff-bg :weight bold))))
   `(magit-diff-added ((,class (:foreground ,leaf :background ,leaf-diff-bg :extend t))))
   `(magit-diff-added-highlight ((,class (:foreground ,leaf :background ,leaf-diff-bg :weight bold :extend t))))
   `(magit-diff-removed ((,class (:foreground ,rose :background ,rose-diff-bg :extend t))))
   `(magit-diff-removed-highlight ((,class (:foreground ,rose :background ,rose-diff-bg :weight bold :extend t))))
   `(magit-diff-file-heading ((,class (:foreground ,fg :weight bold))))
   `(magit-section-heading ((,class (:foreground ,fg :weight bold))))
   `(magit-branch-local ((,class (:foreground ,sky :weight bold))))
   `(magit-branch-remote ((,class (:foreground ,leaf :weight bold))))

   ;; =========================================================================
   ;; Dired
   ;; =========================================================================
   `(dired-directory ((,class (:foreground ,fg :weight bold))))
   `(dired-symlink ((,class (:foreground ,water :slant italic))))
   `(dired-ignored ((,class (:foreground ,fg-muted))))
   `(dired-marked ((,class (:foreground ,blossom :weight bold))))

   ;; =========================================================================
   ;; Markdown & Org Mode
   ;; =========================================================================
   `(markdown-header-face-1 ((,class (:foreground ,fg :weight bold :height 1.3))))
   `(markdown-header-face-2 ((,class (:foreground ,fg :weight bold :height 1.2))))
   `(markdown-header-face-3 ((,class (:foreground ,fg :weight bold :height 1.1))))
   `(markdown-header-face-4 ((,class (:foreground ,fg :weight bold))))
   `(markdown-code-face ((,class (:background ,bg-line :foreground ,type :extend t))))
   `(markdown-inline-code-face ((,class (:foreground ,type))))
   `(markdown-url-face ((,class (:foreground ,sky :underline t))))
   `(markdown-bold-face ((,class (:weight bold))))
   `(markdown-italic-face ((,class (:slant italic))))
   `(org-level-1 ((,class (:foreground ,fg :weight bold :height 1.3))))
   `(org-level-2 ((,class (:foreground ,fg :weight bold :height 1.2))))
   `(org-level-3 ((,class (:foreground ,fg :weight bold :height 1.1))))
   `(org-block ((,class (:background ,bg-line :extend t))))
   `(org-block-begin-line ((,class (:foreground ,fg-muted :background ,bg-line :slant italic :extend t))))
   `(org-block-end-line ((,class (:foreground ,fg-muted :background ,bg-line :slant italic :extend t))))
   `(org-code ((,class (:foreground ,type))))
   `(org-verbatim ((,class (:foreground ,constant))))
   `(org-date ((,class (:foreground ,water :underline t))))
   `(org-table ((,class (:foreground ,type))))

   ;; =========================================================================
   ;; LSP / Eglot (Symbol Highlights, Inlay Hints & Semantic Tokens)
   ;; =========================================================================
   `(eglot-highlight-symbol-face ((,class (:background ,symbol-hl :weight normal :underline nil))))
   `(eglot-inlay-hint-face ((,class (:foreground ,inlay-fg :background ,bg-line :height 0.85))))
   `(eglot-semantic-struct ((,class (:foreground ,type))))
   `(eglot-semantic-class ((,class (:foreground ,type))))
   `(eglot-semantic-type ((,class (:foreground ,type))))
   `(eglot-semantic-typeParameter ((,class (:foreground ,type))))
   `(eglot-semantic-builtinType ((,class (:foreground ,type))))
   `(eglot-semantic-typeAlias ((,class (:foreground ,type))))
   `(eglot-semantic-enum ((,class (:foreground ,type))))
   `(eglot-semantic-enumMember ((,class (:foreground ,constant :weight bold))))
   `(eglot-semantic-namespace ((,class (:foreground ,constant :slant italic))))
   `(eglot-semantic-boolean ((,class (:foreground ,fg :slant italic))))
   `(eglot-semantic-lifetime ((,class (:foreground ,constant :slant italic))))
   `(eglot-semantic-selfKeyword ((,class (:foreground ,constant :slant italic))))
   `(eglot-semantic-selfTypeKeyword ((,class (:foreground ,type))))
   `(eglot-semantic-parenthesis ((,class (:foreground ,delimiter))))
   `(eglot-semantic-bracket ((,class (:foreground ,delimiter))))
   `(eglot-semantic-brace ((,class (:foreground ,delimiter))))
   `(eglot-semantic-punctuation ((,class (:foreground ,delimiter))))
   `(eglot-semantic-property ((,class (:foreground ,fg-dim))))
   `(eglot-semantic-variable ((,class (:foreground ,fg-dim))))
   `(eglot-semantic-parameter ((,class (:foreground ,fg-dim))))
   `(eglot-semantic-function ((,class (:foreground ,fg))))
   `(eglot-semantic-method ((,class (:foreground ,fg))))
   `(eglot-semantic-macro ((,class (:foreground ,fg :weight bold))))
   `(eglot-semantic-keyword ((,class (:foreground ,fg :weight bold))))
   `(eglot-semantic-operator ((,class (:foreground ,fg :weight bold))))
   `(eglot-semantic-decorator ((,class (:foreground ,fg :weight bold))))

   ;; Semantic token modifiers: do not override underlying token colors with function-name / builtin faces
   `(eglot-semantic-declaration ((,class (:inherit nil))))
   `(eglot-semantic-definition ((,class (:inherit nil))))
   `(eglot-semantic-defaultLibrary ((,class (:inherit nil))))
   `(eglot-semantic-readonly ((,class (:inherit nil))))
   `(eglot-semantic-static ((,class (:inherit nil))))
   `(eglot-semantic-modification ((,class (:inherit nil)))))

  ;; Terminal palette integration
  (custom-theme-set-variables
   'zenbones
   `(ansi-color-names-vector
     [,bg ,rose ,leaf ,wood ,water ,blossom ,sky ,fg])))

(provide-theme 'zenbones)
(provide 'zenbones-theme)
;;; zenbones-theme.el ends here
