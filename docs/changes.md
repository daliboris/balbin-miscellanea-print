# Changes

## 2026-11-25 – Fix `err:XC0120` from `p:archive-manifest`

- **Request:** the pipeline stored the IDML but then failed with "Option 'relative-to' is not present
  and source document does not have a base URI".
- **What:** `p:archive-manifest` in `src/xproc/create-idml-template.xpl` gets
  `relative-to="{$output-uri}"`; the same step in `src/test/xidml-create-template.xml` gets
  `relative-to="{static-base-uri()}"`.
- **Why:** the zip from `p:archive` has no base URI (see `gotchas.md`). The pipeline now ends
  successfully and returns the manifest; the test passes its Schematron in Morgana 1.9 and Calabash 3.1.0.

## 2026-11-28 – TEI → IDML: conversion step, IDML template, page estimation

- **Request:** pipeline and library steps that take a template (configuration or an IDML file), a TEI
  document and an XSLT producing content for IDML, and create a new IDML with the converted text
  typeset. Decisions: IDML template supported now (styles, masters, geometry from the IDML; indexes,
  marginalia etc. from the configuration); page count estimated and overridable; a new configuration
  and stylesheet for Balbín's *Miscellanea*.
- **What:**
  - library `src/xproc/idml-library.xpl`: new steps `xidml:read-idml` (IDML → `xidml:idml`),
    `xidml:convert-content` (source + XSLT → `ict:content`, error `xidml:not-content`),
    `xidml:create-document`; port `idml` on `xidml:prepare-input` and `xidml:create-template`, which
    also load `idc:template/@idml`;
  - new pipeline `src/xproc/create-idml-document.xpl`, configuration `src/config/balbin-B5.xml`,
    stylesheet `src/xslt/tei/balbin-to-content.xsl`, sample output `src/result/balbin-miscellanea.idml`;
  - XSLT: template mode (copy the template's parts, drop its document spreads and stories, adapt
    `designmap.xml`, `Styles.xml`, `Preferences.xml`); document pages and frames are derived from the
    master spreads (copy of the primary text frame) in both modes; style references through
    `idf:style-ref`; `idf:estimate-pages` for sections without `@pages` (`idc:pagination`, optional
    smart text reflow); multi-paragraph footnotes (`ict:fn/ict:p`); trailing spaces before a nested
    footnote or marginal note at the end of a paragraph are now trimmed;
  - Schematron: styles and master prefixes of the IDML template, `idc:pagination`, footnote content;
  - tests `xidml-create-document.xml`, `xidml-idml-template.xml`, `xidml-convert-content-not-content.xml`.
- **Why:** the print edition is to be typeset from the TEI of the edition, with the typographic design
  kept either in the configuration or in an InDesign file. The refactoring of spreads keeps the output
  of `create-idml-template.xpl` for `config/edice-B5.xml` unchanged (all 37 parts deep-equal to the
  previous output); all five tests pass in Morgana 1.9 and Calabash 3.1.0.

## 2026-11-28 – Fix debug files written into `src/xproc/` by Calabash

- **Request:** found while testing the TEI pipeline: a Calabash run without `debug-path` overwrote
  `src/xproc/xidml-*.xml` and created `src/xproc/ict-content.xml`.
- **What:** `debug-path` is passed to the `xidml:*` steps with `p:with-option select` instead of an
  attribute value template, in `src/xproc/create-idml-template.xpl`, `src/xproc/create-idml-document.xpl`
  and `src/xproc/idml-library.xpl` (`xidml:create-template`, `xidml:create-document`).
- **Why:** the attribute value template turned the empty option into `""`, which Calabash resolved to
  the pipeline directory (see `gotchas.md`). Debug files are now written only when `debug-path` is
  given, in both processors. The files `src/xproc/xidml-*.xml` are leftovers of this bug (now
  regenerated from `config/edice-B5.xml`) and can be deleted.

## 2026-11-28 – Index pages, default font, no `xmlns:xidml` in the parts

- **Request:** (1) add pages to the estimate based on the text of the indexes, plus one page for each
  index, as every index starts at the top of a column; (2) replace the default font Minion Pro with
  a good serif font under the SIL Open Font License that has every character used in the *Miscellanea*;
  (3) remove the namespace declaration `xmlns:xidml` from the generated parts with `p:namespace-delete`.
