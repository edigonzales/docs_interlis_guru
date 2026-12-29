# docs.interlis.guru

Das Benutzerhandbuch wird in zwei Fassungen veröffentlicht. `ili23` ist die
Standardversion für INTERLIS 2.3. Auf `ili24` werden die weiteren Phasen der
INTERLIS-2.4-Migration bearbeitet und nach Prüfung committed.

## Lokale Vorschau

Für die Entwicklung liegen Handbuch, Portal, Thoth, interlis-web und
interlis-lab-web-component nebeneinander. Java 25 und Node 24 verwenden.
Nach dem ersten Checkout die Browserdistribution bauen und die npm-Abhängigkeiten
des Labs installieren. Bei Änderungen an den Komponenten `./scripts/prepare-local.sh`
erneut ausführen. Änderungen am Handbuch erkennt der laufende Server.

Aus `docs_interlis_guru` starten:

```sh
git -C ../doc-interlis-userhb switch ili24
(cd ../interlis-web && npm ci --prefix interlis-wasm-teavm && ./gradlew "-PnodeExecutable=$(command -v node)" prepareBrowserHarness)
(cd ../interlis-lab-web-component && npm ci)
./scripts/prepare-local.sh
if [ ! -d .thoth/cache-local/repos/userhb/.git ]; then
  git clone "$(cd ../doc-interlis-userhb && pwd)" \
    .thoth/cache-local/repos/userhb
fi
set -- ../thoth/thoth-biblios/build/libs/*-all.jar
if [ "$#" -ne 1 ] || [ ! -f "$1" ]; then
  echo "Genau ein gebautes Biblios-JAR wird benötigt." >&2
else
  java -Dthoth.work.dir=.thoth/cache-local -jar "$1" serve \
    --config biblios.local.yml \
    --use-local-working-tree \
    --port 8091
fi
```

- [INTERLIS 2.4 (Entwurf)](http://localhost:8091/userhb/ili24/)
- [INTERLIS 2.3](http://localhost:8091/userhb/ili23/)

`biblios.local.yml` liest für den ausgecheckten Branch `ili24` den lokalen
Arbeitsstand einschliesslich uncommitteter Änderungen. Bei Dateiänderungen
generiert Biblios die Vorschau automatisch neu. Für `ili23` verwendet es
den committed Stand des lokalen Git-Branches. Andere Dokumentationen werden
aus ihren Remote-Repositories geladen.

Der Aufruf initialisiert den Handbuch-Cache einmalig mit einem absoluten
lokalen Pfad. Die verwendete Biblios-Version kann relative lokale URLs beim
erstmaligen Git-Klonen nicht selbst auflösen. Die Source in der YAML bleibt
relativ zum Konfigurationsverzeichnis.

Der separate Git-Cache liegt unter `.thoth/cache-local/`, damit lokale und
Remote-Quellen unabhängig aufgelöst werden. Die lokale HTML-Ausgabe liegt
unter `site-local/`. PDF und DOCX sind in
dieser Konfiguration deaktiviert. Zum Beenden des Servers `Ctrl+C` drücken.
Ist Port 8091 belegt, im Aufruf einen freien Port einsetzen.

## Handbuch lokal exportieren

Die lokalen Exporte benötigen Java 25, Python ab 3.9 und den aktuellen
Biblios-Build mit den Word-Formatvorlagen. Das bisherige Portalpaket
enthält diese Erweiterungen noch nicht. Im Portalverzeichnis ausführen.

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

Die Fassung 2.3 behält ihre 67 Rasterbilder, die 16 Tipps und die
ursprünglichen Autorenangaben. Das XML-Beispiel zählt als Abbildung 67.
Die drei Karten in 2.4 entsprechen einem einzelnen Rasterbild in 2.3.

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

`biblios.yml` lädt veröffentlichte Commits von den Remote-Repositories.
Nach dem Ermitteln der JAR-Datei wie oben können folgende Befehle verwendet
werden. `BIBLIOS_JAR` bezeichnet den Pfad zur tatsächlich gebauten Datei.

```sh
java -jar "$BIBLIOS_JAR" build --config biblios.yml
java -jar "$BIBLIOS_JAR" build --config biblios.yml --format pdf --pdf-version userhb/ili23
java -jar "$BIBLIOS_JAR" build --config biblios.yml --format docx --docx-version userhb/ili23
```

## Auslieferung der Komponenten

Die Registrierung in `web-components.yml` und die Distribution unter
`components/` entstehen vor dem Website-Build. Das JAR kennt das Aufgabenformat
nicht. Das Portal prüft mit `scripts/check-handbook.mjs` die statischen Handbuchquellen.
Die Lernseite prüft ihre eigenen Aufgaben mit dem Lab-Prüfbefehl.

Für die Freigabe nach der lokalen Vorbereitung und den Browserproben ausführen.

```sh
python3 scripts/release.py ../interlis-lab-web-component ../thoth/thoth-biblios/build/libs
cp components.lock.json ../learn_interlis_guru/
```

Das Archiv unter `build/releases/` enthält das getestete Biblios-JAR, die
Prüfskripte und Browserdateien samt Lizenzen. Die Sperrdatei hält Versionen und
SHA-256-Prüfsummen fest. Das Archiv vor dem Deployment beider Websites unter
dem ausgegebenen Dateinamen dauerhaft bereitstellen und in beiden CI-Projekten
`COMPONENT_RELEASE_BASE` auf das HTTPS-Verzeichnis setzen. Die Sperrdateien
gemeinsam aktualisieren. Die Websites brauchen dann keine lokalen Werkzeugquellen.

```sh
./scripts/install.sh /pfad/zum/archiv.tar.gz
java -jar build/biblios.jar build --config biblios.yml
```

Ohne Argument lädt der Installer das gesperrte Archiv aus der konfigurierten
Ablage. Der Browser benötigt nur die fertige statische Website.
Bei einem Rückwechsel die vorherige Website vollständig wiederherstellen.
Für einen Neubau von P2 gehören Portal fad0af1, Handbuch 5373c40, Lernseiten
7da9478, Thoth 3bbdd92, Lab d4cac8e und interlis-web 477cd34 zusammen.
Server und Publikationspakete mit demselben Katalogformat verwenden.
