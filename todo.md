## refhb
- Example 2 ??
- Bei Examples wird der Codeblock centered -> anschauen und grösseres Padding, das nicht mehr da sein sollte. -> Vgl. geostandards und PDF.
- xref
- Anführungszeichen
- Unterkapitel im TOC


## thoth-biblios
- Schriften.css umstellen (analog jetbrains mono)
- Grautöne...

:root {
  /* Neutral Gray Scale */
  --ng-0:   #FAFAFA; /* page background */
  --ng-50:  #F5F5F5; /* subtle surfaces */
  --ng-100: #E5E5E5; /* cards/panels */
  --ng-200: #D4D4D4; /* borders/dividers */
  --ng-300: #A3A3A3; /* muted text/icons */
  --ng-400: #737373; /* secondary text */
  --ng-500: #525252; /* body text */
  --ng-600: #404040; /* strong text */
  --ng-700: #262626; /* headings */

  /* Accent bleibt separat */
  --accent-500: #2563EB;
  --accent-100: #DBEAFE;
}

Body/Page: --ng-0
TOC Hintergrund: --ng-50
TOC Hover: --ng-100
TOC Active: --accent-100 + Text --accent-500
Content-Panel: --ng-50 (ruhig) oder --ng-100 (stärker)
Borders/Trenner: --ng-200
Fließtext: --ng-500
Überschriften: --ng-700
