unit DataModulTouristikClass;

interface

uses
  webutils,
  Web.HTTPApp, System.JSON, System.SysUtils, System.Classes,
  DataModulTableBaseClass, FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf, FireDAC.Stan.Async, FireDAC.DApt, FireDAC.UI.Intf, FireDAC.Stan.Def,
  FireDAC.Stan.Pool, FireDAC.Phys, FireDAC.Phys.IB, FireDAC.Phys.IBDef, FireDAC.VCLUI.Wait, Data.DB, FireDAC.Comp.Client, FireDAC.Comp.DataSet;

type
  TDataModulTouristik = class(TDataModulTableBase)
    procedure DataModuleCreate(Sender: TObject);
  public
    procedure Demo;
    procedure getGebucht;
    procedure getGebuchtFiltered;
    procedure getGebuchtById;
    procedure getGebuchtKey;
    procedure insertGebucht;
    procedure updateGebucht;
    procedure deleteGebucht;
  end;

function CreateDataModulTouristik(Request: TWebRequest; Response: TWebResponse): TObject;

implementation

function CreateDataModulTouristik(Request: TWebRequest; Response: TWebResponse): TObject;
begin
  Result := TDataModulTouristik.Create(Request, Response);
end;

{%CLASSGROUP 'Vcl.Controls.TControl'}
{$R *.dfm}

{ TDataModulTouristik }

procedure TDataModulTouristik.DataModuleCreate(Sender: TObject);
begin
  inherited;
end;

(*
  ============================  DEMO-Endpunkt  ============================
  Referenz-Vorlage fuer die Entwicklung neuer Endpunkte.
  Demonstriert den SICHEREN Zugriff auf Parameter aus zwei Quellen und den
  Umgang mit fehlenden Werten (ein, mehrere oder gar kein Parameter gesetzt).

  Quellen:
    1) URL / QueryString  -> Request.QueryFields   (Beispiel-Parameter: id, filter)
    2) JSON-Body          -> isParamFromBody / getParamFromBody        (Beispiel-Parameter: name, menge)

  ----------------------------- Aufruf (Postman) -----------------------------
    Methode : POST   (GET reicht, wenn nur URL-Parameter genutzt werden)
    URL     : http://localhost:<port>/ibapi/touristik/demo?id=42&filter=Mueller
    Header  : Authorization: Bearer <JWT-Token>     (Route verlangt Auth)
              Content-Type : application/json
    Body    : (raw / JSON, optional)
              { "name": "Helga", "menge": 5 }

    Test-Kombinationen:
      - nur URL   : POST /touristik/demo?id=42&filter=Mueller   (Body leer lassen)
      - nur Body  : POST /touristik/demo   Body { "name":"Helga","menge":5 }
      - gemischt  : beide Quellen gleichzeitig
      - nichts    : POST /touristik/demo ohne Parameter -> alle Felder als null
    Fehlende Werte erzeugen KEINEN Fehler, sondern erscheinen im Ergebnis als null.
  ----------------------------------------------------------------------------
*)
procedure TDataModulTouristik.Demo;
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

// Route: /touristik/getgebucht  |  Auth: true  |  LocalOnly: false
procedure TDataModulTouristik.getGebucht;
// Body: { "fields": ["nr","vorgang","reisenr",...] | "*", "orderby": "nr" }
const
  ALLOWED: array[0..59] of string = (
    'nr','vorgang','datum','reisenr','kundennr','rechnungan','anrede','name1','name2','name3',
    'land','plz','ort','strasse','agenturcode','kennzeichen','optionsdatum','gesamtpreis','personen','bemerkung',
    'direktinkasso','kategorie','storniert','verbucht','uebernommen','geaendert_am','geaendert_von','bearbeiter','sammeln','status',
    'expedient','zuabschlagtext','zuabschlagbetrag','zuabschlagart','text','stornodatum','stationid','rueckkehr','rueckfahrt','terminnr',
    'vw','telefon1','nachbuchung','rueckreisenr','stornogrund','stornodurch','orgpreis','hinbusnr','ruckbusnr','tgedruckt',
    'bgedruckt','stand','gesamtpreisalt','stornonr','stornobuchung','haupttext','textfeld1','datumfeld1','vertrag','fibu_archiv_am'
  );
begin
  DoSelect('GEBUCHT', ALLOWED);
end;

