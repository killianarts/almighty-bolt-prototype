(defpackage #:almighty-bolt-prototype/themes
  (:use #:cl)
  (:local-nicknames (#:bolt #:almighty-bolt)))

(in-package #:almighty-bolt-prototype/themes)

;;; Gray, black and white: :prototype is the dark one and :prototype-paper the light one.
(bolt:define-theme :prototype (:base nil)
  :style :prototype
  :background "#000000"
  :text "#ffffff"
  :accent "#ffffff"
  :panel "#1e1e1e"
  :dim-text "#8f8f8f"
  :button-text "#000000"
  :ring "#ffffff"
  :field-border "#565656"
  :field-fill "#131313"
  :field-invalid "#e5484d"
  :field-disabled "#1e1e1e"
  :selection "#565656"
  :caret "#ffffff"
  :track "#2b2b2b"
  :thumb "#ffffff"
  :row-selected "#ffffff"
  :row-hover "#2b2b2b"
  :scrim "#00000082"
  :tooltip "#ffffff"
  :tooltip-text "#000000"
  :button "#ffffff"
  :button-hover "#e4e4e4"
  :button-pressed "#c3c3c3"
  :button-disabled "#3a3a3a"
  :font-name "System"
  :font-size 15
  :label-font '("System Mono" :size 11 :tracking 0.5 :line-height 14)
  :heading-font '("System" :weight :medium :size 20 :tracking -0.1 :line-height 24)
  :code-font '("System Mono" :size 13 :line-height 20)
  :button-font '("System" :weight :medium :size 13 :tracking 0.65)
  :radius 4)

(bolt:define-theme :prototype-paper (:base nil)
  :style :prototype
  :background "#ffffff"
  :text "#000000"
  :accent "#000000"
  :panel "#f2f2f2"
  :dim-text "#6c6c6c"
  :button-text "#ffffff"
  :ring "#000000"
  :field-border "#c3c3c3"
  :field-fill "#ffffff"
  :field-invalid "#e5484d"
  :field-disabled "#f2f2f2"
  :selection "#d2d2d2"
  :caret "#000000"
  :track "#e4e4e4"
  :thumb "#000000"
  :row-selected "#000000"
  :row-hover "#e4e4e4"
  :scrim "#0000005a"
  :tooltip "#000000"
  :tooltip-text "#ffffff"
  :button "#000000"
  :button-hover "#3a3a3a"
  :button-pressed "#565656"
  :button-disabled "#d2d2d2"
  :font-name "System"
  :font-size 15
  :label-font '("System Mono" :size 11 :tracking 0.5 :line-height 14)
  :heading-font '("System" :weight :medium :size 20 :tracking -0.1 :line-height 24)
  :code-font '("System Mono" :size 13 :line-height 20)
  :button-font '("System" :weight :medium :size 13 :tracking 0.65)
  :radius 4)

;;; A window whose app gives no theme is drawn in one of these, unless a design system loaded before this one, or
;;; the app, has said otherwise.
(bolt:set-window-themes :light :prototype-paper :dark :prototype :if-set :keep)
