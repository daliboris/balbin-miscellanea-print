<!-- source-version: 2026-12-14T03:47:39 -->
# CLAUDE.md

Tento soubor poskytuje pokyny pro Claude Code (claude.ai/code) při práci s kódem v tomto repozitáři.

## Co to je

Generátor šablon Adobe InDesign (IDML) v XProc 3.0 + XSLT 3.0 pro tištěné vydání Balbínových
*Miscellaneí*. Vstupem je konfigurační XML (formát stránky, okraje, styly, vzorové strany, poznámky
pod čarou, marginálie, rejstříky) a volitelný ukázkový obsah, výstupem zazipovaný `.idml`. Druhá
pipeline vysází zdrojový dokument (TEI *Miscellaneí*) do nového IDML: XSLT ho převede do slovníku
obsahu a šablonou je konfigurace, existující `.idml`, nebo obojí. Vše je v `src/`; `src/README.md`
je uživatelská referenční příručka slovníku konfigurace a obsahu. Sourozenecké složky
(`../balbin-miscellanea-edition`, `../balbin-miscellanea-web-*`) jsou samostatné projekty.
Veřejný git repozitář `git@github.com:daliboris/balbin-miscellanea-print.git` (větev `main`). Soubory
`local.*` (a `CLAUDE.local*.md`) se ignorují: co se nesmí dostat do veřejného repozitáře (lokální
konfigurace, jejich testy, poznámky), patří do nich, ne do veřejných souborů;
`.gitattributes` drží `*.sh` s LF a `*.ps1` s CRLF.

## Spuštění

Ze složky `src/` (cesty v pipeline se vyhodnocují vůči `xproc/`):

```powershell
Morgana xproc/create-idml-template.xpl -option:output-path=../result/kniha.idml
xmlcalabash xproc/create-idml-template.xpl output-path=../result/kniha.idml
```

- Výchozí vstup je `config/edice-B5.xml`, výchozí výstup `result/sablona_edice_B5.idml` (existující
  ukázka – při zkoušení zadejte `output-path` jinam).
- Skript TEI → IDML: `src/scripts/convert-tei-to-idml.ps1` / `.sh` (stejné chování; vstup a XSLT jako poziční
  argumenty, cesty relativní k aktuálnímu adresáři, do pipeline předané jako absolutní URI souborů;
  parametry XSLT jako výrazy XPath; `-Processor`/`-P` morgana|calabash). Použití v `src/README.md`.
- TEI → IDML: `xproc/create-idml-document.xpl` (porty `source` = TEI, výchozí
  `content/tei-balbin/…08-09.xml`, a `stylesheet`, výchozí `xslt/tei/balbin-to-content.xsl`; volby
  `template` = konfigurace `.xml` nebo `.idml`, výchozí `config/balbin-B5.xml`, `idml` = šablona IDML
  doplněná ke konfiguraci, `parameters` = parametry XSLT, výchozí výstup `result/balbin-miscellanea.idml`).
  Volba typu mapa se v obou procesorech předává jako XPath:
  `"-option:parameters=?map{xs:QName('index-mark-position'):'before'}"` (Morgana),
  `"parameters=?map{…}"` (Calabash 3.1.0).
- Pevné mezery za jednopísmennými slovy (česká a, i, k, o, s, u, v, z) v existujícím IDML:
  `xproc/add-nonbreaking-spaces.xpl` (volby `input-path`, výchozí `result/balbin-miscellanea.idml`,
  `output-path`, výchozí `result/balbin-miscellanea-nbsp.idml`, `languages`, `default-language`, `letters`).
- Volby: `validate` (Schematron, výchozí `true()`), `debug-path` (uloží tam mezivýsledky
  `ict-content.xml` (jen pipeline pro TEI), `xidml-input.xml`, `xidml-package.xml`,
  `xidml-manifest.xml` – nejrychlejší způsob, jak zjistit, co XSLT vytvořila), `base-uri`, `indent`
  (odsazení XML částí IDML, výchozí `false()`; `Content` se neodsazuje nikdy, viz `docs/gotchas.md`);
  pipeline pro TEI navíc `format` (`idml` výchozí | `stories` = jen elementy `Story` textu
  v `xidml:stories`, uložené jako XML; výstupní port je pak `c:result` s URI) a
  `nonbreaking-spaces` (výchozí `false()`; tytéž pevné mezery jako `add-nonbreaking-spaces.xpl`,
  použité na `xidml:package` po `create-parts`, takže `xidml-package.xml` se ukládá bez nich; také volba
  kroků `xidml:create-template`, `xidml:create-document`, `xidml:create-stories`; přepínač skriptu
  `-NonBreakingSpaces` / `-N`).
