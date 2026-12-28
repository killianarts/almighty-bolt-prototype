# almighty-bolt Prototype

A design system: flat black and white, for
[almighty-bolt](https://github.com/killianarts/almighty-bolt), the GUI library
for Common Lisp. It is the look of the first prototype of [almighty-bolt
studio](https://github.com/killianarts/almighty-bolt-studio), for any app.

- Hairlines in place of fills, and small corners.
- What is chosen is turned the other way round: the background's color on the
  text's.
- Tabs are words over a line, a slider is a line with an upright bar, and a
  dropdown has a chevron.
- What is wrong has a red edge, and only what floats has a shadow, a soft one.
- Words are in the system's font.

## Use it

Say where it and the library are in a file called `.vend-registry` at the root
of your project:

```
almighty-bolt https://github.com/killianarts/almighty-bolt.git
almighty-bolt-prototype https://github.com/killianarts/almighty-bolt-prototype.git
```

Name both in your system, and fetch them into `vendored/` with `vend get`
([vend](https://github.com/fosskers/vend) 0.4 or later):

```lisp
(defsystem "my-app"
  :depends-on ("almighty-bolt" "almighty-bolt-prototype")
  ...)
```

Loaded first, it gives windows their themes: `:prototype-paper` when the system
is light, and `:prototype` when it is dark. A part of a window, or all of it,
can be in it by name, and `set-window-themes` says which themes windows are in:

```lisp
(bolt:with-theme (:prototype) ...)
(bolt:set-window-themes :light :prototype-paper :dark :prototype)
```

To see every widget in it, add `almighty-bolt-almighty` too, which the library's
examples are drawn in, load `almighty-bolt-examples`, and pick it at the top of
the gallery: `(bolt:open-app 'almighty-bolt-examples/gallery:make-gallery :width
960 :height 760)`.

## A theme of your own

```lisp
(bolt:define-theme :poster (:base :prototype-paper)
  :radius 0 :border-width 2 :shadow-style :hard :surface-pattern :dots)
```

The style heeds a theme's `:radius`; the `:border-width` and `:shadow-style` of
panels; the `:surface-pattern` of the window's background; and its
`:caret-style`.

[The library's
reference](https://github.com/killianarts/almighty-bolt/blob/master/docs/reference.md#themes)
has what else a theme sets.

## A style of your own

The package `almighty-bolt-prototype` exports `prototype-style`.
`(bolt:define-style my-look-style (almighty-bolt-prototype:prototype-style))`
makes a style that draws all that this one does but what it has a method for.

## Work on it

`make deps` puts the library in `vendored/`: a link to the checkout beside this
one (`../almighty-bolt`) if there is one, or else a clone. `make test` compiles
the design system without a warning and works apps drawn in it, with no window.

It is released under the [MIT license](LICENSE).
