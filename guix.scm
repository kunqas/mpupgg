;; mpupgg --- Missing Package Updates / Packages for GNU Guix
;; Copyright © 2026 kunqa <kunqa@disroot.org>

;; This file is part of mpupgg.

;; mpupgg is free software: you can redistribute it and/or modify it
;; under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; mpupgg is distributed in the hope that it will be useful, but WITHOUT
;; ANY WARRANTY; without even the implied warranty of MERCHANTABILITY
;; or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public
;; License for more details.

;; You should have received a copy of the GNU General Public License
;; along with mpupgg.  If not, see <https://www.gnu.org/licenses/>.

;; Build the packages of this channel straight from a checkout:
;;   guix build -f guix.scm
;;   guix shell -f guix.scm
;; The modules live in guix/mpupgg/packages/.  grt is not here: it comes
;; from the grt channel (see the dependency in .guix-channel).

(eval-when (expand load eval)
  (let ((dir (string-append (dirname (current-filename)) "/guix")))
    (unless (member dir %load-path)
      (set! %load-path (cons dir %load-path)))
    (unless (member dir %load-compiled-path)
      (set! %load-compiled-path (cons dir %load-compiled-path)))))

(use-modules (mpupgg packages wayland)
             (mpupgg packages nyxt))

(list wayland-1.26
      nyxt)
