# docs.interlis.guru

```
java -jar /Users/stefan/sources/thoth/thoth-biblios/build/libs/thoth-biblios-0.0.1-all.jar serve \
--config ./biblios.yml \
--port 8091
```

```
java -jar /Users/stefan/sources/thoth/thoth-biblios/build/libs/thoth-biblios-0.0.1-SNAPSHOT-all.jar serve \
--config ./biblios.yml \
--port 8091 \
--use-local-working-tree
```

```
java -jar /Users/stefan/sources/thoth/thoth-biblios/build/libs/thoth-biblios-0.0.1-SNAPSHOT-all.jar build \
--config ./biblios.yml \
--format pdf 
```

```
java -jar /Users/stefan/sources/thoth/thoth-biblios/build/libs/thoth-biblios-0.0.1-SNAPSHOT-all.jar build \
--config ./biblios.yml \
--format pdf \
--pdf-version userhb/main
```

```
java -jar /Users/stefan/sources/thoth/thoth-biblios/build/libs/thoth-biblios-0.0.1-SNAPSHOT-all.jar build \
--config ./biblios.yml \
--format docx \
--docx-version userhb/main
```