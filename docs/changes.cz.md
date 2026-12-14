<!-- source-version: 2026-12-14T10:27:28 -->
# Změny

## 2026-11-25 – Oprava `err:XC0120` z `p:archive-manifest`

- **Požadavek:** pipeline uložila IDML, ale pak selhala s „Option 'relative-to' is not present
  and source document does not have a base URI“.
- **Co:** `p:archive-manifest` v `src/xproc/create-idml-template.xpl` dostal
  `relative-to="{$output-uri}"`; stejný krok v `src/test/xidml-create-template.xml` dostal
  `relative-to="{static-base-uri()}"`.
- **Proč:** ZIP z `p:archive` nemá base URI (viz `gotchas.cz.md`). Pipeline nyní skončí úspěšně
  a vrátí manifest; test projde svým Schematronem v Morganě 1.9 i Calabashi 3.1.0.

## 2026-11-28 – TEI → IDML: krok převodu, šablona IDML, odhad počtu stran

- **Požadavek:** pipeline a kroky knihovny, které vezmou šablonu (konfiguraci nebo soubor IDML),
  dokument TEI a XSLT vytvářející obsah pro IDML a vytvoří nové IDML se sazbou převedeného textu.
  Rozhodnutí: šablona IDML podporována hned (styly, vzorové strany, geometrie z IDML; rejstříky,
  marginálie ap. z konfigurace); počet stran se odhadne a lze ho přepsat; nová konfigurace a XSLT pro
  Balbínova *Miscellanea*.
- **Co:**
  - knihovna `src/xproc/idml-library.xpl`: nové kroky `xidml:read-idml` (IDML → `xidml:idml`),
    `xidml:convert-content` (zdroj + XSLT → `ict:content`, chyba `xidml:not-content`),
    `xidml:create-document`; port `idml` u `xidml:prepare-input` a `xidml:create-template`, které
    také načtou `idc:template/@idml`;
  - nová pipeline `src/xproc/create-idml-document.xpl`, konfigurace `src/config/balbin-B5.xml`,
    XSLT `src/xslt/tei/balbin-to-content.xsl`, ukázkový výstup `src/result/balbin-miscellanea.idml`;
  - XSLT: režim šablony (kopie částí šablony, zahození jejích dvojstran dokumentu a příběhů, úprava
    `designmap.xml`, `Styles.xml`, `Preferences.xml`); stránky a rámečky dokumentu se v obou režimech
    odvozují ze vzorových dvojstran (kopie primárního textového rámečku); odkazy na styly přes
    `idf:style-ref`; `idf:estimate-pages` pro oddíly bez `@pages` (`idc:pagination`, volitelně
    inteligentní přeformátování textu); víceodstavcové poznámky (`ict:fn/ict:p`); koncové mezery před
    vnořenou poznámkou nebo marginálií na konci odstavce se nyní ořezávají;
  - Schematron: styly a prefixy vzorových stran šablony IDML, `idc:pagination`, obsah poznámek;
  - testy `xidml-create-document.xml`, `xidml-idml-template.xml`, `xidml-convert-content-not-content.xml`.
- **Proč:** tištěné vydání se má sázet z TEI edice, přičemž typografický návrh zůstává buď
  v konfiguraci, nebo v souboru InDesignu. Refaktoring dvojstran zachovává výstup
  `create-idml-template.xpl` pro `config/edice-B5.xml` beze změny (všech 37 částí deep-equal
  s předchozím výstupem); všech pět testů prochází v Morganě 1.9 i Calabashi 3.1.0.

## 2026-11-28 – Oprava ladicích souborů zapisovaných Calabashem do `src/xproc/`

- **Požadavek:** zjištěno při testování pipeline pro TEI: běh Calabashe bez `debug-path` přepsal
  `src/xproc/xidml-*.xml` a vytvořil `src/xproc/ict-content.xml`.
- **Co:** `debug-path` se krokům `xidml:*` předává přes `p:with-option select` místo šablony hodnoty
  atributu, v `src/xproc/create-idml-template.xpl`, `src/xproc/create-idml-document.xpl`
  a `src/xproc/idml-library.xpl` (`xidml:create-template`, `xidml:create-document`).
- **Proč:** šablona hodnoty atributu udělala z prázdné volby `""`, které Calabash vyhodnotil na adresář
  pipeline (viz `gotchas.cz.md`). Ladicí soubory se nyní zapisují jen při zadaném `debug-path`, v obou
  procesorech. Soubory `src/xproc/xidml-*.xml` jsou pozůstatkem této chyby (nyní znovu vytvořené
  z `config/edice-B5.xml`) a lze je smazat.

## 2026-11-28 – Strany rejstříků, výchozí písmo, žádné `xmlns:xidml` v částech

- **Požadavek:** (1) přidat do odhadu strany podle textu rejstříků a k tomu jednu stranu za každý
  rejstřík, protože každý rejstřík začíná na začátku sloupce; (2) nahradit výchozí písmo Minion Pro
  kvalitním patkovým písmem s licencí SIL Open Font License, které má všechny znaky používané
  v *Miscellaneích*; (3) odstranit z vytvořených částí deklaraci jmenného prostoru `xmlns:xidml` krokem
  `p:namespace-delete`.
