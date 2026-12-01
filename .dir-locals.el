((nil .
      ((eval .
             (progn
               (defun dstdb/tmux-pane-cmd (pane cmd)
                 "Runs the given shell command in a subshell inside a tmux pane."
                 (interactive)
                 (let* ((resolved-pane (concat "dst-db:" pane))
                        (resolved-cmd (format "'%s'" cmd))
                        (cmd-parts (list "tmux"
                                         "send-keys"
                                         "-t"
                                         resolved-pane
                                         resolved-cmd
                                         "C-m")))
                   (shell-command (format "tmux clear-history -t %s" resolved-pane))
                   (shell-command (mapconcat 'identity cmd-parts " "))))

               (defun get-file-in-project (filename)
                 "Gets absolute path to file inside the project"
                 (interactive "P")
                 (expand-file-name filename (projectile-project-root)))

               (defun dstdb/build ()
                 "Builds the application"
                 (interactive)
                 (dstdb/tmux-pane-cmd "0.0" "C-c")
                 (dstdb/tmux-pane-cmd "0.0" "clear")
                 (dstdb/tmux-pane-cmd "0.0" "cargo build"))

               (defun dstdb/fmt ()
                 "Formats the rust code"
                 (interactive)
                 (dstdb/tmux-pane-cmd "0.0" "C-c")
                 (dstdb/tmux-pane-cmd "0.0" "clear")
                 (dstdb/tmux-pane-cmd "0.0" "cargo fmt"))

               (defun dstdb/run-sh-scratch ()
                 "Runs tmp/scratch.sh"
                 (interactive)
                 (dstdb/tmux-pane-cmd "0.0" "C-c")
                 (dstdb/tmux-pane-cmd "0.0" "clear")
                 (dstdb/tmux-pane-cmd "0.0" "./tmp/scratch.sh"))

               (defun dstdb/run-sql-scratch ()
                 "Runs tmp/scratch.sql"
                 (interactive)
                 (dstdb/tmux-pane-cmd "0.0" "C-c")
                 (dstdb/tmux-pane-cmd "0.0" "clear")
                 (dstdb/tmux-pane-cmd "0.0" "duckdb ./tmp/tests.duckdb -f ./tmp/scratch.sql"))

               (defun dstdb/kill-dev-env ()
                 "Kills all processes and tmux"
                 (interactive)
                 (dstdb/tmux-pane-cmd "0.0" "C-c")
                 (dstdb/tmux-pane-cmd "0.0" "tmux kill-session"))

               (global-set-key (kbd "<f1>") 'dstdb/build)
               (global-set-key (kbd "<f2>") 'dstdb/fmt)
               (global-set-key (kbd "<f3>") 'dstdb/run-sql-scratch)
               (global-set-key (kbd "<f4>") 'dstdb/run-sh-scratch)
               (global-set-key (kbd "<f12>") 'dstdb/kill-dev-env)

               )))))
