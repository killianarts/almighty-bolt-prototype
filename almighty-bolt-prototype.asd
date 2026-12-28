(defsystem "almighty-bolt-prototype"
  :version "0.1.0"
  :description "The Prototype design system for almighty-bolt: hairlines, small corners and inverted selections, the look of the studio's prototype"
  :author "Micah Killian"
  :maintainer "Micah Killian <micah@almightylisp.com>"
  :license "MIT"
  :pathname "src"
  :serial t
  :depends-on ("almighty-bolt")
  :components ((:file "style")
               (:file "themes")
               (:file "almighty-bolt-prototype"))
  :in-order-to ((test-op (test-op "almighty-bolt-prototype/tests"))))

(defsystem "almighty-bolt-prototype/tests"
  :description "Apps drawn in the design system's themes and worked as a person would, with no window"
  :depends-on ("almighty-bolt-prototype" "almighty-bolt/test-support" "lisp-unit2")
  :pathname "t"
  :components ((:file "prototype"))
  :perform (test-op (o s)
                    (let* ((db (uiop:symbol-call :lisp-unit2 :run-tests
                                                 :package :almighty-bolt-prototype/t/prototype))
                           (bad (append (uiop:symbol-call :lisp-unit2 :failed db)
                                        (uiop:symbol-call :lisp-unit2 :errors db))))
                      (uiop:symbol-call :lisp-unit2 :print-summary db)
                      (when bad
                        (error "~d Prototype tests failed." (length bad))))))
