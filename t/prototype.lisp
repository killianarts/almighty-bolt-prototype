(defpackage #:almighty-bolt-prototype/t/prototype
  ;; The library's public package, and what shows an app with no window and works it, are used whole.
  (:use #:cl #:lisp-unit2 #:almighty-bolt #:almighty-bolt/test-support/screen)
  (:local-nicknames (#:core #:almighty-bolt/internals)
                    (#:checks #:almighty-bolt/test-support/style-checks)))

(in-package #:almighty-bolt-prototype/t/prototype)

;;; Apps drawn in :prototype and :prototype-paper, with no window: what is drawn, and that it works.

(defun screen-hash (screen)
  (core:display-list-hash (screen-list screen)))

(define-test prototype-is-written-down-and-read-again-and-can-be-read ()
  (dolist (theme '(:prototype :prototype-paper))
    (checks:check-theme theme :prototype)))

(define-test prototype-has-a-caret-that-blinks ()
  (dolist (theme '(:prototype :prototype-paper))
    (checks:check-caret theme)))

(define-test prototype-has-scrollbars-that-are-dragged ()
  (dolist (theme '(:prototype :prototype-paper))
    (checks:check-scrollbars theme)))

(define-test prototype-draws-an-icon-in-the-color-of-the-words-beside-it ()
  (checks:check-icons :prototype))

(define-test prototype-gives-windows-their-theme-if-nothing-else-has ()
  (assert-eq :prototype-paper (theme-name (window-theme :light)))
  (assert-eq :prototype (theme-name (window-theme :dark))))

(define-test a-button-in-prototype-is-pressed-and-says-so ()
  (let* ((presses 0)
         (screen (show-one (:prototype) (when (button "Go" :id :go) (incf presses))))
         (resting (screen-hash screen)))
    (hold-at screen :go :pressed)
    (assert-false (eql resting (screen-hash screen)))
    (pointer screen :up 25 25 :button 0)
    (assert-eql 1 presses)
    (pointer screen :move 1 1)
    (assert-eql resting (screen-hash screen))))

(defun kinds-and-colors-in (list x y w h)
  "The kind and color of each command that starts in the rectangle, in the order drawn."
  (loop :for i :below (core:display-list-count list)
        :when (and (<= x (core:display-list-x list i)) (< (core:display-list-x list i) (+ x w))
                   (<= y (core:display-list-y list i)) (< (core:display-list-y list i) (+ y h)))
          :collect (cons (core:display-list-kind list i) (core:display-list-color list i))))

(define-test studio-theme-shows-what-is-chosen-wrong-or-focused-though-its-colors-are-one ()
  (dolist (name '(:prototype :prototype-paper))
    (let ((theme (find-theme name))
          (hairline (+ core:+command-rounded-stroke+ 4)))
      (assert-eq :prototype (theme-style theme))
      (assert-true (same-theme-p theme (find-theme (eval (theme-form theme)))))
      (dolist (pair '((:text :background 4.5) (:text :panel 4.5) (:dim-text :panel 4.5)
                      (:button-text :button 4.5) (:button-text :row-selected 4.5)
                      (:text :field-fill 4.5) (:tooltip-text :tooltip 4.5)
                      (:field-invalid :field-fill 3.0)))
        (destructuring-bind (fg bg min-ratio) pair
          (assert-true (>= (contrast-ratio (theme-setting theme fg) (theme-setting theme bg)) min-ratio)
                       name pair)))
      (let* ((screen (show-sized
                      (lambda ()
                        (lambda ()
                          (with-theme (name)
                            (padding (:all 20)
                              (column (:gap 20)
                                (button "Run" :id :run)
                                (switch "On" t :id :on)
                                (text-field "too short" :id :wrong :width 200 :invalid t)
                                (tree '("chosen") :id :tree :selected "chosen" :width 200)
                                (pressable (:id :toggle :all 8 :selected t)
                                  (label "on" :id :words))
                                (pressable (:id :own :all 8 :selected t :selected-color :background)
                                  (label "own" :id :words)))))))
                      400f0 400f0))
             (list (screen-list screen)))
        (flet ((drawn (id &optional (around 0))
                 (multiple-value-bind (x y w h) (core:lookup-target (screen-app screen) id)
                   (kinds-and-colors-in list (- x around) (- y around) (+ w around around)
                                        (+ h around around)))))
          ;; The knob of a switch that is on is not the color of its track.
          (destructuring-bind (track knob &rest words) (drawn :on)
            (declare (ignore words))
            (assert-eql (theme-setting theme :button) (cdr track))
            (assert-eql (theme-setting theme :button-text) (cdr knob)))
          ;; What is wrong is said by a field's edge, and its words are on the usual ground.
          (let ((field (drawn :wrong)))
            (assert-eql (theme-setting theme :field-fill) (cdr (first field)))
            (assert-eql (theme-setting theme :field-invalid) (cdr (assoc hairline field))))
          ;; The words of a tree's selected row are not the color of the row, nor are those of a
          ;; toggle that is on; on a color of the app's own, they are the text's.
          (loop :for (id ground words) :in '((:tree :row-selected :button-text)
                                             (:toggle :row-selected :button-text)
                                             (:own :background :text))
                :do (let ((drawn (drawn id)))
                      (assert-true (find (theme-setting theme ground) drawn :key #'cdr) id)
                      (assert-eql (theme-setting theme words)
                                  (cdr (assoc core:+command-glyph+ drawn)) id)))
          ;; The keyboard's ring is a hairline round a button, off its edge.
          (assert-false (assoc hairline (drawn :run 2)))
          (key screen #\Tab)
          (setf list (screen-list screen))
          (assert-eql (theme-setting theme :ring) (cdr (assoc hairline (drawn :run 2))))
          (assert-false (assoc hairline (drawn :run)))))))
  ;; A theme whose color for what is wrong is a faint one has it behind the words.
  (let* ((theme (make-theme :base :prototype-paper :field-invalid "#fdecea"))
         (screen (show-sized (lambda ()
                               (lambda ()
                                 (with-theme (theme)
                                   (padding (:all 20)
                                     (text-field "too short" :id :wrong :width 200 :invalid t)))))
                             300f0 100f0)))
    (multiple-value-bind (x y w h) (core:lookup-target (screen-app screen) :wrong)
      (assert-eql (theme-setting theme :field-invalid)
                  (cdr (first (kinds-and-colors-in (screen-list screen) x y w h)))))))

(define-test a-theme-of-the-style-says-its-edges-shadows-pattern-and-caret ()
  (let* ((brutalist (make-theme :name :test-brutalist :base :prototype-paper
                                :radius 0
                                :border-width 2
                                :shadow-style :hard
                                :caret-style :block
                                :surface-pattern :dots))
         (soft (make-theme :name :test-soft :base :prototype-paper :shadow-style :soft))
         (stipple (make-theme :name :test-stipple :base :prototype-paper :shadow-style :stipple))
         (paper (find-theme :prototype-paper)))
    (assert-eql 2 (theme-setting brutalist :border-width))
    (assert-eq :hard (theme-setting brutalist :shadow-style))
    (assert-eq :block (theme-setting brutalist :caret-style))
    (assert-eq :dots (theme-setting brutalist :surface-pattern))
    (assert-true (same-theme-p brutalist (find-theme (eval (theme-form brutalist)))))
    (let* ((brut-list (screen-list (show-sized (lambda () (make-showcase brutalist)) 800f0 1400f0)))
           (paper-list (screen-list (show-sized (lambda () (make-showcase paper)) 800f0 1400f0)))
           (soft-list (screen-list (show-sized (lambda () (make-showcase soft)) 800f0 1400f0)))
           (stipple-list (screen-list (show-sized (lambda () (make-showcase stipple)) 800f0 1400f0))))
      (assert-true (has-command-kind-p brut-list core:+command-dots+))
      (assert-false (eql (core:display-list-hash brut-list) (core:display-list-hash paper-list)))
      ;; What floats has a soft shadow in every theme; what lies on the page has the one the theme says.
      (flet ((shadows (list)
               (loop :for i :below (core:display-list-count list)
                     :count (= (core:display-list-kind list i) core:+command-shadow+))))
        (assert-eql (shadows paper-list) (shadows brut-list))
        (assert-true (> (shadows soft-list) (shadows brut-list))))
      (assert-true (has-command-kind-p stipple-list core:+command-checkerboard+)))))

(define-test the-caret-is-as-wide-as-the-theme-says ()
  (flet ((caret (style)
           (let* ((theme (make-theme :base :prototype-paper :caret-style style :caret "#ff0000"))
                  (screen (show-one (theme) (text-field "Go" :id :go))))
             (key screen #\Tab)
             (mapcar #'fourth (remove (parse-color "#ff0000") (commands-over screen :go)
                                      :key #'seventh :test-not #'eql)))))
    (assert-equal '(1.5f0) (caret :bar))
    (assert-equal '(3f0) (caret :thick))
    ;; A block's outline, and the bar in it.
    (assert-equal '(6f0 1.5f0) (caret :block))))
