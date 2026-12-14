# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

An XProc 3.0 + XSLT 3.0 generator of Adobe InDesign templates (IDML) for the print edition of the
Balbín *Miscellanea*. A configuration XML (page size, margins, styles, master pages, footnotes,
marginalia, indexes) plus optional sample content goes in; a zipped `.idml` comes out. A second
pipeline typesets a source document (TEI of the *Miscellanea*) into a new IDML: an XSLT converts it
to the content vocabulary, and the template is a configuration, an existing `.idml`, or both. Everything
lives in `src/`; `src/README.md` (Czech) is the user-level reference for the config and content
vocabulary. Sibling folders of this one (`../balbin-miscellanea-edition`, `../balbin-miscellanea-web-*`)
are separate projects. Public git repository `git@github.com:daliboris/balbin-miscellanea-print.git`
(branch `main`). Files named `local.*` (and `CLAUDE.local*.md`) are ignored: whatever must not reach the
public repository (local configurations, their tests, notes) goes there, not into the public files;
`.gitattributes` keeps `*.sh` LF and `*.ps1` CRLF.

## Running

From `src/` (paths in the pipeline resolve relative to `xproc/`):

```powershell
Morgana xproc/create-idml-template.xpl -option:output-path=../result/kniha.idml
xmlcalabash xproc/create-idml-template.xpl output-path=../result/kniha.idml
```

- Default input is `config/edice-B5.xml`, default output `result/sablona_edice_B5.idml` (an existing
  sample — pass `output-path` elsewhere when experimenting).
- TEI → IDML script: `src/scripts/convert-tei-to-idml.ps1` / `.sh` (same behaviour; source and stylesheet as
  positional arguments, paths relative to the current directory, passed to the pipeline as absolute
  file URIs; XSLT parameters as XPath expressions; `-Processor`/`-P` morgana|calabash). Usage in
  `src/README.md`.
- TEI → IDML: `xproc/create-idml-document.xpl` (ports `source` = TEI, default
  `content/tei-balbin/…08-09.xml`, and `stylesheet`, default `xslt/tei/balbin-to-content.xsl`; options
  `template` = config `.xml` or an `.idml`, default `config/balbin-B5.xml`, `idml` = IDML template added
  to the config, `parameters` = XSLT parameters, default output `result/balbin-miscellanea.idml`).
  A map option is passed as XPath in both processors:
  `"-option:parameters=?map{xs:QName('index-mark-position'):'before'}"` (Morgana),
  `"parameters=?map{…}"` (Calabash 3.1.0).
- No-break spaces after one-letter words (Czech a, i, k, o, s, u, v, z) in an existing IDML:
  `xproc/add-nonbreaking-spaces.xpl` (options `input-path`, default `result/balbin-miscellanea.idml`,
  `output-path`, default `result/balbin-miscellanea-nbsp.idml`, `languages`, `default-language`, `letters`).
- Options: `validate` (Schematron, default `true()`), `debug-path` (stores the intermediate
  `ict-content.xml` (TEI pipeline only), `xidml-input.xml`, `xidml-package.xml`, `xidml-manifest.xml`
  there — the fastest way to inspect what the XSLT produced), `base-uri`, `indent` (indent the XML
  parts of the IDML, default `false()`; `Content` is never indented, see `docs/gotchas.md`); TEI
  pipeline also `format` (`idml` default | `stories` = only the `Story` elements of the text in
  `xidml:stories`, stored as XML; the result port is then `c:result` with the URI) and
  `nonbreaking-spaces` (default `false()`; the same no-break spaces as `add-nonbreaking-spaces.xpl`,
  applied to the `xidml:package` after `create-parts`, so `xidml-package.xml` is stored without them;
  also an option of `xidml:create-template`, `xidml:create-document`, `xidml:create-stories`; script
  switch `-NonBreakingSpaces` / `-N`).
- Content comes from the `content` port, or else from `idc:template/@content` (relative to the config).
- `xproc/config.xml` is a Morgana config (Saxon13 connectors, schxslt2 for Schematron, `.rels` mapped
  to XML). Pass it as the first argument (`-config=xproc/config.xml`) if the global Morgana config
  doesn't suffice; note its Schematron paths are absolute paths on this machine.
- The zip produced by `p:archive` has no base URI, so `p:archive-manifest` on it needs an explicit
  `relative-to` (else `err:XC0120`); see `docs/gotchas.md`.

## Tests