- **What:**
  - `idf:estimate-pages` for a generated index: each entry and subentry counts its name,
    `@paragraph-chars` and `@index-reference-chars` (default 5) per marker; then
    `@index-extra-pages` (default 1) per `idc:index` is added (instead of 200 characters per index
    heading and 10 per entry); both attributes on `idc:pagination` / `idc:override`, checked by the
    Schematron; `config/balbin-B5.xml`: `Rejstřík – nadpis` starts in the next column
    (`StartParagraph="NextColumn"`, no longer `NextPage` and spanning the columns). The sample index
    section grows from 3 to 10 pages (document from 25 to 32 pages);
  - default font `Libertinus Serif` (SIL OFL 1.1) in `xslt/idml-parts.xsl`, `config/balbin-B5.xml`
    and `config/edice-B5.xml`;
  - `xidml:package-parts`: `p:namespace-delete prefixes="xidml"` after unwrapping each part.
- **Why:** the index estimate ignored the page numbers and the space lost at the start of each index,
  so the index section came out too short. Minion Pro is a commercial Adobe font; Libertinus Serif is
  on the list of fonts on openfontlicense.org, covers all characters of the TEI texts (chapters
  VIII–XV) and has italics, bold and small caps. The `xmlns:xidml` declaration was an unused leftover
  of the package wrapper. The output for `config/edice-B5.xml` differs from the previous one only in the
  font name and in the missing `xmlns:xidml`; all five tests pass in Morgana 1.9 and Calabash 3.1.0.

## 2026-11-28 – Marginal notes in the outside margin

- **Request:** in the generated IDML the marginal notes reached into the facing page and sometimes
  overlapped (screenshots from InDesign).
- **What:** `xidml:marginal-frame-settings` (`xslt/modules/idml-resources.xsl`, used by the object style
  and by every anchored frame): `AnchorPoint="TopRightAnchor"`, `HorizontalAlignment="LeftAlign"`
  (was `TopLeftAnchor`, `RightAlign`), `AnchorXoffset` stays plus the gap, new `PinPosition="true"`;
  test `xidml-create-document.xml` checks the anchoring. A first fix with the offset negated put the
  notes into the outside margin but 5 mm into the text on both pages (second report of the user).
- **Why:** with `SpineRelative="true"` InDesign mirrors the settings on the recto, so they have to
  describe the verso, and a positive offset points away from the aligned margin (see `gotchas.md`); all
  notes were in the inside margin, so those of facing pages ran into each other across the spine.
  Notes anchored close together on one page can still overlap.

## 2026-11-28 – InDesign script against overlapping marginal notes

- **Request:** longer marginal notes in paragraphs one below the other overlap (screenshot from InDesign).
- **What:** new InDesign script `src/indesign/fix-marginalia-overlaps.jsx`: resets the notes to their
  original vertical offset, then on each page moves a note down when it starts less than 4 pt below the
  previous one, and reports notes stopped by the bottom of the column or left in overset text;
  `src/README.md` describes its use.
- **Why:** anchored objects do not avoid each other in InDesign and the line breaks are not known when the
  IDML is generated, so the overlaps can only be resolved in InDesign after typesetting.

## 2026-11-28 – Symbols of the indexes after names in the text

- **Request:** an unobtrusive mark after every item of the text that is in an index, distinguishing the
  four indexes, with the option to suppress it. Agreed with the user: outline shapes ○ (persons),
  □ (noble families), △ (places), ◇ (institutions), 50 % grey, off by default.
- **What:** `xslt/tei/balbin-to-content.xsl`: parameters `index-marks` (default `false()`) and
  `index-mark-symbols` (map index id → symbol); with `index-marks` each name with an index marker is
  followed by `ict:c style="Rejstříková značka"` with the symbol, put right after the last word (a space
  at the end of the name moves after the symbol); `config/balbin-B5.xml`: character style
  `Rejstříková značka` (`Position="Superscript"`, `FillColor="Color/Black"`, `FillTint="50"`); new test
  `xidml-convert-content-index-marks.xml`, `xidml-create-document.xml` checks the default.
- **Why:** the reader should see which names are in which index. The symbols were checked to be in
  Libertinus Serif (its cmap; the small variants ▫ ▵ and ☆ are not). Without the parameter the output is
  unchanged (identical `ict:content`); with it the text differs only by the symbols. All six tests pass
  in Morgana 1.9 and Calabash 3.1.0.

## 2026-11-28 – Index symbol before or after the name

- **Request:** two placements of the index symbol: after the text (as so far) or before it.
- **What:** `xslt/tei/balbin-to-content.xsl`: parameter `index-mark-position` (`after`, default, or
  `before`; another value stops the transformation with `b2c:index-mark-position`); with `before` the
  symbol goes right before the first word of the name and whitespace at the start of the name moves
  before the symbol; the mode `b2c:trim-end` became `b2c:trim` (trims the start or the end); new test
  `xidml-convert-content-index-marks-before.xml`.
