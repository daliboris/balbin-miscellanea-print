# Gotchas

## `p:archive-manifest` after `p:archive` needs `relative-to`

The zip document that `p:archive` returns has no base URI, and `p:store` passes it on unchanged.
`p:archive-manifest` without `relative-to` then fails with `err:XC0120`
(Morgana: "Option 'relative-to' is not present and source document does not have a base URI";
Calabash: "A base URI is required"). Verified 2026-11-25 with Morgana 1.9 and Calabash 3.1.0.

Pass `relative-to` explicitly: `create-idml-template.xpl` uses the output URI,
`tests/xidml-create-template.xml` uses `static-base-uri()`. Entry `href`s are resolved against it
(e.g. `…/result/Stories/…` next to the `.idml`); they are informative only, the tests check `@name`.

## `PagesPerDocument` adds blank pages before the spreads

InDesign does not read `DocumentPreference/@PagesPerDocument` as the page count of the IDML: it first
creates that many pages with the default master and appends the spreads of the IDML after them. With
`PagesPerDocument="174"` (the generator wrote `count($pages)` until 2026-12-14) InDesign 21.6 opened the
document with 173 blank pages and the text from page 174 on; a 15-page sample got 14 blank pages, also
with smart text reflow, marginalia, footnotes and index markers removed. InDesign itself writes
`PagesPerDocument="1"`, and so does the generator now, in both modes (verified 2026-12-14 from
`ukazka_ADOBE.idml`, a generated IDML opened and saved as IDML in InDesign 21.6).

## Footnote references need the marker style in the story

InDesign applies `FootnoteOption/@FootnoteMarkerStyle` to a reference when a footnote is inserted, not
when it reads an IDML; the references kept `[No character style]` and were not superscript. Since
2026-12-14 the `CharacterStyleRange` around `Footnote` carries the marker style and `FootnoteOption`
says `MarkerPositioning` `SuperscriptMarker` (in `Properties`, as InDesign writes it). The length of the
rule above footnotes is `RuleWidth` (the generator wrote the unknown `RuleLength`, so InDesign used its
default 72 pt). `MarkerPositioning` alone did not make the references superscript in InDesign 21.6
(2026-12-14); the marker style itself must have `Position="Superscript"`, as in the configurations
`balbin-B5.xml` and `edice-B5.xml`.

## Index topics must precede the stories in designmap.xml

InDesign reads `designmap.xml` in document order and drops every index marker (`PageReference`) whose
`ReferencedTopic` it has not read yet, silently. The generator wrote `Index` after the story references,
so `ukazka_ADOBE.idml` (the sample saved as IDML in InDesign 21.6) kept the topics but none of the 27
markers: the Index panel showed the topics only under Topic, nothing under Reference, the placeholder
index kept its estimated page numbers and Generate Index could not replace it. InDesign itself writes
`Index` before `BackingStory` and the stories, and so does the generator since 2026-12-14 in both modes
(the tests `xidml-create-document.xml` and `xidml-idml-template.xml` assert the order); verified
in InDesign 21.6 on 2026-12-14: the Reference view lists the entries with their page numbers.

## Two colons in an index topic name crash InDesign

InDesign 21.6 crashes while opening an IDML whose index topic (`Topic/@Name`, with the same text in
`@Self` and the `ReferencedTopic` of its markers) contains two colons, e.g. the header form of a place
from the authority file `Jizera (Česko : řeka : dolní tok)`. Topics with one colon (`Vltava (Česko :
řeka)`, `Kategorie:Břežská knížata`) open, and so does the same topic with the second colon replaced.
Found on 2026-12-14 by bisecting the TEI sample in InDesign (no-break spaces, a leading comma and the
placeholder index were ruled out). It was not checked whether InDesign takes a single colon as a level
separator. The generator therefore replaces every colon in topic names, sort orders and the placeholder
index by U+2236 RATIO `∶` (`idf:topic-name`), which looks the same; the generated index shows `∶`, so a
text search for `:` does not find it there. Verified in InDesign 21.6: the regenerated sample opens.

## Generate Index replaces only a story marked as InDesign's index

