<!-- source-version: 2026-12-14T10:27:28 -->
# Úskalí

## `p:archive-manifest` po `p:archive` potřebuje `relative-to`

Dokument ZIP, který vrací `p:archive`, nemá base URI a `p:store` ho předá dál beze změny.
`p:archive-manifest` bez `relative-to` pak selže s `err:XC0120`
(Morgana: „Option 'relative-to' is not present and source document does not have a base URI“;
Calabash: „A base URI is required“). Ověřeno 2026-11-25 s Morganou 1.9 a Calabashem 3.1.0.

`relative-to` je třeba zadat explicitně: `create-idml-template.xpl` používá URI výstupu,
`tests/xidml-create-template.xml` používá `static-base-uri()`. Vůči němu se vyhodnocují `href`
položek (např. `…/result/Stories/…` vedle `.idml`); mají jen informativní význam, testy kontrolují `@name`.

## `PagesPerDocument` přidá prázdné strany před dvojstrany

InDesign nečte `DocumentPreference/@PagesPerDocument` jako počet stran IDML: nejprve vytvoří tolik
stran s výchozí vzorovou stranou a dvojstrany z IDML připojí za ně. S `PagesPerDocument="174"` (generátor
do 2026-12-14 zapisoval `count($pages)`) otevřel InDesign 21.6 dokument se 173 prázdnými stranami a
text začínal na straně 174; patnáctistránková ukázka dostala 14 prázdných stran, i bez inteligentního
přeformátování, marginálií, poznámek a rejstříkových značek. InDesign sám zapisuje
`PagesPerDocument="1"` a nyní i generátor, v obou režimech (ověřeno 2026-12-14 na `ukazka_ADOBE.idml`,
vygenerovaném IDML otevřeném a uloženém jako IDML v InDesignu 21.6).

## Odkazy na poznámky potřebují v příběhu styl značky

InDesign přiřadí odkazu `FootnoteOption/@FootnoteMarkerStyle` při vložení poznámky, ne při čtení IDML;
odkazy zůstaly s `[No character style]` a nebyly v horním indexu. Od 2026-12-14 nese styl značky
`CharacterStyleRange` kolem `Footnote` a `FootnoteOption` uvádí `MarkerPositioning` `SuperscriptMarker`
(v `Properties`, jak ho zapisuje InDesign). Délka linky nad poznámkami je `RuleWidth` (generátor zapisoval
neznámý `RuleLength`, InDesign proto použil výchozích 72 pt). Samotný `MarkerPositioning` odkazy
v InDesignu 21.6 do horního indexu nedostal (2026-12-14); horní index musí mít sám styl značky,
`Position="Superscript"`, jako v konfiguracích `balbin-B5.xml` a `edice-B5.xml`.

## Témata rejstříku musí v designmap.xml předcházet příběhům

InDesign čte `designmap.xml` v pořadí dokumentu a bez varování zahodí každou rejstříkovou značku
(`PageReference`), jejíž `ReferencedTopic` ještě nenačetl. Generátor zapisoval `Index` za odkazy na
příběhy, takže `ukazka_ADOBE.idml` (ukázka uložená jako IDML v InDesignu 21.6) si ponechala témata, ale
žádnou z 27 značek: panel Rejstřík ukazoval témata jen v režimu Téma, v režimu Odkaz nic, zástupný
rejstřík zůstal s odhadnutými čísly stran a Generovat rejstřík ho nemohl nahradit. InDesign sám zapisuje
`Index` před `BackingStory` a příběhy a od 2026-12-14 i generátor, v obou režimech (pořadí kontrolují testy
`xidml-create-document.xml` a `xidml-idml-template.xml`); ověřeno v InDesignu 21.6 dne 2026-12-14: režim Odkaz ukazuje hesla s čísly stran.

## Dvě dvojtečky v názvu tématu rejstříku shodí InDesign