- Obsah se bere z portu `content`, jinak z `idc:template/@content` (relativně ke konfiguraci).
- `xproc/config.xml` je konfigurace Morgany (konektory Saxon13, schxslt2 pro Schematron, `.rels`
  mapováno na XML). Předejte ji jako první argument (`-config=xproc/config.xml`), pokud globální
  konfigurace Morgany nestačí; cesty ke Schematronu v ní jsou absolutní cesty na tomto počítači.
- ZIP vytvořený krokem `p:archive` nemá base URI, takže `p:archive-manifest` nad ním potřebuje
  explicitní `relative-to` (jinak `err:XC0120`); viz `docs/gotchas.md`.

## Testy

`src/tests/*.xml` jsou ve formátu XProc test suite (`t:test`, jmenný prostor
`http://xproc.org/ns/testsuite/3.0`): vložená `t:pipeline`, `expected="pass|fail"` (+ `code`)
a volitelně `t:schematron` ověřovaný na výsledku pipeline. Spouštěč v repozitáři není; ručně se test
spustí tak, že obsah `t:pipeline` zkopírujete do samostatného `.xpl` vedle testu (aby se `../xproc/…`
a `../config/…` správně vyhodnotily) a spustíte ho Morganou/Calabashem. Morgana vyhodnocuje
`p:import` vůči umístění souboru a `xml:base` nebere v úvahu, takže kopie musí skutečně ležet
v `src/tests/` (potom ji smažte); Calabash `xml:base` respektuje. Testy TEI
(`xidml-create-document.xml`, `xidml-idml-template.xml`) ověřují počty vázané na ukázkové TEI
(104 poznámek pod čarou, 83 ukotvených rámečků na okraji = 66 marginálií + 17 čísel stran tisku z roku
1687, 636 rejstříkových značek). Ukázkové TEI (testovací data) jsou v `src/content/tei-balbin/`,
kterou `.gitignore` drží mimo vzdálený repozitář: čerstvý klon je nemá, takže výchozí vstup
`create-idml-document.xpl` a testy TEI v něm selžou.

## Architektura

Kroky pipeline (`xproc/idml-library.xpl`, jmenný prostor `xidml` = `https://www.daliboris.cz/ns/xproc/idml`),
zřetězené krokem `xidml:create-template`:

0. (pipeline pro TEI) `xidml:convert-content` — zdroj + XSLT → `ict:content` (jinak chyba
   `xidml:not-content`); `xidml:create-document` = `convert-content` + `create-template`;
   `xidml:create-stories` = `convert-content` + `prepare-input` + `create-parts`, pak elementy `Story`
   oddílů s textem (`uStSec<n>` oddílů bez `@generate`) a marginálií (`uStMarg<n>`) zabalené
   do `xidml:stories`.
1. `xidml:prepare-input` — zabalí `idc:template` + `ict:content` (+ `xidml:idml`, šablonu IDML načtenou
   krokem `xidml:read-idml` z portu `idml` nebo z `idc:template/@idml`) do `xidml:input` a validuje ho
   pomocí `schematron/xidml-input.sch` (křížové odkazy: prefixy vzorových stran, názvy stylů,
   identifikátory rejstříků, délky; se šablonou IDML platí i její styly a prefixy vzorových stran).
   Na uzel se ve vzoru uplatní jen první vyhovující pravidlo: pravidla pro prvky, na které už míří jiné
   pravidlo vzoru, patří do vzoru `config-values` (délky, odkazy na barvy).
2. `xidml:create-parts` — jediná XSLT (`xslt/idml-parts.xsl`) převede `xidml:input` na
   `xidml:package` s prvky `xidml:part name="<cesta v ZIPu>" content-type="…"`. Celé IDML se tu
   sestaví v paměti.
