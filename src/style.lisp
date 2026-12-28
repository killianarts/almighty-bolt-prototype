(defpackage #:almighty-bolt-prototype/style
  (:use #:cl)
  (:local-nicknames (#:bolt #:almighty-bolt))
  (:export #:prototype-style))

(in-package #:almighty-bolt-prototype/style)

;;; The look that almighty-bolt's studio was first drawn in, from its prototype, for any app: hairlines in
;;; place of fills, small corners, what is chosen turned the other way round (the background's color on the
;;; text's), tabs that are words over a line, sliders that are a line with an upright bar, chevrons, and soft
;;; shadows only under what floats. A theme's :BORDER-WIDTH, :SHADOW-STYLE and :SURFACE-PATTERN are heeded by
;;; panels and the window's background, and its :CARET-STYLE by the caret.

(defun line-color (theme)
  "The color of a line between parts, fainter than a control's edge."
  (bolt:theme-setting theme :row-hover))

(defun small-radius (theme)
  "The radius of what is just inside a control's edge."
  (max 0f0 (- (float (bolt:theme-setting theme :radius) 1f0) 1f0)))

(defun draw-box (canvas x y w h radius fill edge &optional (edge-width 1f0))
  (bolt:push-rounded-rect canvas x y w h radius fill)
  (bolt:push-rounded-stroke canvas x y w h radius edge-width edge))

(defun draw-floating-box (canvas x y w h)
  "What floats over the rest (a menu, a popover, a dialog): a panel with an edge and a soft shadow."
  (let* ((theme (bolt:current-theme))
         (radius (float (bolt:theme-setting theme :radius) 1f0)))
    (bolt:push-shadow canvas x (+ y 8f0) w h radius 24f0 #x00000073)
    (draw-box canvas x y w h radius (bolt:theme-setting theme :panel) (bolt:theme-setting theme :field-border))))

(defun draw-chevron (canvas cx cy color &optional right)
  "A chevron 9 points across with its middle at CX, CY, pointing down, or to the RIGHT."
  (loop :for i :from 0 :below 9
        :for along := (* i 0.5f0)
        :do (if right
                (let ((x (+ cx -2.25f0 along)))
                  (bolt:push-rect canvas x (+ cy -4.5f0 along) 0.5f0 1.5f0 color)
                  (bolt:push-rect canvas x (- cy -3f0 along) 0.5f0 1.5f0 color))
                (let ((y (+ cy -2.25f0 along)))
                  (bolt:push-rect canvas (+ cx -4.5f0 along) y 1.5f0 0.5f0 color)
                  (bolt:push-rect canvas (- cx -3f0 along) y 1.5f0 0.5f0 color)))))

(defun button-color (theme state)
  "The color of a button of THEME that is STATE (:normal, :hover, :pressed or :disabled)."
  (ecase state
    (:normal (bolt:theme-setting theme :button))
    (:hover (bolt:theme-setting theme :button-hover))
    (:pressed (bolt:theme-setting theme :button-pressed))
    (:disabled (bolt:theme-setting theme :button-disabled))))

(defun edge-color (theme state &key focused (enabled t))
  "The color of the edge of a control in STATE."
  (cond ((not enabled) (line-color theme))
        (focused (bolt:theme-setting theme :ring))
        ((member state '(:hover :pressed)) (bolt:theme-setting theme :dim-text))
        (t (bolt:theme-setting theme :field-border))))

(defun strong-enough-p (color ground)
  "True if a line of COLOR can be made out on GROUND (WCAG's 3 to 1 for what is not text)."
  (>= (bolt:contrast-ratio color ground) 3))

(bolt:define-style prototype-style ())

(defmethod bolt:paint-focus ((style prototype-style) canvas x y w h &key (radius 0f0))
  (bolt:push-rounded-stroke canvas (- x 2f0) (- y 2f0) (+ w 4f0) (+ h 4f0) (+ radius 2f0) 1f0
                            (bolt:theme-setting (bolt:current-theme) :ring)))

(defmethod bolt:paint-button-chrome ((style prototype-style) canvas x y w h &key (variant :primary) (state :normal) focused)
  (let* ((theme (bolt:current-theme))
         (radius (float (bolt:theme-setting theme :radius) 1f0))
         (disabled (eq state :disabled)))
    (when focused
      (bolt:paint-focus style canvas x y w h :radius radius))
    (ecase variant
      (:primary (bolt:push-rounded-rect canvas x y w h radius (button-color theme state)))
      (:secondary
       (draw-box canvas x y w h radius
                 (case state
                   (:hover (bolt:theme-setting theme :row-hover))
                   (:pressed (bolt:mix-colors (bolt:theme-setting theme :background)
                                               (bolt:theme-setting theme :text) 0.25))
                   (t (bolt:theme-setting theme :background)))
                 (if disabled (line-color theme) (bolt:theme-setting theme :field-border))))
      (:plain
       (when (member state '(:hover :pressed))
         (let ((side (bolt:theme-setting theme :button-padding-x))
               (thick (if (eq state :pressed) 2f0 1f0)))
           (bolt:push-rect canvas (+ x side) (+ y h -4f0) (max 0f0 (- w (* 2f0 side))) thick
                           (bolt:theme-setting theme :text))))))
    (cond (disabled (bolt:theme-setting theme :dim-text))
          ((eq variant :primary) (bolt:theme-setting theme :button-text))
          (t (bolt:theme-setting theme :text)))))

(defmethod bolt:paint-field-chrome ((style prototype-style) canvas x y w h &key focused invalid (enabled t))
  (let* ((theme (bolt:current-theme))
         (radius (float (bolt:theme-setting theme :radius) 1f0))
         (fill (if enabled (bolt:theme-setting theme :field-fill) (bolt:theme-setting theme :field-disabled)))
         (wrong (bolt:theme-setting theme :field-invalid))
         (edged (and invalid (strong-enough-p wrong fill))))
    (when (and invalid focused)
      (bolt:paint-focus style canvas x y w h :radius radius))
    (draw-box canvas x y w h radius
              (if (and invalid (not edged)) wrong fill)
              (if edged wrong (edge-color theme :normal :focused focused :enabled enabled)))))

(defmethod bolt:paint-gutter-chrome ((style prototype-style) canvas x y width height)
  (bolt:push-rect canvas (+ x width) y 1f0 height (line-color (bolt:current-theme))))

(defmethod bolt:paint-slider ((style prototype-style) canvas x y w h &key (value 0f0) (variant :bar) (state :normal) focused (enabled t))
  (declare (ignore variant))
  (let* ((theme (bolt:current-theme))
         (ink (if enabled (bolt:theme-setting theme :thumb) (bolt:theme-setting theme :dim-text)))
         (thumb-x (+ x (/ bolt:+thumb-size+ 2f0) (* (max 1f0 (- w bolt:+thumb-size+)) value)))
         (middle (+ y (/ h 2f0)))
         (bar (if (eq state :pressed) 5f0 3f0))
         (tall 16f0)
         (left (- thumb-x (/ bar 2f0)))
         (top (- middle (/ tall 2f0))))
    (bolt:push-rect canvas x (- middle 0.5f0) w 1f0 (bolt:theme-setting theme :field-border))
    (bolt:push-rect canvas x (- middle 1f0) (- thumb-x x) 2f0 ink)
    (when focused
      (bolt:paint-focus style canvas left top bar tall))
    (bolt:push-rect canvas left top bar tall ink)))

(defmethod bolt:paint-progress ((style prototype-style) canvas x y w h &key (value 0f0))
  (let ((theme (bolt:current-theme))
        (top (+ y (/ (- h 4f0) 2f0))))
    (bolt:push-rect canvas x top w 4f0 (line-color theme))
    (when (plusp value)
      (bolt:push-rect canvas x top (* w (min 1f0 value)) 4f0 (bolt:theme-setting theme :thumb)))))

(defmethod bolt:paint-checkbox-indicator ((style prototype-style) canvas x y size &key checked tick-style (state :normal) focused (enabled t))
  (declare (ignore tick-style))
  (let* ((theme (bolt:current-theme))
         (radius (small-radius theme)))
    (when focused
      (bolt:paint-focus style canvas x y size size :radius radius))
    (cond
      (checked
       (bolt:push-rounded-rect canvas x y size size radius
                               (if enabled (bolt:theme-setting theme :button) (bolt:theme-setting theme :button-disabled)))
       (values t (if enabled (bolt:theme-setting theme :button-text) (bolt:theme-setting theme :dim-text))))
      (t
       (draw-box canvas x y size size radius
                 (if enabled (bolt:theme-setting theme :field-fill) (bolt:theme-setting theme :field-disabled))
                 (edge-color theme state :enabled enabled))
       (values nil nil)))))

(defmethod bolt:paint-radio-indicator ((style prototype-style) canvas x y size &key selected (state :normal) focused (enabled t))
  (declare (ignore state))
  (let* ((theme (bolt:current-theme))
         (ink (if enabled (bolt:theme-setting theme :row-selected) (bolt:theme-setting theme :dim-text))))
    (when (and focused selected)
      (bolt:paint-focus style canvas x y size size :radius (/ size 2f0)))
    (draw-box canvas x y size size (/ size 2f0)
              (if enabled (bolt:theme-setting theme :field-fill) (bolt:theme-setting theme :field-disabled))
              (if selected ink (edge-color theme :normal :enabled enabled)))
    (when selected
      (bolt:push-rounded-rect canvas (+ x 4f0) (+ y 4f0) (- size 8f0) (- size 8f0)
                              (/ (- size 8f0) 2f0) ink))))

(defmethod bolt:paint-switch-control ((style prototype-style) canvas x y w h &key on (state :normal) focused (enabled t))
  (let* ((theme (bolt:current-theme))
         (radius (min (/ h 2f0) (float (bolt:theme-setting theme :radius) 1f0)))
         (knob (- h 6f0)))
    (when focused
      (bolt:paint-focus style canvas x y w h :radius radius))
    (if on
        (bolt:push-rounded-rect canvas x y w h radius
                                (if enabled (bolt:theme-setting theme :button) (bolt:theme-setting theme :button-disabled)))
        (draw-box canvas x y w h radius
                  (if enabled (bolt:theme-setting theme :field-fill) (bolt:theme-setting theme :field-disabled))
                  (edge-color theme state :enabled enabled)))
    (bolt:push-rounded-rect canvas (if on (+ x w (- knob) -3f0) (+ x 3f0)) (+ y 3f0) knob knob
                            (max 0f0 (- radius 2f0))
                            (cond ((not enabled) (if on (bolt:theme-setting theme :dim-text)
                                                     (bolt:theme-setting theme :button-disabled)))
                                  (on (bolt:theme-setting theme :button-text))
                                  (t (bolt:theme-setting theme :dim-text))))))

(defmethod bolt:paint-segments-chrome ((style prototype-style) canvas x y w h &key lefts widths count selected focused (enabled t))
  (let* ((theme (bolt:current-theme))
         (radius (float (bolt:theme-setting theme :radius) 1f0)))
    (when focused
      (bolt:paint-focus style canvas x y w h :radius radius))
    (draw-box canvas x y w h radius (bolt:theme-setting theme :background)
              (edge-color theme :normal :enabled enabled))
    (dotimes (i count)
      (let ((left (+ x (svref lefts i)))
            (width (svref widths i)))
        (cond ((= i selected)
               (bolt:push-rounded-rect canvas (+ left 2f0) (+ y 2f0) (- width 4f0) (- h 4f0)
                                       (max 0f0 (- radius 2f0))
                                       (if enabled (bolt:theme-setting theme :row-selected)
                                           (bolt:theme-setting theme :button-disabled))))
              ((and (plusp i) (/= (1- i) selected))
               (bolt:push-rect canvas left (+ y 6f0) 1f0 (- h 12f0) (line-color theme))))))
    (values (bolt:theme-setting theme :text) (bolt:theme-setting theme :button-text) (bolt:theme-setting theme :dim-text))))

(defmethod bolt:paint-tabs-chrome ((style prototype-style) canvas x y w h &key lefts widths count selected focused (enabled t) (rule t))
  (let ((theme (bolt:current-theme)))
    (when rule
      (bolt:push-rect canvas x (+ y h -1f0) w 1f0 (line-color theme)))
    (when (<= 0 selected (1- count))
      (let ((left (+ x (svref lefts selected)))
            (width (svref widths selected)))
        (bolt:push-rect canvas (+ left 4f0) (+ y h -2f0) (- width 8f0) 2f0
                        (if enabled (bolt:theme-setting theme :row-selected) (bolt:theme-setting theme :dim-text)))
        (when focused
          (bolt:paint-focus style canvas (+ left 4f0) (+ y 3f0) (- width 8f0) (max 0f0 (- h 9f0))
                             :radius 0f0))))
    (values (bolt:theme-setting theme :dim-text) (bolt:theme-setting theme :text) (bolt:theme-setting theme :dim-text))))

(defmethod bolt:paint-dropdown-chrome ((style prototype-style) canvas x y w h &key (variant :popup) (state :normal) focused (enabled t) open double-arrow)
  (declare (ignore double-arrow))
  (let* ((theme (bolt:current-theme))
         (radius (float (bolt:theme-setting theme :radius) 1f0))
         (color (if enabled (bolt:theme-setting theme :text) (bolt:theme-setting theme :dim-text))))
    (case variant
      (:plain
       (when focused
         (bolt:paint-focus style canvas x y w h :radius 0f0))
       (when (and enabled (or open (member state '(:hover :pressed))))
         (bolt:push-rect canvas x (+ y h -1f0) w 1f0 color))
       (values color x w))
      (t
       (when focused
         (bolt:paint-focus style canvas x y w h :radius radius))
       (draw-box canvas x y w h radius
                 (if enabled (bolt:theme-setting theme :field-fill) (bolt:theme-setting theme :field-disabled))
                 (edge-color theme state :focused open :enabled enabled))
       (draw-chevron canvas (+ x w -16f0) (+ y (/ h 2f0)) color)
       (if (eq variant :field)
           (values color (+ x (bolt:theme-setting theme :field-padding-x)) (- w 40f0))
           (values color (+ x (bolt:theme-setting theme :button-padding-x)) (- w 44f0)))))))

(defmethod bolt:paint-menu-chrome ((style prototype-style) canvas x y w h)
  (draw-floating-box canvas x y w h))

(defmethod bolt:paint-menu-item-chrome ((style prototype-style) canvas x y w h &key highlighted)
  (let ((theme (bolt:current-theme)))
    (when highlighted
      (bolt:push-rounded-rect canvas x y w h (max 0f0 (- (small-radius theme) 1f0))
                              (bolt:theme-setting theme :row-selected)))
    (let ((color (if highlighted (bolt:theme-setting theme :button-text) (bolt:theme-setting theme :text))))
      (values color color))))

(defmethod bolt:paint-list-row-chrome ((style prototype-style) canvas x y w h &key index selected)
  (declare (ignore style index))
  (let ((theme (bolt:current-theme)))
    (when selected
      (bolt:push-rounded-rect canvas x y w h (small-radius theme) (bolt:theme-setting theme :row-selected)))
    (if selected (bolt:theme-setting theme :button-text) (bolt:theme-setting theme :text))))

(defmethod bolt:paint-tooltip-chrome ((style prototype-style) canvas x y w h)
  (let ((theme (bolt:current-theme)))
    (bolt:push-rounded-rect canvas x y w h (small-radius theme) (bolt:theme-setting theme :tooltip))
    (bolt:theme-setting theme :tooltip-text)))

(defmethod bolt:paint-toast-chrome ((style prototype-style) canvas x y w h)
  (let* ((theme (bolt:current-theme))
         (radius (float (bolt:theme-setting theme :radius) 1f0)))
    (bolt:push-shadow canvas x (+ y 8f0) w h radius 24f0 #x00000073)
    (bolt:push-rounded-rect canvas x y w h radius (bolt:theme-setting theme :tooltip))
    (bolt:theme-setting theme :tooltip-text)))

(defmethod bolt:paint-spinner ((style prototype-style) canvas x y w h &key (step 0) (steps 8))
  (let* ((size (min w h))
         (square (max 2f0 (- (/ size 3f0) 2f0)))
         (pitch (/ (- size square) 2f0))
         (left (+ x (/ (- w size) 2f0)))
         (top (+ y (/ (- h size) 2f0)))
         (ink (bolt:theme-setting (bolt:current-theme) :text)))
    (loop :for (column . row) :in '((0 . 0) (1 . 0) (2 . 0) (2 . 1) (2 . 2) (1 . 2) (0 . 2) (0 . 1))
          :for i :from 0
          :for behind := (mod (- (floor (* step 8) steps) i) 8)
          :do (bolt:push-rect canvas (+ left (* column pitch)) (+ top (* row pitch)) square square
                              (bolt:with-alpha ink (max 40 (- 255 (* behind 36))))))))

(defmethod bolt:paint-splitter ((style prototype-style) canvas x y w h &key vertical (state :normal) focused)
  (let* ((theme (bolt:current-theme))
         (strong (or focused (member state '(:hover :pressed))))
         (thick (if strong 2f0 1f0))
         (color (cond (focused (bolt:theme-setting theme :ring))
                      (strong (bolt:theme-setting theme :dim-text))
                      (t (bolt:theme-setting theme :field-border)))))
    (if vertical
        (bolt:push-rect canvas (+ x (/ (- w thick) 2f0)) y thick h color)
        (bolt:push-rect canvas x (+ y (/ (- h thick) 2f0)) w thick color))))

(defmethod bolt:paint-pressable-chrome ((style prototype-style) canvas x y w h &key (radius 0f0) color selected selected-color button-like
                                           (state :normal) focused (enabled t)
                                           border-color (border-width 0f0) border-dash shadows)
  (declare (ignore enabled))
  (bolt:paint-box-shadows canvas x y w h radius shadows)
  (let* ((theme (bolt:current-theme))
         (base (or color (bolt:theme-setting theme :background)))
         (fill (cond (selected (or selected-color (bolt:theme-setting theme :row-selected)))
                     (button-like (button-color theme state))
                     (t (case state
                          (:hover (bolt:mix-colors base (bolt:theme-setting theme :text) 0.08))
                          (:pressed (bolt:mix-colors base (bolt:theme-setting theme :text) 0.16))
                          (t base))))))
    (when focused
      (bolt:paint-focus style canvas x y w h :radius radius))
    (bolt:push-rounded-rect canvas x y w h radius fill)
    (cond (border-color
           (bolt:paint-box-border canvas x y w h radius border-color border-width border-dash))
          ((not (or color selected button-like))
           (bolt:push-rounded-stroke canvas x y w h radius 1f0 (line-color theme))))))

(defmethod bolt:paint-popover-chrome ((style prototype-style) canvas x y w h)
  (draw-floating-box canvas x y w h))

(defmethod bolt:paint-dialog-chrome ((style prototype-style) canvas x y w h)
  (draw-floating-box canvas x y w h))

(defmethod bolt:paint-divider ((style prototype-style) canvas x y w h &key vertical color)
  (declare (ignore style vertical color))
  (bolt:push-rect canvas x y w h (line-color (bolt:current-theme))))

(defmethod bolt:paint-tree-focus ((style prototype-style) canvas x y w h)
  (bolt:paint-focus style canvas x y w h :radius (float (bolt:theme-setting (bolt:current-theme) :radius) 1f0)))

(defmethod bolt:paint-tree-row ((style prototype-style) canvas x y w h &key selected (state :normal) (disclosure :none) disclosure-x)
  (let ((theme (bolt:current-theme)))
    (cond (selected
           (bolt:push-rounded-rect canvas x y w h (small-radius theme) (bolt:theme-setting theme :row-selected)))
          ((member state '(:hover :pressed))
           (bolt:push-rounded-rect canvas x y w h (small-radius theme) (bolt:theme-setting theme :row-hover))))
    (unless (eq disclosure :none)
      (draw-chevron canvas disclosure-x (+ y (/ h 2f0))
                    (if selected (bolt:theme-setting theme :button-text) (bolt:theme-setting theme :dim-text))
                    (eq disclosure :collapsed)))))

;;; --- the page, panels, what scrolls and the caret ---

(defun border-width-of-theme ()
  (float (bolt:theme-setting (bolt:current-theme) :border-width) 1f0))

(defun draw-theme-shadow (canvas x y w h radius &key (offset 2f0) (blur 6f0))
  (let ((theme (bolt:current-theme)))
    (ecase (bolt:theme-setting theme :shadow-style)
      (:none nil)
      (:soft
       (bolt:push-shadow canvas x (+ y (max 1f0 (* offset 0.5f0))) w h radius blur #x00000038))
      (:hard
       (bolt:push-rounded-rect canvas (+ x offset) (+ y offset) w h radius
                               (bolt:theme-setting theme :field-border)))
      (:stipple
       (bolt:push-pattern canvas :checkerboard (+ x offset) (+ y offset) w h radius
                          #x00000000 (bolt:theme-setting theme :text))))))

(defmethod bolt:paint-background ((style prototype-style) canvas width height theme)
  (let ((bg (bolt:theme-setting theme :background))
        (pattern (bolt:theme-setting theme :surface-pattern)))
    (bolt:push-rect canvas 0 0 width height bg)
    (unless (eq pattern :solid)
      (bolt:push-pattern canvas pattern 0 0 width height 0
                         bg (bolt:mix-colors bg (bolt:theme-setting theme :text) 0.08)))))

(defmethod bolt:paint-panel-chrome ((style prototype-style) canvas x y w h &key (radius 0f0) color border-color (border-width 0f0) border-dash shadows)
  (let ((theme (bolt:current-theme))
        (bw (border-width-of-theme)))
    (bolt:paint-box-shadows canvas x y w h radius shadows)
    (unless shadows
      (draw-theme-shadow canvas x y w h radius :offset 3f0 :blur 8f0))
    (bolt:push-rounded-rect canvas x y w h radius (or color (bolt:theme-setting theme :panel)))
    (if (and border-color (plusp border-width))
        (bolt:paint-box-border canvas x y w h radius border-color border-width border-dash)
        (when (and (null color) (> bw 1f0))
          (bolt:push-rounded-stroke canvas x y w h radius bw (bolt:theme-setting theme :field-border))))))

(defmethod bolt:paint-scrollbar ((style prototype-style) canvas x y w h &key (shown-fraction 1f0) (position-fraction 0f0) (context :scroll) (state :normal))
  (declare (ignore state))
  (multiple-value-bind (top bar) (bolt:scrollbar-thumb style h shown-fraction position-fraction context)
    (if (eq context :menu)
        (bolt:push-rounded-rect canvas (+ x w -6f0) (+ y top) 3f0 bar 1.5f0
                                (bolt:theme-setting (bolt:current-theme) :field-border))
        (bolt:push-rounded-rect canvas (+ x w -8f0) (+ y top) 4f0 bar 2f0
                                (bolt:theme-setting (bolt:current-theme) :field-border)))))

(defmethod bolt:paint-caret ((style prototype-style) canvas x y height color)
  (ecase (bolt:theme-setting (bolt:current-theme) :caret-style)
    (:bar (bolt:push-rect canvas x y 1.5f0 height color))
    (:thick (bolt:push-rect canvas x y 3f0 height color))
    (:block
     (let ((ch (max 4f0 height)))
       (bolt:push-rounded-stroke canvas x y 6f0 ch 0f0 1f0 color)
       (bolt:push-rect canvas x y 1.5f0 ch color)))))