`src/tests/*.xml` are in the XProc test suite format (`t:test`, namespace
`http://xproc.org/ns/testsuite/3.0`): an inline `t:pipeline`, `expected="pass|fail"` (+ `code`), and an
optional `t:schematron` asserted on the pipeline result. There is no runner in the repo; to run one by
hand, copy the `t:pipeline` content into a standalone `.xpl` next to the test (so `../xproc/…` and
`../config/…` resolve) and run it with Morgana/Calabash. Morgana resolves `p:import` against the
file location and ignores `xml:base`, so the copy must really lie in `src/tests/` (delete it afterwards);
Calabash honours `xml:base`. The TEI tests (`xidml-create-document.xml`, `xidml-idml-template.xml`)
assert counts tied to the TEI sample (104 footnotes, 83 anchored marginal frames = 66 notes + 17 page
numbers of the 1687 print, 636 index markers). The TEI samples (test data) are in
`src/content/tei-balbin/`, which `.gitignore` keeps out of the remote repository: a fresh clone lacks
them, so the default source of `create-idml-document.xpl` and the TEI tests fail there.

## Architecture

Pipeline steps (`xproc/idml-library.xpl`, namespace `xidml` = `https://www.daliboris.cz/ns/xproc/idml`),
chained by `xidml:create-template`:

0. (TEI pipeline) `xidml:convert-content` — source + XSLT → `ict:content` (error `xidml:not-content`
   otherwise); `xidml:create-document` = `convert-content` + `create-template`;
   `xidml:create-stories` = `convert-content` + `prepare-input` + `create-parts`, then the `Story`
   elements of the text sections (`uStSec<n>` of sections without `@generate`) and the marginalia
   (`uStMarg<n>`) wrapped in `xidml:stories`.
1. `xidml:prepare-input` — wraps `idc:template` + `ict:content` (+ `xidml:idml`, the IDML template read
   by `xidml:read-idml` from the port `idml` or from `idc:template/@idml`) into `xidml:input`, validates it
   with `schematron/xidml-input.sch` (cross-references: master prefixes, style names, index ids, lengths;
   with an IDML template its styles and master prefixes count too). A node fires only the first
   matching rule of a pattern: rules for elements another rule of the pattern already matches go to the
   pattern `config-values` (lengths, colour references).
2. `xidml:create-parts` — one XSLT (`xslt/idml-parts.xsl`) turns `xidml:input` into an
   `xidml:package` of `xidml:part name="<path in zip>" content-type="…"` elements. The whole IDML is
   built in memory here.
3. `xidml:package-parts` — `xslt/idml-manifest.xsl` builds the `c:archive` manifest (`mimetype`
   first, stored uncompressed — required by IDML); each part is unwrapped, given a fake base URI
   under `parts-base-uri` matching its manifest `href`, and zipped by `p:archive`.
4. (optional, separate) `xidml:add-nonbreaking-spaces` — IDML zip → IDML zip: `xslt/idml-nonbreaking-spaces.xsl`
   puts U+00A0 after one-letter words in the `Content` of `Stories/*.xml` whose language (`AppliedLanguage`
   of the ranges, then of their styles along `BasedOn`) is in `languages`, recognising words across
   elements (one `xsl:iterate` per story/footnote/cell carrying the last two characters). The archive is
   rebuilt with the input's own manifest, other entries copied as binary (`p:archive` updating via its
   `archive` port reorders entries in Morgana; see `docs/gotchas.md`).

XSLT (`idml-parts.xsl` includes `xslt/modules/*.xsl`; all share its global variables):

- `idml-parts.xsl` holds the globals every module relies on: `$config`, `$content`, `$idml` (template
  parts or empty) with `$idml-prefs`, `$idml-designmap`, `$style-defs`, page geometry in points (`$PW`,
  `$PH`, margins, text area `$TW`/`$TH`, spread coordinates centred vertically via `$HY`; from the IDML
  preferences when there is a template), `$master-spreads` (`MasterSpread` elements from the template or
  generated from `idc:master`), `$layer-id`, and `$pages` — a flat list of
  `<page n side section k master blank/>` computed from `ict:section/@pages` (or `idf:estimate-pages`
  from `idc:pagination`) and `@start="recto"` (inserting blank verso pages). Spreads are groups of
  `$pages` by `idf:spread-no`. A text section is estimated by page groups (`idf:page-groups`, cached
  in `$page-groups`): a new group starts at each paragraph whose style starts a new page
  (`idf:starts-page`), each rounded up; `idf:page-offset` gives the placeholder TOC and index the page of
  a node within its section.
