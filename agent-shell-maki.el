;;; agent-shell-maki.el --- Maki agent configurations -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Rainer Poisel

;; This package is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation; either version 3, or (at your option)
;; any later version.

;; This package is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with GNU Emacs.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:
;;
;; This file includes Maki configuration using `maki acp'.
;;

;;; Code:

(eval-when-compile
  (require 'cl-lib))
(require 'shell-maker)
(require 'acp)

(declare-function agent-shell--make-acp-client "agent-shell")
(declare-function agent-shell-make-agent-config "agent-shell")
(autoload 'agent-shell-make-agent-config "agent-shell")
(declare-function agent-shell--dwim "agent-shell")

(defcustom agent-shell-maki-acp-command
  '("maki" "acp")
  "Command and parameters for the Maki client.

The first element is the command name, and the rest are command parameters."
  :type '(repeat string)
  :group 'agent-shell)

(defcustom agent-shell-maki-default-model-id
  nil
  "Default Maki model ID.

Must be one of the model ID's displayed under \"Available models\"
when starting a new shell.

Can be set to either a string or a function that returns a string."
  :type '(choice (const nil) string function)
  :group 'agent-shell)

(defcustom agent-shell-maki-default-session-mode-id
  nil
  "Default Maki session mode ID.

Must be one of the mode ID's displayed under \"Available modes\"
when starting a new shell.  Maki advertises \"build\" and \"plan\"."
  :type '(choice (const nil) string)
  :group 'agent-shell)

(defcustom agent-shell-maki-environment
  nil
  "Environment variables for the Maki client.

This should be a list of environment variables to be used when
starting the Maki client process.

A value given as a function is resolved each time the agent starts,
rather than when this variable is set.  See
`agent-shell-make-environment-variables'."
  :type '(repeat (choice (string :tag "NAME=VALUE")
                         (cons :tag "Resolved at agent start"
                               (string :tag "Name")
                               (function :tag "Value function"))))
  :group 'agent-shell)

(defun agent-shell-maki-make-config ()
  "Create a Maki agent configuration.

Returns an agent configuration alist using `agent-shell-make-agent-config'."
  (agent-shell-make-agent-config
   :identifier 'maki
   :mode-line-name "Maki"
   :buffer-name "Maki"
   :shell-prompt "Maki> "
   :shell-prompt-regexp "Maki> "
   :icon-name "https://maki.sh/android-chrome-192x192.png"
   :client-maker (lambda (buffer)
                   (agent-shell-maki-make-client :buffer buffer))
   :default-model-id (lambda () (if (functionp agent-shell-maki-default-model-id)
                                    (funcall agent-shell-maki-default-model-id)
                                  agent-shell-maki-default-model-id))
   :default-session-mode-id (lambda () agent-shell-maki-default-session-mode-id)
   :install-instructions "See https://maki.sh/ for installation."))

;;;###autoload
(defun agent-shell-maki-start-agent ()
  "Start an interactive Maki agent shell."
  (interactive)
  (agent-shell--dwim :config (agent-shell-maki-make-config)
                     :new-shell t))

(cl-defun agent-shell-maki-make-client (&key buffer)
  "Create a Maki ACP client with BUFFER as context."
  (unless buffer
    (error "Missing required argument: :buffer"))
  (agent-shell--make-acp-client :command (car agent-shell-maki-acp-command)
                                :command-params (cdr agent-shell-maki-acp-command)
                                :environment-variables agent-shell-maki-environment
                                :context-buffer buffer))

(provide 'agent-shell-maki)

;;; agent-shell-maki.el ends here
