unit DataModulStoredProceduresClass;

interface

uses
  Web.HTTPApp,   System.JSON,
  DataModulTableBaseClass,
  System.SysUtils, System.Classes, DataModulBaseClass, FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf, FireDAC.Stan.Async, FireDAC.DApt, FireDAC.UI.Intf,
  FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Phys, FireDAC.Phys.IB, FireDAC.Phys.IBDef, FireDAC.VCLUI.Wait, Data.DB, FireDAC.Comp.Client, FireDAC.Comp.DataSet;

type
  TDataModulStoredProcedures = class(TDataModulTableBase)
  private

    { Private-Deklarationen }
  public
    { Public-Deklarationen }
     procedure Demo;
     procedure SP_Zahlungen;
     procedure BuildGSFibu;
     procedure GutscheinStorno;
     procedure GegenBuchen;
  end;


function CreateDataModulStoredProcedures(Request: TWebRequest; Response: TWebResponse): TObject;

implementation
uses webutils, System.DateUtils;

function CreateDataModulStoredProcedures(Request: TWebRequest; Response: TWebResponse): TObject;
begin
  Result := TDataModulStoredProcedures.Create(Request, Response);
end;

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}




(*
  ============================  DEMO-Endpunkt  ============================
  Referenz-Vorlage fuer die Entwicklung neuer Endpunkte.
  Demonstriert den SICHEREN Zugriff auf Parameter aus zwei Quellen und den
  Umgang mit fehlenden Werten (ein, mehrere oder gar kein Parameter gesetzt).

  Quellen:
    1) URL / QueryString  -> Request.QueryFields   (Beispiel-Parameter: id, filter)
    2) JSON-Body          -> isParamFromBody / getParamFromBody (Beispiel-Parameter: name, menge)

  ----------------------------- Aufruf (Postman) -----------------------------
    Methode : POST   (GET reicht, wenn nur URL-Parameter genutzt werden)
    URL     : http://localhost:<port>/ibapi/<controller>/demo?id=42&filter=Mueller
    Header  : Authorization: Bearer <JWT-Token>     (Route verlangt Auth)
              Content-Type : application/json
    Body    : (raw / JSON, optional)
              { "name": "Helga", "menge": 5 }

    Test-Kombinationen:
      - nur URL   : POST /<controller>/demo?id=42&filter=Mueller   (Body leer lassen)
      - nur Body  : POST /<controller>/demo   Body { "name":"Helga","menge":5 }
      - gemischt  : beide Quellen gleichzeitig
      - nichts    : POST /<controller>/demo ohne Parameter -> alle Felder als null
    Fehlende Werte erzeugen KEINEN Fehler, sondern erscheinen im Ergebnis als null.
  ----------------------------------------------------------------------------

  *)


procedure TDataModulStoredProcedures.Demo;
var
  // --- 1) URL-Parameter ---
  idText      : string;
  id          : Integer;
  idGesetzt   : Boolean;
  filter      : string;
  // --- 2) Body-Parameter ---
  name        : string;
  nameGesetzt : Boolean;
  menge       : Integer;
  mengeGesetzt: Boolean;
  // --- Antwort ---
  UrlObj, BodyObj, Ergebnis: TJSONObject;
