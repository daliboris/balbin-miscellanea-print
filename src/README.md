# IDML z XProc 3.x

Generuje šablony Adobe InDesign (IDML) z konfiguračního XML: rozměry, okraje, styly, vzorové strany,
poznámky pod čarou, ukotvené marginálie, několik tematických rejstříků, zástupný obsah.
Umí také vysázet text zdrojového dokumentu (např. TEI) do nového IDML: zdrojový dokument se převede
vlastní XSLT do obsahu `ict:content` a ten se vysází podle šablony, kterou je konfigurace,
soubor IDML, nebo obojí.

## Struktura

```
config/edice-B5.xml             konfigurace šablony (idc:template)
config/balbin-B5.xml            konfigurace pro Balbínova Miscellanea (styly pro balbin-to-content.xsl)
content/ukazka-edice.xml        ukázkový obsah (ict:content)
xproc/create-idml-template.xpl  pipeline: konfigurace (+ obsah) → šablona IDML
xproc/create-idml-document.xpl  pipeline: TEI + XSLT + šablona → IDML se sazbou
xproc/add-nonbreaking-spaces.xpl pipeline: IDML → IDML s pevnými mezerami za jednopísmennými slovy
xproc/idml-library.xpl          knihovna kroků xidml:*
scripts/convert-tei-to-idml.*   skript: spuštění create-idml-document.xpl (vstup, XSLT, šablona, …)
xslt/idml-parts.xsl             konfigurace + obsah (+ šablona IDML) → části IDML (xidml:package)
xslt/modules/*.xsl              funkce, zdroje, příběhy, dvojstrany, designmap
xslt/idml-manifest.xsl          manifest pro p:archive
xslt/idml-nonbreaking-spaces.xsl pevné mezery za jednopísmennými slovy v příbězích IDML
xslt/tei/balbin-to-content.xsl  TEI Balbínových Miscellaneí → ict:content
schematron/xidml-input.sch      kontrola konzistence konfigurace, šablony IDML a obsahu
indesign/*.jsx                  skripty pro InDesign (úpravy po sazbě)
tests/*.xml                     testy ve formátu XProc test suite
content/tei-balbin/             ukázkové TEI (testovací data; mimo vzdálený repozitář, viz .gitignore)
result/                         výstup
```

## Kroky (`xmlns:xidml="https://www.daliboris.cz/ns/xproc/idml"`)

| krok | vstup → výstup |
|---|---|
| `xidml:prepare-input` | `idc:template` (+ `ict:content`, + šablona IDML) → `xidml:input`, validace Schematronem |
| `xidml:create-parts` | `xidml:input` → `xidml:package` (části IDML) |
| `xidml:package-parts` | `xidml:package` → ZIP (`mimetype` první, nekomprimovaný) |
| `xidml:create-template` | celý řetězec |
| `xidml:read-idml` | soubor IDML (ZIP) → `xidml:idml` (XML části, `xidml:part/@name` = cesta v archivu) |
| `xidml:convert-content` | zdrojový dokument + XSLT (port `stylesheet`) → `ict:content`; jiný výsledek = chyba `xidml:not-content` |
| `xidml:create-document` | zdrojový dokument + XSLT + šablona (port `template`, volitelně `idml`) → IDML |
| `xidml:create-stories` | zdrojový dokument + XSLT + šablona → `xidml:stories` s elementy `Story` textu: příběhy oddílů s textem (ne generovaného obsahu a rejstříků ani vzorových stran) a pak příběhy marginálií |
| `xidml:add-nonbreaking-spaces` | soubor IDML (ZIP) → IDML (ZIP), v němž je v českém textu za jednopísmennými předložkami a spojkami pevná mezera (viz níže) |

### Pevné mezery za jednopísmennými slovy

`xidml:add-nonbreaking-spaces` (pipeline `xproc/add-nonbreaking-spaces.xpl`, XSLT
`xslt/idml-nonbreaking-spaces.xsl`) nahradí v příbězích (`Stories/*.xml`) libovolného souboru IDML obyčejnou
mezeru (U+0020) za jednopísmenným slovem pevnou mezerou (U+00A0), aby slovo nezůstalo na konci řádku.
Jednopísmenné slovo je jedno z písmen `letters` (výchozí `aikosuvzAIKOSUVZ`) na začátku odstavce nebo za
znakem, který není písmeno ani číslice (mezera, závorka, uvozovka…); řetězy (`a v Praze`) se nahradí celé.

