# License

This book is under two licenses: one for its text, one for its code.

| Part | License | Full text |
|---|---|---|
| Text: the prose of `index.qmd` and `chapters/*.qmd`, and the figures, tables and printed output the chapters render, except the third-party data in them (see below); the plan files (`PLAN*.md`), `CLAUDE.md` | Creative Commons Attribution 4.0 International (CC BY 4.0) | `LICENSE-CC-BY-4.0.txt`, <https://creativecommons.org/licenses/by/4.0/legalcode> |
| Code: the code chunks and inline code of `index.qmd` and `chapters/*.qmd`, `chapters/_common.R`, `tools/`, `.github/`, the Quarto configuration (`_quarto.yml`, `_variables.yml`); the logos, styles and brand files in `assets/` and `_brand.yml`; and everything else in the repository not named in the row above, except the license texts themselves, which keep their own terms | MIT | below |

Copyright (c) 2026 the FeRx core developer team.

Reusing the text requires attribution as set out in Section 3(a) of the CC BY 4.0
license: among other things, name "the FeRx core developer team", keep the copyright
notice and the notice of the license and its disclaimer of warranties, link the book
(<https://ferx-nlme.org/ferx-book/>) and the license, and say whether you changed it.
Copying the code requires keeping the MIT copyright and permission notice below with
it.

## Not covered: third-party data

Published datasets that a chapter fits belong to others and have their own licenses. An
example is the data of `ferx_example("mbma_naproxen")` in the MBMA chapter (Boucher and
Bennetts 2018, doi:10.1002/psp4.12299), which are CC BY-NC 4.0: no commercial use. The
book loads such data from the installed ferx package, and the book's sources hold no
copy of the data files. Where the book prints or plots such data, the data keep their
own license, and neither license above applies to them. The chapter names the source and
the license next to the data.

## Not covered: ferx itself

These licenses cover the book only. The ferx R package and ferx-core that the book's
code runs carry their own licenses: see ferx-r's `LICENSE` and `DESCRIPTION`, the
`COPYRIGHTS` file installed with the package in builds newer than ferx-r 0.4.0
(`system.file("COPYRIGHTS", package = "ferx")`), and
<https://ferx-nlme.org/ferx-core/license.html>.

## Logos and name

The logos are released under this repository's MIT license, as ferx-core's copies are
under its MIT license. Neither license grants any right to use the ferx name or
logo as a trademark.

---

## MIT License (code)

Copyright (c) 2026 the FeRx core developer team

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