begin
  // ===== 1) Parameter aus der URL (QueryString) =====
  // QueryFields.Values liefert IMMER einen String ('' wenn nicht vorhanden) -
  // also nie nil und nie eine Exception.

  // a) numerisch "id": sicher ueber StrToIntDef, Praesenz ueber ''-Pruefung
  idText    := Trim(Request.QueryFields.Values['id']);
  idGesetzt := idText <> '';
  id        := StrToIntDef(idText, 0);   // Default 0, falls fehlt oder keine Zahl

  // b) String "filter": '' bedeutet "nicht gesetzt"
  filter := Trim(Request.QueryFields.Values['filter']);

  // ===== 2) Parameter aus dem JSON-Body =====
  // Body-Parameter liest man ueber zwei Methoden der Basisklasse - fuer JEDEN
  // Parameter immer nach demselben Muster:
  //   isParamFromBody('x')  -> ist 'x' im Body vorhanden (und nicht null)?
  //   getParamFromBody('x') -> Wert von 'x' als String ('' wenn nicht vorhanden)
  //
  // Der Body wird dabei intern EINMAL geparst (leak-sicher) und beim Zerstoeren
  // des Moduls automatisch freigegeben. Deshalb hier KEIN ParseJSONObject und
  // KEIN try/finally noetig - und keine Gefahr eines Leaks.
  //
  // Werte kommen IMMER als String (so wie im JSON). Brauchst du eine Zahl,
  // wandelst du an der Aufrufstelle mit StrToIntDef - es gibt bewusst keine
  // typgetrennten Varianten.

  // a) String "name"
  nameGesetzt := isParamFromBody('name');
  name        := getParamFromBody('name');

  // b) Zahl "menge": String-Wert mit StrToIntDef in Integer wandeln
  mengeGesetzt := isParamFromBody('menge');
  menge        := StrToIntDef(getParamFromBody('menge'), 0);

  // ===== 3) Antwort aufbauen und senden =====
  // JsonOrNull(gesetzt, wert) -> Wert oder JSON null (eine Zeile pro Feld).
  // SendJson(obj)             -> setzt Content-Type + Status, sendet obj als
  //                              JSON und gibt es frei (auch verschachtelte
  //                              Objekte). Kein try/finally, kein manuelles Free.
  UrlObj := TJSONObject.Create;
  UrlObj.AddPair('id',     JsonOrNull(idGesetzt,    id));
  UrlObj.AddPair('filter', JsonOrNull(filter <> '', filter));

  BodyObj := TJSONObject.Create;
  BodyObj.AddPair('name',  JsonOrNull(nameGesetzt,  name));
  BodyObj.AddPair('menge', JsonOrNull(mengeGesetzt, menge));

  Ergebnis := TJSONObject.Create;
  Ergebnis.AddPair('url',  UrlObj);    // Ownership geht an Ergebnis ueber
  Ergebnis.AddPair('body', BodyObj);   // Ownership geht an Ergebnis ueber
  SendJson(Ergebnis);
end;


(*
  ===========================  SP_ZAHLUNGEN  ===========================
  Kapselt die Stored Procedure SP_ZAHLUNGEN(VORGANG, BEREICH, SELART).

  Die Prozedur ist SELECTABLE (enthaelt SUSPEND), liefert also ein
  Result-Set und wird per SELECT * FROM ... aufgerufen -- NICHT per
  EXECUTE PROCEDURE.

  ------------------------------- Eingabe -------------------------------
  Body (JSON):
    vorgang  CHAR(20)   PFLICHT. Rechnungsnummer = Belegfeld1 der FIBU.
                        Bei leerem Wert liefert die Prozedur nichts, daher
                        wird ein fehlender Parameter hier abgewiesen.
                        ACHTUNG: Bei bereich='TOUPAC' vergleicht die Prozedur
                        intern gegen T_VORGANG.RECHNUNGSNR (numerisch). Ein
                        nicht-numerischer Wert (z.B. 'GS18576') fuehrt dort zu
                        einem InterBase-Konversionsfehler -> HTTP 400.
                        Gutschein-Belege gehoeren nach bereich='GUTSCHEIN'.
    bereich  CHAR(20)   Optional. Von der Prozedur ausgewertet werden
                        'TOUPAC', 'TPSAMMEL' und 'GUTSCHEIN'. Bei anderen
                        Werten bleibt das Debitor-/Kreditorkonto intern
                        unbestimmt -- SELART 0 und 3 liefern dann leer.
    selart   INTEGER    Optional, Default 0.
                          0 = nur Zahlungen des Debitors
                          1 = alle Zahlungen
                          2 = Summe aller Zahlungen             (eine Zeile)
                          3 = Summe aller Zahlungen des Debitors(eine Zeile)

  ------------------------------ Rueckgabe ------------------------------
  Result-Set mit 14 Spalten im Standardformat von SerializeQuery
  (Objekt mit "header" und "data"):
    betrag, belegdatum, konto, text, debitor, erfasstdurch, erfasst_am,
    bezeichnung, kostelle1, kostelle2, vorlaufnr, journalisierungsnr,
    uebertragung, nr
  Bei SELART 2 und 3 ist nur betrag gefuellt, die uebrigen Spalten sind null.

  ----------------------------- Aufruf (Postman) ------------------------
    Methode : POST
    URL     : http://localhost/ibapi/storedprocedures/sp_zahlungen
    Header  : Authorization: Bearer <JWT-Token>
              Content-Type : application/json
    Body    : { "vorgang": "25000123", "bereich": "TOUPAC", "selart": 0 }
  ------------------------------------------------------------------------
*)

