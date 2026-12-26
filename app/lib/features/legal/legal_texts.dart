/// Impressum und Datenschutzerklärung als Daten, auf Deutsch und Englisch.
///
/// Bewusst reine Dart-Objekte ohne Flutter: Die Texte lassen sich so in
/// Tests gegen die tatsächlichen Funktionen der App prüfen (z. B. dass
/// jede Netzwerkverbindung genannt wird) und später unverändert auch für
/// eine Webseite oder die Store-Einträge verwenden.
///
/// Wichtig: Ändert sich, welche Daten die App verarbeitet oder wohin sie
/// Verbindungen aufbaut, muss [privacyPolicy] im selben Änderungssatz
/// angepasst und [legalAsOf] erhöht werden.
library;

/// Anbieterangaben (Diensteanbieter nach § 5 DDG).
class ProviderInfo {
  const ProviderInfo._();

  static const business = 'Wisdompeak Apps';
  static const owner = 'Simon Mählmann';
  static const street = 'Oderstraße 13';
  static const city = '28844 Weyhe';
  static const countryDe = 'Deutschland';
  static const countryEn = 'Germany';
  static const email = 'smaehlmann.appdev@gmail.com';
  static const vatId = 'DE430437820';

  static List<String> addressLines({required bool en}) => [
    business,
    en ? 'Owner: $owner' : 'Inhaber: $owner',
    street,
    city,
    en ? countryEn : countryDe,
  ];
}

/// Stand beider Texte. Bei jeder inhaltlichen Änderung anpassen.
String legalAsOf({required bool en}) => en ? 'December 2026' : 'Dezember 2026';

/// Ein Abschnitt: Überschrift, Absätze, optional eine Aufzählung und
/// Absätze danach.
class LegalSection {
  const LegalSection(
    this.title,
    this.paragraphs, {
    this.bullets = const [],
    this.trailing = const [],
  });

  final String title;
  final List<String> paragraphs;
  final List<String> bullets;

  /// Absätze nach der Aufzählung.
  final List<String> trailing;
}

class LegalDocument {
  const LegalDocument({
    required this.title,
    required this.asOf,
    required this.sections,
  });

  final String title;
  final String asOf;
  final List<LegalSection> sections;

  /// Gesamter Text, z. B. für Tests und zum Kopieren.
  String get plainText => [
    title,
    asOf,
    for (final s in sections) ...[
      s.title,
      ...s.paragraphs,
      ...s.bullets,
      ...s.trailing,
    ],
  ].join('\n');
}