- **Why:** the placement is a typographic choice to be tried out. The `after` output is identical to the
  previous one; with `before` the text differs from the output without symbols only by the symbols.
  All seven tests pass in Morgana 1.9 and Calabash 3.1.0.

## 2026-11-28 – Page numbers of the 1687 print in the margin

- **Request:** the value of `tei:pb/@n` belongs in a marginal frame like the marginal notes, not in the
  text.
- **What:** `xslt/tei/balbin-to-content.xsl`: `pb` → `ict:marg style="Marginálie – strana předlohy"`
  with the number, anchored at the break (was `[n]` in the character style `Strana předlohy` in the
  text); inside a note, where a frame cannot be anchored, still `[n]` in the text (no such `pb` in the
  sample). Leading whitespace right after a break is dropped when the text before ends with whitespace
  or the break starts the paragraph, so no double spaces appear (also with `page-breaks=false()`, where
  they appeared before); words touching the break on both sides get a space. `config/balbin-B5.xml`:
  paragraph style `Marginálie – strana předlohy` based on `Marginálie`; Schematron checks
  `ict:marg/@style`; `xidml-create-document.xml` expects 83 anchored frames (66 notes + 17 page numbers)
  and no page numbers in the text.
- **Why:** the page numbers of the source are an apparatus, like the marginal notes, and should not
  interrupt the text. The words of the text are unchanged (compared with the previous output without the
  page numbers). The anchored frames share the object style `Marginálie`, so
  `indesign/fix-marginalia-overlaps.jsx` moves them too.

## 2026-11-28 – Character style of the footnote number in the footnote

- **Request:** a new style for the footnote numbers in the footnotes (`<?ACE 4?>`), superscript like in the
  main text; so far the number had `[No character style]`.
- **What:** new optional attribute `idc:footnotes/@number-style` (checked by the Schematron);
  `xslt/modules/idml-stories.xsl` applies it to the number at the start of each footnote, the tab after it
  keeps no character style (without the attribute the output is unchanged); `config/balbin-B5.xml`:
  `number-style="Číslo poznámky"`, character style `Číslo poznámky` with `Position="Superscript"`;
  `xidml-create-document.xml` checks all 104 numbers.
- **Why:** the number in the footnote should look like the reference in the text. `config/edice-B5.xml`
  has no `number-style`, so its template is unchanged.

## 2026-11-28 – Page numbers in the inside margin, page-break mark with spaces

- **Request:** the page numbers of the original belong in frames in the inside margin (they were in the
  outside margin like the marginal notes); the mark of a page break in the text (parameter
  `line-break-mark`, added by the user together with the character style `Značka strany předlohy`) needs
  a space on both sides; the character style gets larger tracking, a larger size and 75 % grey.
- **What:**
  - configuration: `idc:marginalia` may be repeated, with `@id` and `@side` (`outside`, default, or
    `inside`), each with its own object style; `ict:marg/@marginalia` picks one (`idf:marginalia`);
    Schematron checks `@side`, unique `@id` and object styles, one default, and the reference;
    `xidml:marginal-frame-settings` anchors `inside` frames with `TopLeftAnchor`, `RightAlign`;
  - `config/balbin-B5.xml`: marginalia `strany` (inside, 12 mm wide, 3 mm gap, object style
    `Marginálie – vnitřní okraj`), `Marginálie – strana předlohy` aligned away from the spine,
    `Značka strany předlohy` with `PointSize="12" Tracking="100" FillTint="75"`;
  - `xslt/tei/balbin-to-content.xsl`: parameter `page-break-marginalia` (default `strany`); the page
    number `[n]` goes to those marginalia; the mark `line-break-mark` in the text gets a space before
    (unless the paragraph starts there or the text before ends with whitespace) and after (unless the
    paragraph ends there or closing punctuation follows), the whitespace after the break in the TEI is
    dropped; an empty `line-break-mark` leaves no mark; documented the parameter;
  - `xidml-create-document.xml` checks the 17 inside frames, their anchoring and the 17 marks.
- **Why:** the page numbers of the original are a reference apparatus apart from the marginal notes. The
  template from `config/edice-B5.xml` (one marginalia definition without `side`) is unchanged; all seven
  tests pass in Morgana 1.9 and Calabash 3.1.0.

## 2026-11-29 – TEI → IDML: index entries from `standOff`

- **Request:** take the information about the entities (`persName`, `orgName`, `placeName`) from the
  lists in `standOff` by the reference to their `@xml:id`, mainly the form of the name shown in the
  index, i.e. the name with `@type='sort'`; it concerns
  `src/test/tei-balbin/local.miscellanea-decas-ii-liber-i-00-19.xml`.