// Route: /touristik/getgebuchtfiltered  |  Auth: true  |  LocalOnly: false
procedure TDataModulTouristik.getGebuchtFiltered;
// Body: { "fields": [...] | "*", "reisenr": "...", "storniert": "JA", "orderby": "datum" }
// Alle Filter-Parameter sind optional – nur im Body vorhandene Parameter werden als WHERE-Bedingung eingesetzt.
// Blob-Feld 'haupttext' ist nur in ALLOWED, nicht als Filter.
const
  ALLOWED: array[0..59] of string = (
    'nr','vorgang','datum','reisenr','kundennr','rechnungan','anrede','name1','name2','name3',
    'land','plz','ort','strasse','agenturcode','kennzeichen','optionsdatum','gesamtpreis','personen','bemerkung',
    'direktinkasso','kategorie','storniert','verbucht','uebernommen','geaendert_am','geaendert_von','bearbeiter','sammeln','status',
    'expedient','zuabschlagtext','zuabschlagbetrag','zuabschlagart','text','stornodatum','stationid','rueckkehr','rueckfahrt','terminnr',
    'vw','telefon1','nachbuchung','rueckreisenr','stornogrund','stornodurch','orgpreis','hinbusnr','ruckbusnr','tgedruckt',
    'bgedruckt','stand','gesamtpreisalt','stornonr','stornobuchung','haupttext','textfeld1','datumfeld1','vertrag','fibu_archiv_am'
  );
  // Eine Bedingung pro Parameter (Index muss mit FILTER_PARAMS übereinstimmen).
  CONDITIONS: array[0..58] of string = (
    'nr = :nr',
    'vorgang = :vorgang',
    'datum = :datum',
    'reisenr = :reisenr',
    'kundennr = :kundennr',
    'rechnungan = :rechnungan',
    'anrede = :anrede',
    'name1 = :name1',
    'name2 = :name2',
    'name3 = :name3',
    'land = :land',
    'plz = :plz',
    'ort = :ort',
    'strasse = :strasse',
    'agenturcode = :agenturcode',
    'kennzeichen = :kennzeichen',
    'optionsdatum = :optionsdatum',
    'gesamtpreis = :gesamtpreis',
    'personen = :personen',
    'bemerkung = :bemerkung',
    'direktinkasso = :direktinkasso',
    'kategorie = :kategorie',
    'storniert = :storniert',
    'verbucht = :verbucht',
    'uebernommen = :uebernommen',
    'geaendert_am = :geaendert_am',
    'geaendert_von = :geaendert_von',
    'bearbeiter = :bearbeiter',
    'sammeln = :sammeln',
    'status = :status',
    'expedient = :expedient',
    'zuabschlagtext = :zuabschlagtext',
    'zuabschlagbetrag = :zuabschlagbetrag',
    'zuabschlagart = :zuabschlagart',
    'text = :text',
    'stornodatum = :stornodatum',
    'stationid = :stationid',
    'rueckkehr = :rueckkehr',
    'rueckfahrt = :rueckfahrt',
    'terminnr = :terminnr',
    'vw = :vw',
    'telefon1 = :telefon1',
    'nachbuchung = :nachbuchung',
    'rueckreisenr = :rueckreisenr',
    'stornogrund = :stornogrund',
    'stornodurch = :stornodurch',
    'orgpreis = :orgpreis',
    'hinbusnr = :hinbusnr',
    'ruckbusnr = :ruckbusnr',
    'tgedruckt = :tgedruckt',
    'bgedruckt = :bgedruckt',
    'stand = :stand',
    'gesamtpreisalt = :gesamtpreisalt',
    'stornonr = :stornonr',
    'stornobuchung = :stornobuchung',
    'textfeld1 = :textfeld1',
    'datumfeld1 = :datumfeld1',
    'vertrag = :vertrag',
    'fibu_archiv_am = :fibu_archiv_am'
  );
  FILTER_PARAMS: array[0..58] of string = (
    'nr', 'vorgang', 'datum', 'reisenr', 'kundennr', 'rechnungan', 'anrede', 'name1', 'name2', 'name3',
    'land', 'plz', 'ort', 'strasse', 'agenturcode', 'kennzeichen', 'optionsdatum', 'gesamtpreis', 'personen', 'bemerkung',
    'direktinkasso', 'kategorie', 'storniert', 'verbucht', 'uebernommen', 'geaendert_am', 'geaendert_von', 'bearbeiter', 'sammeln', 'status',
    'expedient', 'zuabschlagtext', 'zuabschlagbetrag', 'zuabschlagart', 'text', 'stornodatum', 'stationid', 'rueckkehr', 'rueckfahrt', 'terminnr',
    'vw', 'telefon1', 'nachbuchung', 'rueckreisenr', 'stornogrund', 'stornodurch', 'orgpreis', 'hinbusnr', 'ruckbusnr', 'tgedruckt',
    'bgedruckt', 'stand', 'gesamtpreisalt', 'stornonr', 'stornobuchung', 'textfeld1', 'datumfeld1', 'vertrag', 'fibu_archiv_am'
  );
begin
  DoSelectFilteredDynamic('GEBUCHT', ALLOWED, CONDITIONS, FILTER_PARAMS);
end;