LegalDocument imprint({required bool en}) {
  final address = ProviderInfo.addressLines(en: en).join('\n');
  if (en) {
    return LegalDocument(
      title: 'Legal notice',
      asOf: 'Vorratskammer · As of ${legalAsOf(en: true)}',
      sections: [
        LegalSection('Information pursuant to § 5 DDG (German law)', [address]),
        const LegalSection('Contact', ['Email: ${ProviderInfo.email}']),
        const LegalSection('Responsible for content (§ 18 (2) MStV)', [
          '${ProviderInfo.owner}, address as above.',
        ]),
        const LegalSection('VAT', [
          'VAT identification number pursuant to § 27a UStG: '
              '${ProviderInfo.vatId}',
          'Small business pursuant to § 19 UStG. No VAT is shown on '
              'invoices.',
        ]),
        const LegalSection('Consumer dispute resolution', [
          'We are neither willing nor obliged to take part in dispute '
              'resolution proceedings before a consumer arbitration board.',
        ]),
        const LegalSection('Liability for content', [
          'The content of this app has been prepared with care. The app '
              'calculates guideline values based on public recommendations '
              '(see “Sources & notes”). It does not replace advice and '
              'cannot guarantee that a supply will be sufficient in an '
              'emergency. It is not a service of any public authority. No '
              'guarantee is given for the accuracy, completeness or '
              'timeliness of the content.',
        ]),
        const LegalSection('Product data', [
          'Barcode lookups use data from Open Food Facts '
              '(openfoodfacts.org), available under the Open Database '
              'License (ODbL). The provider has no influence on this data.',
        ]),
        const LegalSection('Copyright', [
          'The content and works created by the provider in this app are '
              'subject to German copyright law. Your own entries remain '
              'exclusively on your device and are not affected by this.',
        ]),
      ],
    );
  }
  return LegalDocument(
    title: 'Impressum',
    asOf: 'Vorratskammer · Stand: ${legalAsOf(en: false)}',
    sections: [
      LegalSection('Angaben gemäß § 5 DDG', [address]),
      const LegalSection('Kontakt', ['E-Mail: ${ProviderInfo.email}']),
      const LegalSection(
        'Verantwortlich für den Inhalt nach § 18 Abs. 2 MStV',
        ['${ProviderInfo.owner}, Anschrift wie oben.'],
      ),
      const LegalSection('Umsatzsteuer', [
        'Umsatzsteuer-Identifikationsnummer gemäß § 27 a UStG: '
            '${ProviderInfo.vatId}',
        'Kleinunternehmer gemäß § 19 UStG. Es wird keine Umsatzsteuer '
            'ausgewiesen.',
      ]),
      const LegalSection('Verbraucherstreitbeilegung', [
        'Wir sind nicht bereit und nicht verpflichtet, an '
            'Streitbeilegungsverfahren vor einer '
            'Verbraucherschlichtungsstelle teilzunehmen.',
      ]),
      const LegalSection('Haftung für Inhalte', [
        'Die Inhalte dieser App wurden mit Sorgfalt erstellt. Die App '
            'berechnet Richtwerte auf Grundlage öffentlicher Empfehlungen '
            '(siehe „Quellen & Hinweise“). Sie ersetzt keine Beratung und '
            'gibt keine Garantie, dass ein Vorrat im Ernstfall ausreicht. '
            'Sie ist kein Angebot einer Behörde. Für die Richtigkeit, '
            'Vollständigkeit und Aktualität der Inhalte kann keine Gewähr '
            'übernommen werden.',
      ]),
      const LegalSection('Produktdaten', [
        'Die Barcode-Suche nutzt Daten von Open Food Facts '
            '(openfoodfacts.org) unter der Open Database License (ODbL). '
            'Auf diese Daten hat der Anbieter keinen Einfluss.',
      ]),
      const LegalSection('Urheberrecht', [
        'Die durch den Anbieter erstellten Inhalte und Werke in dieser App '
            'unterliegen dem deutschen Urheberrecht. Ihre eigenen Eingaben '
            'verbleiben ausschließlich auf Ihrem Gerät und sind davon nicht '
            'berührt.',
      ]),
    ],
  );
}

LegalDocument privacyPolicy({required bool en}) =>
    en ? _privacyEn() : _privacyDe();