- **What:** `xslt/tei/balbin-to-content.xsl` only (the pipeline is unchanged, `standOff` is in the same
  document): key `b2c:entity` (elements with `@xml:id` inside `standOff`) and function
  `b2c:standoff-entry`; `ict:idx/@entry` is the name of the referenced entity with `@type='sort'`, else
  `@type='main'`, else the text of the name as before. The reference is the first token of `@ref`
  (without `#`), else `@key`. Documented in the stylesheet and in `src/README.md`.
- **Why:** the request named `@ref`, but the file uses `@key` with the bare `@xml:id` (no `@ref` in it),
  so both are read. Inflected forms no longer make separate entries: the 00-19 sample has 4593 markers
  in 2602 entries (about 3100 different name texts before); 4526 of 4528 references resolve. The 08-09
  sample has no `standOff`, its output is unchanged (636 markers). The full pipeline on 00-19 passes the
  Schematron in Morgana 1.9.

## 2026-11-29 – Script for the TEI → IDML conversion

- **Request:** a script that runs the conversion of a TEI document to IDML, with the input XML document
  and the XSLT among its parameters.
- **What:** `src/convert-tei-to-idml.ps1` (PowerShell 7, CRLF) and `src/convert-tei-to-idml.sh`
  (Git Bash, Linux; LF) with the same behaviour: source and stylesheet (positional), template, IDML
  template, output (default `result/<name of the source>.idml`), XSLT parameters (XPath expressions,
  turned into the `parameters` map), processor (Morgana or Calabash), debug path, no validation, manifest
  output on request. Relative paths are resolved against the current directory and passed to the pipeline
  as absolute file URIs. Usage in `src/README.md`.
- **Why:** the command lines differ between the processors and the map option is awkward to write by
  hand. Tested with both processors from both shells on the 08-09 sample (parameters reach the XSLT:
  2 recto sections, 636 index symbols); an output path with a space tested in the `.sh` only.

## 2026-11-29 – Reorganized files: scripts, tests, test data

- **Request:** move the scripts to `src/scripts`, rename `src/test` to `src/tests`, move the test data
  (`tei-balbin`) to `src/content`, and keep the files of `tei-balbin` out of the remote repository.
- **What:** `src/scripts/convert-tei-to-idml.ps1` / `.sh` (they now find `src/` as the parent of their
  folder; examples updated); `src/tests/` with the test suite only; `src/content/tei-balbin/`
  (hrefs in the four TEI tests and the default `source` of `xproc/create-idml-document.xpl` updated);
  `.gitignore` in the project root with `src/content/tei-balbin/`. Paths updated in `src/README.md`,
  `CLAUDE.md`, `docs/gotchas.md`; older entries of this file keep the paths of their time.
- **Why:** tidier layout: test suite apart from test data, test data next to the other content. The
  script runs from `src/` and from the project root, the default pipeline input resolves, and
  `xidml-create-document.xml` passes its Schematron in Morgana 1.9. A fresh clone lacks the TEI samples
  (see `gotchas.md`).

## 2026-11-29 – Indentation, stories output, page estimate of the table of contents

- **Request:** (1) indented files in the IDML, switched by an option, unindented by default; (2) a
  script returning the conversion of TEI as one or more `<Story>` elements; (3) estimate the pages of the
  table of contents from the headings; (4) lower the estimate of the text and index pages: the whole text
  had 14 empty pages.
- **What:**
  - option `indent` (default `false()`) in `xidml:package-parts`, `xidml:create-template`,
    `xidml:create-document` and both pipelines; the serialization of the parts suppresses indentation
    inside `Content` (see `gotchas.md`);
  - new step `xidml:create-stories` (convert, prepare, create parts, then the `Story` elements of the
    text sections and of the marginalia in `xidml:stories`); `create-idml-document.xpl` option
    `format` (`idml` | `stories`); scripts `-Format`/`-f` and `-Indent`/`-I` (default output `.xml` for
    stories);
  - `idf:estimate-pages` for a generated table of contents: title + one entry per heading of the
    `idc:toc/idc:entry/@source` styles and per index (text, `paragraph-chars`, `index-reference-chars`)
    instead of a fixed page;
  - `config/balbin-B5.xml`: `chars-per-page` 2800 → 3150, index override `paragraph-chars="20"` (half a
    line of the 2-column index; was 40); the defaults in `idf:estimate-pages` (used by
    `config/edice-B5.xml`) are unchanged;
  - tests `xidml-create-stories.xml` and `xidml-indent.xml`.