// Route: /storedprocedures/sp_zahlungen  |  Auth: true  |  LocalOnly: false
procedure TDataModulStoredProcedures.SP_Zahlungen;
// Body: { "vorgang": "25000123", "bereich": "TOUPAC", "selart": 0 }
var
  vorgang: string;
  bereich: string;
  selart:  Integer;
begin
  if not isParamFromBody('vorgang') then
    raise exception.Create('Parameter "vorgang" fehlt');

  vorgang := getParamFromBody('vorgang');
  bereich := getParamFromBody('bereich');
  selart  := StrToIntDef(getParamFromBody('selart'), 0);

  Query.Close;
  Query.SQL.Text := 'SELECT * FROM SP_ZAHLUNGEN(:vorgang, :bereich, :selart)';
  Query.ParamByName('vorgang').AsString := vorgang;
  Query.ParamByName('bereich').AsString := bereich;
  Query.ParamByName('selart').AsInteger := selart;
  Query.Open;

  // Kein Commit: reiner SELECT, es wurde keine Transaktion explizit gestartet
  // (StartTransaction/Commit nur bei schreibenden Operationen).
  Response.ContentType := 'application/json';
  Response.StatusCode  := 200;
  Response.Content     := SerializeQuery(Query);
end;


(*
  ===========================  BUILDGSFIBU  ===========================
  Kapselt die Stored Procedure BUILDGSFIBU(GSNR, BUCHTEXT).
  SCHREIBEND: erzeugt die FIBU-Buchung zu einem Gutschein.

  Ablauf in der Prozedur:
    - liest den Gutschein (GUTSCHEIN.NR = GSNR)
    - bricht OHNE Buchung ab, wenn FIRMENSTAMM.FIBUAKTIV <> 'JA'
    - ruft GEGENBUCHEN(GSNR, 'GS', TODAY, ...) auf (alte Buchungen
      loeschen bzw. gegenbuchen)
    - legt eine neue FIBU-Zeile mit ART='GS', RECHNUNGNR=GSNR an
      (bei KULANZ='JA' mit vertauschtem Soll/Haben und negativem Betrag)

  ------------------------------- Eingabe -------------------------------
  Body (JSON):
    gsnr      INTEGER       PFLICHT. Nummer des Gutscheins (GUTSCHEIN.NR).
    buchtext  VARCHAR(40)   Optional. Buchungstext; leer -> Name2 der
                            Adresse des Gutscheins.

  ------------------------------ Rueckgabe ------------------------------
    {"status":"OK","message":"..."}

  ----------------------------- Aufruf (Postman) ------------------------
    Methode : POST
    URL     : http://localhost/ibapi/storedprocedures/buildgsfibu
    Body    : { "gsnr": 18576, "buchtext": "Gutschein Mueller" }
  ------------------------------------------------------------------------
*)

// Route: /storedprocedures/buildgsfibu  |  Auth: true  |  LocalOnly: false
procedure TDataModulStoredProcedures.BuildGSFibu;
// Body: { "gsnr": 18576, "buchtext": "Gutschein Mueller" }
var
  gsnr:     Integer;
  buchtext: string;
begin
  if not isParamFromBody('gsnr') then
    raise exception.Create('Parameter "gsnr" fehlt');

  gsnr := StrToIntDef(getParamFromBody('gsnr'), 0);
  if gsnr <= 0 then
    raise exception.Create('Parameter "gsnr" ist keine gueltige Gutscheinnummer');

  buchtext := Copy(getParamFromBody('buchtext'), 1, 40);

  Query.Close;
  Query.SQL.Text := 'EXECUTE PROCEDURE BUILDGSFIBU(:gsnr, :buchtext)';
  Query.ParamByName('gsnr').AsInteger    := gsnr;
  Query.ParamByName('buchtext').AsString := buchtext;
  try
    Connection.StartTransaction;
    Query.ExecSQL;
    Connection.Commit;
  except
    on E: Exception do
    begin
      if Connection.InTransaction then
        Connection.Rollback;
      raise;
    end;
  end;

  Response.ContentType := 'application/json';
  Response.StatusCode  := 200;
  Response.Content     := CreateJsonResponse('OK',
    'BUILDGSFIBU fuer Gutschein ' + IntToStr(gsnr) + ' ausgefuehrt');
