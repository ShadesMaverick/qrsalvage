# Veröffentlichung eines Releases

Diese Checkliste beschreibt die externen Schritte einer Veröffentlichung. Sie führt keinen davon
automatisch aus.

## Voraussetzungen

- Der Release-Branch ist sauber und enthält ausschließlich die beabsichtigten Änderungen.
- Die vollständige Verifikation einschließlich Tests, Lint und Typprüfung ist erfolgreich.
- Für Änderungen am Wiederherstellungspfad liegt nachvollziehbare Benchmark-Evidenz vor.
- GitHub ordnet den Release-Commit dem vorgesehenen Konto zu. Ein `[verified]` im
  Commit-Betreff ist nur Text und keine Signatur.
- Bestehende historische Commits bleiben unverändert; diese Checkliste verlangt weder ihr
  Umschreiben noch eine nachträgliche Signatur.

## Reihenfolge

1. Die nächste Version festlegen und in `pyproject.toml` eintragen.
2. Die vollständige Verifikation erneut ausführen.
3. Einen signierten Tag im Format `vX.Y.Z` erstellen (`git tag -s vX.Y.Z`).
4. Branch und Tag zu Forgejo pushen (`git push origin main vX.Y.Z`). Forgejo Actions prüft den
   Tag-Commit vollständig mit `verify.ps1` und veröffentlicht erst danach Branch und Tag auf
   GitHub. Direkt zu GitHub wird nicht gepusht.
5. Auf GitHub Folgendes prüfen:
   - GitHub ordnet den Release-Commit dem vorgesehenen Konto zu.
   - GitHub erkennt die Signatur des Release-Tags an.
6. Einen GitHub Release erstellen und Wheel sowie Source Distribution anhängen.
7. Exakt dieselben Artefakte auf PyPI veröffentlichen.
8. Die Installation in einer frischen Umgebung prüfen.
9. Erst nach erfolgreicher Installation die README auf `pip install qrsalvage` umstellen.

## GitHub-Einstellungen

- `main` und die Release-Tags auf GitHub schreibt nur Forgejo Actions, mit einem Deploy-Key und
  erst nach erfolgreicher Prüfung. Änderungen kommen über Forgejo, nicht über Pull Requests auf
  GitHub — ein Merge dort würde die nächste Veröffentlichung anhalten.
- Ein Ruleset verbietet Force-Pushes und das Löschen von `main` und von `v*`-Tags.

## Abbruch

Wenn ein Artefakt-Digest abweicht, eine frische Installation fehlschlägt, eine Signatur nicht
anerkannt wird oder eine CI-Prüfung fehlschlägt, wird der nächste Veröffentlichungskanal nicht
bedient. PyPI wird bis zur vollständigen Klärung nicht beworben.