- **Co:**
  - `idf:estimate-pages` pro generovaný rejstřík: každé heslo a podheslo počítá svůj název,
    `@paragraph-chars` a `@index-reference-chars` (výchozí 5) za každou značku; pak se přičte
    `@index-extra-pages` (výchozí 1) za každý `idc:index` (místo 200 znaků za nadpis rejstříku a 10 za
    heslo); oba atributy na `idc:pagination` / `idc:override`, kontroluje je Schematron;
    `config/balbin-B5.xml`: `Rejstřík – nadpis` začíná v dalším sloupci (`StartParagraph="NextColumn"`,
    už ne `NextPage` přes všechny sloupce). Oddíl rejstříků v ukázce vzroste ze 3 na 10 stran (dokument
    z 25 na 32 stran);
  - výchozí písmo `Libertinus Serif` (SIL OFL 1.1) v `xslt/idml-parts.xsl`, `config/balbin-B5.xml`
    a `config/edice-B5.xml`;
  - `xidml:package-parts`: `p:namespace-delete prefixes="xidml"` po rozbalení každé části.
- **Proč:** odhad rejstříků nebral v úvahu čísla stran ani místo ztracené na začátku každého rejstříku,
  takže oddíl rejstříků vycházel příliš krátký. Minion Pro je komerční písmo Adobe; Libertinus Serif je
  na seznamu písem na openfontlicense.org, pokrývá všechny znaky TEI (kapitoly VIII–XV) a má kurzívu,
  tučný řez a kapitálky. Deklarace `xmlns:xidml` byla nepoužitým pozůstatkem obalu balíčku. Výstup pro
  `config/edice-B5.xml` se od předchozího liší jen názvem písma a chybějícím `xmlns:xidml`; všech pět
  testů prochází v Morganě 1.9 i Calabashi 3.1.0.

## 2026-11-28 – Marginálie na vnějším okraji

- **Požadavek:** ve vygenerovaném IDML zasahovaly marginálie do protější strany a někdy se překrývaly
  (snímky z InDesignu).
- **Co:** `xidml:marginal-frame-settings` (`xslt/modules/idml-resources.xsl`, používá ho styl objektu
  i každý ukotvený rámeček): `AnchorPoint="TopRightAnchor"`, `HorizontalAlignment="LeftAlign"`
  (dříve `TopLeftAnchor`, `RightAlign`), `AnchorXoffset` zůstává plus mezera, nově
  `PinPosition="true"`; test `xidml-create-document.xml` ukotvení kontroluje. První oprava se záporným
  posunem umístila marginálie na vnější okraj, ale o 5 mm do textu na obou stranách (druhé hlášení
  uživatele).
- **Proč:** se `SpineRelative="true"` InDesign nastavení na pravé straně zrcadlí, takže musí popisovat
  levou stranu, a kladný posun míří od zarovnaného okraje ven (viz `gotchas.cz.md`); všechny marginálie
  byly na vnitřním okraji, takže se marginálie protějších stran přes hřbet srážely. Marginálie ukotvené
  blízko sebe na jedné straně se mohou dál překrývat.

## 2026-11-28 – Skript pro InDesign proti překrývání marginálií

- **Požadavek:** delší marginálie v odstavcích pod sebou se překrývají (snímek z InDesignu).
- **Co:** nový skript pro InDesign `src/indesign/fix-marginalia-overlaps.jsx`: vrátí marginálie na
  původní svislý posun, pak na každé stránce posune marginálii dolů, pokud začíná méně než 4 b pod
  předchozí, a ohlásí marginálie zastavené spodním okrajem sloupce nebo zůstavší v přesahujícím textu;
  použití popisuje `src/README.md`.
- **Proč:** ukotvené objekty se v InDesignu navzájem nevyhýbají a zalomení řádků není při generování
  IDML známé, takže překryvy lze vyřešit jen v InDesignu po sazbě.

## 2026-11-28 – Symboly rejstříků za jmény v textu

- **Požadavek:** nenápadná značka za každou položkou textu uvedenou v rejstříku, která odliší čtyři
  rejstříky, s možností ji potlačit. Domluveno s uživatelem: obrysové tvary ○ (osoby), □ (šlechtické
  rody), △ (místa), ◇ (instituce), šedá 50 %, ve výchozím stavu vypnuto.
- **Co:** `xslt/tei/balbin-to-content.xsl`: parametry `index-marks` (výchozí `false()`)
  a `index-mark-symbols` (mapa identifikátor rejstříku → symbol); s `index-marks` následuje za každým
  jménem s rejstříkovou značkou `ict:c style="Rejstříková značka"` se symbolem, vložený těsně za poslední
  slovo (mezera na konci jména se přesune za symbol); `config/balbin-B5.xml`: znakový styl
  `Rejstříková značka` (`Position="Superscript"`, `FillColor="Color/Black"`, `FillTint="50"`); nový test
  `xidml-convert-content-index-marks.xml`, `xidml-create-document.xml` kontroluje výchozí stav.
- **Proč:** čtenář má vidět, která jména jsou ve kterém rejstříku. Že symboly jsou v Libertinus Serif,
  bylo ověřeno v jeho tabulce cmap (malé varianty ▫ ▵ a ☆ v něm nejsou). Bez parametru je výstup beze
  změny (totožný `ict:content`); s ním se text liší jen o symboly. Všech šest testů prochází v Morganě 1.9
  i Calabashi 3.1.0.

## 2026-11-28 – Symbol rejstříku před jménem, nebo za ním

- **Požadavek:** dvě varianty umístění symbolu rejstříku: za text (dosavadní), nebo před text.
- **Co:** `xslt/tei/balbin-to-content.xsl`: parametr `index-mark-position` (`after`, výchozí, nebo
  `before`; jiná hodnota zastaví transformaci chybou `b2c:index-mark-position`); s `before` se symbol
  vloží těsně před první slovo jména a bílé znaky na začátku jména se přesunou před symbol; režim
  `b2c:trim-end` se změnil na `b2c:trim` (ořezává začátek nebo konec); nový test
  `xidml-convert-content-index-marks-before.xml`.