// Route: /touristik/getgebuchtbyid  |  Auth: true  |  LocalOnly: false
procedure TDataModulTouristik.getGebuchtById;
// Body: { "nr": 42, "fields": [...] | "*" }
const
  ALLOWED: array[0..59] of string = (
    'nr','vorgang','datum','reisenr','kundennr','rechnungan','anrede','name1','name2','name3',
    'land','plz','ort','strasse','agenturcode','kennzeichen','optionsdatum','gesamtpreis','personen','bemerkung',
    'direktinkasso','kategorie','storniert','verbucht','uebernommen','geaendert_am','geaendert_von','bearbeiter','sammeln','status',
    'expedient','zuabschlagtext','zuabschlagbetrag','zuabschlagart','text','stornodatum','stationid','rueckkehr','rueckfahrt','terminnr',
    'vw','telefon1','nachbuchung','rueckreisenr','stornogrund','stornodurch','orgpreis','hinbusnr','ruckbusnr','tgedruckt',
    'bgedruckt','stand','gesamtpreisalt','stornonr','stornobuchung','haupttext','textfeld1','datumfeld1','vertrag','fibu_archiv_am'
  );
begin
  DoSelectOne('GEBUCHT', ALLOWED, 'nr');
end;

// Route: /touristik/getgebuchtkey  |  Auth: true  |  LocalOnly: false
procedure TDataModulTouristik.getGebuchtKey;
begin
  // Hinweis: GEBUCHT_NR_GEN liefert die nr (Primärschlüssel). GEBUCHT_VORGANG_GEN gehört zur
  // Vorgangsnummer ('BU' || n) und wird vom Trigger TI2_GEBUCHT verwendet (Abstimmung Nutzer 2026-11-18).
  Query.SQL.Text := 'SELECT GEN_ID(GEBUCHT_NR_GEN,1) AS nr FROM RDB$DATABASE';
  Query.Open;
  Response.ContentType := 'application/json';
  Response.StatusCode  := 200;
  Response.Content     := SerializeQuery(Query);
end;

// Route: /touristik/insertgebucht  |  Auth: true  |  LocalOnly: false
procedure TDataModulTouristik.insertGebucht;
// Body: { "reisenr": "...", "kundennr": 10003, "personen": 2, ... }
const
  ALLOWED: array[0..59] of string = (
    'nr','vorgang','datum','reisenr','kundennr','rechnungan','anrede','name1','name2','name3',
    'land','plz','ort','strasse','agenturcode','kennzeichen','optionsdatum','gesamtpreis','personen','bemerkung',
    'direktinkasso','kategorie','storniert','verbucht','uebernommen','geaendert_am','geaendert_von','bearbeiter','sammeln','status',
    'expedient','zuabschlagtext','zuabschlagbetrag','zuabschlagart','text','stornodatum','stationid','rueckkehr','rueckfahrt','terminnr',
    'vw','telefon1','nachbuchung','rueckreisenr','stornogrund','stornodurch','orgpreis','hinbusnr','ruckbusnr','tgedruckt',
    'bgedruckt','stand','gesamtpreisalt','stornonr','stornobuchung','haupttext','textfeld1','datumfeld1','vertrag','fibu_archiv_am'
  );
begin
  DoInsert('GEBUCHT', ALLOWED);
end;

// Route: /touristik/updategebucht  |  Auth: true  |  LocalOnly: false
procedure TDataModulTouristik.updateGebucht;
// Body: { "nr": 42, "bemerkung": "...", ... }
const
  ALLOWED: array[0..59] of string = (
    'nr','vorgang','datum','reisenr','kundennr','rechnungan','anrede','name1','name2','name3',
    'land','plz','ort','strasse','agenturcode','kennzeichen','optionsdatum','gesamtpreis','personen','bemerkung',
    'direktinkasso','kategorie','storniert','verbucht','uebernommen','geaendert_am','geaendert_von','bearbeiter','sammeln','status',
    'expedient','zuabschlagtext','zuabschlagbetrag','zuabschlagart','text','stornodatum','stationid','rueckkehr','rueckfahrt','terminnr',
    'vw','telefon1','nachbuchung','rueckreisenr','stornogrund','stornodurch','orgpreis','hinbusnr','ruckbusnr','tgedruckt',
    'bgedruckt','stand','gesamtpreisalt','stornonr','stornobuchung','haupttext','textfeld1','datumfeld1','vertrag','fibu_archiv_am'
  );
begin
  DoUpdate('GEBUCHT', ALLOWED, 'nr');
end;

// Route: /touristik/deletegebucht  |  Auth: true  |  LocalOnly: false
procedure TDataModulTouristik.deleteGebucht;
// Body: { "nr": 42 }
begin
  DoDelete('GEBUCHT', 'nr');
end;




end.
