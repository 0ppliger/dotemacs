;;; defaults.el --- Default setup for Emacs

;;; Commentary:

;; This package only contains global configurations that applies to
;; the built-in Emacs packages.

;;; Code:
(use-package emacs
  :ensure nil
    
  :custom
  ;; y/n instead of yes/no
  (use-short-answers t)
  ;; do not disable functions
  (disabled-command-function nil)
  ;; auto revert dired when dir changes
  (global-auto-revert-non-file-buffers t)
  ;; disable enoying files
  (create-lockfiles nil)
  (make-backup-files nil)
  ;; setup completion
  (completion-styles '(basic substring partial-completion flex))
  (completion-auto-select t)
  (completion-auto-help 'visible)
  (completions-format 'one-column)
  (completions-sort 'historical)
  (completions-max-height 20)
  (completion-ignore-case t)
  (completion-ignored-extensions
   (append completion-ignored-extensions '("../")))
  (explicit-shell-file-name "/bin/bash")

  
  :config
  ;; disable ui
  (menu-bar-mode   -1)
  (tool-bar-mode   -1)
  (scroll-bar-mode -1)
  (tooltip-mode	   -1)
  ;; move cursor through SubWords
  (global-subword-mode 1)
  ;; delete selection
  (delete-selection-mode 1)
  ;; display line & column in modeline
  (column-number-mode 1)
  (line-number-mode   1)
  ;; use fido vertical as completion framework
  (fido-vertical-mode 1)
  ;; preview completion
  (completion-preview-mode 1)
  ;; reverts buffer when file changes on disk
  (global-auto-revert-mode 1))

(provide 'defaults)

;;; defaults.el ends here