- **Why:** on the 00-19 sample (now `miscellanea-decas-ii-liber-i-00-19.full.xml`) the estimate goes
  from 193 to 172 pages: text 149 → 136 (2800 left 14 empty pages; 3150 keeps 1 page reserve), indexes
  43 → 32, table of contents 1 → 3 (59 headings). Counting distinct pages instead of markers per index
  entry was tried and changed the index estimate by less than a page, so it was not added. Indented and
  unindented IDML have identical `Content` (13,710 elements). All 9 tests pass in Morgana 1.9; the new
  tests and `xidml-create-document.xml` pass in Calabash 3.1.0.

## 2026-11-29 – No page mark in headings; new configuration features

- **Request:** (1) remove the page mark of the 1687 print "‖" from the table of contents; (2) the
  configuration features a further template needs; the existing template stays.
- **What:**
  - `xslt/tei/balbin-to-content.xsl`: a page break at the start of a heading leaves no mark in the text
    (`b2c:pb-mark`, new `b2c:text-before`), its page number stays in the margin; the test
    `xidml-create-document.xml` expects 16 marks for the 17 page breaks and no mark in a heading;
  - generator: optional `idc:master/idc:margins` (`idf:margins`; master page margins, primary frame,
    running heads and folio follow them), `idc:folio/@before`/`@after` (text around the page number),
    `idc:toc/@separator` (between an entry of the placeholder and its page number, default the right
    indent tab), `idc:colors/idc:color` (CMYK swatches in `Graphic.xml`);
  - Schematron: rules for `idc:color`, colour references of styles, at most one `idc:margins` per master;
    the length rule moved to a new pattern `config-values`, as it hid the rule of `idc:marginalia`;
  - `config/balbin-B5.xml` is unchanged;
  - test `xidml-unknown-color.xml` (expected fail, `err:XC0054`).
- **Why:** InDesign builds the table of contents from the whole text of the heading paragraph, so the
  mark had to leave the heading itself, not only the placeholder. Wider pages for the table
  of contents and indexes, coloured marginal notes and text around the folio could not be expressed
  before. All 11 tests pass in Morgana 1.9; the new test, `xidml-create-document.xml` and
  `xidml-idml-template.xml` in Calabash 3.1.0. Not checked in InDesign.

## 2026-11-29 – Page mark back in headings, left out of the table of contents only

- **Request:** the previous change removed the page mark "‖" from the heading in the text too; it must
  stay there and be missing only in the table of contents.
- **What:** `xslt/tei/balbin-to-content.xsl` is back as before (`b2c:pb-mark` without the heading case,
  `b2c:text-before` removed). New config element `idc:toc/idc:exclude/@character-style`: text in these
  character styles is left out of the placeholder table of contents and of its page estimate
  (`idf:toc-text`); Schematron checks the style names. `config/balbin-B5.xml`
  excludes `Značka strany předlohy`. `xidml-create-document.xml` expects 17
  marks again, the mark in the heading of chapter VIII and none in the table of contents.
- **Why:** the mark belongs to the text of the heading. On the 00-19 sample the 8 headings keep their
  mark and the table of contents has none. All 11 tests pass in Morgana 1.9;
  `xidml-create-document.xml` in Calabash 3.1.0.

## 2026-11-29 – All chapters in one story; page estimate by page groups

- **Request:** text at the end of a chapter was missing (the PDF exported from DesignCraft lacked a
  passage with footnote 17): the frames did not take all the text. Decided with the user: all chapters
  in one story, each chapter starting on a new page.
- **What:**
  - `xslt/tei/balbin-to-content.xsl`: `chapter-start` defaults to `continue` (was `any`);
    `body/div/head` → `Kapitola`, nested `div/div/head` → new style `Podkapitola` (runs on in the text;
    before, every one of the 59 headings of the 00-19 sample was `Kapitola`);
  - `idf:estimate-pages` counts a text section by page groups (`idf:page-groups`, `$page-groups`): a new
    group at each paragraph whose style starts a new page (`idf:starts-page`, `StartParagraph`
    `NextPage`/`NextOddPage`/`NextEvenPage`, also through `based-on`), each rounded up;
    `idf:page-offset` gives the page numbers of the placeholder table of contents and index within the
    section; new helper `idf:pagination`;
  - `config/balbin-B5.xml`: `Podkapitola` (11.5/15 pt, no page break), `Obsah 2`, TOC entry,
    `idc:override master="T" reserve="2"`;
  - tests: `xidml-create-stories.xml` expects one text section story, `xidml-create-document.xml` checks
    3 sections and a later TOC page for the second chapter.
- **Why:** each chapter was a story of its own with an estimated page count; when the estimate was too
  low, the story overflowed. InDesign would add pages (smart text reflow is set in the IDML), DesignCraft
  does not. In one story an underestimated chapter pushes the following chapters on, and only the end
  of the text can overflow, where 2 spare pages take the error. On the 00-19 sample: 174 pages in all
  (B5). All 11 tests pass in Morgana 1.9; 4 of
  them also in Calabash 3.1.0.

