;;; send-to-main.el --- Mandar la región al frame principal -*- lexical-binding: t; -*-

;;; Commentary:

;; El frame principal es siempre el que se abre al iniciar Emacs.  Desde un
;; frame secundario, `C-SPC y m' inserta la región seleccionada en el buffer
;; activo del frame principal (en su punto; si está en una zona de solo
;; lectura, al final del buffer) y le da el foco a ese frame.

;;; Code:

(defvar my/main-frame nil "Frame inicial de Emacs.")

(add-hook 'window-setup-hook
          (lambda () (setq my/main-frame (selected-frame))))

(defun my/send-region-to-main (beg end)
  "Inserta la región en el punto del frame principal.
Si el punto está en una zona de solo lectura, inserta al final del buffer."
  (interactive "r")
  (unless (frame-live-p my/main-frame)
    (user-error "El frame principal ya no existe"))
  (let ((text (buffer-substring beg end)))
    (with-selected-frame my/main-frame
      (condition-case nil
          (insert text)
        (text-read-only
         (goto-char (point-max))
         (insert text))))
    (deactivate-mark)
    (select-frame-set-input-focus my/main-frame)
    (message "Enviado al frame principal (%d caracteres)" (length text))))

;; y = yank en vim.el; m = main
(global-set-key (kbd "C-SPC y m") #'my/send-region-to-main)

(provide 'send-to-main)
;;; send-to-main.el ends here
