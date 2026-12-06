# Vollversion (Einmalkauf) einrichten

Der Code für den Kauf ist fertig. Damit echte Käufe funktionieren, braucht es ein Produkt in beiden Stores.

## Produkt

| Feld | Wert |
| --- | --- |
| Produkt-ID | `pro` (in `ProStore.productId`, beide Stores gleich) |
| Typ | App Store: **Nicht-Verbrauchsartikel** · Google Play: **Einmalprodukt** (In-App-Produkt) |
| Preis | 5,99 € (Preisstufe je Land vom Store) |
| Name | Vorratskammer Vollversion |
| Beschreibung | Alle Räume (Küche, Draußen, Auto, Wald, Hausapotheke), alle Szenarien, eigene Artikel und Barcode-Scan. Einmalkauf, kein Abo. |

## App Store Connect

1. App anlegen (Bundle-ID wie in Xcode, `de.vorratskammer.app`).
2. Funktionen → In-App-Käufe → „+“ → Nicht-Verbrauchsartikel, Produkt-ID `pro`.
3. Preis, Lokalisierung (Deutsch) und einen Screenshot für die Prüfung hinterlegen (fertige Texte und Kaufblatt-Screenshot: [STORE-EINTRAG.md](STORE-EINTRAG.md)).
4. In Xcode beim Target „Runner“ unter *Signing & Capabilities* die Fähigkeit **In-App Purchase** hinzufügen.
5. Für Tests einen Sandbox-Tester unter *Benutzer und Zugriff → Sandbox* anlegen.

## Google Play Console

1. App anlegen (Paketname `de.vorratskammer.app`).
2. Einen ersten Build in einen internen Test-Track hochladen (Play zeigt Produkte erst danach an).
3. Monetarisieren → Produkte → In-App-Produkte → Produkt-ID `pro`, Preis 5,99 €, aktivieren.
4. Unter *Lizenztests* das eigene Google-Konto eintragen, damit Testkäufe nichts kosten.

## Build

Solange die Produkte fehlen, ist Pro in Testbuilds per Flag frei (`PRO_UNLOCKED`, Standard `true`). Für Store-Builds und zum Testen des Kaufs:

```bash
flutter build appbundle --dart-define=PRO_UNLOCKED=false
flutter build ipa --dart-define=PRO_UNLOCKED=false
```

## Verhalten in der App

- Pro-Blatt (Menü → Vorratskammer Pro oder gesperrte Funktion): Preis aus dem Store, Kaufen, Wiederherstellen.
- Ein Kauf wird lokal gemerkt und gilt dann auch offline. Neues Gerät: „Kauf wiederherstellen“.
- Ausstehende Zahlungen werden freigeschaltet, sobald der Store sie bestätigt, auch nach einem Neustart.
- Keine Server-Prüfung der Belege (kein Konto, kein Backend). Bewusster Kompromiss, siehe RISIKEN.md.
