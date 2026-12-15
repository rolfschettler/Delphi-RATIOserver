unit webUtils;

interface

uses
  System.NetEncoding, Data.DB, IOUTILS,
  System.Character,
  System.JSON,
  System.SyncObjs,
  Web.HTTPApp,
  System.IniFiles,
  System.SysUtils,
  System.Net.HttpClient, System.Net.URLClient,
  System.Classes;

type
  TConfigFile = class
  private
    class var FRequest           : TWebRequest;
    class var FCachedConfigFilename : string;        // einmalig ermittelter Pfad
    class var FConfigLock        : TCriticalSection; // schützt ersten Schreibzugriff

    class function GetDocumentRootFromCgi: string;

  public
    class constructor Create;
    class destructor  Destroy;

    class procedure init(pRequest: TWebRequest);
    class function  GetConfigfilename: string;
    class function  GetConfigValue(section: string; key: string; default: string = ''): string;
  end;

function ExcludeLastSlash(s: string): string;

function CreateJsonResponse(const AStatus, AMessage: string): string;
function BlobToBase64(Field: TField): string;
procedure SetBase64ToBlob(const Base64: string; AField: TField);
function GetValueCaseInsensitive(JsonObj: TJSONObject; const key: string): TJSONValue;

// Hilfen zum Antwort-Aufbau: liefern den Wert als JSON-Wert, wenn Gesetzt = True,
// sonst JSON null. Gedacht fuer AddPair(...). Beim JSON-Erzeugen ist der Typ
// relevant (Zahl 5 vs. String "5"), daher je ein Overload fuer String und Integer.
function JsonOrNull(Gesetzt: Boolean; const Value: string): TJSONValue; overload;
function JsonOrNull(Gesetzt: Boolean; Value: Integer): TJSONValue; overload;

// Leak-sicherer Ersatz für: TJSONObject.ParseJSONValue(X) as TJSONObject
// Liefert das TJSONObject (Aufrufer übernimmt Eigentum) oder nil, wenn der Inhalt
// kein gültiges JSON-Objekt ist. Nicht-Objekt-Werte werden freigegeben (kein Leak).
function ParseJSONObject(const AJson: string): TJSONObject;

// Rollen-Liste normalisieren: trennt an Zeilenumbruch (CR/LF), Komma und Semikolon,
// trimmt, wandelt in Kleinbuchstaben, entfernt Leereintraege und Dubletten.
// Ergebnis ist eine Komma-Liste, z.B. 'supervisor,dispo,/getadressen'.
function NormalizeRoleList(const ARoles: string): string;

// Rollenpruefung fuer eine Route.
//   UserRoles:  Rollen des Benutzers (Komma-Liste aus dem Token, Feld 'rollen')
//   RouteRoles: optionale Rollennamen der Route (Komma-Liste aus AddRoute)
//   Path:       aufgerufener Pfad (lowercase, ohne abschliessenden Slash)
// Zugriff, wenn UserRoles leer ist (= keine Einschraenkung), der Benutzer
// 'supervisor' hat, eine Benutzerrolle in RouteRoles vorkommt oder ein
// Benutzereintrag den Endpunkt selbst nennt ('/getadressen' bzw. '/adressen/*').
function HasRouteAccess(const UserRoles, RouteRoles, Path: string): boolean;

// Serialisiert ein geöffnetes Dataset als { "header": {...Feldtypen...}, "data": [...] }
// WithBlob = True: BLOB-Felder als Base64, sonst als Platzhalter 'BLOB'
// BlobAsString = True: binaere BLOB-Felder (ftBlob) als Klartext-String (ANSI)
//   statt Base64. Text-Blobs (ftMemo) kommen immer als Klartext.
// In Datenmodulen nicht direkt aufrufen: TDataModulBaseClass.SerializeQuery
// setzt BlobAsString anhand des Body-Parameters "blobformat".
function SerializeQuery(Dataset: TDataSet; WithBlob: Boolean = true;
  BlobAsString: Boolean = false): string;