InDesign knows which story holds its generated index from
`Document/Properties/InstanceList/IndexInstanceType/@Story` in `designmap.xml`; without it, Replace
Existing Index is disabled and the placeholder index cannot be replaced (InDesign 21.6, 2026-12-14). The
settings of the Generate Index dialog are `IndexOptions` in `Resources/Preferences.xml`; without them
InDesign proposes its own styles Index Level 1–4 and the index headings lose their style. Both found in
a typeset document with an index generated in InDesign 21.6, saved as IDML. Since 2026-12-14 the generator writes both: the placeholder index story is the
index instance (in template mode it replaces the template's instance, whose story is dropped), and
`IndexOptions` takes its styles from `idc:indexes`. Verified in InDesign 21.6 on 2026-12-14: Replace
Existing Index is available the first time and replaces the placeholder. In the generated index the page numbers are `HyperlinkTextSource` elements
with `AlternativeDestination Type="IndexMarker"` and a `Hyperlink` in `designmap.xml`; the placeholder
does without them. The level-1 topics (the indexes, `SortOrder` 1–4) fall into the Symbol group, which
has `HeaderType="Nothing"`, so Include Index Section Headings adds no heading above them.

## Overridden master items in InDesign 2026

A document frame that overrides a master item is recorded in `Page/@OverrideList` as pairs of ids
(`OverrideList="<master item> <document item> …"`); InDesign 21.6 writes no `OverriddenMasterPageItem`
on the frame. Frames that InDesign adds by smart text reflow are no overrides at all. Since 2026-12-14
the generator writes plain frames (copies of the master's primary text frame) and an empty
`OverrideList`; InDesign threads and fills them (checked with `ukazka_ADOBE.idml`).

## IDML output is not verified in InDesign

There is no InDesign on this machine. The TEI pipeline and the IDML template mode were checked
structurally only (2026-11-28): every `designmap.xml` reference has a part, `StoryList` matches the
stories, ids are unique, frames point to existing stories, masters, master items, layers and styles,
index markers to existing topics; Morgana 1.9 and Calabash 3.1.0 produce identical packages.
Unverified assumptions:

- `TextPreference` attributes for smart text reflow (`SmartTextReflow`, `AddPages="EndOfStory"`,
  `LimitToMasterTextFrames`, `PreserveFacingPageSpreads`, `DeleteEmptyPages`) are taken from the
  InDesign scripting DOM. InDesign 21.6 reflows right after opening the IDML (pages added at the end of
  an overflowing story; 2026-12-14).
- Page estimation (`idc:pagination`) is a character count; the defaults (2800 characters per page,
  footnotes weighted 0.6) are a guess for B5 with 10.5/13 pt type and were not calibrated (the guess was
  made for Minion Pro; Libertinus Serif, the default since 2026-11-28, sets slightly wider). Index pages
  count each marker as one page number (`index-reference-chars`), an upper bound, plus
  `index-extra-pages` (1) per index; for the TEI sample this gives 10 index pages, whereas a rough count
  of the column lines (about 470 entries, 2 × 53 lines of 9/11 pt per page) gives 6 pages plus the
  columns left empty before each index.
- The default font `Libertinus Serif` (SIL OFL 1.1, https://github.com/alerque/libertinus) is only
  referenced by name (`AppliedFont`, `FontStyle` `Regular`/`Italic`/`Bold`); it is not embedded, so it
  has to be installed where the IDML is opened, else InDesign reports a missing font. The style names
  were not checked in InDesign. It covers every character of the TEI texts of chapters VIII–XV
  (Latin-1, Latin Extended-A such as `ą ł ż œ ř ů`, `– „ “ † …`, no-break space) and has true small caps
  (`Capitalization="SmallCaps"`).
- With an IDML template, document text frames copy the master's primary text frame including its
  `ItemTransform`; this relies on master spreads and document spreads having the same page positions
  (two-page facing spreads, left page at `-PageWidth`). One-page masters on facing pages are not handled.
- Styles in style groups: `idf:style-ref` accepts `Group:Style` and a bare name; whether InDesign writes
  the group path into `Name` (`Name="Group:Style"`) or only into `Self` was not checked, so both are
  looked up.

## Generated ids may collide with an IDML template saved from this generator

Generated ids (`uP1`, `uTF1`, `uSp1`, `uStSec1`, `uStMarg1`, `uPageRef1`, `uSection1`, `uIndex…`) contain
letters outside hex digits, so they cannot collide with ids written by InDesign (`u` + hex). A template
that is an unchanged output of this generator does contain them, but only in the document spreads,
stories, section and index that are dropped and replaced, so there is no clash (verified with such a
template, 2026-11-28). A template whose master spreads use these ids would clash.

## Morgana ignores `xml:base` when resolving `p:import`

A pipeline generated elsewhere with `xml:base` pointing to `src/tests/` still fails in Morgana 1.9 with
`err:XS0052` (it resolves `../xproc/idml-library.xpl` against the file location); Calabash 3.1.0 honours
`xml:base`. To run a test by hand in Morgana, the extracted pipeline has to be stored in `src/tests/`
(verified 2026-11-28).

## Unwrapped parts keep `xmlns:xidml`

`p:unwrap` of `xidml:part` leaves the in-scope namespace `xidml` on the new root, so every XML part in
the zip used to declare `xmlns:xidml` (unused; 36 of 36 parts of `result/sablona_edice_B5.idml` before
2026-11-28), also the parts copied from an IDML template with `copy-namespaces="no"`. Since 2026-11-28
`xidml:package-parts` removes it with `<p:namespace-delete prefixes="xidml"/>` right after the unwrap,
the last change before serialization. Any new wrapper namespace around the parts needs the same.

## An empty optional URI option must not be passed as an attribute value template

`debug-path="{$debug-path}"` turns the empty sequence into `""`; Calabash 3.1.0 converts `""` to
`xs:anyURI` by resolving it against the base URI, i.e. the directory of the pipeline, so `debug-path`
became `…/src/xproc/` and every Calabash run without `debug-path` wrote `xidml-input.xml`,
`xidml-package.xml`, `xidml-manifest.xml` (and `ict-content.xml`) into `src/xproc/` (Morgana did not).
Fixed on 2026-11-28 by passing the option as `<p:with-option name="debug-path" select="$debug-path"/>`,
which keeps the empty sequence. Do the same for any other optional `xs:anyURI?` option.

## Spine-relative anchored objects: the settings describe the verso page, the offset points outward

With `AnchoredObjectSetting SpineRelative="true"` InDesign applies the horizontal settings
(`AnchorPoint`, `HorizontalAlignment`, `AnchorXoffset`) as written on a left (verso) page and mirrors
them on a right (recto) page. The marginal notes were first written for the recto (`TopLeftAnchor`,
`RightAlign`, offset `+gap`) and, opened in InDesign, all ended up in the inside margin, crossing the
spine and overlapping the notes of the facing page (reported by the user, 2026-11-28).

A positive `AnchorXoffset` moves the frame away from the margin it is aligned to: with `LeftAlign` to
the left, with `RightAlign` to the right (on the verso; mirrored on the recto). The second attempt
(`TopRightAnchor`, `LeftAlign`, offset `-gap`) put the notes into the outside margin, but the gap into
the text on both pages. The working setting is `TopRightAnchor`, `LeftAlign`, offset `+gap`;
`PinPosition="true"` keeps the frames within the top and bottom column boundaries. Both rules are
inferred from the user's screenshots of the two attempts (four cases, all consistent with them); the
final setting was not yet checked in InDesign.

Anchored objects do not avoid each other: long marginal notes anchored on the same or neighbouring
lines of one page overlap. Where the lines break is known only to InDesign, so the generator cannot
prevent it; `src/indesign/fix-marginalia-overlaps.jsx` moves overlapping notes down after typesetting
(see below).

## `fix-marginalia-overlaps.jsx` is untested

The InDesign script was written without InDesign (2026-11-28), only checked by a JavaScript parser.
Assumptions: `Story.textFrames` returns the text frames anchored in the story, `TextFrame.parentPage` is
`null` for a frame in overset text, a changed `anchorYoffset` is reflected in `geometricBounds` right
away. Whether a larger `anchorYoffset` moves the frame down is not known (the horizontal offset behaved
unexpectedly, see above), so the script checks the movement and reverses the sign if the frame went up.
It stores the original offset of each note in the label `xidml-anchor-y0` and restores it on every run.
The object style name is written as `Margin\u00E1lie`, as the encoding in which ExtendScript reads a
file without a BOM depends on the system.

## Marginal frames in the inside margin are not verified in InDesign

`idc:marginalia side="inside"` (the page numbers of the 1687 print) anchors frames with `TopLeftAnchor`,
`RightAlign` and a positive offset: the first setting tried for the marginal notes, which put them into
the inside margin on both pages (screenshots of the user, 2026-11-28). The new frames themselves were not
seen in InDesign yet. `src/indesign/fix-marginalia-overlaps.jsx` only handles frames of the object style
`Marginálie`, so the page-number frames (`Marginálie – vnitřní okraj`) are left where they are.

## TEI names refer to `standOff` by `@key`, and names in the text have `@xml:id` too

In `src/content/tei-balbin/miscellanea-decas-ii-liber-i-00-19.full.xml` the names in the text point to the entities of
`standOff` (`person`, `personGrp`, `place`, `org`) by `@key="wikidata-Q868"` (the bare `@xml:id`), not by
`@ref="#…"`; `balbin-to-content.xsl` reads both. The names in the text carry their own `@xml:id`
(`per.div-00.p-01.01`), so `id()` could find them instead of an entity; the stylesheet uses a key limited
to `standOff`. A name may refer to an entity of another kind (an `orgName` to a `place`), so any name
child of the entity counts. Two references of the sample do not resolve (`wikidata-Q136259666`,
`wikidata-Q31175757`); their entry stays the text of the name (checked 2026-11-29).

## The TEI samples are not in the remote repository

`src/content/tei-balbin/` (the TEI samples and the entity lists) is listed in `.gitignore` (request of
the user, 2026-11-29). A fresh clone therefore lacks the default `source` of
`xproc/create-idml-document.xpl` and the input of the TEI tests in `src/tests/`
(`xidml-create-document.xml`, `xidml-idml-template.xml`, `xidml-convert-content-index-marks*.xml`):
they fail with a missing file until the samples are copied there.

## Indentation must not reach `Content`

With `indent` on, Saxon would indent before a processing instruction that starts an element, so
`<Content><?ACE 4?></Content>` (footnote number) and `<Content><?ACE 18?></Content>` (page number) would get
a newline and spaces, which InDesign reads as text. The serialization of the parts therefore sets
`suppress-indentation` to `Content` (both processors accept `QName('', 'Content')` in the map).
Whitespace between other story elements is ignored by InDesign (its own IDML export is indented), but
indented IDML was not opened in InDesign here (no InDesign on this machine).

## Text documents merge in `p:wrap-sequence`

Wrapping several text documents (e.g. parts read by `p:unarchive` as `text/plain`) in one
`p:wrap-sequence` gives one element with a single text node: adjacent text nodes merge. Wrap each document
first (`p:for-each` + `p:wrap-sequence`), as `tests/xidml-indent.xml` does. Like `p:archive-manifest`,
`p:unarchive` on the zip from `p:archive` needs `relative-to` (else `err:XC0120`).

## Schematron fires only the first matching rule of a pattern

In `schematron/xidml-input.sch` the rule for lengths (`idc:document | idc:margins | idc:marginalia |
idc:baseline-grid`) stood before the rule for `idc:marginalia` in the same pattern, so the checks of the
marginalia (paragraph style, object style, `@side`, unique ids) never ran (found 2026-11-29). Rules for
elements that another rule of the pattern matches belong in a pattern of their own (`config-values`).

## A table of contents generated in InDesign brings the page mark back

`idc:toc/idc:exclude` only affects the placeholder table of contents written by the generator. A table
of contents generated in InDesign (Layout › Table of Contents) copies the whole text of the heading
paragraph, including the page mark `‖` in the character style `Značka strany předlohy`; InDesign's TOC
styles cannot leave out text by character style. After generating it there, remove the marks from the
TOC story, e.g. by Find/Change (GREP `‖\s*` in that story only). Not tested in InDesign.

## DesignCraft does not add pages to an overflowing story

The IDML sets InDesign's smart text reflow (`idc:pagination/@smart-reflow`: add pages at the end of an
overflowing story, delete empty pages), but a PDF exported from DesignCraft (2026-11-29) cut a chapter off
where its estimated pages ended. That is why all chapters are one story by default
(`chapter-start="continue"`): only the end of the text can overflow, and `reserve` pages of the text
master take the error; spare pages left empty at the end have to be deleted by hand there. Whether
DesignCraft honours `StartParagraph="NextPage"` in threaded frames was not checked. The page estimate
treats `NextOddPage` and `NextEvenPage` like `NextPage` (a possible blank page before them is not
counted).

## DesignCraft honours a page break at the start of a story

A paragraph style with `StartParagraph="NextPage"` (or another page break) at the very start of a story
is ignored by InDesign, but DesignCraft moves the text to the next frame and leaves the first page empty
(seen 2026-11-29 with `Kapitola` at the start of each chapter section). The generator therefore writes
`StartParagraph="Anywhere"` on the first paragraph of every section story whose style breaks the page
(`idf:no-page-break`); a section starts on a new page anyway (`@start="recto"` adds a blank verso
itself).

## Updating an archive with `p:archive` reorders it in Morgana

`p:archive` can update an existing archive (port `archive`: entries named in the manifest are replaced,
the rest kept). XML Calabash 3.1.0 keeps the order of the entries, Morgana 1.9 does not: the replaced
entry came first and `mimetype` ended up in the middle (tested 2026-11-29), which breaks IDML. So
`xidml:add-nonbreaking-spaces` rebuilds the whole archive with the input's own manifest
(`p:archive-manifest`, which lists the entries in archive order with `method`, in both processors),
reduced to `name`, `href` and `method`; the entries it does not change are unarchived as
`application/octet-stream`, so they are copied byte for byte.

## No-break spaces depend on the language set in the IDML

`xidml:add-nonbreaking-spaces` changes only text whose `AppliedLanguage` is in `languages`. The generator
sets a language only on `$ID/NormalParagraphStyle` (`idc:document/@language`, default `$ID/Czech`) and
`balbin-to-content.xsl` does not carry `xml:lang` over, so in an IDML from this generator all text counts
as Czech, Latin quotations included (`a`, `o` are Latin words too). To keep Latin out, give its styles
`AppliedLanguage="$ID/Latin"` in the configuration. Not checked in InDesign: whether InDesign uses exactly
`$ID/Czech` for Czech in IDML it saves (the generator writes that value). Attributes are never changed,
so the topic names in `PageReference/@ReferencedTopic` keep their ordinary spaces and still match the
topics in `designmap.xml`.