3. `xidml:package-parts` — `xslt/idml-manifest.xsl` vytvoří manifest `c:archive` (`mimetype` první
   a nekomprimovaný – IDML to vyžaduje); každá část se rozbalí, dostane fiktivní base URI pod
   `parts-base-uri` odpovídající `href` v manifestu a `p:archive` je zazipuje.
4. (volitelný, samostatný) `xidml:add-nonbreaking-spaces` — ZIP IDML → ZIP IDML: `xslt/idml-nonbreaking-spaces.xsl`
   vloží U+00A0 za jednopísmenná slova v `Content` souborů `Stories/*.xml`, jejichž jazyk (`AppliedLanguage`
   úseků, pak jejich stylů přes `BasedOn`) je v `languages`; slova pozná i přes hranice prvků (jeden
   `xsl:iterate` na příběh/poznámku/buňku, nese poslední dva znaky). Archiv se sestaví znovu s manifestem
   vstupu, ostatní položky se kopírují binárně (`p:archive` aktualizující archiv přes port `archive`
   v Morganě přehází pořadí položek; viz `docs/gotchas.md`).

XSLT (`idml-parts.xsl` vkládá `xslt/modules/*.xsl`; všechny sdílejí jeho globální proměnné):

- `idml-parts.xsl` obsahuje globální proměnné, na které spoléhají všechny moduly: `$config`,
  `$content`, `$idml` (části šablony, nebo prázdné) s `$idml-prefs`, `$idml-designmap`, `$style-defs`,
  geometrii stránky v bodech (`$PW`, `$PH`, okraje, sazební obrazec `$TW`/`$TH`, souřadnice dvojstrany
  vertikálně centrované pomocí `$HY`; se šablonou z jejích předvoleb), `$master-spreads` (prvky
  `MasterSpread` ze šablony, nebo vytvořené z `idc:master`), `$layer-id` a `$pages` – plochý seznam
  `<page n side section k master blank/>` vypočtený z `ict:section/@pages` (nebo `idf:estimate-pages`
  podle `idc:pagination`) a `@start="recto"` (vkládá prázdné sudé strany). Dvojstrany jsou skupiny
  `$pages` podle `idf:spread-no`. Oddíl s textem se odhaduje po úsecích stran (`idf:page-groups`,
  uložené v `$page-groups`): nový úsek začíná každým odstavcem, jehož styl začíná novou stranu
  (`idf:starts-page`), každý se zaokrouhlí nahoru; `idf:page-offset` dává zástupnému obsahu a rejstříku
  stranu uzlu v rámci jeho oddílu.
- Dva režimy balíčku (`xidml:config-parts` / `xidml:template-parts`): bez šablony se vše vytváří; se
  šablonou se její části kopírují kromě dvojstran dokumentu a příběhů mimo vzorové dvojstrany
  a `designmap.xml`, `Styles.xml` (styly konfigurace, které chybějí, se připojí) a `Preferences.xml`
  se upraví identickými transformacemi (režimy `xidml:template-*`).
- Odkazy na styly jdou přes `idf:style-ref(kind, name)` (hledání v šabloně podle Self, Name, názvu ve
  skupině; jinak `kind/name`) – nikdy nesestavujte `ParagraphStyle/…` ručně.
- `idml-functions.xsl` (`idf:` = `https://www.daliboris.cz/ns/xslt/idml/functions`): převod jednotek
  (`idf:pt`, `idf:value`), deterministické identifikátory IDML a názvy souborů částí, geometrie rámečků.
- `idml-resources.xsl`: Styles, Graphic, Fonts, Preferences, Tags, BackingStory, container.xml.
  Atributy stylů v konfiguraci začínající velkým písmenem se kopírují do IDML beze změny (délky
  převedené na body); malými písmeny (`name`, `based-on`, `next`, `leading`, `font`, `shortcut`) se
  zpracovávají zvlášť.
- `idml-stories.xsl`: `$stories` – jeden zřetězený příběh na `ict:section` a zvláštní příběhy pro
  každou `ict:marg` (ukotvené rámečky); řádkový obsah (`ict:fn`, `ict:idx`, `ict:c`, zkratky…)
  v režimu `xidml:inline`.