- Mění se jen text v jazycích `languages` (výchozí `$ID/Czech`). Jazyk určuje `AppliedLanguage` úseku
  znakového stylu, pak jeho znakového stylu, pak úseku odstavcového stylu, pak odstavcového stylu (styly ho
  dědí přes `BasedOn`, čtou se z `Resources/Styles.xml`); neurčí-li ho nic, platí `default-language`
  (výchozí `$ID/Czech`). Generátor nastavuje jazyk jen u `$ID/NormalParagraphStyle`
  (`idc:document/@language`), takže latinský text se vynechá jen tehdy, má-li latinu jeho styl
  (`AppliedLanguage="$ID/Latin"` v konfiguraci) nebo úsek.
- Slova se poznají i přes hranice prvků (úseky stylů, `Content`, rejstříkové značky `PageReference`): `v`
  na konci jednoho úseku a mezera na začátku dalšího se nahradí. Konec odstavce (`Br`), zvláštní znaky
  (`<?ACE …?>`), poznámka pod čarou, ukotvený rámeček a tabulka slovo oddělují; text poznámek a buněk
  tabulek se zpracuje samostatně.
- Atributy (např. názvy rejstříkových hesel v `ReferencedTopic`) se nemění. Ostatní položky archivu se
  zkopírují beze změny, pořadí a komprese zůstanou (`mimetype` první, nekomprimovaný).
- Rovnou při sazbě: volba `nonbreaking-spaces` (výchozí `false()`) kroků `xidml:create-template`,
  `xidml:create-document`, `xidml:create-stories` a pipeline `create-idml-document.xpl` (ve skriptu
  `-NonBreakingSpaces` / `-N`) použije tutéž XSLT na balíček částí před zabalením; výsledek je stejný jako
  po samostatném kroku, s výchozími `languages`, `default-language` a `letters`. Mezivýsledek
  `xidml-package.xml` (`debug-path`) se ukládá ještě před touto úpravou.

Volby: `validate` (výchozí `true()`), `debug-path` (ukládá mezivýsledky `ict-content.xml`,
`xidml-input.xml`, `xidml-package.xml`, `xidml-manifest.xml`), `base-uri`; u `xidml:convert-content`
a `xidml:create-document` navíc `parameters` (mapa parametrů XSLT); u `xidml:package-parts`,
`xidml:create-template` a `xidml:create-document` navíc `indent` (odsazení částí IDML, výchozí
`false()`; obsah elementů `Content` se neodsazuje nikdy, mezera by se stala textem); u
`xidml:create-template`, `xidml:create-document` a `xidml:create-stories` navíc `nonbreaking-spaces`
(pevné mezery za jednopísmennými slovy, výchozí `false()`); v pipeline navíc `output-path`.

## Spuštění

V oXygenu scénářem frameworku nad pipeline, nebo z adresáře `src/`, např.