## 2026-11-29 – No page break at the start of a section story

- **Request:** in the IDML typeset in DesignCraft the chapters started on an odd page after 2 empty pages
  even when the previous chapter ended on an even page.
- **What:** `xslt/modules/idml-stories.xsl`: the first paragraph of every section story gets
  `StartParagraph="Anywhere"` when its style starts a new page (`idf:no-page-break`, using
  `idf:starts-page`); the following headings keep the page break. The examples of XSLT parameters in
  `src/README.md`, `CLAUDE.md`, the scripts and the pipelines no longer use `chapter-start='recto'`.
  Test: `xidml-create-document.xml` (first chapter heading without, second with the page break).
- **Why:** the IDML had been generated with `chapter-start='recto'` (the example of the README): one
  section per chapter, each on a recto, so a blank verso was inserted before a chapter after an odd
  page, as intended. The second empty page came from the heading style `Kapitola`
  (`StartParagraph="NextPage"`) at the very start of the section story: InDesign ignores the break there,
  DesignCraft moves the text to the next frame, leaves the first page of the chapter empty and loses one
  of its estimated pages. The same would have emptied the first page of the text in the default
  one-story mode. All 11
  tests pass in Morgana 1.9; the two changed tests also in Calabash 3.1.0.

## 2026-11-29 – No-break spaces after one-letter words

- **Request:** a separate step that replaces the ordinary spaces after one-letter conjunctions and
  prepositions (a, i, k, o, s, u, v, z) with no-break spaces in the Czech text of an IDML.
- **What:** new library step `xidml:add-nonbreaking-spaces` (IDML zip → IDML zip) in
  `src/xproc/idml-library.xpl`, stylesheet `src/xslt/idml-nonbreaking-spaces.xsl`, pipeline
  `src/xproc/add-nonbreaking-spaces.xpl` (options `input-path`, default `result/balbin-miscellanea.idml`,
  `output-path`, default `result/balbin-miscellanea-nbsp.idml`, `languages`, `default-language`,
  `letters`), test `src/tests/xidml-nonbreaking-spaces.xml`, section in `src/README.md`. Only text whose
  language (`AppliedLanguage` of the style ranges or, inherited along `BasedOn`, of their styles) is in
  `languages` (default `$ID/Czech`) changes; words split between elements (style ranges, index markers)
  are recognised; attributes and the entries other than the stories stay as they are.
- **Why:** a step of its own works on any IDML, also one saved from InDesign or produced by
  `create-idml-document.xpl`, and leaves the generator's output unchanged unless asked for. On the sample
  `result/balbin-miscellanea.idml` it adds 431 no-break spaces, the same in Morgana 1.9 and Calabash
  3.1.0; nothing but U+0020 → U+00A0 inside `Content` changes, and the other entries of the zip are
  byte-identical, in the same order. The new test passes in both processors.

## 2026-11-29 – Option `nonbreaking-spaces` when typesetting

- **Request:** an option that adds the no-break spaces after one-letter words right when typesetting.
- **What:** option `nonbreaking-spaces` (`xs:boolean`, default `false()`) on `xidml:create-template`,
  `xidml:create-document`, `xidml:create-stories` (`src/xproc/idml-library.xpl`) and
  `src/xproc/create-idml-document.xpl`; switch `-NonBreakingSpaces` (`convert-tei-to-idml.ps1`) / `-N`,
  `--nbsp` (`convert-tei-to-idml.sh`); new test `src/tests/xidml-create-template-nbsp.xml`; `src/README.md`.
  With the option, `xslt/idml-nonbreaking-spaces.xsl` runs on the `xidml:package` between `create-parts`
  and `package-parts` (or the selection of the stories).
- **Why:** no extra pass over the zip. The stylesheet takes any root with `xidml:part` children, so it
  works on the package as well. On the TEI sample 08-09 the IDML typeset with the option has the same
  stories as the IDML typeset without it and then passed through `add-nonbreaking-spaces.xpl` (431
  no-break spaces), in Morgana 1.9 and Calabash 3.1.0; the other parts do not change, and the stories of
  `format=stories` equal those of the IDML. The new test, `xidml-nonbreaking-spaces.xml` and
  `xidml-create-template.xml` pass in both processors.

## 2026-11-30 – Git repository; local files; whitespace

- **Request:** commit the work to the public repository `daliboris/balbin-miscellanea-print`, keep
  local files and the information about them out of it, set the line endings of scripts, fix what
  `git diff --check` reports.