// ---------------------------------------------------------------------------
// Umlautsicherer, case-insensitiver Textvergleich gegen die Datenbank
//
// Die Datenbank laeuft mit Zeichensatz NONE. UPPER() mappt dort NUR die
// ASCII-Buchstaben a-z, Umlaute bleiben unveraendert ('Müller' -> 'MüLLER').
// Delphis UpperCase()/LowerCase() verhalten sich genauso (loInvariantLocale),
// ein Vergleich UPPER(feld) = UPPER(:param) findet 'MÜLLER' bei Eingabe
// 'müller' deshalb NICHT. Ein CAST auf ISO8859_1/UTF8 scheitert ("Cannot
// transliterate character between character sets"), COLLATE UNICODE gibt es
// nicht -- ueber die Collation ist das Problem also nicht loesbar.
//
// Loesung: Die ASCII-Buchstaben werden auf beiden Seiten gleich normalisiert
// (Feld per UPPER, Parameter per UpperCaseAscii); fuer die Umlaute werden die
// drei moeglichen Schreibweisen geprueft -- wie eingegeben, komplett klein und
// komplett gross. LOWER() kennt InterBase hier nicht.
//
// Verwendung (Parameter in der Reihenfolge _asc, _asclo, _ascup setzen):
//   Q.SQL.Text := 'SELECT nr FROM REGISTRIERUNG WHERE ' +
//                 CaseInsCondition('username', 'username');
//   Q.ParamByName('username_asc').AsString   := UpperCaseAscii(Wert);
//   Q.ParamByName('username_asclo').AsString := UpperCaseAscii(ToLowerUni(Wert));
//   Q.ParamByName('username_ascup').AsString := UpperCaseAscii(ToUpperUni(Wert));
// ---------------------------------------------------------------------------

// Bildet exakt das UPPER() der Datenbank nach: nur ASCII a-z, Umlaute bleiben.
function UpperCaseAscii(const AValue: string): string;

// Gross-/Kleinschreibung inklusive Umlauten -- im Gegensatz zu UpperCase und
// LowerCase, die nur ASCII umwandeln. Zeichenweise ueber den TCharHelper, damit
// das Ergebnis nicht von der Locale des Dienstkontos abhaengt.
// Hinweis: 'ß' bleibt 'ß' (die Umwandlung zu 'SS' verlaengert den String).
function ToUpperUni(const AValue: string): string;
function ToLowerUni(const AValue: string): string;

// Liefert die Vergleichsbedingung fuer ein Feld, z.B.
//   CaseInsCondition('name1', 'name1') ->
//   '(UPPER(name1) = :name1_asc OR UPPER(name1) = :name1_asclo OR ...)'
function CaseInsCondition(const AField, APrefix: string): string;

implementation

// ---------------------------------------------------------------------------
// Base64-Encoder OHNE Zeilenumbrueche
//
// TNetEncoding.Base64 ist eine MIME-Instanz (RFC 2045) und bricht die Ausgabe
// alle 76 Zeichen mit CRLF um. Das ist zwar gueltiges Base64, aber:
//   - strikte Parser (RFC 4648) lehnen die Umbrueche ab,
//   - in der JSON-Ansicht von Postman/Bruno erscheinen sie als literale
//     Escape-Sequenzen und ueberleben ein Copy-Paste nicht,
//   - die Blob-Pruefung von insertT_Bildtext wies die eigene GET-Ausgabe ab.
// FBase64NoWrap ist mit CharsPerLine = 0 konfiguriert und liefert deshalb eine
// einzige durchgehende Zeile. Kodieren aendert den Zustand der Instanz nicht,
// sie ist daher wie TNetEncoding.Base64 aus mehreren Threads nutzbar
// (Apache-DLL). Erzeugt/freigegeben in initialization/finalization.
// ---------------------------------------------------------------------------
var
  FBase64NoWrap: TBase64Encoding;


// ---------------------------------------------------------------------------
// Hilfsfunktionen
// ---------------------------------------------------------------------------

// Siehe Erlaeuterung im interface-Teil.
function UpperCaseAscii(const AValue: string): string;
var
  i: Integer;
begin
  Result := AValue;
  for i := 1 to Length(Result) do
    if CharInSet(Result[i], ['a' .. 'z']) then
      Result[i] := Chr(Ord(Result[i]) - 32);
end;

function ToUpperUni(const AValue: string): string;
var
  i: Integer;
begin
  Result := AValue;
  for i := 1 to Length(Result) do
    Result[i] := Result[i].ToUpper;
end;

function ToLowerUni(const AValue: string): string;
var
  i: Integer;
begin
  Result := AValue;
  for i := 1 to Length(Result) do
    Result[i] := Result[i].ToLower;
end;

