# RATIOserver – Projektregeln

## CRUD/Controller Workflow (Pflicht – absolut verbindlich)
`ClaudeCodeInstructions.md` ist die Standard-Referenz für alle Code-Generierungsaufgaben.
Vor jeder CRUD- oder Controller-Aufgabe ZUERST `ClaudeCodeInstructions.md` lesen und strikt befolgen.

**Kritische Regeln (absolut):**
1. Einzige Referenz: `ClaudeCodePatterns/DataModulWhateverClass.pas` — nur diese Datei als Vorlage, exakt kopieren.
2. Keine neuen Dateien: Niemals `.pas` oder `.dfm` erstellen (außer bei Pattern 2 – Controller-Duplikation).
3. Keinen bestehenden Code ändern: Nur neue CRUD-Methoden hinzufügen.
4. Keine anderen Projektdateien als Referenz konsultieren.

**Pattern 1 – CRUD-Generierung:**
- DB-Struktur per `isql.exe` abrufen (Standard): `SHOW TABLE TABELLENNAME;` — Aufruf siehe `ClaudeCodeInstructions.md` Schritt 1, Regeln siehe „Datenbankzugriff per isql“
- Ausweichweg, nur wenn `isql.exe`/`config.ini` fehlt oder keine Verbindung möglich ist: `curl -H "Authorization: Bearer <token>" "http://localhost/ibapi/tablestructure?table=TABELLENNAME"` (Token steht in `ClaudeCodePatterns/token.local.txt`)
- Methoden: `get[Entity]Key`, `get[Entity]`, `get[Entity]Filtered`, `get[Entity]ById`, `insert[Entity]`, `update[Entity]`, `delete[Entity]`
- Achtung: Key-Methode heißt `get[Entity]Key` — NICHT `getNextKey`
- Entity-Name = exakter Tabellenname (inkl. Präfix): Tabelle `T_VORGANG` → Entity `T_Vorgang` → Methoden `getT_Vorgang`, `insertT_Vorgang` etc.; Routen `/gett_vorgang`, `/insertt_vorgang` etc.
- Routes in `Shared\WebModuleUnit1.pas` ergänzen

