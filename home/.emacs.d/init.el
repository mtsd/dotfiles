;;; -*- lexical-binding: t -*-

(set-language-environment "Japanese")
(prefer-coding-system 'utf-8)

(global-set-key (kbd "C-h") #'delete-backward-char)
(define-key isearch-mode-map (kbd "C-h") #'isearch-delete-char)

(setq inhibit-startup-screen t)
(ido-mode t)

;; dotfiles のように、リンク先がバージョン管理されている場合も確認しない
(setq vc-follow-symlinks t)

;; 設定ファイルの控えに認証情報が含まれることがあるため、本人だけが読めるようにする
(let ((dir (locate-user-emacs-file "backups/")))
  (make-directory dir t)
  (set-file-modes dir #o700)
  (setq backup-directory-alist `(("." . ,dir))))

;; 画面で変更した設定を、リポジトリの init.el に書き込ませない
(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file t t)