- Two package modes (`xidml:config-parts` / `xidml:template-parts`): without a template everything is
  generated; with one, its parts are copied except document spreads and stories not placed on master
  spreads, and `designmap.xml`, `Styles.xml` (config styles it lacks are appended), `Preferences.xml`
  are adapted by identity transforms (modes `xidml:template-*`).
- Style references go through `idf:style-ref(kind, name)` (template lookup by Self, Name, name within a
  group; falls back to `kind/name`) — never build `ParagraphStyle/…` by hand.
- `idml-functions.xsl` (`idf:` = `https://www.daliboris.cz/ns/xslt/idml/functions`): unit conversion
  (`idf:pt`, `idf:value`), deterministic IDML ids and part file names, frame geometry.
- `idml-resources.xsl`: Styles, Graphic, Fonts, Preferences, Tags, BackingStory, container.xml.
  Config style attributes starting with an uppercase letter are copied verbatim into IDML
  (lengths converted to points); lowercase ones (`name`, `based-on`, `next`, `leading`, `font`,
  `shortcut`) get special handling.
- `idml-stories.xsl`: `$stories` — one threaded story per `ict:section`, plus separate stories for
  each `ict:marg` (anchored frames); inline content (`ict:fn`, `ict:idx`, `ict:c`, shortcuts…) in mode
  `xidml:inline`.
- `idml-spreads.xsl`: master spreads (config mode) and document spreads. Document pages copy the
  margins of the master page; their text frames copy the master's primary text frame
  (`idf:master-frame`: frames of the `@PrimaryTextFrame` story, left/right by `idf:center-x`) as plain
  page items, without `OverriddenMasterPageItem` (`idf:master-frame-copy`); without a primary frame they
  fill the margins (`idf:text-frame`). A master
  may have its own `idc:margins` (`idf:margins` fills the missing ones from the document margins); its
  page margins, primary frame, running heads and folio follow them.
- Configs: `config/edice-B5.xml` (generic sample), `config/balbin-B5.xml` (shares the style names of
  `balbin-to-content.xsl`). Optional config features: `idc:colors/idc:color`
  (CMYK swatches, `FillColor="Color/<name>"`), `idc:folio/@before`/`@after`, `idc:toc/@separator`,
  `idc:toc/idc:exclude/@character-style` (text left out of the placeholder table of contents, e.g. the
  page mark `‖`, which must stay in the heading itself; `idf:toc-text`).
- `idml-designmap.xsl`: `designmap.xml` linking all parts, plus the index topics (each `idc:index`
  is a level-1 topic of InDesign's single index).
- `xslt/tei/balbin-to-content.xsl` (`b2c:` prefix): TEI → `ict:content` with the style names of
  `config/balbin-B5.xml`; by default all chapters are one section and story (`chapter-start="continue"`:
  an underestimated chapter pushes the text on instead of being cut off where the typesetting program
  adds no pages, e.g. DesignCraft), `body/div/head` → `Kapitola` (new page), `div/div/head` →
  `Podkapitola` (runs on); drops whitespace-only text outside `xml:space="preserve"` (indentation); index entries are the `@type='header'` names of the `standOff` entities the names refer to by `@ref`/`@key`, sorted by their `@type='sort'` names (`@sort-as`); either falls back to the `@type='main'` name, then the text of the name (`b2c:standoff-name`).
- `indesign/fix-marginalia-overlaps.jsx`: ExtendScript run in InDesign after typesetting; moves
  overlapping anchored marginal notes down (the generator cannot know the line breaks). Keep it ASCII
  (other characters as `\uXXXX`).

Namespaces: `idc` = config (`https://www.daliboris.cz/ns/idml/config`), `ict` = content
(`https://www.daliboris.cz/ns/idml/content`). When adding a config/content feature, touch the
Schematron rules, the relevant module, and the vocabulary sections of `src/README.md` together.

## Conventions

- Existing code comments and `p:documentation` are in Czech; the user's global rules (English
  comments, `xd:doc` per language in XSLT) apply to new code.
- `DocumentPreference/@PagesPerDocument` is always `1`: InDesign creates that many blank pages before
  the spreads of the IDML (see `docs/gotchas.md`).
- The IDML DOM version defaults to `8.0` (`idc:document/@dom-version`, else the template's).
- Pass optional `xs:anyURI?` options such as `debug-path` to steps with `p:with-option select`, never as
  `debug-path="{$debug-path}"` (Calabash turns the empty value into the pipeline directory).
- No InDesign on this machine: IDML output is checked structurally only (cross-references between
  designmap, parts, stories, frames, styles); see `docs/gotchas.md` for what is unverified.