- **Proč:** umístění je typografická volba, kterou je třeba vyzkoušet. Výstup s `after` je totožný
  s předchozím; s `before` se text od výstupu bez symbolů liší jen o symboly. Všech sedm testů prochází
  v Morganě 1.9 i Calabashi 3.1.0.

## 2026-11-28 – Čísla stran tisku z roku 1687 na okraji

- **Požadavek:** hodnota `tei:pb/@n` patří do rámečku na okraji stejně jako marginální poznámky, ne do
  textu.
- **Co:** `xslt/tei/balbin-to-content.xsl`: `pb` → `ict:marg style="Marginálie – strana předlohy"`
  s číslem, ukotvená v místě konce strany (dříve `[n]` ve znakovém stylu `Strana předlohy` v textu);
  uvnitř poznámky, kde rámeček ukotvit nelze, dál `[n]` v textu (v ukázce takový `pb` není). Bílé znaky
  na začátku hned za koncem strany se vynechají, pokud text před ním končí bílým znakem nebo konec strany
  začíná odstavec, takže nevznikají dvojité mezery (ani s `page-breaks=false()`, kde dříve vznikaly);
  slova dotýkající se konce strany z obou stran oddělí mezera. `config/balbin-B5.xml`: odstavcový styl
  `Marginálie – strana předlohy` založený na `Marginálie`; Schematron kontroluje `ict:marg/@style`;
  `xidml-create-document.xml` očekává 83 ukotvených rámečků (66 poznámek + 17 čísel stran) a žádná čísla
  stran v textu.
- **Proč:** čísla stran předlohy jsou aparát jako marginální poznámky a nemají přerušovat text. Slova
  textu se nezměnila (porovnáno s předchozím výstupem bez čísel stran). Ukotvené rámečky mají společný
  styl objektu `Marginálie`, takže je posouvá i `indesign/fix-marginalia-overlaps.jsx`.

## 2026-11-28 – Znakový styl čísla poznámky v poznámce

- **Požadavek:** nový styl pro čísla poznámek pod čarou v poznámkách (`<?ACE 4?>`), v horním indexu stejně
  jako v hlavním textu; dosud mělo číslo `[No character style]`.
- **Co:** nový volitelný atribut `idc:footnotes/@number-style` (kontroluje ho Schematron);
  `xslt/modules/idml-stories.xsl` ho použije na číslo na začátku každé poznámky, tabulátor za ním zůstane
  bez znakového stylu (bez atributu je výstup beze změny); `config/balbin-B5.xml`:
  `number-style="Číslo poznámky"`, znakový styl `Číslo poznámky` s `Position="Superscript"`;
  `xidml-create-document.xml` kontroluje všech 104 čísel.
- **Proč:** číslo v poznámce má vypadat jako odkaz v textu. `config/edice-B5.xml` `number-style` nemá,
  takže jeho šablona je beze změny.

## 2026-11-28 – Čísla stran na vnitřním okraji, značka konce strany s mezerami

- **Požadavek:** čísla stran originálu patří do rámečků na vnitřním okraji (byla na vnějším okraji jako
  marginálie); značka konce strany v textu (parametr `line-break-mark`, který doplnil uživatel spolu se
  znakovým stylem `Značka strany předlohy`) má mít mezeru z obou stran; znakový styl dostane větší
  prostrkání, větší velikost a šedou 75 %.
- **Co:**
  - konfigurace: `idc:marginalia` se může opakovat, s `@id` a `@side` (`outside`, výchozí, nebo
    `inside`), každé s vlastním stylem objektu; `ict:marg/@marginalia` jedny vybere (`idf:marginalia`);
    Schematron kontroluje `@side`, jedinečné `@id` a styly objektu, jedny výchozí a odkaz;
    `xidml:marginal-frame-settings` ukotvuje rámečky `inside` s `TopLeftAnchor`, `RightAlign`;
  - `config/balbin-B5.xml`: marginálie `strany` (vnitřní, šířka 12 mm, mezera 3 mm, styl objektu
    `Marginálie – vnitřní okraj`), `Marginálie – strana předlohy` zarovnaná od hřbetu,
    `Značka strany předlohy` s `PointSize="12" Tracking="100" FillTint="75"`;
  - `xslt/tei/balbin-to-content.xsl`: parametr `page-break-marginalia` (výchozí `strany`); číslo strany
    `[n]` jde do těchto marginálií; značka `line-break-mark` v textu dostane mezeru před (pokud tam
    nezačíná odstavec a text před ní nekončí bílým znakem) a za (pokud tam nekončí odstavec a nenásleduje
    zavírající interpunkce), bílé znaky za koncem strany v TEI se vynechají; prázdný `line-break-mark`
    značku nevloží; parametr je zdokumentovaný;
  - `xidml-create-document.xml` kontroluje 17 vnitřních rámečků, jejich ukotvení a 17 značek.
- **Proč:** čísla stran originálu jsou odkazový aparát oddělený od marginálií. Šablona
  z `config/edice-B5.xml` (jedny marginálie bez `side`) je beze změny; všech sedm testů prochází
  v Morganě 1.9 i Calabashi 3.1.0.

## 2026-11-29 – TEI → IDML: rejstříková hesla ze `standOff`

- **Požadavek:** brát informace o entitách (`persName`, `orgName`, `placeName`) ze seznamů ve `standOff`
  podle odkazu na jejich `@xml:id`, hlavně podobu jména, která se objeví v rejstříku, tj. jméno
  s `@type='sort'`; týká se souboru `src/test/tei-balbin/local.miscellanea-decas-ii-liber-i-00-19.xml`.