InDesign 21.6 spadne při otevírání IDML, jehož téma rejstříku (`Topic/@Name`, se stejným textem v
`@Self` a v `ReferencedTopic` jeho značek) obsahuje dvě dvojtečky, např. hlavičková podoba místa
z autoritního souboru `Jizera (Česko : řeka : dolní tok)`. Témata s jednou dvojtečkou (`Vltava (Česko :
řeka)`, `Kategorie:Břežská knížata`) se otevřou, stejně jako totéž téma s nahrazenou druhou dvojtečkou.
Zjištěno 2026-12-14 půlením ukázky TEI v InDesignu (nezlomitelné mezery, úvodní čárka i zástupný
rejstřík byly vyloučeny). Neověřovalo se, zda InDesign bere jednu dvojtečku jako oddělovač úrovní.
Generátor proto nahrazuje každou dvojtečku v názvech témat, řadicích klíčích a v zástupném rejstříku
znakem U+2236 RATIO `∶` (`idf:topic-name`), který vypadá stejně; vygenerovaný rejstřík ukazuje `∶`,
takže ho tam hledání textu `:` nenajde. Ověřeno v InDesignu 21.6: znovu vygenerovaná ukázka se otevře.

## Generovat rejstřík nahradí jen příběh označený jako rejstřík InDesignu

InDesign pozná příběh se svým vygenerovaným rejstříkem podle
`Document/Properties/InstanceList/IndexInstanceType/@Story` v `designmap.xml`; bez něj je Nahradit
existující rejstřík neaktivní a zástupný rejstřík nahradit nejde (InDesign 21.6, 2026-12-14). Nastavení
dialogu Generovat rejstřík je `IndexOptions` v `Resources/Preferences.xml`; bez něj InDesign nabídne
vlastní styly Úroveň rejstříku 1–4 a nadpisy rejstříků přijdou o svůj styl. Obojí zjištěno
ve vysázeném dokumentu s rejstříkem vygenerovaným v InDesignu 21.6, uloženém jako IDML. Od 2026-12-14 generátor zapisuje obojí: příběh zástupného rejstříku je instancí
rejstříku (v režimu šablony nahradí instanci šablony, jejíž příběh se vynechá) a `IndexOptions` bere
styly z `idc:indexes`. Ověřeno v InDesignu 21.6 dne 2026-12-14: Nahradit
existující rejstřík je aktivní hned napoprvé a zástupnou sazbu nahradí.
Ve vygenerovaném rejstříku jsou čísla stran prvky `HyperlinkTextSource` s `AlternativeDestination
Type="IndexMarker"` a `Hyperlink` v `designmap.xml`; zástupná sazba se bez nich obejde. Témata 1. úrovně
(rejstříky, `SortOrder` 1–4) spadnou do skupiny symbolů, která má `HeaderType="Nothing"`, takže Včetně
nadpisů oddílů rejstříku nad ně žádný nadpis nepřidá.

## Přepsané objekty vzorových stran v InDesignu 2026

Rámeček dokumentu, který přepisuje objekt vzorové strany, je zapsán v `Page/@OverrideList` jako dvojice
identifikátorů (`OverrideList="<objekt vzoru> <objekt dokumentu> …"`); InDesign 21.6 nezapisuje na
rámeček `OverriddenMasterPageItem`. Rámečky, které InDesign přidá inteligentním přeformátováním, nejsou
přepsáním vůbec. Od 2026-12-14 generátor zapisuje obyčejné rámečky (kopie primárního textového rámečku
vzorové strany) a prázdný `OverrideList`; InDesign je zřetězí a naplní (ověřeno na `ukazka_ADOBE.idml`).

## Výstup IDML není ověřen v InDesignu

Na tomto počítači není InDesign. Pipeline pro TEI a režim šablony IDML byly ověřeny jen strukturálně
(2026-11-28): každý odkaz v `designmap.xml` má svou část, `StoryList` odpovídá příběhům, identifikátory
jsou jedinečné, rámečky odkazují na existující příběhy, vzorové strany, objekty vzorových stran, vrstvy
a styly, rejstříkové značky na existující témata; Morgana 1.9 a Calabash 3.1.0 vytvoří shodné balíčky.
Neověřené předpoklady:

- Atributy `TextPreference` pro inteligentní přeformátování textu (`SmartTextReflow`,
  `AddPages="EndOfStory"`, `LimitToMasterTextFrames`, `PreserveFacingPageSpreads`, `DeleteEmptyPages`)
  jsou převzaty ze skriptovacího DOM InDesignu. InDesign 21.6 text přeformátuje hned po otevření IDML
  (na konec přetékajícího příběhu přidá stránky; 2026-12-14).
- Odhad stran (`idc:pagination`) počítá znaky; výchozí hodnoty (2800 znaků na stranu, poznámky
  s váhou 0,6) jsou odhad pro B5 s písmem 10,5/13 b a nebyly kalibrovány (odhad vznikl pro Minion Pro;
  Libertinus Serif, výchozí od 2026-11-28, sází o něco šířeji). Strany rejstříků počítají každou značku
  jako jedno číslo strany (`index-reference-chars`), což je horní odhad, a k tomu `index-extra-pages` (1)
  za každý rejstřík; pro ukázkové TEI to dává 10 stran rejstříků, kdežto hrubý počet řádků sloupců
  (asi 470 hesel, 2 × 53 řádků 9/11 b na stranu) dává 6 stran plus sloupce zůstávající prázdné před
  každým rejstříkem.
- Výchozí písmo `Libertinus Serif` (SIL OFL 1.1, https://github.com/alerque/libertinus) je uvedeno jen
  názvem (`AppliedFont`, `FontStyle` `Regular`/`Italic`/`Bold`); není vložené, takže musí být nainstalované
  tam, kde se IDML otevírá, jinak InDesign ohlásí chybějící písmo. Názvy řezů nebyly v InDesignu ověřeny.
  Pokrývá všechny znaky TEI kapitol VIII–XV (Latin-1, Latin Extended-A jako `ą ł ż œ ř ů`, `– „ “ † …`,
  nezlomitelná mezera) a má skutečné kapitálky (`Capitalization="SmallCaps"`).
- Se šablonou IDML kopírují textové rámečky dokumentu primární textový rámeček vzorové strany včetně
  `ItemTransform`; spoléhá se na to, že vzorové dvojstrany a dvojstrany dokumentu mají stránky na
  stejných pozicích (dvoustránkové protilehlé dvojstrany, levá stránka na `-PageWidth`).
  Jednostránkové vzorové strany u protilehlých stran nejsou ošetřeny.
- Styly ve skupinách stylů: `idf:style-ref` přijímá `Skupina:Styl` i samotný název; zda InDesign zapisuje
  cestu skupiny do `Name` (`Name="Skupina:Styl"`), nebo jen do `Self`, nebylo ověřeno, proto se hledá
  obojí.

## Vytvořené identifikátory se mohou střetnout se šablonou IDML uloženou z tohoto generátoru

Vytvořené identifikátory (`uP1`, `uTF1`, `uSp1`, `uStSec1`, `uStMarg1`, `uPageRef1`, `uSection1`,
`uIndex…`) obsahují písmena mimo šestnáctkové číslice, takže se nemohou střetnout s identifikátory, které
zapisuje InDesign (`u` + hex). Šablona, která je nezměněným výstupem tohoto generátoru, je obsahuje, ale
jen ve dvojstranách dokumentu, příbězích, oddílu a rejstříku, které se zahazují a nahrazují, takže ke
střetu nedojde (ověřeno s takovou šablonou, 2026-11-28). Šablona, jejíž vzorové dvojstrany tyto
identifikátory používají, by se střetla.

## Morgana při vyhodnocování `p:import` nebere v úvahu `xml:base`

Pipeline vytvořená jinde s `xml:base` ukazujícím na `src/tests/` v Morganě 1.9 přesto selže s
`err:XS0052` (vyhodnocuje `../xproc/idml-library.xpl` vůči umístění souboru); Calabash 3.1.0 `xml:base`
respektuje. Pro ruční spuštění testu v Morganě je třeba extrahovanou pipeline uložit do `src/tests/`
(ověřeno 2026-11-28).

## Rozbalené části si ponechají `xmlns:xidml`

`p:unwrap` prvku `xidml:part` ponechá novému kořeni jmenný prostor `xidml` v rozsahu platnosti, takže
každá XML část v ZIPu deklarovala (nepoužitý) `xmlns:xidml` (36 z 36 částí
`result/sablona_edice_B5.idml` před 2026-11-28), i části převzaté ze šablony IDML s
`copy-namespaces="no"`. Od 2026-11-28 ho `xidml:package-parts` odstraňuje krokem
`<p:namespace-delete prefixes="xidml"/>` hned po rozbalení, jako poslední změnou před serializací.
Každý nový obalový jmenný prostor kolem částí potřebuje totéž.

## Prázdnou volitelnou volbu typu URI nepředávat šablonou hodnoty atributu

`debug-path="{$debug-path}"` udělá z prázdné sekvence `""`; Calabash 3.1.0 převede `""` na `xs:anyURI`
vyhodnocením vůči base URI, tj. adresáři pipeline, takže `debug-path` byl `…/src/xproc/` a každý běh
Calabashe bez `debug-path` zapsal `xidml-input.xml`, `xidml-package.xml`, `xidml-manifest.xml`
(a `ict-content.xml`) do `src/xproc/` (Morgana ne). Opraveno 2026-11-28 předáním volby jako
`<p:with-option name="debug-path" select="$debug-path"/>`, které zachová prázdnou sekvenci. Stejně
postupujte u každé další volitelné volby `xs:anyURI?`.

## Ukotvené objekty vztažené ke hřbetu: nastavení popisuje levou stranu, posun míří ven

S `AnchoredObjectSetting SpineRelative="true"` InDesign použije vodorovné nastavení (`AnchorPoint`,
`HorizontalAlignment`, `AnchorXoffset`) tak, jak je zapsané, na levé (sudé) straně a na pravé (liché)
straně ho zrcadlí. Marginálie byly nejprve zapsané pro pravou stranu (`TopLeftAnchor`, `RightAlign`,
posun `+gap`) a po otevření v InDesignu všechny skončily na vnitřním okraji, přes hřbet, a překrývaly se
s marginálemi protější strany (nahlásil uživatel, 2026-11-28).

Kladný `AnchorXoffset` posouvá rámeček od okraje, ke kterému je zarovnán, směrem ven: při `LeftAlign`
doleva, při `RightAlign` doprava (na levé straně; na pravé zrcadlově). Druhý pokus (`TopRightAnchor`,
`LeftAlign`, posun `-gap`) umístil marginálie na vnější okraj, ale o mezeru do textu na obou stranách.
Funkční nastavení je `TopRightAnchor`, `LeftAlign`, posun `+gap`; `PinPosition="true"` drží rámečky
v horní a dolní hranici sloupce. Obě pravidla jsou odvozena ze snímků obrazovky obou pokusů od uživatele
(čtyři případy, všechny s nimi v souladu); výsledné nastavení zatím v InDesignu ověřeno nebylo.

Ukotvené objekty se navzájem nevyhýbají: dlouhé marginálie ukotvené na stejném nebo sousedních řádcích
jedné strany se překrývají. Kde se řádky zalomí, ví jen InDesign, takže generátor tomu zabránit nemůže;
`src/indesign/fix-marginalia-overlaps.jsx` posune překrývající se marginálie po sazbě dolů (viz dále).

## `fix-marginalia-overlaps.jsx` není vyzkoušený

Skript pro InDesign vznikl bez InDesignu (2026-11-28), zkontrolovaný jen parserem JavaScriptu.
Předpoklady: `Story.textFrames` vrací textové rámečky ukotvené v příběhu, `TextFrame.parentPage` je
`null` u rámečku v přesahujícím textu, změněný `anchorYoffset` se hned projeví v `geometricBounds`.
Zda větší `anchorYoffset` posouvá rámeček dolů, není známo (vodorovný posun se choval nečekaně, viz
výše), proto skript pohyb kontroluje a při posunu nahoru znaménko obrátí. Původní posun každé marginálie
uloží do štítku `xidml-anchor-y0` a při každém spuštění ho obnoví. Název stylu objektu je zapsán jako
`Margin\u00E1lie`, protože kódování, ve kterém ExtendScript čte soubor bez BOM, závisí na systému.

## Rámečky marginálií na vnitřním okraji nejsou ověřené v InDesignu

`idc:marginalia side="inside"` (čísla stran tisku z roku 1687) ukotvuje rámečky s `TopLeftAnchor`,
`RightAlign` a kladným posunem: to je první nastavení zkoušené pro marginálie, které je umístilo na
vnitřní okraj na obou stranách (snímky uživatele, 2026-11-28). Samotné nové rámečky zatím v InDesignu
vidět nebyly. `src/indesign/fix-marginalia-overlaps.jsx` zpracovává jen rámečky stylu objektu
`Marginálie`, takže rámečky s čísly stran (`Marginálie – vnitřní okraj`) nechává na místě.

## Jména v TEI odkazují do `standOff` přes `@key` a jména v textu mají také `@xml:id`

V `src/content/tei-balbin/miscellanea-decas-ii-liber-i-00-19.full.xml` odkazují jména v textu na entity ve `standOff`
(`person`, `personGrp`, `place`, `org`) přes `@key="wikidata-Q868"` (holé `@xml:id`), ne přes
`@ref="#…"`; `balbin-to-content.xsl` čte obojí. Jména v textu mají vlastní `@xml:id`
(`per.div-00.p-01.01`), takže `id()` by mohlo najít je místo entity; šablona používá klíč omezený na
`standOff`. Jméno může odkazovat na entitu jiného druhu (`orgName` na `place`), proto se počítá
kterékoli jméno entity. Dva odkazy v ukázce se nerozřeší (`wikidata-Q136259666`,
`wikidata-Q31175757`); heslem zůstane text jména (ověřeno 2026-11-29).

## Ukázkové TEI nejsou ve vzdáleném repozitáři

`src/content/tei-balbin/` (ukázkové TEI a seznamy entit) je uvedena v `.gitignore` (požadavek
uživatele, 2026-11-29). Čerstvému klonu proto chybí výchozí `source` pipeline
`xproc/create-idml-document.xpl` i vstup testů TEI v `src/tests/`
(`xidml-create-document.xml`, `xidml-idml-template.xml`, `xidml-convert-content-index-marks*.xml`):
selžou na chybějícím souboru, dokud se ukázky do složky nezkopírují.

## Odsazení nesmí zasáhnout `Content`

Se zapnutým `indent` by Saxon odsadil před instrukcí pro zpracování, kterou element začíná, takže
`<Content><?ACE 4?></Content>` (číslo poznámky) a `<Content><?ACE 18?></Content>` (číslo strany) by
dostaly konec řádku a mezery, které InDesign čte jako text. Serializace částí proto nastavuje
`suppress-indentation` na `Content` (oba procesory přijmou v mapě `QName('', 'Content')`). Bílé znaky mezi
ostatními elementy příběhu InDesign ignoruje (jeho vlastní export IDML je odsazený), ale odsazené IDML tu
v InDesignu otevřené nebylo (na tomto počítači InDesign není).

## Textové dokumenty se v `p:wrap-sequence` slijí

Zabalením několika textových dokumentů (např. částí načtených krokem `p:unarchive` jako `text/plain`)
do jednoho `p:wrap-sequence` vznikne element s jediným textovým uzlem: sousední textové uzly se spojí.
Nejdřív je třeba obalit každý dokument zvlášť (`p:for-each` + `p:wrap-sequence`), jako to dělá
`tests/xidml-indent.xml`. Stejně jako `p:archive-manifest` potřebuje i `p:unarchive` nad ZIPem z
`p:archive` atribut `relative-to` (jinak `err:XC0120`).

## Schematron uplatní ve vzoru jen první vyhovující pravidlo

V `schematron/xidml-input.sch` stálo pravidlo pro délky (`idc:document | idc:margins | idc:marginalia |
idc:baseline-grid`) ve stejném vzoru před pravidlem pro `idc:marginalia`, takže kontroly marginálií
(odstavcový styl, styl objektu, `@side`, jedinečné identifikátory) se nikdy neprováděly (zjištěno
2026-11-29). Pravidla pro prvky, na které už míří jiné pravidlo vzoru, patří do samostatného vzoru
(`config-values`).

## Obsah vygenerovaný v InDesignu značku strany vrátí

`idc:toc/idc:exclude` platí jen pro zástupný obsah, který zapisuje generátor. Obsah vygenerovaný
v InDesignu (Rozvržení › Obsah) kopíruje celý text odstavce nadpisu včetně značky strany `‖` ve znakovém
stylu `Značka strany předlohy`; styly obsahu InDesignu neumějí vynechat text podle znakového stylu. Po
vygenerování je třeba značky z příběhu obsahu odstranit, např. Najít/Změnit (GREP `‖\s*` jen v tomto
příběhu). V InDesignu neověřeno.

## DesignCraft nepřidává stránky přetékajícímu příběhu

IDML nastavuje inteligentní přeformátování textu InDesignu (`idc:pagination/@smart-reflow`: přidat
stránky na konec přetékajícího příběhu, odstranit prázdné stránky), ale PDF vyexportované z DesignCraftu
(2026-11-29) ořízlo kapitolu tam, kde skončily její odhadnuté strany. Proto jsou ve výchozím stavu všechny
kapitoly jedním příběhem (`chapter-start="continue"`): přetéct může jen konec textu a chybu zachytí
rezervní strany (`reserve`) vzorové strany textu; prázdné rezervní strany na konci je tam nutné smazat
ručně. Zda DesignCraft respektuje `StartParagraph="NextPage"` ve zřetězených rámečcích, ověřeno nebylo.
Odhad stran počítá `NextOddPage` a `NextEvenPage` stejně jako `NextPage` (případnou prázdnou stranu před
nimi nepočítá).

## DesignCraft respektuje zalomení strany na začátku příběhu

Odstavcový styl se `StartParagraph="NextPage"` (nebo jiným zalomením strany) na samém začátku příběhu
InDesign ignoruje, DesignCraft ale přesune text do dalšího rámečku a první stranu nechá prázdnou (viděno
2026-11-29 u stylu `Kapitola` na začátku oddílu každé kapitoly). Generátor proto u prvního odstavce
každého příběhu oddílu, jehož styl zalamuje stranu, zapíše `StartParagraph="Anywhere"`
(`idf:no-page-break`); oddíl začíná na nové straně tak jako tak (`@start="recto"` si prázdnou sudou stranu
vloží sám).

## Aktualizace archivu krokem `p:archive` přehází v Morganě pořadí

`p:archive` umí aktualizovat existující archiv (port `archive`: položky uvedené v manifestu se nahradí,
ostatní zůstanou). XML Calabash 3.1.0 pořadí položek zachová, Morgana 1.9 ne: nahrazená položka se dostala
na začátek a `mimetype` doprostřed (vyzkoušeno 2026-11-29), což IDML rozbije. Proto
`xidml:add-nonbreaking-spaces` sestaví celý archiv znovu s vlastním manifestem vstupu
(`p:archive-manifest`, který v obou procesorech vypíše položky v pořadí archivu i s `method`), zúženým na
`name`, `href` a `method`; položky, které nemění, rozbalí jako `application/octet-stream`, takže se
zkopírují bajt po bajtu.

## Pevné mezery závisejí na jazyku nastaveném v IDML

`xidml:add-nonbreaking-spaces` mění jen text, jehož `AppliedLanguage` je v `languages`. Generátor nastavuje
jazyk jen u `$ID/NormalParagraphStyle` (`idc:document/@language`, výchozí `$ID/Czech`) a
`balbin-to-content.xsl` `xml:lang` nepřenáší, takže v IDML z tohoto generátoru se za český považuje
všechen text včetně latinských citátů (`a`, `o` jsou i latinská slova). Chcete-li latinu vynechat, dejte
jejím stylům v konfiguraci `AppliedLanguage="$ID/Latin"`. V InDesignu neověřeno: zda InDesign v IDML,
které uloží, používá pro češtinu právě `$ID/Czech` (generátor zapisuje tuto hodnotu). Atributy se nemění
nikdy, takže názvy hesel v `PageReference/@ReferencedTopic` si ponechají obyčejné mezery a dál odpovídají
heslům v `designmap.xml`.