```powershell
# šablona z konfigurace
Morgana xproc/create-idml-template.xpl -option:output-path=../result/kniha.idml
xmlcalabash xproc/create-idml-template.xpl output-path=../result/kniha.idml

# sazba TEI (výchozí: ukázkové TEI, xslt/tei/balbin-to-content.xsl, config/balbin-B5.xml,
# výstup result/balbin-miscellanea.idml)
Morgana xproc/create-idml-document.xpl -option:output-path=../result/balbin.idml
xmlcalabash xproc/create-idml-document.xpl output-path=../result/balbin.idml

# jiné TEI a jiné XSLT
Morgana xproc/create-idml-document.xpl -input:source=../data/kniha.xml -input:stylesheet=../xslt/tei/moje.xsl
xmlcalabash xproc/create-idml-document.xpl --input:source=../data/kniha.xml --input:stylesheet=../xslt/tei/moje.xsl

# parametry XSLT (hodnota začínající ? je výraz XPath; klíče mapy jsou xs:QName)
Morgana xproc/create-idml-document.xpl "-option:parameters=?map{xs:QName('index-mark-position'):'before'}"
xmlcalabash xproc/create-idml-document.xpl "parameters=?map{xs:QName('index-mark-position'):'before'}"

# odsazené části IDML (výchozí bez odsazení); jen příběhy textu jako XML
Morgana xproc/create-idml-document.xpl -option:indent=?true()
Morgana xproc/create-idml-document.xpl -option:format=stories -option:output-path=../result/pribehy.xml

# šablona IDML doplňující konfiguraci, nebo samotný soubor IDML
Morgana xproc/create-idml-document.xpl -option:idml=../sablony/balbin.idml
Morgana xproc/create-idml-document.xpl -option:template=../sablony/balbin.idml

# sazba s pevnými mezerami za jednopísmennými slovy
Morgana xproc/create-idml-document.xpl -option:nonbreaking-spaces=?true()
xmlcalabash xproc/create-idml-document.xpl "nonbreaking-spaces=?true()"

# pevné mezery v hotovém IDML (výchozí vstup result/balbin-miscellanea.idml,
# výstup result/balbin-miscellanea-nbsp.idml); jiné jazyky a písmena
Morgana xproc/add-nonbreaking-spaces.xpl -option:input-path=../result/balbin.idml -option:output-path=../result/balbin-nbsp.idml
xmlcalabash xproc/add-nonbreaking-spaces.xpl input-path=../result/balbin.idml output-path=../result/balbin-nbsp.idml
Morgana xproc/add-nonbreaking-spaces.xpl "-option:languages=?('`$ID/Czech','`$ID/Slovak')" -option:letters=aikosuvzAIKOSUVZ
```

Volby `add-nonbreaking-spaces.xpl`: `input-path`, `output-path`, `languages`, `default-language`, `letters`,
`base-uri`.

Volby `create-idml-document.xpl`: `template` (konfigurace `.xml`, nebo soubor `.idml`), `idml`
(šablona IDML ke konfiguraci; přepíše `idc:template/@idml`), `parameters`, `output-path`, `validate`,
`indent` (odsazení ukládaného XML, výchozí `false()`), `format` (`idml` = celé IDML, výchozí;
`stories` = jen elementy `Story` textu v `xidml:stories`, uložené jako XML; výsledkem pipeline je pak
`c:result` s URI souboru), `nonbreaking-spaces` (pevné mezery za jednopísmennými slovy, výchozí
`false()`), `debug-path`, `base-uri`; porty `source` (zdrojový dokument) a `stylesheet`.

U `create-idml-template.xpl` lze obsah předat i na port `content` (volba `indent` jako výše); jinak se načte z `idc:template/@content`.

### Skript pro sazbu TEI

`scripts/convert-tei-to-idml.ps1` (PowerShell 7) a `scripts/convert-tei-to-idml.sh` (Git Bash, Linux) spustí
`create-idml-document.xpl` v Morganě nebo Calabashi. Relativní cesty se berou od aktuálního adresáře,
takže skript lze spustit odkudkoli. Výchozí XSLT je `xslt/tei/balbin-to-content.xsl`, výchozí šablona
`config/balbin-B5.xml`, výchozí výstup `result/<název vstupu>.idml` (s `-Format stories` / `-f stories`
`.xml`: jen příběhy textu). `-Indent` / `-I` odsadí ukládané XML, `-NonBreakingSpaces` / `-N`
vloží pevné mezery za jednopísmenná slova. Výpis výsledku pipeline (manifest
archivu) se potlačí (zobrazí ho `-ShowManifest` / `-m`).

```powershell
# vstupní dokument a XSLT (poziční parametry)
./scripts/convert-tei-to-idml.ps1 content/tei-balbin/miscellanea-decas-ii-liber-i-00-19.full.xml xslt/tei/balbin-to-content.xsl

# další volby; hodnoty parametrů XSLT jsou výrazy XPath (řetězce v apostrofech)
./scripts/convert-tei-to-idml.ps1 -Source ../data/kniha.xml -Stylesheet ../xslt/moje.xsl -Output result/kniha.idml `
  -Template config/balbin-B5.xml -Idml ../sablony/balbin.idml -Processor calabash -DebugPath ../debug `
  -NoValidate -Parameters @{ 'index-marks' = 'true()'; 'index-mark-position' = "'before'" }

# jen příběhy textu (xidml:stories), odsazené
./scripts/convert-tei-to-idml.ps1 content/tei-balbin/miscellanea-decas-ii-liber-i-00-19.full.xml -Format stories -Indent
```