LegalDocument _privacyDe() {
  final address = ProviderInfo.addressLines(en: false).join('\n');
  return LegalDocument(
    title: 'Datenschutzerklärung',
    asOf: 'Vorratskammer · Stand: ${legalAsOf(en: false)}',
    sections: [
      LegalSection('1. Verantwortlicher', [
        'Verantwortlich im Sinne von Art. 4 Nr. 7 DSGVO ist:',
        address,
        'E-Mail: ${ProviderInfo.email}',
        'Ein Datenschutzbeauftragter ist nicht bestellt, da die '
            'Voraussetzungen des Art. 37 DSGVO und des § 38 BDSG nicht '
            'vorliegen.',
      ]),
      const LegalSection('2. Grundsatz: Ihre Daten bleiben bei Ihnen', [
        'Vorratskammer arbeitet offline. Es gibt kein Benutzerkonto, keine '
            'Registrierung, keine Cloud, keine Werbung und keine Analyse- '
            'oder Trackingdienste. Der Anbieter betreibt keine Server, an '
            'die die App Daten sendet, und erhält keine Ihrer Eingaben.',
        'Nur bei den unten genannten Funktionen, die Sie selbst auslösen, '
            'baut die App eine Verbindung ins Internet auf.',
      ]),
      const LegalSection(
        '3. Welche Daten auf dem Gerät gespeichert werden',
        ['Gespeichert werden ausschließlich auf Ihrem Gerät:'],
        bullets: [
          'Haushalt: Land, Anzahl der Erwachsenen, Kinder und Babys, '
              'Anzahl und Art der Haustiere sowie die gewünschte Zahl an '
              'Vorratstagen. Namen, Alter oder Gesundheitsangaben fragt die '
              'App nicht ab.',
          'Vorrat: Artikel, Mengen, Mindesthaltbarkeitsdaten und '
              'Lagerorte, die Sie eintragen, sowie der Zeitpunkt der '
              'letzten Änderung (für das Zusammenführen von Dateien).',
          'Eigene Artikel: Name, gegebenenfalls Barcode-Nummer, '
              'Kalorien- oder Literangaben.',
          'Einstellungen: ob die Einführung abgeschlossen ist, ob '
              'Erinnerungen eingeschaltet sind, die gewählte Sprache, ob '
              'die Vollversion freigeschaltet ist, das Farbschema (System, '
              'hell, dunkel) und ob Vibration, Erfolgsmeldungen und der '
              'Ton der Zeitschaltuhr eingeschaltet sind.',
          'Proben mit Abzeichen: welche Aufgaben Sie abgehakt haben '
              '(zum Beispiel „Wochenende ohne Strom“).',
        ],
        trailing: [
          'Die Daten liegen im geschützten Speicher der App (im Browser: im '
              'lokalen Speicher der Website). Daneben legt die App dort eine '
              'Sicherungskopie vom letzten Start ab, falls der aktuelle Stand '
              'beschädigt wird. Nichts davon wird übertragen. '
              'Beim Deinstallieren der App bzw. beim Löschen der Websitedaten '
              'werden sie vollständig entfernt. Einzelne Einträge können Sie '
              'in der App löschen, den gesamten Vorrat über „Vorrat leeren“ und '
              'alle Angaben über Einstellungen → „App zurücksetzen“.',
        ],
      ),
      const LegalSection('4. Barcode-Suche (Open Food Facts)', [
        'Wenn Sie bei einem eigenen Artikel einen Barcode nachschlagen, '
            'sendet die App die Barcode-Nummer an die Datenbank Open Food '
            'Facts (Open Food Facts, Association loi 1901, Frankreich; '
            'world.openfoodfacts.org). Technisch bedingt erhält Open Food '
            'Facts dabei auch Ihre IP-Adresse, den Zeitpunkt der Anfrage und '
            'eine Kennung der App (ohne Angaben zu Ihrer Person). Weitere '
            'Daten werden nicht gesendet.',
        'Die Abfrage findet nur statt, wenn Sie sie auslösen. '
            'Rechtsgrundlage ist Art. 6 Abs. 1 lit. b DSGVO (Bereitstellung '
            'der von Ihnen gewünschten Funktion). Für die Verarbeitung bei '
            'Open Food Facts gilt deren Datenschutzerklärung '
            '(world.openfoodfacts.org/privacy). Ohne Internet oder ohne '
            'Abfrage legen Sie Artikel einfach von Hand an.',
      ]),
      const LegalSection('5. Kamera', [
        'Für das Scannen eines Barcodes fragt die App einmalig nach der '
            'Kamera-Berechtigung. Die Kamera ist nur aktiv, solange der '
            'Scanner geöffnet ist. Die Bilder werden auf dem Gerät '
            'ausgewertet und weder gespeichert noch übertragen; die App '
            'übernimmt nur die erkannte Nummer.',
        'Auf Android-Geräten erfolgt die Erkennung mit Google ML Kit. '
            'Nach Angaben von Google kann ML Kit dabei Informationen zum '
            'Gerät, zur App und zur Leistung der Erkennung (keine '
            'Kamerabilder) an Google senden. Für diese Verarbeitung gilt die '
            'Datenschutzerklärung von Google. Wenn Sie das vermeiden '
            'möchten, tippen Sie die Barcode-Nummer von Hand ein.',
      ]),
      const LegalSection('6. Erinnerungen', [
        'Erinnerungen an ablaufende Mindesthaltbarkeitsdaten sind '
            'standardmäßig ausgeschaltet. Schalten Sie sie ein, fragt das '
            'System nach der Erlaubnis für Mitteilungen. Die Erinnerungen '
            'plant das Gerät selbst, ohne Server; damit sie einen Neustart '
            'überstehen, darf die App nach dem Hochfahren die geplanten '
            'Termine wiederherstellen. Es werden keine Daten übertragen.',
      ]),
      const LegalSection('7. Teilen, Familien-Sync und PDF', [
        'Für den Abgleich mit anderen Geräten erzeugt die App eine Datei '
            '(Endung .vorrat) mit Ihrem Haushalt, Ihrem Vorrat, Ihren '
            'eigenen Artikeln und dem Zeitpunkt der Erstellung. PDFs '
            '(Einkaufsliste, Checklisten) erzeugt die App ebenfalls auf dem '
            'Gerät. Beides geben Sie über die Teilen- oder Druckfunktion '
            'Ihres Geräts weiter; wohin die Datei gelangt (z. B. Messenger, '
            'E-Mail, Cloud-Speicher, Drucker), entscheiden allein Sie, und '
            'es gelten die Bedingungen des gewählten Dienstes.',
        'Beim Einlesen wählen Sie eine Datei selbst aus; die App liest nur '
            'diese eine Datei.',
      ]),
      const LegalSection('8. In-App-Kauf', [
        'Sofern Sie die Vollversion erwerben, wird der Kauf vollständig über den App '
            'Store von Apple bzw. Google Play abgewickelt. Zahlungsdaten '
            'erhält der Anbieter nicht. Die App erfährt vom Store lediglich, '
            'ob die Vollversion für Ihr Konto freigeschaltet ist, und merkt sich dies '
            'auf dem Gerät, damit sie auch ohne Internet gilt. Es gelten die '
            'Datenschutzbestimmungen von Apple bzw. Google.',
      ]),
      const LegalSection('9. Bezug über einen App-Store', [
        'Beim Herunterladen der App verarbeitet der Betreiber des '
            'App-Stores eigenständig Daten (etwa Konto, Gerät und Zeitpunkt '
            'des Downloads). Darauf hat der Anbieter keinen Einfluss. Es '
            'gelten die Datenschutzbestimmungen des jeweiligen Betreibers.',
      ]),
      const LegalSection('10. Web-Vorschau', [
        'Die Vorschau im Browser wird über GitHub Pages bereitgestellt '
            '(GitHub, Inc., USA). Beim Aufruf verarbeitet GitHub technisch '
            'notwendige Verbindungsdaten wie Ihre IP-Adresse und speichert '
            'sie nach eigenen Angaben zu Sicherheitszwecken. Rechtsgrundlage '
            'ist Art. 6 Abs. 1 lit. f DSGVO (berechtigtes Interesse an einer '
            'sicheren Bereitstellung). GitHub ist nach dem EU-US Data '
            'Privacy Framework zertifiziert. Es gilt zusätzlich die '
            'Datenschutzerklärung von GitHub.',
        'Die Web-Vorschau bringt ihre Schrift selbst mit. Nur wenn ein '
            'Zeichen darin fehlt (etwa Emojis oder fremde Schriftzeichen), '
            'lädt der Browser eine passende Schriftdatei von Google Fonts '
            '(fonts.gstatic.com, Google Ireland Ltd.); dabei erhält Google '
            'Ihre IP-Adresse. Die installierte App lädt keine Schriften aus '
            'dem Internet.',
        'Ihre Eingaben bleiben auch in der Web-Vorschau nur im Browser.',
      ]),
      const LegalSection('11. Ihre Rechte', [
        'Ihnen stehen die Rechte auf Auskunft, Berichtigung, Löschung, '
            'Einschränkung der Verarbeitung, Datenübertragbarkeit und '
            'Widerspruch nach Art. 15 bis 21 DSGVO zu. Da beim Anbieter '
            'keine Ihrer Eingaben gespeichert werden, kann er darüber keine '
            'Auskunft geben; Sie können alle Daten jederzeit selbst in der '
            'App löschen oder per Datei exportieren.',
        'Sie haben außerdem das Recht, sich bei einer '
            'Datenschutz-Aufsichtsbehörde zu beschweren, zum Beispiel bei '
            'der für den Anbieter zuständigen Landesbeauftragten für den '
            'Datenschutz Niedersachsen.',
      ]),
      const LegalSection('12. Änderungen dieser Erklärung', [
        'Diese Erklärung wird angepasst, sobald sich Funktionen der App '
            'ändern, die für den Datenschutz erheblich sind. Die jeweils '
            'gültige Fassung ist in der App abrufbar.',
      ]),
      const LegalSection('13. Kontakt', [
        'Bei Fragen zum Datenschutz schreiben Sie bitte an '
            '${ProviderInfo.email}.',
      ]),
    ],
  );
}