end;


(*
  =========================  GUTSCHEINSTORNO  =========================
  Kapselt die Stored Procedure GUTSCHEINSTORNO(GSNR, GRUND).
  SCHREIBEND: storniert einen Gutschein.

  Ablauf in der Prozedur:
    - bucht alle FIBU-Zeilen mit ART='GS' und RECHNUNGNR=GSNR mit
      negativem Betrag als ART='SG' gegen (Belegdatum TODAY, gebucht 'JA')
    - setzt GUTSCHEIN.STORNIERT='JA', STORNOGRUND=GRUND, STORNIERT_AM=TODAY

  Die Prozedur selbst verhindert eine Doppel-Stornierung NICHT zuverlaessig
  (SUSPEND bei bereits storniertem Gutschein, danach laeuft sie weiter).
  Daher prueft der Endpunkt VORHER:
    - Gutschein nicht vorhanden     -> Fehler
    - GUTSCHEIN.STORNIERT = 'JA'    -> Fehler, es wird nichts gebucht

  ------------------------------- Eingabe -------------------------------
  Body (JSON):
    gsnr   INTEGER    PFLICHT. Nummer des Gutscheins (GUTSCHEIN.NR).
    grund  CHAR(50)   Optional. Stornogrund.

  ------------------------------ Rueckgabe ------------------------------
    {"status":"OK","message":"..."}

  ----------------------------- Aufruf (Postman) ------------------------
    Methode : POST
    URL     : http://localhost/ibapi/storedprocedures/gutscheinstorno
    Body    : { "gsnr": 18576, "grund": "Kunde hat storniert" }
  ------------------------------------------------------------------------
*)

// Route: /storedprocedures/gutscheinstorno  |  Auth: true  |  LocalOnly: false
procedure TDataModulStoredProcedures.GutscheinStorno;
// Body: { "gsnr": 18576, "grund": "Kunde hat storniert" }
var
  gsnr:  Integer;
  grund: string;
  alterGrund: string;
begin
  if not isParamFromBody('gsnr') then
    raise exception.Create('Parameter "gsnr" fehlt');

  gsnr := StrToIntDef(getParamFromBody('gsnr'), 0);
  if gsnr <= 0 then
    raise exception.Create('Parameter "gsnr" ist keine gueltige Gutscheinnummer');

  grund := Copy(getParamFromBody('grund'), 1, 50);

  // Vorpruefung: existiert der Gutschein und ist er noch nicht storniert?
  Query.Close;
  Query.SQL.Text := 'SELECT STORNIERT, STORNOGRUND FROM GUTSCHEIN WHERE NR = :gsnr';
  Query.ParamByName('gsnr').AsInteger := gsnr;
  Query.Open;
  if Query.IsEmpty then
  begin
    Query.Close;
    raise exception.Create('Gutschein ' + IntToStr(gsnr) + ' nicht gefunden');
  end;
  if Trim(Query.FieldByName('STORNIERT').AsString) = 'JA' then
  begin
    alterGrund := Trim(Query.FieldByName('STORNOGRUND').AsString);
    Query.Close;
    raise exception.Create('Gutschein ' + IntToStr(gsnr) + ' ist bereits storniert'
      + ' (Grund: ' + alterGrund + ')');
  end;
  Query.Close;

  Query.SQL.Text := 'EXECUTE PROCEDURE GUTSCHEINSTORNO(:gsnr, :grund)';
  Query.ParamByName('gsnr').AsInteger := gsnr;
  Query.ParamByName('grund').AsString := grund;
  try
    Connection.StartTransaction;
    Query.ExecSQL;
    Connection.Commit;
  except
    on E: Exception do
    begin
      if Connection.InTransaction then
        Connection.Rollback;
      raise;
    end;
  end;

  Response.ContentType := 'application/json';
  Response.StatusCode  := 200;
  Response.Content     := CreateJsonResponse('OK',
    'Gutschein ' + IntToStr(gsnr) + ' storniert');
