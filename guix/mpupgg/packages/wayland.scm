;; Wayland 1.26.0 for the mpupgg channel.
;; Copyright © 2026 kunqa <kunqa@disroot.org>

;; This file is part of mpupgg.

;; The upstream release tarball, built without documentation (this also
;; avoids the new mdbook/Rust requirement).  Use it as wayland@1.26.0.
;; The model will be removed when Wayland 1.26.0 arrives in Guix Master.

(define-module (mpupgg packages wayland)
  #:use-module (guix gexp)
  #:use-module (guix download)
  #:use-module (guix packages)
  #:use-module (guix utils)
  #:use-module (gnu packages freedesktop))

(define-public wayland-1.26
  (package
    (inherit wayland)
    (version "1.26.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append "https://gitlab.freedesktop.org/wayland/wayland"
                           "/-/releases/" version "/downloads/wayland-"
                           version ".tar.xz"))
       (sha256
        (base32 "18xpc8qv5ll1hfswjfphzlbzrbrihgpyby46w81rk5p48sm6w5v4"))))
    (arguments
     (substitute-keyword-arguments (package-arguments wayland)
       ((#:configure-flags flags #~(list))
        #~(cons "-Ddocumentation=false" #$flags))
       ((#:phases phases #~%standard-phases)
        #~(modify-phases #$phases
            (delete 'move-doc)))))))