function CaseInsCondition(const AField, APrefix: string): string;
begin
  Result := '(UPPER(' + AField + ') = :' + APrefix + '_asc' +
            ' OR UPPER(' + AField + ') = :' + APrefix + '_asclo' +
            ' OR UPPER(' + AField + ') = :' + APrefix + '_ascup)';
end;

function ExcludeLastSlash(s: string): string;
begin
  Result := s;
  if (Result <> '') and (Result[Length(Result)] = '/') then
    SetLength(Result, Length(Result) - 1);
end;

function CreateJsonResponse(const AStatus, AMessage: string): string;
var
  JSONObject: TJSONObject;
begin
  JSONObject := TJSONObject.Create;
  try
    JSONObject.AddPair('status',  AStatus);
    JSONObject.AddPair('message', AMessage);
    Result := JSONObject.ToString;
  finally
    JSONObject.Free;
  end;
end;

function BlobToBase64(Field: TField): string;
var
  Stream: TMemoryStream;
begin
  if Field.IsNull then
    Exit('');
  Stream := TMemoryStream.Create;
  try
    TBlobField(Field).SaveToStream(Stream);
    Stream.Position := 0;
    Result := FBase64NoWrap.EncodeBytesToString(Stream.Memory, Stream.Size);
  finally
    Stream.Free;
  end;
end;

procedure SetBase64ToBlob(const Base64: string; AField: TField);
var
  Bytes  : TBytes;
  Stream : TMemoryStream;
begin
  Bytes  := TNetEncoding.Base64.DecodeStringToBytes(Base64);
  Stream := TMemoryStream.Create;
  try
    if Length(Bytes) > 0 then
      Stream.WriteBuffer(Bytes[0], Length(Bytes)); // Bytes[0]: Daten schreiben, nicht die Array-Variable
    Stream.Position := 0;
    TBlobField(AField).LoadFromStream(Stream);
  finally
    Stream.Free;
  end;
end;

function GetValueCaseInsensitive(JsonObj: TJSONObject; const key: string): TJSONValue;
var
  Pair: TJSONPair;
begin
  Result := nil;
  for Pair in JsonObj do
    if SameText(Pair.JSONString.Value, key) then
    begin
      Result := Pair.JsonValue;
      Exit;
    end;
end;

function JsonOrNull(Gesetzt: Boolean; const Value: string): TJSONValue;
begin
  if Gesetzt then
    Result := TJSONString.Create(Value)
  else
    Result := TJSONNull.Create;
end;

function JsonOrNull(Gesetzt: Boolean; Value: Integer): TJSONValue;
begin
  if Gesetzt then
    Result := TJSONNumber.Create(Value)
  else
    Result := TJSONNull.Create;
end;

function ParseJSONObject(const AJson: string): TJSONObject;
var
  V: TJSONValue;
begin
  Result := nil;
  V := TJSONObject.ParseJSONValue(AJson);
  if V is TJSONObject then
    Result := TJSONObject(V)
  else
    V.Free;   // nil-sicher; gibt geparste Nicht-Objekt-Werte frei
end;

function NormalizeRoleList(const ARoles: string): string;
var
  Parts: TArray<string>;
  Seen: TStringList;
  S: string;
