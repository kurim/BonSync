# Changelog

Alle nennenswerten Änderungen an BonSync stehen in dieser Datei.

Das Format folgt [Keep a Changelog](https://keepachangelog.com/de/1.1.0/), die Versionierung
[Calendar Versioning](https://calver.org/) (`JJJJ.MM.PATCH`, ältere Releases bis 0.4.0 noch SemVer). Ein gepushter Tag `vJJJJ.MM.PATCH` erzeugt automatisch
ein GitHub-Release, dessen Text der passende Abschnitt `## [JJJJ.MM.PATCH]` aus dieser Datei ist
(siehe `.github/workflows/docker.yml`, Job `release`). Vor dem Taggen also den Abschnitt
`[Unreleased]` in eine Versionsnummer mit Datum umbenennen.

## [Unreleased]

## [2026.12.0] - 2026-12-14

### Fixed

- Docker: Das Image lässt sich wieder für arm64 bauen. Chromium (für LIDL-Beleg-PDFs) kommt jetzt aus den Debian-Paketen statt aus `playwright install`, das unter QEMU mit „Illegal instruction“ abstürzte. BonSync startet es über `CHROMIUM_PATH=/usr/bin/chromium`.

### Security

- Abhängigkeit `ws` auf 8.23.1 aktualisiert (GHSA-37g9-w4hg-h9qr).

### Changed

- Docker-Image auf Node.js 26.15.0 angehoben (davor 26.13.0).
- Abhängigkeiten aktualisiert (u. a. SvelteKit 3.5, Svelte 5.60, Vite 8.4, `mqtt` 5.17.0, Playwright 1.66.0 sowie die Schriften Inter, Manrope und JetBrains Mono).

## [2026.11.2] - 2026-11-14

### Fixed

- REWE: Shop-in-Shop-Belege (Konzessionär): zweite Steuerzeile wird als Konzessionär (z. B. X01) beschriftet, und die USt-ID des Händlers wird nicht mehr von der des Konzessionärs überschrieben.

## [2026.11.1] - 2026-11-14

### Fixed

- Beleg-Detailseite: Fehler `each_key_duplicate` (Fehler 500), wenn ein Beleg mehrere Steuerzeilen mit gleichem Steuercode enthält (z. B. REWE).

## [2026.11.0] - 2026-11-14

Ab diesem Release gilt CalVer statt SemVer.

### Fixed

- Svelte-Fehler `each_key_duplicate`: Listen mit nicht eindeutigen Schlüsseln verwenden jetzt den Index als Key.

### Security

- Docker-Image auf Node.js 26.13.0 angehoben (davor 26.12.1 wegen der Security-Releases vom Oktober 2026).
- Abhängigkeit `ip-address` aktualisiert (GHSA-rxp7-6hxx-x8q5).

### Changed

- Abhängigkeiten aktualisiert (u.a. `pdfjs-dist` 6.5.438, `mqtt` 5.16.1, Playwright 1.65.0 und weitere Dev-Abhängigkeiten).

## [0.4.0] - 2026-10-12

### Added

- Kassenzettel: „Beleg fotografieren“ auf der Kassenzettel-Seite. Foto mit der Kamera aufnehmen oder aus der Galerie wählen, der Text wird lokal auf dem Server per Tesseract erkannt (kein Cloud-Dienst, kein Schlüssel). Markt, Datum, Summe und Artikel werden vor dem Speichern zur Kontrolle und Korrektur angezeigt. Der Händler wird aus dem Bon erkannt und dem passenden Modul zugeordnet (z.B. dm), sonst erscheint der Beleg unter „Sonstige“; auch Anschrift, Mengenzeilen („4x 0,95“) und Steuerklassen werden gelesen. Das Foto wird vor der Erkennung auf den hellen Bon zugeschnitten. Das Docker-Image enthält dafür `tesseract-ocr` mit deutschen Sprachdaten; ohne Docker muss Tesseract (Sprache `deu`) selbst installiert sein.

## [0.3.0] - 2026-10-05

### Added

- Deals für mich: „Preis überwachen“ je Produkt. Eigene Produktseite mit Preisverlauf je Markt und Schalter zum Überwachen, dazu eine Liste der überwachten Produkte. Der Angebotspreis wird ab jetzt bei jedem Abruf pro Markt und Tag festgehalten; der Verlauf füllt sich ab dem nächsten Abruf.
- Angebote / Deals für mich: einzelne Produkte lassen sich dauerhaft ausblenden; über „Ausgeblendete anzeigen“ erscheinen sie abgeblendet und können wieder eingeblendet werden.
- Angebote: Kategorienfilter. Die Kategorien kommen vom Anbieter (Modul-Feld `category` am Angebot); Module ohne Kategorien zeigen keinen Filter.

### Fixed

- Angebote / Deals für mich: inhaltsgleiche Angebote erscheinen nicht mehr doppelt (REWE führt ein Produkt teils in mehreren Kategorien auf).
- Angebote / Deals für mich: der Preis bricht nicht mehr um („1,19“ und „€“ in zwei Zeilen).
- Angebote: Produktbilder werden über den BonSync-Server geladen und zwischengespeichert statt direkt vom Händler-CDN (die Content-Security-Policy erlaubt keine fremden Bild-Hosts, und CDNs sperren Hotlinking). Geladen wird erst beim Anzeigen.
- Angebote: Fehler beim Laden werden jetzt angezeigt (nach dem Hinzufügen eines Marktes und bei „Aktualisieren“), inklusive Anzahl der geladenen Angebote je Händler. Angebote der kommenden Woche zeigen „ab <Datum>“.

### Added

- Deals für mich: Treffer mit gleicher Marke und mit ähnlicher Produktart lassen sich einzeln ein- und ausschalten (ersetzt die bisherige Stufenauswahl; bestehende Einstellung wird übernommen).
- Neuer Menüpunkt „Angebote“: aktuelle Angebote aller Händler für die gewählten Märkte, mit Suche und
  Händlerfilter. Märkte werden aus den Filialen der Belege vorgeschlagen oder per PLZ-Suche ergänzt.
- Neuer Menüpunkt „Deals für mich“: Angebote, die zu bisher gekauften Artikeln passen, mit Kaufanzahl.
  Wie ähnlich ein Angebot sein darf (gleiches Produkt, gleiche Marke, ähnliche Produktart wie
  Pepsi Cola ↔ Coca-Cola) ist einstellbar.
- Modul-Vertrag: optionale Methoden `searchMarkets` und `fetchOffers` (siehe `docs/module-format.md`).
  Angebote kommen aus den Händler-Modulen -- ohne Modul-Update zeigen die Seiten einen Hinweis.

## [0.2.1] - 2026-10-04

### Added

- PENNY-Bon: zusätzliche Vorteile vom Bon-Ende ("Deine zusätzlichen Vorteile heute") werden angezeigt.

## [0.2.0] - 2026-10-04

### Added

- Installierbare Web-App (PWA): vollständiges Manifest mit `id`, `start_url`, `scope`, Sprache,
  Beschreibung und App-Shortcuts für Kassenzettel und Statistiken.
- Maskierbare App-Icons (192 und 512 px), damit Android das Icon nicht mit weißem Rand zuschneidet.
- iOS-Meta-Tags für die installierte App (Vollbild, transparente Statusleiste, App-Titel) und
  `theme-color` passend zum App-Hintergrund.
- Bottom-Navigation auf iPhone und Handy (hoch und quer) mit Dashboard, Kassenzettel, Statistiken
  und „Mehr“ für die übrigen Bereiche, die Version und Abmelden. iPad und Desktop behalten die
  Sidebar.
- `CHANGELOG.md` und automatische GitHub-Releases aus diesem Changelog beim Push eines `v*`-Tags.
- Hinweis „Neue Version verfügbar“ mit „Neu laden“, sobald auf dem Server ein neuer Build läuft
  (Prüfung alle 5 Minuten).
- Kassenzettel auf dem Handy als Kartenliste statt breiter Tabelle.

### Changed

- Mobile Kopfzeile statt der horizontal scrollenden Navigationsleiste unter 768 px.
- Inhalte berücksichtigen Notch, Statusleiste und Home-Indikator (`viewport-fit=cover`,
  `env(safe-area-inset-*)`).
- Volle Höhe über `100dvh`, damit die Ansicht auf iOS nicht mit der Adressleiste springt.
- Lade-Overlay beim Seitenwechsel erscheint erst nach 150 ms und flackert so bei schnellen
  Wechseln nicht mehr.
- Kein Gummiband-Effekt am Seitenende in der installierten App.

### Fixed

- Installierte App auf iOS 27: Der verwischte Rand unter der Statusleiste ist auf dem Handy
  kaschiert (deckende Statusleiste, 16-px-Streifen in Kopfzeilenfarbe, Kopfzeile darunter).
- „Abmelden“ war auf dem Handy nicht erreichbar, weil das Konto-Menü dort ausgeblendet war.
- Breite Tabellen machten die Seite auf dem Handy breiter als den Bildschirm.

## [0.1.0] - 2026-10-03

### Added

- Kassenbon-Hub mit dynamischem Modulsystem für Händler-Schnittstellen (REWE, PENNY, ROSSMANN,
  LIDL) und Modul-Store mit gecachtem Katalog.
- Dashboard, Kassenzettel-Liste und -Detailansicht mit PDF, Statistiken und Filial-Karte.
- REWE-Bon: gesammelter Bonus pro Einkauf wird erkannt und angezeigt.
- Onboarding-Assistent, Login mit Rate-Limit, MQTT-Anbindung und automatischer Sync.
- Docker-Image in der GitHub Container Registry (`:latest`, `:stable`, `:vX.Y.Z`) mit
  App-Version in der Oberfläche.

### Security

- Content-Security-Policy, Security-Header, Pfadvalidierung und Allowlist für den Store-Katalog.

[Unreleased]: https://github.com/kurim/BonSync/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/kurim/BonSync/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/kurim/BonSync/releases/tag/v0.1.0