- `idml-spreads.xsl`: vzorové dvojstrany (režim konfigurace) a dvojstrany dokumentu. Stránky dokumentu
  přebírají okraje stránky vzorové dvojstrany; jejich textové rámečky jsou kopií primárního textového
  rámečku vzorové strany (`idf:master-frame`: rámečky příběhu z `@PrimaryTextFrame`, levý/pravý podle
  `idf:center-x`) jako obyčejné objekty stránky, bez `OverriddenMasterPageItem` (`idf:master-frame-copy`);
  bez primárního rámečku vyplní okraje (`idf:text-frame`).
  Vzorová strana může mít vlastní `idc:margins` (`idf:margins` doplní chybějící z okrajů dokumentu);
  řídí se jimi její okraje stránky, primární rámeček, záhlaví a folio.
- Konfigurace: `config/edice-B5.xml` (obecná ukázka), `config/balbin-B5.xml` (sdílí názvy stylů
  `balbin-to-content.xsl`). Volitelné prvky konfigurace:
  `idc:colors/idc:color` (vzorník CMYK, `FillColor="Color/<název>"`), `idc:folio/@before`/`@after`,
  `idc:toc/@separator`, `idc:toc/idc:exclude/@character-style` (text vynechaný ze zástupného obsahu,
  např. značka strany `‖`, která musí zůstat v samotném nadpisu; `idf:toc-text`).
- `idml-designmap.xsl`: `designmap.xml` propojující všechny části a témata rejstříku (každý
  `idc:index` je téma 1. úrovně jediného rejstříku InDesignu).
- `xslt/tei/balbin-to-content.xsl` (prefix `b2c:`): TEI → `ict:content` s názvy stylů
  z `config/balbin-B5.xml`; ve výchozím stavu jsou všechny kapitoly jedním oddílem a příběhem
  (`chapter-start="continue"`: podhodnocená kapitola posune text dál, místo aby se ořízla tam, kde
  sázecí program stránky nepřidá, např. DesignCraft), `body/div/head` → `Kapitola` (nová strana),
  `div/div/head` → `Podkapitola` (plyne v textu); vynechává text jen z bílých znaků mimo `xml:space="preserve"` (odsazení); rejstříková hesla jsou jména s `@type='header'` entit ze `standOff`, na které jména odkazují přes `@ref`/`@key`, řazená podle jejich jmen s `@type='sort'` (`@sort-as`); chybí-li, použije se jméno s `@type='main'`, jinak text jména (`b2c:standoff-name`).
- `indesign/fix-marginalia-overlaps.jsx`: ExtendScript spouštěný v InDesignu po sazbě; posune
  překrývající se ukotvené marginálie dolů (generátor zalomení řádků znát nemůže). Udržujte ho v ASCII
  (ostatní znaky jako `\uXXXX`).

Jmenné prostory: `idc` = konfigurace (`https://www.daliboris.cz/ns/idml/config`), `ict` = obsah
(`https://www.daliboris.cz/ns/idml/content`). Při přidávání funkce konfigurace/obsahu upravte
společně pravidla Schematronu, příslušný modul a oddíly slovníku v `src/README.md`.

## Konvence

- Stávající komentáře v kódu a `p:documentation` jsou česky; pro nový kód platí globální pravidla
  uživatele (anglické komentáře, `xd:doc` pro každý jazyk v XSLT).
- `DocumentPreference/@PagesPerDocument` je vždy `1`: InDesign vytvoří tolik prázdných stran před
  dvojstranami IDML (viz `docs/gotchas.md`).
- Verze DOM IDML je ve výchozím stavu `8.0` (`idc:document/@dom-version`, jinak ze šablony).
- Volitelné volby `xs:anyURI?` jako `debug-path` předávejte krokům přes `p:with-option select`, nikdy
  jako `debug-path="{$debug-path}"` (Calabash z prázdné hodnoty udělá adresář pipeline).
- Na tomto počítači není InDesign: výstup IDML se kontroluje jen strukturálně (křížové odkazy mezi
  designmap, částmi, příběhy, rámečky a styly); co není ověřeno, viz `docs/gotchas.md`.
