(defun conf-dir ()
  (file-name-directory (or load-file-name buffer-file-name)))

(add-to-list 'load-path (conf-dir))
(add-to-list 'load-path (file-name-concat (conf-dir) "pkgs"))

;; bootstrap straight
(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name "straight/repos/straight.el/bootstrap.el" user-emacs-directory))
      (bootstrap-version 6))
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
         'silent 'inhibit-cookies)
      (goto-char (point-max))
      (eval-print-last-sexp)))
  (load bootstrap-file nil 'nomessage))

;; use use-package
(straight-use-package 'use-package)

;; automatically ensure every package exists (like :ensure or :straight)
(setq straight-use-package-by-default t)

(require 'defaults)

(require 'presentation)
(require 'devops)
