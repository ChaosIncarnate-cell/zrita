# Zrita

Persoenliche Android-Variante von [Krita](https://krita.org) (GPL-3.0), Basis: Krita `v6.0.5.1` (Android 5.3.5.1).

Aenderungen (siehe `zrita.patch`):
- Neue Bilder werden bei "Speichern" ohne Dateidialog nach `Documents/Krita Projekte` gespeichert,
  Name `Illustration JJJJMMTT.kra` (bei Bedarf ` 2`, ` 3` ...).
- App-Name "Zrita", blaues Icon, Paketname `org.krita.zrita` (laeuft neben Krita).

Gebaut wird per GitHub Actions im offiziellen KDE-Android-Bauimage. Die fertige APK liegt als Artefakt `zrita-apk` am Workflow-Lauf.

Krita ist Software der KDE-Community und steht unter GPL-3.0; diese Variante ebenso.