**Pattern 2 – DataModul-Duplikation (neuer Controller):**
- Template: `ClaudeCodePatterns/DataModulDemoClass.pas` + `.dfm`
- Beide Dateien kopieren, umbenennen, alle Klassennamen + Unit-Namen anpassen
- Ziel: `Shared\DataModuls\`
- USES in `CGIStandalone\IBApiTest.dpr` und `ApacheDll\mod_webbroker.dpr` ergänzen
- Template-Dateien NICHT verändern

**Blacklist (häufige Fehler):**
- Methodennamen variieren (falsch: `getTeilnehmerNextNr` → richtig: `getTeilnehmerKey`)
- Andere Dateien als Referenz nutzen (nur Pattern-Datei)
- Neue Dateien anlegen statt in bestehende einfügen
- Bestehende Methoden modifizieren
- Body-Parameter manuell parsen (`ParseJSONObject(Request.Content)` + `try/finally`) statt `isParamFromBody`/`getParamFromBody` der Basisklasse zu nutzen

## Datenbankzugriff per isql (gilt für alle Entwickler)
- Werden Metadaten der InterBase-Datenbank benötigt: `isql.exe` benutzen (`-sqldialect 1`).
- Zugangsdaten dürfen immer aus `cgi-config\config.ini`, Abschnitt `[DB]`, gelesen werden. Passwort über `ISC_USER`/`ISC_PASSWORD` übergeben, nie ausgeben oder committen.
- Lesender Zugriff: selbstständig, ohne Rückfrage.
- Schreibender Zugriff: nur, wenn der Benutzer direkt oder indirekt darum bittet.
- Die in der `config.ini` eingetragene Datenbank enthält ausschließlich Testdaten; Änderungen daran sind kein Risiko.

## JSON Parsing
In `Shared\webUtils.pas` existiert die Funktion `ParseJSONObject(const AJson: string): TJSONObject`.
Sie ist der leak-sichere Drop-in-Ersatz für `TJSONObject.ParseJSONValue(X) as TJSONObject` und MUSS überall verwendet werden — auch in neuen CRUD-Handlern / Pattern-basiertem Code.

**Statt:** `X := TJSONObject.ParseJSONValue(s) as TJSONObject;`
**Immer:** `X := ParseJSONObject(s);`

Rückgabe ist das Objekt oder `nil` (bei Nicht-Objekt/ungültigem JSON) — vorhandene `if X = nil then raise` / `if Assigned(X)`-Guards bleiben gültig.

**Grund:** Der `as TJSONObject`-Cast leckt Speicher, wenn der Client gültiges JSON sendet, das aber kein Objekt ist (z.B. `[...]`, `"text"`, `123`, `true`): `ParseJSONValue` erzeugt ein `TJSONValue`, der Cast wirft `EInvalidCast`, das geparste Objekt wird nie freigegeben. In der Apache-DLL (Dauerläufer) ist das ein remote auslösbares Leck. Am 2026-06-04 wurden alle ~23 Fundstellen projektweit umgestellt.

Korrektes manuelles Muster (parse → `is TJSONObject` → `FreeAndNil`) als Vorbild: `DataModulDispoClass.pas`.

## Request-Body lesen & Antwort senden
In Controller-Handlern Body-Parameter NICHT manuell parsen, sondern die Methoden der Basisklasse `TDataModulBaseClass` nutzen (Body wird intern einmal geparst, leak-sicher freigegeben):
- `isParamFromBody('x')` — ist Parameter `x` im Body vorhanden (und nicht null)?
- `getParamFromBody('x', default)` — Wert von `x` als String (Zahl bei Bedarf an der Aufrufstelle per `StrToIntDef`).
- `SendJson(obj)` — sendet `obj` als JSON-Antwort (setzt Content-Type + Status) und gibt es frei; kein `try/finally`/`Free` nötig.
- `JsonOrNull(gesetzt, wert)` (in `webUtils`) — Wert oder JSON `null` für `AddPair`.

Vorbild/Vorlage: `Demo`-Methode in `ClaudeCodePatterns/DataModulDemoClass.pas`.

## Bruno Collections (Standard für alle neuen Endpunkte)
Für neue Endpunkte IMMER eine Bruno-Collection im OpenCollection-YAML-Format erstellen (nicht `.bru`, nicht Postman).
Vorbild: `C:\Users\rsche\Documents\bruno\RATIOserver – Öffentliche Endpunkte` bzw. `bruno\Rollen-Tests` im Repo.
- Struktur: `opencollection.yml` (Collection-Variablen + `docs`), je Ordner `folder.yml` (`info.type: folder`, `seq`), je Request eine `.yml`.
- Dateiname/Name: `METHODE -pfad-mit-bindestrichen – Beschreibung.yml`, z.B. `GET -adressen-getadressen – Adressen auflisten.yml`; Ordner `1 – Name`, `2 – Name` …
- Auth: IMMER `auth: { type: bearer, token: "{{jwttoken}}" }` — NIEMALS manueller `Authorization`-Header. Einzige Ausnahme: Tests, die bewusst ohne Token laufen (`auth: inherit` + Hinweis in `docs`).
- Variablen: `{{baseURL}}` (z.B. `http://localhost/ibapi`), `{{jwttoken}}`.
- **Keine `.env`-Dateien, kein `{{process.env.…}}`** (seit 2026-11-13): Alle Parameter sind „super-globale“ Collection-Variablen in `opencollection.yml` (`request.variables`): Login (`loginuser`, `loginpassword`, ggf. weitere Benutzer/Passwörter), URLs und Tokens/Hashes, die man wirklich setzen muss. **Keine Beispiel-ID-Variablen** (`{{nr}}`, `{{kennziffer}}` …) – Beispielwerte stehen fest im Body (`"nr": 42`); von vorherigen Requests erzeugte IDs nur per `bru.setVar` als Laufzeitvariable. Passwörter stehen bewusst im Klartext in `opencollection.yml` (gewollt, kein Befund).
- Login-Request setzt den Token per `bru.setVar("jwttoken", …)` (Laufzeit-Variable) — NICHT `setCollectionVar`, sonst landet der Token in `opencollection.yml`. In `opencollection.yml` steht `jwttoken` immer mit leerem Wert.
- Skripte unter `runtime.scripts` (`before-request` / `after-response`); Tests mit `test(...)` im `after-response`-Skript, Antwort defensiv lesen (`res.getBody()` in try/catch, Body kann String sein).
- Jeder Request bekommt `settings` (wie Vorbild) und `docs` (Auth, Body, Antwort, Besonderheiten). Bruno dient als API-Doku → docs vollständig: Zweck, Auth/Rollen, Body-Parameter, Antwortformat, Fehlerfälle, Besonderheiten.
- `get…filtered`-Endpunkte: docs enthalten immer „Alle Felder außer Blobfeldern und Passwortfeldern können als Filterparameter verwendet werden.“
- `bruno/Oeffentliche-Endpunkte` enthält genau alle Routen mit LocalOnly=false aus `Shared/WebModuleUnit1.pas` (plus /login, /verifytoken).

## Postman Collections (Altbestand)
IMMER `auth`-Block verwenden (type: bearer, value: {{jwttoken}}) — NIEMALS manueller Authorization-Header.
Variablennamen: {{baseURL}} (nicht baseUrl), {{jwttoken}} (nicht token).
`header`: leeres Array `[]`.
Body: `options.raw.language` = `"json"` setzen.
`response`: leeres Array `[]` (nicht null).

IMMER jeder Request benötigt {{jwttoken}}



## Projektkontext (Kurzfassung)
Delphi WebBroker REST-API, Apache-DLL + CGI, FireDAC/IB, JWT-Auth, OpenAI GPT-4o, Touristik-Domain.