begin
  Result := '';
  Parts := ARoles.Split([#13, #10, ',', ';']);
  Seen := TStringList.Create;
  try
    Seen.CaseSensitive := false;
    for S in Parts do
    begin
      var R := LowerCase(Trim(S));
      if (R = '') or (Seen.IndexOf(R) >= 0) then
        continue;
      Seen.Add(R);
    end;
    Seen.Delimiter := ',';
    Seen.StrictDelimiter := true;
    Result := Seen.DelimitedText;
  finally
    Seen.Free;
  end;
end;

function HasRouteAccess(const UserRoles, RouteRoles, Path: string): boolean;
var
  UserList, RouteList: TArray<string>;
  U, R, Prefix, APath: string;
begin
  Result := false;

  // Keine Rollen hinterlegt = keine Einschraenkung
  if NormalizeRoleList(UserRoles) = '' then
    exit(true);

  APath := LowerCase(ExcludeLastSlash(Path));
  UserList := NormalizeRoleList(UserRoles).Split([',']);
  RouteList := NormalizeRoleList(RouteRoles).Split([',']);

  for U in UserList do
  begin
    // Supervisor darf alles
    if U = 'supervisor' then
      exit(true);

    // Benutzerrolle ist fuer die Route freigegeben
    for R in RouteList do
      if U = R then
        exit(true);

    // Benutzereintrag nennt den Endpunkt direkt ('/getadressen' oder 'getadressen')
    if U.StartsWith('/') then
      Prefix := U
    else
      Prefix := '/' + U;
    if Prefix.EndsWith('*') then
    begin
      Prefix := ExcludeLastSlash(Prefix.TrimRight(['*']));
      if APath.StartsWith(Prefix + '/') then
        exit(true);
    end
    else if ExcludeLastSlash(Prefix) = APath then
      exit(true);
  end;
end;

// ---------------------------------------------------------------------------
// TConfigFile
// ---------------------------------------------------------------------------

class constructor TConfigFile.Create;
begin
  FRequest              := nil;
  FCachedConfigFilename := '';
  FConfigLock           := TCriticalSection.Create;
end;

class destructor TConfigFile.Destroy;
begin
  FConfigLock.Free;
end;

class procedure TConfigFile.init(pRequest: TWebRequest);
begin
  // Request wird nur noch benötigt wenn der Pfad noch nicht gecacht ist.
  // Wir speichern ihn kurz, GetConfigfilename holt ihn sich falls nötig.
  FConfigLock.Enter;
  try
    FRequest := pRequest;
  finally
    FConfigLock.Leave;
  end;
end;

class function TConfigFile.GetDocumentRootFromCgi: string;
// ACHTUNG: darf nur aus GetConfigfilename innerhalb des Locks aufgerufen werden!
var
  ExePath      : string;
  RelScriptName: string;
  SlashCount   : Integer;
  i            : Integer;
begin
  ExePath       := ExcludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  RelScriptName := FRequest.ScriptName;

  while Pos('//', RelScriptName) > 0 do
    RelScriptName := StringReplace(RelScriptName, '//', '/', [rfReplaceAll]);
  while (Length(RelScriptName) > 0) and (RelScriptName[Length(RelScriptName)] = '/') do
    SetLength(RelScriptName, Length(RelScriptName) - 1);

  SlashCount := 0;
  for i := 1 to Length(RelScriptName) do
    if RelScriptName[i] = '/' then
      Inc(SlashCount);

  for i := 1 to SlashCount - 1 do
    ExePath := ExtractFilePath(ExcludeTrailingPathDelimiter(ExePath));

  Result := IncludeTrailingPathDelimiter(ExePath);
end;

class function TConfigFile.GetConfigfilename: string;
var
  root    : string;
  DocRoot : string;
  filename: string;
begin
  // Schneller Pfad: Dateiname bereits bekannt → kein Lock nötig
  // (FCachedConfigFilename wird nur einmal von '' auf einen Wert gesetzt,
  //  danach nie mehr geändert → sicheres Lesen ohne Lock)
  if FCachedConfigFilename <> '' then
  begin
    Result := FCachedConfigFilename;
    Exit;
  end;

  // Langsamer Pfad: einmalig ermitteln, mit Lock absichern
  FConfigLock.Enter;
  try
    // Nochmal prüfen – ein anderer Thread könnte inzwischen gesetzt haben
    if FCachedConfigFilename = '' then
    begin
      if FRequest = nil then
        raise Exception.Create('TConfigFile.init() wurde noch nicht aufgerufen.');

      root    := GetDocumentRootFromCgi;
      DocRoot := ExtractFilePath(ExcludeTrailingPathDelimiter(root));
      DocRoot := IncludeTrailingPathDelimiter(DocRoot);
      filename := DocRoot + 'cgi-config\config.ini';

      if not FileExists(filename) then
        raise Exception.Create('Configfile (' + filename + ') ist nicht vorhanden.');

      FCachedConfigFilename := filename;  // atomar schreiben
    end;
    Result := FCachedConfigFilename;
  finally
    FConfigLock.Leave;
  end;
end;

class function TConfigFile.GetConfigValue(section: string; key: string; default: string = ''): string;
var
  Ini        : TIniFile;
  inifilename: string;
begin
  inifilename := GetConfigfilename;
  Ini := TIniFile.Create(inifilename);
  try
    Result := Ini.ReadString(section, key, '');

    if (Result = '') and (default <> '') then
      Result := default;

    if Result = '' then
      raise Exception.Create(section + ' / ' + key + ': ist nicht in Configfile definiert.');
  finally
    Ini.Free;
  end;
end;

// ---------------------------------------------------------------------------
// SerializeQuery
// ---------------------------------------------------------------------------

function SerializeQuery(Dataset: TDataSet; WithBlob: Boolean;
  BlobAsString: Boolean): string;
var
  JSONArray  : TJSONArray;
  JSONdata   : TJSONObject;
  JSONheader : TJSONObject;
  row        : TJSONObject;
  i          : Integer;
  Field      : TField;
  dt         : TDateTime;
begin
  row        := nil;
  JSONArray  := TJSONArray.Create;
  JSONheader := TJSONObject.Create;
  JSONdata   := TJSONObject.Create;
  try
    // Header: Feldname → Delphi-Typ
    for i := 0 to Dataset.Fields.Count - 1 do
    begin
      Field := Dataset.Fields[i];
      case Field.DataType of
        ftFloat, ftCurrency, ftBCD, ftFMTBcd:
          JSONheader.AddPair(LowerCase(Field.FieldName), 'ftfloat');
        ftDate:
          JSONheader.AddPair(LowerCase(Field.FieldName), 'ftdate');
        ftTime, ftDateTime, ftTimeStamp:
          JSONheader.AddPair(LowerCase(Field.FieldName), 'ftdatetime');
        ftBoolean:
          JSONheader.AddPair(LowerCase(Field.FieldName), 'ftinteger');
        ftInteger, ftSmallint, ftWord, ftLargeint, ftAutoInc:
          JSONheader.AddPair(LowerCase(Field.FieldName), 'ftinteger');
        ftBlob:
          JSONheader.AddPair(LowerCase(Field.FieldName), 'ftblob');
      else
        JSONheader.AddPair(LowerCase(Field.FieldName), 'ftstring ' + IntToStr(Field.Size));
      end;
    end;

    // Daten
    Dataset.First;
    while not Dataset.Eof do
    begin
      row := TJSONObject.Create;
      for i := 0 to Dataset.Fields.Count - 1 do
      begin
        Field := Dataset.Fields[i];
        if Field.IsNull then
          row.AddPair(LowerCase(Field.FieldName), TJSONNull.Create)
        else
          case Field.DataType of
            ftFloat, ftCurrency, ftBCD, ftFMTBcd:
              row.AddPair(LowerCase(Field.FieldName),
                TJSONNumber.Create(StringReplace(Field.AsString, ',', '.', [rfReplaceAll])));
            ftDate:
              row.AddPair(LowerCase(Field.FieldName),
                FormatDateTime('yyyy-mm-dd', Field.AsDateTime));
            ftTime, ftDateTime, ftTimeStamp:
              begin
                dt := Field.AsDateTime;
                if Frac(dt) = 0 then
                  row.AddPair(LowerCase(Field.FieldName), FormatDateTime('yyyy-mm-dd', dt))
                else
                  row.AddPair(LowerCase(Field.FieldName), FormatDateTime('yyyy-mm-dd hh:nn:ss', dt));
              end;
            ftBoolean:
              row.AddPair(LowerCase(Field.FieldName), TJSONBool.Create(Field.AsBoolean));
            ftInteger, ftSmallint, ftWord, ftLargeint, ftAutoInc:
              row.AddPair(LowerCase(Field.FieldName), TJSONNumber.Create(Field.AsInteger));
            ftBlob:
              if not WithBlob then
                row.AddPair(LowerCase(Field.FieldName), 'BLOB')
              else if BlobAsString then
                // DB-Zeichensatz NONE -> Bytes als ANSI interpretieren (wie ftMemo)
                row.AddPair(LowerCase(Field.FieldName),
                  TEncoding.ANSI.GetString(TBlobField(Field).AsBytes))
              else
                row.AddPair(LowerCase(Field.FieldName), BlobToBase64(Field));
          else
            row.AddPair(LowerCase(Field.FieldName), Field.AsString);
          end;
      end;
      JSONArray.AddElement(row);
      row := nil;
      Dataset.Next;
    end;

    JSONdata.AddPair('header', JSONheader);
    JSONheader := nil;
    JSONdata.AddPair('data', JSONArray);
    JSONArray  := nil;
    Result := JSONdata.ToJSON;
  finally
    JSONdata.Free;
    if Assigned(JSONArray)  then JSONArray.Free;
    if Assigned(JSONheader) then JSONheader.Free;
    if Assigned(row)        then row.Free;
  end;
end;


initialization
  // CharsPerLine = 0 -> keine Zeilenumbrueche in der Base64-Ausgabe.
  FBase64NoWrap := TBase64Encoding.Create(0);

finalization
  FreeAndNil(FBase64NoWrap);

end.