- **Co:** jen `xslt/tei/balbin-to-content.xsl` (pipeline beze změny, `standOff` je ve stejném
  dokumentu): klíč `b2c:entity` (elementy s `@xml:id` uvnitř `standOff`) a funkce `b2c:standoff-entry`;
  `ict:idx/@entry` je jméno odkazované entity s `@type='sort'`, jinak `@type='main'`, jinak jako dosud
  text jména. Odkazem je první token `@ref` (bez `#`), jinak `@key`. Zdokumentováno v šabloně
  a v `src/README.md`.
- **Proč:** požadavek uváděl `@ref`, soubor ale používá `@key` s holým `@xml:id` (`@ref` v něm není),
  proto se čte obojí. Skloňované tvary už netvoří samostatná hesla: ukázka 00-19 má 4593 značek ve 2602
  heslech (dříve asi 3100 různých textů jmen); rozřeší se 4526 z 4528 odkazů. Ukázka 08-09 nemá
  `standOff`, její výstup je beze změny (636 značek). Celá pipeline na 00-19 projde Schematronem
  v Morganě 1.9.

## 2026-11-29 – Skript pro konverzi TEI → IDML

- **Požadavek:** skript, který spustí konverzi dokumentu TEI do IDML; mezi parametry vstupní dokument XML
  a šablona XSLT.
- **Co:** `src/convert-tei-to-idml.ps1` (PowerShell 7, CRLF) a `src/convert-tei-to-idml.sh`
  (Git Bash, Linux; LF) se stejným chováním: vstup a XSLT (poziční), šablona, šablona IDML, výstup
  (výchozí `result/<název vstupu>.idml`), parametry XSLT (výrazy XPath, převedené na mapu `parameters`),
  procesor (Morgana nebo Calabash), adresář pro mezivýsledky, bez validace, na požádání výpis manifestu.
  Relativní cesty se berou od aktuálního adresáře a do pipeline se předávají jako absolutní URI souborů.
  Použití v `src/README.md`.
- **Proč:** příkazové řádky obou procesorů se liší a volbu typu mapa je pracné psát ručně. Vyzkoušeno
  s oběma procesory z obou shellů na ukázce 08-09 (parametry dojdou do XSLT: 2 oddíly recto, 636 symbolů
  rejstříku); výstupní cesta s mezerou vyzkoušena jen u `.sh`.

## 2026-11-29 – Přeorganizované soubory: skripty, testy, testovací data

- **Požadavek:** přesunout skripty do `src/scripts`, přejmenovat `src/test` na `src/tests`, přesunout
  testovací data (`tei-balbin`) do `src/content` a soubory z `tei-balbin` nesynchronizovat se vzdáleným
  repozitářem.
- **Co:** `src/scripts/convert-tei-to-idml.ps1` / `.sh` (`src/` teď najdou jako nadřazenou složku své
  složky; příklady upraveny); `src/tests/` jen s testovací sadou; `src/content/tei-balbin/` (upravené
  `href` ve čtyřech testech TEI a výchozí `source` pipeline `xproc/create-idml-document.xpl`);
  `.gitignore` v kořeni projektu s `src/content/tei-balbin/`. Cesty upraveny v `src/README.md`,
  `CLAUDE.md`, `docs/gotchas.md`; starší záznamy tohoto souboru si ponechávají tehdejší cesty.
- **Proč:** přehlednější uspořádání: testovací sada odděleně od testovacích dat, testovací data vedle
  ostatního obsahu. Skript běží ze `src/` i z kořene projektu, výchozí vstup pipeline se najde
  a `xidml-create-document.xml` projde Schematronem v Morganě 1.9. Čerstvému klonu ukázkové TEI chybí
  (viz `gotchas.md`).

## 2026-11-29 – Odsazení, výstup příběhů, odhad stran obsahu

- **Požadavek:** (1) odsazené soubory v IDML, zapínané volbou, výchozí bez odsazení; (2) skript, který
  vrátí konverzi TEI jako jeden nebo více elementů `<Story>`; (3) odhadnout strany obsahu podle nadpisů;
  (4) snížit odhad stran textu a rejstříků: celý text měl 14 prázdných stran.
- **Co:**
  - volba `indent` (výchozí `false()`) v `xidml:package-parts`, `xidml:create-template`,
    `xidml:create-document` a v obou pipeline; serializace částí potlačí odsazení uvnitř `Content`
    (viz `gotchas.md`);
  - nový krok `xidml:create-stories` (převod, příprava, části, pak elementy `Story` oddílů s textem
    a marginálií v `xidml:stories`); volba `format` (`idml` | `stories`) v `create-idml-document.xpl`;
    skripty `-Format`/`-f` a `-Indent`/`-I` (výchozí výstup pro příběhy `.xml`);
  - `idf:estimate-pages` pro generovaný obsah: nadpis + jedna položka za každý nadpis ve stylech
    z `idc:toc/idc:entry/@source` a za každý rejstřík (text, `paragraph-chars`, `index-reference-chars`)
    místo pevné jedné strany;
  - `config/balbin-B5.xml`: `chars-per-page` 2800 → 3150, override rejstříků `paragraph-chars="20"`
    (půl řádku dvousloupcového rejstříku; dříve 40); výchozí hodnoty v `idf:estimate-pages` (používá je
    `config/edice-B5.xml`) jsou beze změny;
  - testy `xidml-create-stories.xml` a `xidml-indent.xml`.
