;;; ob-bash-to-term.el --- Send org-babel bash blocks to a term-mode terminal

;;; Commentary:
;; When the cursor is inside an org-babel src block using the `bash` language,
;; `ob-bash-to-term-send' extracts the block body and any :dir header argument,
;; then sends the command to a `term-mode' buffer named "*terminal*", creating
;; it if necessary.  If a :dir property is present the terminal's working
;; directory is changed first via a `cd' command.

;;; Code:

(defun ob-bash-to-term--get-or-create-terminal ()
  "Return the *terminal* buffer, creating it with `term' if needed."
  (let ((buf (get-buffer "*terminal*")))
    (if (and buf (buffer-live-p buf)
             (with-current-buffer buf
               (derived-mode-p 'term-mode)))
        buf
      ;; Create a new term buffer running bash.
      (save-window-excursion
        (term (or (executable-find "bash") "/bin/bash"))
        ;; `term' pops up the buffer; rename it to our canonical name.
        (with-current-buffer "*terminal*"
          (current-buffer))))))

(defun ob-bash-to-term--send-string (buf str)
  "Send STR as input to the term-mode buffer BUF."
  (with-current-buffer buf
    (term-send-string (get-buffer-process buf) str)))

;;;###autoload
(defun ob-bash-to-term-send ()
  "Send the current org-babel bash block to the *terminal* buffer.

If the block has a :dir header argument the terminal is first directed to
that directory with `cd'.  The block body is then sent verbatim followed
by a newline so it executes immediately."
  (interactive)
  (unless (derived-mode-p 'org-mode)
    (user-error "Not in an org-mode buffer"))

  (let* ((element  (org-element-at-point))
         (type     (org-element-type element)))

    (unless (eq type 'src-block)
      (user-error "Cursor is not inside a src-block"))

    (let ((lang (org-element-property :language element)))
      (unless (string= lang "bash")
        (user-error "src-block language is `%s', expected `bash'" lang)))

    (let* ((body      (org-element-property :value element))
           ;; Retrieve parsed header arguments.
           (info      (org-babel-get-src-block-info 'light))
           (params    (nth 2 info))
           (dir-param (cdr (assq :dir params)))
           ;; Expand a relative :dir relative to the org file's directory.
           (dir       (when (and dir-param
                                 (not (string-empty-p dir-param)))
                        (expand-file-name dir-param
                                          (file-name-directory
                                           (or (buffer-file-name) default-directory)))))
           (term-buf  (ob-bash-to-term--get-or-create-terminal)))

      ;; Change directory in the terminal when :dir is set.
      (when dir
        (ob-bash-to-term--send-string term-buf (concat "cd " (shell-quote-argument dir) "\n")))

      ;; Send the block body fully trimmed, without a trailing newline so
      ;; the user can review and press RET themselves to execute.
      (ob-bash-to-term--send-string
       term-buf
       (string-trim body))

      ;; Display the terminal in a window to the right, reusing it if already
      ;; visible, otherwise splitting the current window horizontally.
      (display-buffer
       term-buf
       '((display-buffer-reuse-window
          display-buffer-in-direction)
         (direction . right)
         (window-width . 0.5)))
      (message "Sent bash block to *terminal*%s"
               (if dir (format " (cd %s)" dir) "")))))

;;; Suggested key binding (add to your init file):
;;
;;   (with-eval-after-load 'org
;;     (define-key org-mode-map (kbd "C-c C-x t") #'ob-bash-to-term-send))

(provide 'ob-bash-to-term)
;;; ob-bash-to-term.el ends here
