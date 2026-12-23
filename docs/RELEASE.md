# Release: Android-APK und TestFlight

Kennung auf beiden Plattformen: **`de.vorratskammer.app`** (wie `de.zirkelwerk.app`).
Sie lässt sich nach dem ersten Store-Upload nicht mehr ändern.

Version: `version:` in `app/pubspec.yaml` (derzeit `1.0.0`) ist der sichtbare
Versionsname. Die Build-Nummer setzt die CI automatisch auf die Laufnummer des
Workflows, sie steigt also immer.

App-Icon: `python3 app/tool/make_icons.py` erzeugt alle Größen (iOS, Android
inkl. adaptivem Icon, Web) aus einer Zeichnung. Vorschau: `art/icon/app-icon-1024.png`.

## Android-APK

Workflow `.github/workflows/android.yml`.

- **Zum Ausprobieren:** Nach jedem Merge auf `main` liegt die neueste APK unter
  *Releases → „Android-Testversion“* (`Vorratskammer-test.apk`). Auf dem Handy
  öffnen, antippen, „Aus dieser Quelle installieren“ erlauben.
- **Für einen beliebigen Stand:** *Actions → Android-APK → Run workflow*, danach
  im Lauf unter *Artifacts* herunterladen (ZIP, darin die APK).
- **Feste Version:** Tag `v1.0.0` pushen → Release mit APK, Pro nur per Kauf.

### Eigener Signierschlüssel (einmalig, empfohlen)

Ohne Schlüssel signiert die CI mit einem Wegwerf-Debug-Schlüssel. Folge: vor
jedem Update muss die App deinstalliert werden, die Daten auf dem Gerät sind
dann weg. Für Updates und den Play Store einen **eigenen** Keystore anlegen
(nicht den von Zirkelwerk oder FairMix):

```bash
keytool -genkey -v -keystore vorratskammer.keystore -alias vorratskammer \
        -keyalg RSA -keysize 2048 -validity 10000
base64 -w0 vorratskammer.keystore     # Windows: certutil -encode, Kopfzeilen entfernen
```

Repository → *Settings → Secrets and variables → Actions*:

| Secret | Inhalt |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Ausgabe von `base64` |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore-Passwort |
| `ANDROID_KEY_ALIAS` | `vorratskammer` |
| `ANDROID_KEY_PASSWORD` | Schlüssel-Passwort |

Keystore und Passwörter sicher aufbewahren: Ohne sie gibt es keine Updates mehr
für dieselbe App. Mit Schlüssel baut die CI zusätzlich das AAB für Google Play.

## iOS / TestFlight

Workflow `.github/workflows/ios.yml`. Bei jedem Push/PR läuft ein unsignierter
Build (beweist, dass iOS übersetzt). Hochgeladen wird nur beim manuellen Start.

### Einmalig im Apple-Konto

1. **developer.apple.com → Identifiers → „+“ → App IDs:** Bundle-ID
   `de.vorratskammer.app` (explizit), Fähigkeit *In-App Purchase* ist Standard.
2. **Profiles → „+“ → App Store Connect:** für `de.vorratskammer.app` mit dem
   vorhandenen Apple-Distribution-Zertifikat. Herunterladen, base64-kodieren.
3. **App Store Connect → Apps → „+“:** Neue App, Plattform iOS, Name
   „Vorratskammer – Notvorrat einfach planen“, Sprache Deutsch, Bundle-ID
   `de.vorratskammer.app`, SKU z. B. `vorratskammer`.

### Secrets in diesem Repository

Gleiche Namen wie bei Zirkelwerk. Secrets gelten je Repository, deshalb hier
erneut eintragen. Zertifikat, Team und API-Schlüssel sind dieselben, **nur das
Profil ist neu**.

| Secret | Inhalt |
|---|---|
| `IOS_CERTIFICATE_P12_BASE64` | wie bei Zirkelwerk |
| `IOS_CERTIFICATE_PASSWORD` | wie bei Zirkelwerk |
| `IOS_PROVISIONING_PROFILE` | **neues** Profil für `de.vorratskammer.app`, base64 |
| `IOS_TEAM_ID` | wie bei Zirkelwerk |
| `IOS_SIGNING_IDENTITY` | wie bei Zirkelwerk |
| `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8` | wie bei Zirkelwerk |

### Build hochladen

*Actions → iOS / TestFlight → Run workflow* (Häkchen „hochladen“ an). Nach
5–30 Minuten erscheint der Build in App Store Connect unter *TestFlight*.

Das Häkchen „Pro ohne Kauf freischalten“ ist standardmäßig aus. So gebaut
zeigt die App die Gratisversion mit Kaufblatt, wie Apple sie prüfen muss.
Nur für eigene Tests anhaken und einen solchen Build nie zur Prüfung
einreichen. Im Protokoll des Schritts „Signierte IPA bauen“ steht
`--dart-define=PRO_UNLOCKED=false`, wenn der Build einreichbar ist.
Interne Tester (bis 100, aus dem eigenen Team) können sofort testen; externe
brauchen beim ersten Build eine kurze Beta-Prüfung durch Apple.

Exportvorschriften sind beantwortet (`ITSAppUsesNonExemptEncryption = NO`, die
App nutzt nur HTTPS), TestFlight fragt deshalb nicht nach.

## Vor dem Store-Release noch offen

- Datenschutz-URL: `https://simaehlmann-cloud.github.io/vorratskammer/datenschutz.html`
- Store-Screenshots und Beschreibung
- In-App-Produkt `pro` anlegen (siehe `STORE.md`), dann mit `PRO_UNLOCKED=false` testen