LegalDocument _privacyEn() {
  final address = ProviderInfo.addressLines(en: true).join('\n');
  return LegalDocument(
    title: 'Privacy policy',
    asOf: 'Vorratskammer · As of ${legalAsOf(en: true)}',
    sections: [
      LegalSection('1. Controller', [
        'The controller within the meaning of Art. 4(7) GDPR is:',
        address,
        'Email: ${ProviderInfo.email}',
        'No data protection officer has been appointed, as the '
            'requirements of Art. 37 GDPR and § 38 BDSG are not met.',
      ]),
      const LegalSection('2. Principle: your data stays with you', [
        'Vorratskammer works offline. There is no user account, no '
            'registration, no cloud, no advertising and no analytics or '
            'tracking. The provider runs no servers that the app sends data '
            'to and receives none of your entries.',
        'The app connects to the internet only for the features listed '
            'below, and only when you use them.',
      ]),
      const LegalSection(
        '3. Data stored on your device',
        ['The following is stored on your device only:'],
        bullets: [
          'Household: country, number of adults, children and babies, '
              'number and type of pets, and the number of days your supply '
              'should last. The app does not ask for names, ages or health '
              'information.',
          'Supply: items, quantities, best-before dates and storage '
              'locations you enter, plus the time of the last change (used '
              'when merging files).',
          'Own items: name, barcode number if any, calories or liters.',
          'Settings: whether onboarding is finished, whether reminders are '
              'on, the selected language, whether the full version is '
              'unlocked, the color scheme (system, light, dark) and whether '
              'vibration, success messages and the timer sound are on.',
          'Challenges with badges: which tasks you have ticked off (for '
              'example “A weekend without power”).',
        ],
        trailing: [
          'The data is kept in the app’s protected storage (in a browser: '
              'the website’s local storage). Next to it, the app keeps a '
              'backup copy from the last start in case the current data gets '
              'damaged. None of it is transmitted. '
              'Uninstalling the app or clearing the website data removes it '
              'completely. You can delete single entries in the app, or the '
              'whole supply via “Clear supplies” and everything via Settings → '
              '“Reset app”.',
        ],
      ),
      const LegalSection('4. Barcode lookup (Open Food Facts)', [
        'When you look up a barcode for an own item, the app sends the '
            'barcode number to the Open Food Facts database (Open Food '
            'Facts, Association loi 1901, France; world.openfoodfacts.org). '
            'For technical reasons Open Food Facts also receives your IP '
            'address, the time of the request and an identifier of the app '
            '(without any information about you). No other data is sent.',
        'The lookup only happens when you trigger it. The legal basis is '
            'Art. 6(1)(b) GDPR (providing the feature you requested). The '
            'privacy policy of Open Food Facts applies to their processing '
            '(world.openfoodfacts.org/privacy). Without internet, or if you '
            'prefer, simply enter items by hand.',
      ]),
      const LegalSection('5. Camera', [
        'To scan a barcode, the app asks once for camera permission. The '
            'camera is only active while the scanner is open. Images are '
            'analyzed on the device and are neither stored nor transmitted; '
            'the app only keeps the recognized number.',
        'On Android devices, recognition uses Google ML Kit. According to '
            'Google, ML Kit may send information about the device, the app '
            'and recognition performance (no camera images) to Google. '
            'Google’s privacy policy applies to that processing. To avoid '
            'it, type the barcode number by hand.',
      ]),
      const LegalSection('6. Reminders', [
        'Reminders about expiring best-before dates are off by default. If '
            'you turn them on, the system asks for permission to show '
            'notifications. The device schedules reminders itself, without '
            'a server; so that they survive a restart, the app may restore '
            'the scheduled times after the device boots. No data is '
            'transmitted.',
      ]),
      const LegalSection('7. Sharing, family sync and PDF', [
        'To sync with other devices, the app creates a file (extension '
            '.vorrat) containing your household, your supply, your own items '
            'and the time it was created. PDFs (shopping list, checklists) '
            'are also created on the device. You pass both on using your '
            'device’s share or print function; you alone decide where the '
            'file goes (e.g. messenger, email, cloud storage, printer), and '
            'the terms of the chosen service apply.',
        'When importing, you choose a file yourself; the app reads only '
            'that one file.',
      ]),
      const LegalSection('8. In-app purchase', [
        'If you buy the full version, the purchase is handled entirely by Apple’s App '
            'Store or Google Play. The provider receives no payment data. '
            'The app only learns from the store whether it is unlocked for '
            'your account and remembers this on the device so that it '
            'works offline. The privacy policies of Apple or Google apply.',
      ]),
      const LegalSection('9. Download via an app store', [
        'When you download the app, the app store operator processes data '
            'on its own responsibility (such as account, device and time of '
            'download). The provider has no influence on this. The privacy '
            'policy of the respective operator applies.',
      ]),
      const LegalSection('10. Web preview', [
        'The browser preview is hosted on GitHub Pages (GitHub, Inc., USA). '
            'When you open it, GitHub processes technically necessary '
            'connection data such as your IP address and, according to '
            'GitHub, stores it for security purposes. The legal basis is '
            'Art. 6(1)(f) GDPR (legitimate interest in secure delivery). '
            'GitHub is certified under the EU-US Data Privacy Framework. '
            'GitHub’s privacy statement also applies.',
        'The web preview ships its own font. Only if a character is '
            'missing from it (such as emojis or other scripts) does the '
            'browser load a matching font file from Google Fonts '
            '(fonts.gstatic.com, Google Ireland Ltd.), which gives Google '
            'your IP address. The installed app does not load fonts from '
            'the internet.',
        'Even in the web preview, your entries stay in your browser.',
      ]),
      const LegalSection('11. Your rights', [
        'You have the rights of access, rectification, erasure, '
            'restriction of processing, data portability and objection '
            'under Art. 15 to 21 GDPR. As the provider stores none of your '
            'entries, it cannot provide information about them; you can '
            'delete all data in the app or export it to a file at any time.',
        'You also have the right to lodge a complaint with a data '
            'protection supervisory authority, for example the authority '
            'responsible for the provider, the Data Protection Commissioner '
            'of Lower Saxony (Landesbeauftragte für den Datenschutz '
            'Niedersachsen).',
      ]),
      const LegalSection('12. Changes to this policy', [
        'This policy is updated whenever features of the app that are '
            'relevant to data protection change. The current version is '
            'available in the app.',
      ]),
      const LegalSection('13. Contact', [
        'For privacy questions, please write to ${ProviderInfo.email}.',
      ]),
    ],
  );
}
