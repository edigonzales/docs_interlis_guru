# docs.interlis.guru

Das Portal öffnet standardmässig `ILI 2.4 (Entwurf)` vom Branch `ili24`.
Die bisherige Fassung `ILI 2.3` bleibt über die Versionsauswahl erreichbar.
Portaländerungen erfolgen auf `main` in diesem Repository.

## Lokale Vorschau

Für die Vorschau genügen das Portal und das benachbarte Handbuch,
Java 25, Python ab 3.9 und curl. Im Portalverzeichnis ausführen.

```sh
git -C ../doc-interlis-userhb switch ili24
./scripts/install.sh
java -Dthoth.work.dir=.thoth/cache-local -jar build/biblios.jar serve \
  --config biblios.local.yml --use-local-working-tree --port 8091
```

- [INTERLIS 2.4 (Entwurf)](http://localhost:8091/userhb/ili24/)
- [INTERLIS 2.3](http://localhost:8091/userhb/ili23/)

`biblios.local.yml` liest für den ausgecheckten Branch `ili24` den lokalen
Arbeitsstand einschliesslich uncommitteter Änderungen. Bei Dateiänderungen
generiert Biblios die Vorschau automatisch neu. Für `ili23` verwendet es
den committed Stand des lokalen Git-Branches. Andere Dokumentationen werden
aus ihren Remote-Repositories geladen.

Der separate Git-Cache liegt unter `.thoth/cache-local/`, damit lokale und
Remote-Quellen unabhängig aufgelöst werden. Die lokale HTML-Ausgabe liegt
unter `site-local/`. PDF und DOCX sind in
dieser Konfiguration deaktiviert. Zum Beenden des Servers `Ctrl+C` drücken.
Ist Port 8091 belegt, im Aufruf einen freien Port einsetzen.

## Handbuch lokal exportieren

Die lokalen Exporte benötigen Java 25, Python ab 3.9 und den aktuellen
Biblios-Build mit den Word-Formatvorlagen. Standard ist das mit
`./scripts/install.sh` geladene JAR. Für einen lokalen Thoth-Build ausführen.

```sh
(cd ../thoth && ./gradlew :thoth-biblios:fatJar)
set -- ../thoth/thoth-biblios/build/libs/*-all.jar
export BIBLIOS_JAR="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
./scripts/export-handbook.sh both all
```

Der erste Parameter wählt `pdf`, `docx` oder `both`, der zweite `ili23`,
`ili24` oder `all`. Ohne Parameter entsteht wie bisher das PDF von 2.4.

- `./scripts/export-handbook.sh docx` verwendet den ausgecheckten Branch
  `ili24` samt lokalen Änderungen im benachbarten `doc-interlis-userhb`.
- `./scripts/export-handbook.sh both ili23` baut den lokalen Commit von `ili23`.
- `./scripts/export-handbook.sh both all` baut die beiden lokalen Branches
  aus temporären Klonen. Beide Branches müssen lokal vorhanden sein.
  Uncommittete Änderungen im Handbuch bleiben bei diesem Vergleich aussen vor.

Der Arbeitsbranch und die HTML-Vorschau bleiben unverändert. Beide Ausgaben
verwenden die Vorlagen aus `biblios.yml`. Auf dem PDF-Titel stehen Datum
und kurze Git-ID der letzten Änderung unter `docs/`. Bei lokalen Änderungen
an 2.4 erscheint zusätzlich «lokale Änderungen».

Die Dateien liegen unter `build/handbook-<format>/userhb/<branch>/` und
heissen zum Beispiel `userhb-ili23.pdf` oder `userhb-ili24.docx`. Erst
wenn alle angeforderten Exporte erfolgreich sind, ersetzt das Skript
die betreffenden Dateien. Die übrigen Exporte bleiben erhalten.

Die Titelseiten von PDF und DOCX zeigen in beiden Fassungen keine Autoren.
Die Autorenangaben im Vorwort bleiben erhalten.

Die Fassung 2.3 behält ihre 67 Rasterbilder, die 16 Tipps und die
ursprünglichen Autorenangaben. Das XML-Beispiel zählt als Abbildung 67.
Die drei Karten in 2.4 entsprechen einem einzelnen Rasterbild in 2.3.

### Schrift und Massstab im Handbuch-PDF prüfen

Beide Versionen verwenden JetBrains Mono für Inline-Code und Codeblöcke.
Die Vorlage unter `pdf/userhb/` bringt die Schriften mit. In der Ausgabe
2.4 verwenden auch die Attribute in den UML-Diagrammen JetBrains Mono.
Die Rasterbilder der Ausgabe 2.3 behalten ihre ursprüngliche Beschriftung.

Für die Prüfung mit lokalen Änderungen in 2.4 die Exporte einzeln bauen.
Die Prüfung benötigt PyMuPDF wie die ausführliche lokale Downloadprüfung.

```sh
./scripts/export-handbook.sh pdf ili23
./scripts/export-handbook.sh pdf ili24
python3 scripts/check-handbook-pdf.py
```

Die Prüfung sucht die Abbildungen anhand ihrer Legenden und misst die
Klassenkästen und Schriften direkt im PDF. So fallen auch Abweichungen
auf, die erst beim Einbetten der SVGs entstehen.

### Ausgangsbefund zu INTERLIS 2.4

Mit dem Portalpaket `biblios-b515e10c870ecfcc.tar.gz` (Biblios 0.0.1-SNAPSHOT)
und dem Handbuchstand `4da7ce3` scheiterten beide Erstläufe.

- PDF brach beim Hinweissymbol `fas-circle-info` ab. Das Handbuch verwendet
  jetzt die Vorlage unter `pdf/userhb/` mit textlichen Hinweisen und Randlinie.
  Sie basiert auf dem IQL-Theme aus `interlis-explorer/docs/iql/pdf/`.
  Die Schriftlizenzen liegen neben den Schriften.
- DOCX brach früher bei der ersten freistehenden Überschrift ab. Der lokale
  Biblios-Build unterstützt diese Überschriften und gruppierte Abbildungen.

### Word-Ausgabe für INTERLIS 2.4

Die [Word-Vorlage](docx/userhb.docx) enthält die Absatz- und Tabellenformate
sowie die Fusszeile. Sie verwendet Georgia, Arial und Courier New. Die
Formatvorlagen in der Referenzdatei bearbeiten und ihre IDs beibehalten.
Biblios ersetzt den Dokumentinhalt beim Export. Das Inhaltsverzeichnis zeigt
zunächst anklickbare Kapitel und Unterkapitel. Nach der Feldaktualisierung
berechnet das Office-Programm die Seitenzahlen.

**Prüfstand der Ausgabe mit Handbuchstand `8fbd249`**

Alle 138 Überschriften und 68 Legenden wurden mit den eingebundenen Quellen
und der PDF-Ausgabe abgeglichen. Die 68 Abbildungsanker sind vorhanden.
Die Tabellen 7–10, die Kombination aus Diagramm und Code in 26–28,
die drei Karten in 36 und das XML in 67 bleiben bearbeitbar bzw. einzeln
auswählbar. Die Bilder 33 und 42 verwenden wegen der SVG-Beschneidung
in Nextcloud Office ausschliesslich die hochauflösende PNG-Darstellung.

**Offene Prüfung in Microsoft Word**

Auf einer Kopie vor Abbildung 36 eine zusätzliche nummerierte Abbildung
einfügen und einen Querverweis auf die drei Karten anlegen. Im Original
gibt es keinen solchen Verweis. Alle Felder und das Inhaltsverzeichnis
aktualisieren, speichern und erneut öffnen. Die Legende und der Verweis
müssen beide «Abbildung 37» zeigen. In Nextcloud Office wurde die Legende
zu 37 und das Inhaltsverzeichnis erhielt Seitenzahlen. Der Testverweis
blieb auch nach erneutem Öffnen und Aktualisieren bei 36. Für die
Word-Prüfung deshalb von der frisch erzeugten DOCX-Datei ausgehen.

## Veröffentlichung und Exporte

Der manuell gestartete Forgejo-Workflow «Build Biblios Site» lädt das
aktuelle ausführbare Biblios-JAR direkt aus den
[Maven-Metadaten](https://jars.interlis.guru/snapshots/guru/interlis/thoth-biblios/0.0.1-SNAPSHOT/maven-metadata.xml).
Der Installer vergleicht die SHA-256-Prüfsumme mit der Veröffentlichung.
Vor dem Start prüfen, dass der gewünschte Thoth-Build publiziert wurde.
Die Versionswahl erfolgt organisatorisch. Das Portal benötigt weder ein
Komponentenarchiv noch eine Sperrdatei. Die Lernseite wird separat betrieben.

Für einen vollständigen Test in einem frischen Checkout mit Java 25, Node 24
und Python 3.12 in einer virtuellen Umgebung ausführen.

```sh
./scripts/install.sh
git clone --branch ili24 https://codeberg.org/edigonzales/doc-interlis-userhb.git build/handbook
git -C build/handbook branch ili23 origin/ili23
./scripts/build-site.sh
python3 -m pip install --only-binary=:all: pymupdf==1.26.5
python3 scripts/check-downloads.py site
```

Der Build erzeugt HTML für alle Quellen sowie PDF und DOCX ausschliesslich
für `userhb/ili23` und `userhb/ili24`. Beide Branches kommen aus demselben
Klon. Vor dem Deployment prüft die CI nur, ob die vier Downloads
verlinkt und die Dateien vorhanden und nicht leer sind.
Die ausführliche lokale Prüfung vergleicht Downloadlinks, Titelseiten und
PDF-Revisionsangaben mit diesem Stand. Bei einem Fehler vor dem Deployment
bleibt das bisherige Portal online. Nach dem Deployment dieselbe Prüfung
mit `python3 scripts/check-downloads.py https://docs.interlis.guru` ausführen.
Bei einem bestätigten Auslieferungsfehler die letzte funktionierende
Portalausgabe über Codeberg Pages erneut bereitstellen.

## GitHub Pages

Der Workflow `Build and deploy Biblios site` baut bei einem Push auf
`main` oder manuell die Website und veröffentlicht das geprüfte
`site/`-Verzeichnis über GitHub Pages. Die Testadresse lautet
https://edigonzales.github.io/docs_interlis_guru/ . Die Domain
`docs.interlis.guru` bleibt vorerst bei Codeberg.

Biblios lädt das veröffentlichte Thoth-Snapshot-JAR über
`scripts/install.sh`. Die Handbücher kommen von GitHub. Bei einer
späteren Domainumstellung müssen Biblios-URL, Pages-Einstellungen und DNS
gemeinsam angepasst werden.