```bash
./scripts/convert-tei-to-idml.sh -o result/kniha.idml -p "index-marks=true()" -p "index-mark-position='before'" \
  -P calabash -d ../debug -n content/tei-balbin/miscellanea-decas-ii-liber-i-00-19.full.xml xslt/tei/balbin-to-content.xsl
./scripts/convert-tei-to-idml.sh --help
```

## Konfigurace

- Délky s jednotkou `mm`, `cm`, `pt`, `in` (bez jednotky = body).
- `idc:document/@font` – základní písmo; výchozí je `Libertinus Serif` (SIL Open Font License,
  https://github.com/alerque/libertinus), které musí být nainstalované tam, kde se IDML otevírá.
- U `idc:paragraph` / `idc:character` se atributy s velkým počátečním písmenem
  (`PointSize`, `Justification`, `SpaceBefore` …) kopírují do IDML; speciální jsou
  `name`, `based-on`, `next`, `leading`, `font`, `shortcut`, `idc:tab`.
- `idc:master` – vzorová strana (`prefix`, `name`, `columns`, `idc:header` | `idc:folio`); volitelně
  vlastní `idc:margins` (kterýkoli z atributů `top`, `bottom`, `inside`, `outside`, `gutter`; chybějící se
  vezmou z okrajů dokumentu), např. širší sazba rejstříků bez marginálií. Primární textový rámeček,
  záhlaví a folio vzorové strany se řídí jejími okraji.
- `idc:folio` – číslo strany (`bottom`, `height`, `style`); `before`, `after` = text před číslem a za
  ním, např. `before=") " after=" ("` → „) 70 (“.
- `idc:toc` – obsah (`title`, `title-style`, `idc:entry source format`); `separator` = text mezi
  položkou zástupného obsahu a číslem strany (výchozí tabulátor k pravé zarážce), např. `"&#x2002;("`
  (půlčtverčíková mezera a závorka) → „O Šumavě (47“; `idc:exclude character-style="…"` (může jich být
  víc) = text v tomto znakovém stylu se do zástupného obsahu nepřevezme, v nadpisu zůstane (např. značka
  strany předlohy `‖`). Obsah vygenerovaný v InDesignu (Rozvržení › Obsah) přebírá celý text nadpisu,
  takže tam se značka objeví znovu (viz `docs/gotchas.md`).
- `idc:colors/idc:color` – vzorník procesních barev: `name`, `cmyk` (čtyři čísla 0–100); styly na ně
  odkazují `FillColor="Color/<name>"`. Schematron kontroluje, že každá barva stylu (`FillColor`,
  `StrokeColor`) existuje (Black, Paper, Registration, barvy konfigurace, barvy šablony IDML). Se šablonou
  IDML se `Graphic.xml` kopíruje ze šablony beze změny: barvy konfigurace se do něj nepřidají.
- `idc:marginalia` – ukotvené rámečky marginálií (`width`, `gap`, `first-baseline`, `object-style`,
  `paragraph-style`); může jich být víc: jedny bez `id` (výchozí) a další s `id`, na které odkazuje
  `ict:marg/@marginalia`. `side="outside"` (výchozí) = vnější okraj, `side="inside"` = vnitřní okraj
  (u hřbetu). Každé marginálie mají vlastní styl objektu.
- `idc:footnotes` – poznámky pod čarou: `marker-style` (znakový styl odkazu v textu; aby byl odkaz
  v InDesignu v horním indexu, musí ho mít sám styl, `Position="Superscript"`), `text-style`
  (odstavcový styl poznámky), `number-style` (volitelný znakový styl čísla na začátku textu poznámky,
  např. horní index jako odkaz v textu; bez něj číslo nemá znakový styl), linka a mezery.
- `idc:indexes` – každý `idc:index` je téma 1. úrovně (kategorie) jediného rejstříku InDesignu.
  Odstavcové styly `heading-style` (nadpis rejstříku), `level1-style` (heslo), `level2-style` (podheslo),
  volitelný znakový styl čísel stran `page-number-style`, `collation` pro řazení zástupné sazby. Styly
  použije zástupná sazba a předvyplní je dialog Generovat rejstřík v InDesignu.
- `idc:pagination` – odhad počtu stran oddílů bez `@pages`:
  - `chars-per-page` (výchozí 2800; `balbin-B5.xml` 3150) – znaků hlavního textu na stranu,
  - `footnote-weight` (0.6) – váha znaků poznámek pod čarou (menší písmo),
  - `paragraph-chars` (40) – přirážka za odstavec (nedopsaný poslední řádek, mezery; zhruba půl řádku),
  - `reserve` (0) – stran navíc k odhadu každého oddílu (v `balbin-B5.xml`
    `idc:override master="T" reserve="5"`: rezerva na konci textu, který je jedním příběhem,
    a `idc:override master="O" reserve="1"`: jedna strana navíc pro obsah),
  - `index-reference-chars` (5) – znaků za každou rejstříkovou značku (číslo strany v hesle),
  - `index-extra-pages` (1) – stran navíc za každý rejstřík (každý začíná na začátku sloupce),
  - `smart-reflow="true"` – zapne v InDesignu inteligentní přeformátování textu: přetékající příběh
    si přidá stránky na konec, prázdné stránky se odstraní,
  - `idc:override master="R" chars-per-page="4500" paragraph-chars="20"` – jiné hodnoty pro oddíly
    s danou vzorovou stranou (v `balbin-B5.xml` rejstříky: sloupec má asi 42 znaků na řádek).

  Odhad: (znaky textu + `paragraph-chars` × odstavce + `footnote-weight` × znaky poznámek) ÷
  `chars-per-page`, zaokrouhleno nahoru, + `reserve`. Text oddílu se počítá po úsecích: před každým
  odstavcem, jehož styl začíná novou stranu (`StartParagraph` `NextPage`, `NextOddPage`, `NextEvenPage`,
  i přes `based-on`), začíná nový úsek, každý se zaokrouhlí nahoru zvlášť (zbytek strany před zalomením se
  ztratí). Podle úseků se počítají i čísla stran v zástupném obsahu a rejstříku. Generovaný obsah: jeho nadpis a za každý nadpis
  ve stylu z `idc:toc/idc:entry/@source` a za každý rejstřík text + `paragraph-chars` +
  `index-reference-chars` (číslo strany). Rejstříky: za každé heslo a podheslo jeho délka + `paragraph-chars` + `index-reference-chars` × počet značek, výsledný
  počet stran + `index-extra-pages` × počet rejstříků. Marginálie se nepočítají.
- `idc:template/@idml` – šablona IDML (cesta relativní ke konfiguraci), viz dále.

### Šablona pro Balbína

- `config/balbin-B5.xml` – B5 (176 × 250 mm), široký vnější okraj pro marginálie, živá záhlaví.

### Šablona IDML

Je-li zadán soubor IDML (`idc:template/@idml`, volba `idml` nebo `template=….idml`, port `idml`):

- **ze šablony IDML** se berou styly (`Resources/Styles.xml`), vzorové dvojstrany a jejich příběhy
  (živá záhlaví, folia), rozměr stránky a okraje (`Resources/Preferences.xml`), grafika, písma, vrstvy,
  nastavení poznámek pod čarou a ostatní části beze změny;
- **z konfigurace** se berou rejstříky (`idc:indexes`), obsah (`idc:toc`), marginálie
  (`idc:marginalia`), odhad stran (`idc:pagination`), zkratky znakových stylů (`shortcut`)
  a styly, které šablona nemá (připojí se k jejím stylům); `idc:document`, `idc:margins`
  a `idc:masters` se nepoužijí;
- dvojstrany dokumentu a jejich příběhy ze šablony se **zahodí** (stejně jako hypertextové odkazy,
  záložky, oddíly a rejstřík v `designmap.xml`) a nahradí je vytvořené;
- `ict:section/@master` odkazuje na prefix vzorové strany šablony (`NamePrefix`, např. `A`);
- stránky dokumentu přebírají okraje a sloupce ze stránky vzorové dvojstrany a textový rámeček je
  kopií jejího **primárního textového rámečku** (geometrie, styl objektu, nastavení rámečku);
  vzorová dvojstrana bez primárního textového rámečku dostane rámeček podle okrajů stránky.
  Vzorové dvojstrany mají mít dvě strany (levou a pravou);
- styl z obsahu se v šabloně hledá podle názvu; styl ve skupině lze zapsat jako `Skupina:Styl`,
  nebo jen názvem, je-li jednoznačný.

Samotný soubor IDML bez konfigurace stačí jen pro obsah bez rejstříků, obsahu, marginálií a zkratek
`ict:i`/`ict:b`/`ict:sc` (Schematron ohlásí, co chybí).

## Obsah

`ict:section` (`master`, `pages`, `start="recto|any"`, `generate="toc|index"`),
`ict:p`, `ict:c`, `ict:i`/`ict:b`/`ict:sc`, `ict:fn`, `ict:marg`,
`ict:idx` (`index`, `entry`, `sub`, `sort-as`), `ict:tab`, `ict:right-tab`, `ict:br`, `ict:page-number`.

- Oddíl bez `@pages` dostane odhadnutý počet stran (`idc:pagination`).
- `ict:fn` obsahuje buď řádkové prvky (jeden odstavec), nebo jen odstavce `ict:p` (víceodstavcová
  poznámka; `ict:p/@style` nahradí styl poznámky).
- `ict:marg/@style` nahradí odstavcový styl marginálie (`idc:marginalia/@paragraph-style`),
  `ict:marg/@marginalia` vybere marginálie podle `idc:marginalia/@id` (jinak výchozí).

## TEI → obsah (`xslt/tei/balbin-to-content.xsl`)

| TEI | obsah |
|---|---|
| `text/body/div` | všechny kapitoly v jednom `ict:section master="T"` (výchozí `chapter-start="continue"`), nebo jeden oddíl na kapitolu (`any`, `recto`) |
| `body/div/head` | `ict:p style="Kapitola"` (začíná novou stranu) |
| `div/div/head` (vnořené oddíly) | `ict:p style="Podkapitola"` (plyne v textu) |
| `p[@rendition]` | `Text`, po nadpisu `Text – první odstavec` |
| `p` bez `@rendition` (citáty, verše) | `Text – citát` |
| `note[@place='margin']` | `ict:marg` |
| `note` | `ict:fn`; více `p` → více odstavců (`Poznámka – další odstavec`) |
| `app/note` (komentáře překladu) | vynechá se (parametr `comments`) |
| `persName[@type='person']`, `persName[@type='noble']`, `placeName`, `orgName` | `ict:idx` v rejstříku `osoby`, `rody`, `mista`, `instituce` + text; heslem je jméno s `@type='header'` entity ze `standOff`, na kterou jméno odkazuje přes `@ref` (`#id`) nebo `@key` (`id`), řazené podle jejího jména s `@type='sort'` (`ict:idx/@sort-as`); chybí-li některé z nich, použije se jméno s `@type='main'`, jinak text jména |
| `hi[@rendition]` `italic`/`bold`/`smallcaps` | `ict:i`/`ict:b`/`ict:sc`; barvy jen s parametrem `highlights` (`Ke kontrole`) |
| (za jménem v rejstříku, nebo před ním) | symbol rejstříku ve stylu `Rejstříková značka`: osoby ○, rody □, místa △, instituce ◇ (parametry `index-marks`, `index-mark-position`) |
| `pb/@n` | `[n]` v rámečku na vnitřním okraji (`ict:marg marginalia="strany"`, styl `Marginálie – strana předlohy`), ukotveném v místě konce strany, a v textu značka `‖` s mezerou z obou stran (styl `Značka strany předlohy`; i v nadpisu, do obsahu se nepřevezme díky `idc:toc/idc:exclude`); uvnitř poznámky `[n]` v textu ve stylu `Strana předlohy` (parametry `page-breaks`, `page-break-marginalia`, `line-break-mark`) |
| `lb` | `ict:br` (na začátku odstavce se vynechá) |

Parametry: `chapter-start` (`continue` = všechny kapitoly v jednom oddílu a příběhu, novou stranu začíná
styl `Kapitola`, výchozí | `any` | `recto` = oddíl a příběh pro každou kapitolu; kapitola, která se do
odhadnutých stran nevejde, se pak ořízne, pokud sázecí program sám nepřidá stránky),
`toc`, `indexes`, `page-breaks` (výchozí `true()`), `highlights`, `comments`, `index-marks` (výchozí `false()`),
`index-mark-position` (`after` = za jménem, výchozí, | `before` = před jménem),
`index-mark-symbols` (mapa identifikátor rejstříku → symbol),
`page-break-marginalia` (marginálie pro čísla stran, výchozí `strany`),
`line-break-mark` (značka konce strany v textu, výchozí `‖`; prázdný řetězec = bez značky),
`text-master`, `toc-master`, `index-master` (`T`, `O`, `R`).

Symboly rejstříků (`index-marks=true()`) stojí těsně za posledním slovem jména, před interpunkcí,
nebo s `index-mark-position='before'` těsně před jeho prvním slovem; mezera na konci (na začátku) jména
v TEI se přesune vně symbolu. Jiná hodnota `index-mark-position` je chyba `b2c:index-mark-position`. Styl `Rejstříková značka` je horní index v 50% šedé;
vzhled se mění v InDesignu, symboly parametrem `index-mark-symbols`, např.
`"-option:parameters=?map{xs:QName('index-marks'):true()}"`.

Heslem rejstříku je text jména, jak je v TEI: skloňované tvary („Čechy“, „Čech“, „Čechám“) tvoří
samostatná hesla, dokud TEI nemá klíče do rejstříku (`@key`, `@ref`).

Pro jiné TEI stačí napsat vlastní XSLT, které vytvoří `ict:content` se styly z použité konfigurace.

## V InDesignu

- **Počet stran:** odhad je přibližný; s `smart-reflow="true"` InDesign po úpravě textu přidá
  či odebere stránky na konci oddílu (Předvolby › Text › Inteligentní přeformátování textu).
- **Obsah:** založit styl obsahu (Rozvržení › Styly obsahu) podle `idc:toc` a vygenerovat; zástupná sazba se nahradí.
- **Marginálie:** ukotvené rámečky se navzájem nevyhýbají, takže dlouhé marginálie u blízkých řádků
  se překrývají. Skript `indesign/fix-marginalia-overlaps.jsx` (panel Skripty; soubor zkopírovat do
  složky Uživatel) posune na každé stránce překrývající se marginálie dolů, aby mezi nimi zbyly 4 b;
  spouští se, až je text hotový, a znovu po každé změně, která text posune (vrátí nejdřív původní
  polohy). Ohlásí stránky, kde marginálii zastavil spodní okraj sloupce. Styl objektu marginálií
  a mezera jsou na začátku skriptu.
- **Rejstříky:** Okno › Text a tabulky › Rejstřík, v nabídce panelu Generovat rejstřík… (Nahradit
  existující rejstřík), bez nadpisů oddílů rejstříku; úroveň 1 = `Rejstřík – nadpis`, úroveň 2 =
  `Rejstřík 1`, úroveň 3 = `Rejstřík 2`. Tyto volby (styly z `idc:indexes`, oddělovače jako v zástupné
  sazbě) generátor předvyplní (`IndexOptions` v `Preferences.xml`). Zástupná sazba rejstříku je
  označená jako rejstřík InDesignu (`IndexInstanceType` v `designmap.xml`), takže ji Nahradit
  existující rejstřík nahradí hned napoprvé. Kdyby volba nebyla aktivní: smazat text zástupné sazby
  (Ctrl+A v rámečku rejstříku, Delete) a vygenerovaný rejstřík umístit kliknutím do prvního rámečku.
  Dvojtečky v heslech (`ict:idx/@entry`, `@sub`, `@sort-as`) generátor nahrazuje znakem `∶` (U+2236),
  protože dvě dvojtečky v názvu tématu shodí InDesign při otevírání IDML.