- **Proč:** u ukázky 00-19 (nyní `miscellanea-decas-ii-liber-i-00-19.full.xml`) klesne odhad ze 193 na
  172 stran: text 149 → 136 (s 2800 zbylo 14 prázdných stran; 3150 nechává rezervu 1 strany), rejstříky
  43 → 32, obsah 1 → 3 (59 nadpisů). Počítání různých stran místo značek u hesla jsem vyzkoušel, odhad
  rejstříků změnilo o méně než stranu, proto není zavedeno. Odsazené a neodsazené IDML mají shodné
  `Content` (13 710 elementů). Všech 9 testů prochází v Morganě 1.9; nové testy a
  `xidml-create-document.xml` v Calabashi 3.1.0.

## 2026-11-29 – Bez značky strany v nadpisech; nové prvky konfigurace

- **Požadavek:** (1) odstranit z obsahu značku konce strany tisku z roku 1687 „‖“; (2) prvky
  konfigurace, které potřebuje další šablona; stávající šablona zůstane.
- **Co:**
  - `xslt/tei/balbin-to-content.xsl`: konec strany na začátku nadpisu nezanechá v textu značku
    (`b2c:pb-mark`, nová `b2c:text-before`), jeho číslo strany na okraji zůstane; test
    `xidml-create-document.xml` čeká 16 značek pro 17 konců stran a žádnou značku v nadpisu;
  - generátor: volitelné `idc:master/idc:margins` (`idf:margins`; řídí se jimi okraje vzorové strany,
    primární rámeček, záhlaví a folio), `idc:folio/@before`/`@after` (text kolem čísla strany),
    `idc:toc/@separator` (mezi položkou zástupného obsahu a číslem strany, výchozí tabulátor k pravé
    zarážce), `idc:colors/idc:color` (vzorník CMYK v `Graphic.xml`);
  - Schematron: pravidla pro `idc:color`, odkazy stylů na barvy, nejvýš jedny `idc:margins` na vzorovou
    stranu; pravidlo pro délky přesunuto do nového vzoru `config-values`, protože zastiňovalo pravidlo
    `idc:marginalia`;
  - `config/balbin-B5.xml` je beze změny;
  - test `xidml-unknown-color.xml` (očekávané selhání, `err:XC0054`).
- **Proč:** InDesign sestavuje obsah z celého textu odstavce nadpisu, proto musela značka zmizet ze
  samotného nadpisu, nejen ze zástupného obsahu. Širší strany obsahu a rejstříků, barevné marginálie a text
  kolem čísla strany dosud vyjádřit nešly. Všech 11 testů prochází v Morganě 1.9; nový
  test, `xidml-create-document.xml` a `xidml-idml-template.xml` v Calabashi 3.1.0. V InDesignu
  neověřeno.

## 2026-11-29 – Značka strany zpět v nadpisech, vynechaná jen v obsahu

- **Požadavek:** předchozí změna odstranila značku strany „‖“ i z nadpisu v textu; tam musí zůstat
  a chybět má jen v obsahu.
- **Co:** `xslt/tei/balbin-to-content.xsl` je jako dřív (`b2c:pb-mark` bez případu nadpisu,
  `b2c:text-before` odstraněna). Nový prvek konfigurace `idc:toc/idc:exclude/@character-style`: text
  v těchto znakových stylech se do zástupného obsahu ani do odhadu jeho stran nepřevezme
  (`idf:toc-text`); Schematron kontroluje názvy stylů. `config/balbin-B5.xml`
  vynechává `Značka strany předlohy`. `xidml-create-document.xml` čeká
  opět 17 značek, značku v nadpisu VIII. kapitoly a žádnou v obsahu.
- **Proč:** značka patří k textu nadpisu. U ukázky 00-19 si 8 nadpisů značku ponechá a obsah žádnou
  nemá. Všech 11 testů prochází v Morganě 1.9; `xidml-create-document.xml`
  v Calabashi 3.1.0.

## 2026-11-29 – Všechny kapitoly v jednom příběhu; odhad stran po úsecích

- **Požadavek:** na konci kapitoly chyběl text (v PDF vyexportovaném z DesignCraftu chyběla pasáž
  s poznámkou 17): rámečky nepojaly všechen text. Domluveno s uživatelem: všechny kapitoly v jednom
  příběhu, každá kapitola začne na nové straně.
- **Co:**
  - `xslt/tei/balbin-to-content.xsl`: výchozí `chapter-start` je `continue` (dříve `any`);
    `body/div/head` → `Kapitola`, vnořené `div/div/head` → nový styl `Podkapitola` (plyne v textu;
    dříve byl každý z 59 nadpisů ukázky 00-19 `Kapitola`);
  - `idf:estimate-pages` počítá oddíl s textem po úsecích stran (`idf:page-groups`, `$page-groups`):
    nový úsek u každého odstavce, jehož styl začíná novou stranu (`idf:starts-page`, `StartParagraph`
    `NextPage`/`NextOddPage`/`NextEvenPage`, i přes `based-on`), každý zaokrouhlený nahoru;
    `idf:page-offset` dává čísla stran zástupného obsahu a rejstříku v rámci oddílu; nová pomocná
    `idf:pagination`;
  - `config/balbin-B5.xml`: `Podkapitola` (11,5/15 pt, bez zalomení strany), `Obsah 2`, položka obsahu,
    `idc:override master="T" reserve="2"`;
  - testy: `xidml-create-stories.xml` čeká jeden příběh oddílu s textem, `xidml-create-document.xml`
    kontroluje 3 oddíly a pozdější stranu druhé kapitoly v obsahu.
- **Proč:** každá kapitola byla samostatným příběhem s odhadnutým počtem stran; při podhodnocení
  příběh přetekl. InDesign by stránky přidal (inteligentní přeformátování je v IDML nastavené),
  DesignCraft ne. V jednom příběhu podhodnocená kapitola posune další kapitoly a přetéct může jen konec
  textu, kde chybu zachytí 2 rezervní strany. U ukázky 00-19: celkem 174 stran
  (B5). Všech 11 testů prochází v Morganě 1.9; 4 z nich i v Calabashi
  3.1.0.