- **What:**
  - the folder became a clone of the repository (branch `main` on top of its initial commit with
    `LICENSE` and `README.md`); `CLAUDE.md` describes it instead of "not a git repository";
  - `.gitignore`: `local.*` and `CLAUDE.local*.md`; files that must stay out of the public repository
    are named so, and what the public documentation said about them moved into `local.*` counterparts
    of `src/README.md`, `docs/changes.md` and `docs/gotchas.md` and into `CLAUDE.local.md` (loaded by
    Claude Code); the debugging dumps `src/xproc/xidml-*.xml` were deleted;
  - `.gitattributes`: `*.sh text eol=lf`, `*.ps1 text eol=crlf`;
  - trailing whitespace removed in `src/xproc/create-idml-template.xpl` and
    `src/xslt/tei/balbin-to-content.xsl`; `src/xproc/config.xml` (adapted from the sample configuration
    of Morgana) keeps its trailing spaces.
- **Why:** the repository is public. With `core.autocrlf=true` a checkout on Windows would give the
  shell scripts CRLF, which Git Bash cannot run. All 12 public tests pass in Morgana 1.9.

## 2026-12-14 – IDML opens in InDesign without blank leading pages

- **Request:** InDesign 21.6 opened the typeset IDML with 173 blank pages and the text from page 174 on;
  find a way to produce an IDML that InDesign opens correctly the first time.
- **What:**
  - `DocumentPreference/@PagesPerDocument` is `1` (was the page count) in both modes
    (`src/xslt/modules/idml-resources.xsl`); `src/tests/xidml-idml-template.xml` asserts it;
  - document text frames are plain copies of the master's primary text frame
    (`idf:master-frame-copy`, was `idf:override-frame`) without `OverriddenMasterPageItem`; pages have
    an empty `OverrideList` (it held only the master item, whereas InDesign writes pairs).
- **Why:** InDesign creates `PagesPerDocument` pages before the spreads of the IDML (see
  `gotchas.md`); found by bisection with a 15-page sample and variants without smart text reflow,
  primary text frames, marginalia, footnotes and index markers, which all failed the same way, and by
  the sample saved as IDML in InDesign. The regenerated sample and the full document open in InDesign
  21.6 with the text from page 1. `xidml-idml-template.xml` passes in Morgana 1.9.

## 2026-12-14 – Superscript footnote references in InDesign

- **Request:** footnote references in the text were not superscript in InDesign 21.6.
- **What:** the `CharacterStyleRange` around `Footnote` carries the marker style
  (`idc:footnotes/@marker-style`, else the template's `FootnoteMarkerStyle`; `$footnote-marker-style` in
  `src/xslt/modules/idml-stories.xsl`); `FootnoteOption` gets `MarkerPositioning` `SuperscriptMarker`
  and `RuleWidth` instead of the unknown `RuleLength`; the marker style `Značka poznámky` of
  `src/config/balbin-B5.xml` and `src/config/edice-B5.xml` gets `Position="Superscript"`, noted in
  `src/README.md`.
- **Why:** InDesign applies the marker style only when a footnote is inserted, not when it reads an
  IDML, and `MarkerPositioning` alone did not make the references superscript (see `gotchas.md`). With
  the superscript marker style they are superscript in InDesign 21.6.

## 2026-12-14 – Index markers survive opening the IDML in InDesign

- **Request:** in a longer document the page numbers in the indexes did not match the occurrences, and
  the index could not be regenerated in InDesign (Replace Existing Index disabled, nothing under
  Reference in the Index panel).