end;


(*
  ===========================  GEGENBUCHEN  ===========================
  Kapselt die Stored Procedure GEGENBUCHEN(VRECHNUNGNR, VART, VBELEGDATUM, VTEXT).
  SCHREIBEND: bucht die FIBU-Buchungen eines Belegs gegen.

  Ablauf in der Prozedur:
    - loescht alle noch NICHT gebuchten FIBU-Zeilen (ART, RECHNUNGNR)
    - bucht alle bereits gebuchten Zeilen mit negativem Betrag gegen
      (Belegdatum je nach FIRMENSTAMM.GEGENBUCHDATUM / FIBUKONFIG-Zeitraum)
    - archiviert die Zeilen (ARCHIV='JA', RECHNUNGNR=NULL, STAPEL=-2)
    - bei ART='TP' wird T_VORGANG.STAND hochgezaehlt

  ------------------------------- Eingabe -------------------------------
  Body (JSON):
    rechnungnr  INTEGER     PFLICHT. FIBU.RECHNUNGNR des Belegs.
    art         CHAR(2)     PFLICHT. FIBU.ART, z.B. 'GS' (Gutschein), 'TP'.
    belegdatum  TIMESTAMP   Optional, ISO-8601 (z.B. '2026-11-17').
                            Default: jetzt. ACHTUNG: wird von der Prozedur
                            derzeit NICHT ausgewertet.
    text        CHAR(40)    Optional. Ersetzt TEXT2 der Gegenbuchungen.

  ------------------------------ Rueckgabe ------------------------------
    {"status":"OK","message":"..."}

  ----------------------------- Aufruf (Postman) ------------------------
    Methode : POST
    URL     : http://localhost/ibapi/storedprocedures/gegenbuchen
    Body    : { "rechnungnr": 18576, "art": "GS", "text": "Korrektur" }
  ------------------------------------------------------------------------
*)

// Route: /storedprocedures/gegenbuchen  |  Auth: true  |  LocalOnly: false
procedure TDataModulStoredProcedures.GegenBuchen;
// Body: { "rechnungnr": 18576, "art": "GS", "belegdatum": "2026-11-17", "text": "Korrektur" }
var
  rechnungnr: Integer;
  art:        string;
  belegdatum: TDateTime;
  text:       string;
begin
  if not isParamFromBody('rechnungnr') then
    raise exception.Create('Parameter "rechnungnr" fehlt');
  if not isParamFromBody('art') then
    raise exception.Create('Parameter "art" fehlt');

  rechnungnr := StrToIntDef(getParamFromBody('rechnungnr'), 0);
  if rechnungnr <= 0 then
    raise exception.Create('Parameter "rechnungnr" ist keine gueltige Nummer');

  art := Trim(getParamFromBody('art'));
  if (art = '') or (Length(art) > 2) then
    raise exception.Create('Parameter "art" muss 1-2 Zeichen lang sein');

  belegdatum := Now;
  if isParamFromBody('belegdatum') then
    if not TryISO8601ToDate(getParamFromBody('belegdatum'), belegdatum, False) then
      raise exception.Create('Parameter "belegdatum" ist kein gueltiges Datum (ISO-8601, z.B. 2026-11-17)');

  text := Copy(getParamFromBody('text'), 1, 40);

  Query.Close;
  Query.SQL.Text := 'EXECUTE PROCEDURE GEGENBUCHEN(:rechnungnr, :art, :belegdatum, :text)';
  Query.ParamByName('rechnungnr').AsInteger  := rechnungnr;
  Query.ParamByName('art').AsString          := art;
  Query.ParamByName('belegdatum').AsDateTime := belegdatum;
  Query.ParamByName('text').AsString         := text;
  try
    Connection.StartTransaction;
    Query.ExecSQL;
    Connection.Commit;
  except
    on E: Exception do
    begin
      if Connection.InTransaction then
        Connection.Rollback;
      raise;
    end;
  end;

  Response.ContentType := 'application/json';
  Response.StatusCode  := 200;
  Response.Content     := CreateJsonResponse('OK',
    'GEGENBUCHEN fuer ' + art + ' ' + IntToStr(rechnungnr) + ' ausgefuehrt');
end;




end.