## 2026-11-29 – Žádné zalomení strany na začátku příběhu oddílu

- **Požadavek:** v IDML vysázeném v DesignCraftu začínaly kapitoly na liché straně po 2 prázdných
  stranách, i když předchozí kapitola končila na sudé straně.
- **Co:** `xslt/modules/idml-stories.xsl`: první odstavec každého příběhu oddílu dostane
  `StartParagraph="Anywhere"`, pokud jeho styl začíná novou stranu (`idf:no-page-break`, přes
  `idf:starts-page`); další nadpisy zalomení ponechají. Příklady parametrů XSLT v `src/README.md`,
  `CLAUDE.md`, skriptech a pipeline už nepoužívají `chapter-start='recto'`. Test:
  `xidml-create-document.xml` (první nadpis kapitoly bez zalomení, druhý se zalomením).
- **Proč:** IDML bylo vygenerováno s `chapter-start='recto'` (příklad z README): oddíl pro každou
  kapitolu, každý na liché straně, takže po kapitole končící na liché straně se vložila prázdná sudá
  strana, jak má. Druhá prázdná strana pocházela ze stylu nadpisu `Kapitola`
  (`StartParagraph="NextPage"`) na samém začátku příběhu oddílu: InDesign tam zalomení ignoruje,
  DesignCraft přesune text do dalšího rámečku, nechá první stranu kapitoly prázdnou a přijde o jednu
  z jejích odhadnutých stran. Totéž by ve výchozím režimu jednoho příběhu vyprázdnilo první stranu
  textu. Všech 11 testů prochází
  v Morganě 1.9; oba změněné testy i v Calabashi 3.1.0.

## 2026-11-29 – Pevné mezery za jednopísmennými slovy

- **Požadavek:** samostatný krok, který v českém textu IDML nahradí obyčejné mezery za jednopísmennými
  spojkami a předložkami (a, i, k, o, s, u, v, z) pevnými mezerami.
- **Co:** nový krok knihovny `xidml:add-nonbreaking-spaces` (ZIP IDML → ZIP IDML) v
  `src/xproc/idml-library.xpl`, šablona `src/xslt/idml-nonbreaking-spaces.xsl`, pipeline
  `src/xproc/add-nonbreaking-spaces.xpl` (volby `input-path`, výchozí `result/balbin-miscellanea.idml`,
  `output-path`, výchozí `result/balbin-miscellanea-nbsp.idml`, `languages`, `default-language`,
  `letters`), test `src/tests/xidml-nonbreaking-spaces.xml`, oddíl v `src/README.md`. Mění se jen text,
  jehož jazyk (`AppliedLanguage` úseků stylů nebo, zděděný přes `BasedOn`, jejich stylů) je v `languages`
  (výchozí `$ID/Czech`); slova rozdělená mezi prvky (úseky stylů, rejstříkové značky) se poznají; atributy
  a položky archivu kromě příběhů zůstávají beze změny.
- **Proč:** samostatný krok funguje nad libovolným IDML, i uloženým z InDesignu nebo vytvořeným
  `create-idml-document.xpl`, a výstup generátoru nemění, pokud se o to nepožádá. Na ukázce
  `result/balbin-miscellanea.idml` přidá 431 pevných mezer, v Morganě 1.9 i Calabashi 3.1.0 stejně; mění
  se jen U+0020 → U+00A0 uvnitř `Content`, ostatní položky zipu jsou bajtově shodné a ve stejném pořadí.
  Nový test prochází v obou procesorech.

## 2026-11-29 – Volba `nonbreaking-spaces` při sazbě

- **Požadavek:** volba, která pevné mezery za jednopísmennými slovy doplní rovnou při sazbě.
- **Co:** volba `nonbreaking-spaces` (`xs:boolean`, výchozí `false()`) kroků `xidml:create-template`,
  `xidml:create-document`, `xidml:create-stories` (`src/xproc/idml-library.xpl`) a pipeline
  `src/xproc/create-idml-document.xpl`; přepínač `-NonBreakingSpaces` (`convert-tei-to-idml.ps1`) / `-N`,
  `--nbsp` (`convert-tei-to-idml.sh`); nový test `src/tests/xidml-create-template-nbsp.xml`;
  `src/README.md`. S volbou se `xslt/idml-nonbreaking-spaces.xsl` spustí nad `xidml:package` mezi
  `create-parts` a `package-parts` (nebo výběrem příběhů).
- **Proč:** bez dalšího průchodu zipem. Šablona přijme libovolný kořen s potomky `xidml:part`, takže
  funguje i nad balíčkem. Na ukázce TEI 08-09 má IDML vysázené s volbou stejné příběhy jako IDML vysázené
  bez ní a prohnané `add-nonbreaking-spaces.xpl` (431 pevných mezer), v Morganě 1.9 i Calabashi 3.1.0;
  ostatní části se nemění a příběhy z `format=stories` se shodují s příběhy v IDML. Nový test,
  `xidml-nonbreaking-spaces.xml` a `xidml-create-template.xml` procházejí v obou procesorech.

## 2026-11-30 – Git repozitář; lokální soubory; bílé znaky

- **Požadavek:** commitnout práci do veřejného repozitáře `daliboris/balbin-miscellanea-print`, lokální
  soubory a informace o nich do něj nepustit, nastavit konce řádků skriptů, opravit to, co hlásí
  `git diff --check`.
