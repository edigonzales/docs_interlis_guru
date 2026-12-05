# docs.interlis.guru

Das Benutzerhandbuch wird in zwei Fassungen veröffentlicht. `ili23` ist die
Standardversion für INTERLIS 2.3. Auf `ili24` werden die weiteren Phasen der
INTERLIS-2.4-Migration bearbeitet und nach Prüfung committed.

## Lokale Vorschau

Die drei Repositories `docs_interlis_guru`, `doc-interlis-userhb` und `thoth`
liegen nebeneinander. Das Biblios-JAR wird bei Bedarf in `thoth` mit
`./gradlew :thoth-biblios:build` gebaut.

Aus `docs_interlis_guru` starten:

```sh
git -C ../doc-interlis-userhb switch ili24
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

## Veröffentlichung und Exporte

`biblios.yml` lädt veröffentlichte Commits von den Remote-Repositories.
Nach dem Ermitteln der JAR-Datei wie oben können folgende Befehle verwendet
werden. `BIBLIOS_JAR` bezeichnet den Pfad zur tatsächlich gebauten Datei.

```sh
java -jar "$BIBLIOS_JAR" build --config biblios.yml
java -jar "$BIBLIOS_JAR" build --config biblios.yml --format pdf --pdf-version userhb/ili23
java -jar "$BIBLIOS_JAR" build --config biblios.yml --format docx --docx-version userhb/ili23
```