- **What:** `designmap.xml` lists the `Index` with its topics before `BackingStory` and the stories
  (was after them) in both modes (`src/xslt/modules/idml-designmap.xsl`; in template mode before the
  template's first story reference); `src/tests/xidml-create-document.xml` and
  `src/tests/xidml-idml-template.xml` assert the order.
- **Why:** InDesign drops index markers whose topic it has not read yet (see `gotchas.md`); the sample
  saved from InDesign had all topics but no `PageReference`, so only the placeholder index with
  estimated page numbers remained.

## 2026-12-14 – More spare pages in `config/balbin-B5.xml`

- **Request:** generate one more page of the table of contents and three more pages of text.
- **What:** in `src/config/balbin-B5.xml` the `reserve` of the text master `T` is `5` (was `2`) and the
  table of contents master `O` gets `reserve="1"` (was none, i.e. `0`); noted in `src/README.md`.
- **Why:** requested by the user. The TEI sample now has 34 pages instead of 30 (2 table of contents
  pages instead of 1, 23 text pages instead of 20).

## 2026-12-14 – Generate Index offers the index styles of the configuration

- **Request:** after Generate Index in InDesign the headings of the individual indexes lost their
  formatting.
- **What:** `Resources/Preferences.xml` gets `IndexOptions` when the configuration has `idc:indexes`
  (`idf:index-options-attributes` in `src/xslt/modules/idml-resources.xsl`): level 1 =
  `@heading-style`, level 2 = `@level1-style`, levels 3 and 4 = `@level2-style`, no title, no index
  section headings, separators `, ` as in the placeholder; in template mode these attributes override
  those of the template's `IndexOptions`. `src/tests/xidml-create-document.xml` asserts it; noted in
  `src/README.md`.
- **Why:** without `IndexOptions` the Generate Index dialog proposes InDesign's own styles
  (Index Level 1…4), so the index headings lost the style `Rejstřík – nadpis` (also its start in the
  next column). Checked in InDesign: pending.

## 2026-12-14 – Placeholder index marked as InDesign's index

- **Request:** Replace Existing Index stayed disabled; a document with an index generated by InDesign,
  saved as IDML, served for comparison.
- **What:** `designmap.xml` gets `Document/Properties/InstanceList/IndexInstanceType` pointing to the
  story of the first section with `@generate="index"` (`$index-instance` in
  `src/xslt/modules/idml-designmap.xsl`); in template mode it replaces the template's own index instance.
  The tests `xidml-create-document.xml` and `xidml-idml-template.xml` assert it; `src/README.md` updated.
- **Why:** InDesign replaces only the story recorded as its index instance (see `gotchas.md`), so the
  placeholder had to be deleted by hand before the first Generate Index. Verified in InDesign 21.6: the
  placeholder is replaced the first time.

## 2026-12-14 – Character style for index page numbers (`idc:indexes/@page-number-style`)

- **Request:** add the character style of the index page numbers to the configuration (set by hand in
  Generate Index so far).
- **What:** optional `idc:indexes/@page-number-style` (a character style; Schematron rule in
  `src/schematron/xidml-input.sch`): `IndexOptions/@PageNumberStyle` in `Preferences.xml`, and the page
  numbers of the placeholder index are character style ranges in that style (`idf:page-list` in
  `src/xslt/modules/idml-stories.xsl` returns ranges instead of a string). `src/config/balbin-B5.xml`
  and `src/config/edice-B5.xml` set `Rejstřík – strany`; described in `src/README.md`;
  `src/tests/xidml-create-document.xml` asserts both.
- **Why:** the Generate Index dialog then proposes the style, and the placeholder looks like the index
  InDesign generates.

## 2026-12-14 – TEI index entries: header form shown, sort form as sort key

- **Request:** in the generated indexes, sort the entries by `persName`/`orgName`/`placeName[@type='sort']`
  of the `standOff` entity (found by `@key` = `@xml:id`) and show `…[@type='header']`; when these are
  missing, use `…[@type='main']`, else the text of the name.
- **What:** `src/xslt/tei/balbin-to-content.xsl`: `b2c:standoff-entry` replaced by
  `b2c:standoff-name($name, $types)` (first name of the entity with the first of the `@type`s it has);
  `ict:idx/@entry` = header (else main, else text), `ict:idx/@sort-as` = sort (else main, else text),
  written only when it differs from the entry. `src/README.md` and `CLAUDE.md` updated.
- **Why:** the authority (header) form reads better in the index, but does not sort well (e.g.
  "z Hradce, Menhart, I." vs. sort form "Hradce, Menhart I. z"). The placeholder index sorts by
  `(@sort-as, @entry)` and the index topics carry `@sort-as` as `SortOrder`, so InDesign's Generate
  Index sorts the same way. Checked on the local sample `local.miscellanea-ukazka-00-01.xml`.

## 2026-12-14 – Colons in index topic names replaced (InDesign crashed)

- **Request:** InDesign crashed when opening the IDML typeset from the TEI sample; find the cause.
- **What:** `idf:topic-name` in `src/xslt/modules/idml-functions.xsl` replaces every colon with U+2236
  RATIO `∶`; it is applied to the names, sort orders and ids of the index topics
  (`idml-designmap.xsl`, `idf:topic-id`, hence also `ReferencedTopic` of the markers) and to the text of
  the placeholder index (`idml-stories.xsl`). `src/tests/xidml-create-document.xml` asserts that no
  topic contains a colon; `src/README.md` and `docs/gotchas.md` describe it.
- **Why:** since the index entries are the header forms of the `standOff` entities, a place has the
  name `Jizera (Česko : řeka : dolní tok)`, and two colons in a topic name crash InDesign 21.6 (found by
  bisecting in InDesign, see `gotchas.md`). Verified in InDesign 21.6: the regenerated sample opens.