- **Co:**
  - ze složky se stal klon repozitáře (větev `main` nad jeho úvodním commitem s `LICENSE`
    a `README.md`); `CLAUDE.md` to popisuje místo „není git repozitář“;
  - `.gitignore`: `local.*` a `CLAUDE.local*.md`; soubory, které musí zůstat mimo veřejný repozitář, se
    tak jmenují, a co o nich říkala veřejná dokumentace, se přesunulo do protějšků `local.*`
    k `src/README.md`, `docs/changes.md` a `docs/gotchas.md` a do `CLAUDE.local.md` (načítá ho Claude
    Code); ladicí výpisy `src/xproc/xidml-*.xml` byly smazány;
  - `.gitattributes`: `*.sh text eol=lf`, `*.ps1 text eol=crlf`;
  - odstraněny mezery na konci řádků v `src/xproc/create-idml-template.xpl`
    a `src/xslt/tei/balbin-to-content.xsl`; `src/xproc/config.xml` (upravená ukázková konfigurace
    Morgany) si je ponechává.
- **Proč:** repozitář je veřejný. S `core.autocrlf=true` by checkout na Windows dal skriptům pro shell
  CRLF a Git Bash by je nespustil. Všech 12 veřejných testů prochází v Morganě 1.9.

## 2026-12-14 – IDML se v InDesignu otevře bez prázdných stran na začátku

- **Požadavek:** InDesign 21.6 otevřel vysázený IDML se 173 prázdnými stranami a text začínal na straně
  174; najít způsob, jak vytvořit IDML, který InDesign napoprvé otevře správně.
- **Co:**
  - `DocumentPreference/@PagesPerDocument` je `1` (dříve počet stran) v obou režimech
    (`src/xslt/modules/idml-resources.xsl`); kontroluje to `src/tests/xidml-idml-template.xml`;
  - textové rámečky dokumentu jsou obyčejné kopie primárního textového rámečku vzorové strany
    (`idf:master-frame-copy`, dříve `idf:override-frame`) bez `OverriddenMasterPageItem`; stránky mají
    prázdný `OverrideList` (obsahoval jen objekt vzoru, InDesign zapisuje dvojice).
- **Proč:** InDesign vytvoří `PagesPerDocument` stran před dvojstranami IDML (viz `gotchas.md`); zjištěno
  půlením na patnáctistránkové ukázce a variantách bez inteligentního přeformátování, primárních rámečků,
  marginálií, poznámek a rejstříkových značek, které všechny selhaly stejně, a z ukázky uložené
  v InDesignu jako IDML. Znovu vygenerovaná ukázka i celý dokument se v InDesignu 21.6 otevřou s textem
  od strany 1. `xidml-idml-template.xml` projde v Morgana 1.9.

## 2026-12-14 – Odkazy na poznámky v horním indexu v InDesignu

- **Požadavek:** odkazy na poznámky v textu nebyly v InDesignu 21.6 v horním indexu.
- **Co:** `CharacterStyleRange` kolem `Footnote` nese styl značky (`idc:footnotes/@marker-style`, jinak
  `FootnoteMarkerStyle` šablony; `$footnote-marker-style` v `src/xslt/modules/idml-stories.xsl`);
  `FootnoteOption` má `MarkerPositioning` `SuperscriptMarker` a `RuleWidth` místo neznámého
  `RuleLength`; styl značky `Značka poznámky` v `src/config/balbin-B5.xml` a `src/config/edice-B5.xml`
  dostal `Position="Superscript"`, poznámka v `src/README.md`.
- **Proč:** InDesign přiřadí styl značky jen při vložení poznámky, ne při čtení IDML, a samotný
  `MarkerPositioning` odkazy do horního indexu nedostal (viz `gotchas.md`). Se stylem značky v horním
  indexu jsou odkazy v InDesignu 21.6 v horním indexu.

## 2026-12-14 – Rejstříkové značky přežijí otevření IDML v InDesignu

- **Požadavek:** v delším dokumentu nesouhlasila čísla stran v rejstřících s výskyty a rejstřík nešlo
  v InDesignu přegenerovat (Nahradit existující rejstřík nebyl aktivní, v panelu Rejstřík v režimu Odkaz nic).
- **Co:** `designmap.xml` uvádí `Index` s tématy před `BackingStory` a příběhy (dříve za nimi), v obou
  režimech (`src/xslt/modules/idml-designmap.xsl`; v režimu šablony před prvním odkazem na příběh
  šablony); pořadí kontrolují `src/tests/xidml-create-document.xml` a `src/tests/xidml-idml-template.xml`.
- **Proč:** InDesign zahodí rejstříkové značky, jejichž téma ještě nenačetl (viz `gotchas.md`); ukázka
  uložená z InDesignu měla všechna témata, ale žádný `PageReference`, takže zbyl jen zástupný rejstřík
  s odhadnutými čísly stran.

## 2026-12-14 – Víc rezervních stran v `config/balbin-B5.xml`

- **Požadavek:** při generování přidat jednu stranu obsahu a tři strany textu.
- **Co:** v `src/config/balbin-B5.xml` má vzorová strana textu `T` `reserve` `5` (dříve `2`) a vzorová
  strana obsahu `O` dostala `reserve="1"` (dříve žádný, tedy `0`); poznámka v `src/README.md`.
- **Proč:** požadavek uživatele. Vzorek TEI má nyní 34 stran místo 30 (obsah 2 strany místo 1, text 23
  stran místo 20).

## 2026-12-14 – Generovat rejstřík nabídne styly rejstříků z konfigurace

- **Požadavek:** po Generovat rejstřík v InDesignu ztratily nadpisy jednotlivých rejstříků formátování.
- **Co:** `Resources/Preferences.xml` dostane `IndexOptions`, má-li konfigurace `idc:indexes`
  (`idf:index-options-attributes` v `src/xslt/modules/idml-resources.xsl`): úroveň 1 = `@heading-style`,
  úroveň 2 = `@level1-style`, úrovně 3 a 4 = `@level2-style`, bez nadpisu, bez nadpisů oddílů rejstříku,
  oddělovače `, ` jako v zástupné sazbě; v režimu šablony tyto atributy přepíší atributy `IndexOptions`
  šablony. Kontroluje to `src/tests/xidml-create-document.xml`; poznámka v `src/README.md`.
- **Proč:** bez `IndexOptions` dialog Generovat rejstřík nabídne vlastní styly InDesignu (Úroveň
  rejstříku 1…4), takže nadpisy rejstříků přišly o styl `Rejstřík – nadpis` (i o začátek v dalším
  sloupci). Ověření v InDesignu: zatím chybí.

## 2026-12-14 – Zástupný rejstřík označený jako rejstřík InDesignu

- **Požadavek:** Nahradit existující rejstřík zůstával neaktivní; pro srovnání posloužil dokument s rejstříkem
  vygenerovaným InDesignem, uložený jako IDML.
- **Co:** `designmap.xml` dostane `Document/Properties/InstanceList/IndexInstanceType` s odkazem na příběh
  prvního oddílu s `@generate="index"` (`$index-instance` v `src/xslt/modules/idml-designmap.xsl`);
  v režimu šablony nahradí vlastní instanci rejstříku šablony. Kontrolují to testy
  `xidml-create-document.xml` a `xidml-idml-template.xml`; upraven `src/README.md`.
- **Proč:** InDesign nahradí jen příběh zapsaný jako jeho instance rejstříku (viz `gotchas.md`), takže
  zástupnou sazbu bylo před prvním Generovat rejstřík nutné smazat ručně. Ověřeno v InDesignu 21.6:
  zástupná sazba se nahradí hned napoprvé.

## 2026-12-14 – Znakový styl čísel stran rejstříku (`idc:indexes/@page-number-style`)

- **Požadavek:** přidat do konfigurace znakový styl čísel stran rejstříku (dosud nastavovaný ručně
  v dialogu Generovat rejstřík).
- **Co:** volitelný `idc:indexes/@page-number-style` (znakový styl; pravidlo Schematronu
  v `src/schematron/xidml-input.sch`): `IndexOptions/@PageNumberStyle` v `Preferences.xml` a čísla stran
  zástupného rejstříku jsou úseky v tomto stylu (`idf:page-list` v `src/xslt/modules/idml-stories.xsl`
  vrací úseky místo řetězce). `src/config/balbin-B5.xml` a `src/config/edice-B5.xml` nastavují
  `Rejstřík – strany`; popsáno v `src/README.md`; obojí kontroluje `src/tests/xidml-create-document.xml`.
- **Proč:** dialog Generovat rejstřík pak styl nabídne a zástupná sazba vypadá jako rejstřík
  vygenerovaný InDesignem.

## 2026-12-14 – Rejstříková hesla z TEI: zobrazená podoba header, řazení podle sort

- **Požadavek:** ve vygenerovaných rejstřících řadit hesla podle `persName`/`orgName`/`placeName[@type='sort']`
  entity ze `standOff` (dohledané přes `@key` = `@xml:id`) a zobrazit `…[@type='header']`; když chybí,
  použít `…[@type='main']`, jinak text jména.
- **Co:** `src/xslt/tei/balbin-to-content.xsl`: `b2c:standoff-entry` nahrazena funkcí
  `b2c:standoff-name($name, $types)` (první jméno entity s prvním z `@type`, který entita má);
  `ict:idx/@entry` = header (jinak main, jinak text), `ict:idx/@sort-as` = sort (jinak main, jinak text),
  zapisuje se jen tehdy, když se liší od hesla. Upraveny `src/README.md` a `CLAUDE.md`.
- **Proč:** autoritní podoba (header) se v rejstříku čte lépe, ale špatně se řadí (např.
  „z Hradce, Menhart, I.“ proti řadicí podobě „Hradce, Menhart I. z“). Zástupný rejstřík řadí podle
  `(@sort-as, @entry)` a témata rejstříku nesou `@sort-as` jako `SortOrder`, takže Generovat rejstřík
  v InDesignu řadí stejně. Ověřeno na místní ukázce `local.miscellanea-ukazka-00-01.xml`.

## 2026-12-14 – Dvojtečky v názvech témat rejstříku nahrazeny (InDesign padal)

- **Požadavek:** InDesign padal při otevírání IDML vysázeného z ukázky TEI; najít příčinu.
- **Co:** `idf:topic-name` v `src/xslt/modules/idml-functions.xsl` nahrazuje každou dvojtečku znakem
  U+2236 RATIO `∶`; použije se na názvy, řadicí klíče a identifikátory témat rejstříku
  (`idml-designmap.xsl`, `idf:topic-id`, tedy i `ReferencedTopic` značek) a na text zástupného
  rejstříku (`idml-stories.xsl`). `src/tests/xidml-create-document.xml` ověřuje, že žádné téma dvojtečku
  neobsahuje; popsáno v `src/README.md` a `docs/gotchas.md`.
- **Proč:** od chvíle, kdy jsou hesly rejstříku hlavičkové podoby entit ze `standOff`, má jedno místo
  název `Jizera (Česko : řeka : dolní tok)` a dvě dvojtečky v názvu tématu shodí InDesign 21.6 (zjištěno
  půlením v InDesignu, viz `gotchas.md`). Ověřeno v InDesignu 21.6: znovu vygenerovaná ukázka se otevře.
