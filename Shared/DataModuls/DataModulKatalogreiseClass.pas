unit DataModulKatalogreiseClass;

interface

uses
  Web.HTTPApp,   System.JSON,
  DataModulTableBaseClass,
  System.SysUtils, System.Classes, DataModulBaseClass, FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf, FireDAC.Stan.Async, FireDAC.DApt, FireDAC.UI.Intf,
  FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Phys, FireDAC.Phys.IB, FireDAC.Phys.IBDef, FireDAC.VCLUI.Wait, Data.DB, FireDAC.Comp.Client, FireDAC.Comp.DataSet,
  FireDAC.Phys.IBBase, Xml.xmldom, Xml.Win.msxmldom, Xml.XMLDoc, Xml.XMLIntf;

(*
  Controller Katalogreise
  Übernommen aus DataReaderModul (Projekt Exporttest, FireDAC-Fassung). Erzeugt die Katalog-/Reise-XML
  der Webbuchung; die Querys laufen über die geerbte Connection (Zugangsdaten aus config.ini).
  Endpunkte: /katalogreise/demo, /katalogreise/get_katalogreise
*)

type
  // Callback für NestedDataSetToXml: wird für jedes geschriebene Feld aufgerufen
  TValidateFieldEvent = procedure(Sender: TObject; Node: IXmlNode) of object;

  TDataModulKatalogreise = class(TDataModulTableBase)
    Reise: TFDQuery;
    Reisetext: TFDQuery;
    ReiseSource: TDataSource;
    katalogreisetext: TFDQuery;
    ltraeger: TFDQuery;
    ltraegersource: TDataSource;
    paket: TFDQuery;
    IntegerField1: TIntegerField;
    IBStringField1: TStringField;
    paketleistung: TFDQuery;
    paketsource: TDataSource;
    Beschreibung: TFDQuery;
    Image: TFDQuery;
    Leistungsbeschreibung: TFDQuery;
    paketleistungSource: TDataSource;
    Leistungsimage: TFDQuery;
    Reisetermin: TFDQuery;
    DateTimeField1: TDateTimeField;
    DateTimeField2: TDateTimeField;
    pakettext: TFDQuery;
    Katalog: TFDQuery;
    KatalogSource: TDataSource;
    PreisQuery: TFDQuery;
    t_leistung: TFDQuery;
    t_leistungsource: TDataSource;
    LeistungText: TFDQuery;
    Leistungbild: TFDQuery;
    paketleistungPACKAGENR: TIntegerField;
    paketleistungLTRAEGERNR: TIntegerField;
    paketleistungLEISTUNGNR: TIntegerField;
    paketleistungREISELEISTUNGNR: TIntegerField;
    paketleistungLEISTUNGSTRAEGER: TStringField;
    paketleistungLEISTUNG: TStringField;
    paketleistungTYP: TIntegerField;
    paketleistungINTERNET: TStringField;
    Zustieg: TFDQuery;
    ReiseterminTERMINNR: TIntegerField;
    ReiseKATALOG: TStringField;
    ReiseKATALOGJAHR: TIntegerField;
    ReiseLAND: TStringField;
    ReiseREGION: TStringField;
    ReiseSUCHBEGRIFF: TStringField;
    ReiseZIEL: TStringField;
    ReiseREISETHEMA: TStringField;
    ReiseKATEGORIE: TBlobField;
    ReiseINTERNET: TStringField;
    ReiseKATALOGCODE: TStringField;
    ReiseREISECODE: TStringField;
    ReiseBEFKATEGORIE: TStringField;
    ReiseANGEBOT: TStringField;
    ReiseREISESTAUS: TIntegerField;
    ReiseMINIMUMPERS: TIntegerField;
    ReiseMAXIMUMPERS: TIntegerField;
    ReiseYKOORD: TStringField;
    ReiseXKOORD: TStringField;
    ReiseREISENR: TIntegerField;
    ReiseKATALOGREISENR: TIntegerField;
    ReiseDETAILFILE: TStringField;
    ReiseSTAND: TStringField;
    paketleistungLEISTUNGSTRAEGER_NACHNAME: TStringField;
    paketleistungLEISTUNGSTRAEGER_NACHNAME2: TStringField;
    paketleistungLEISTUNGSTRAEGER_ZUSATZ: TStringField;
    Katalogreisebild: TFDQuery;
    Reisezeitraum: TFDQuery;
    DateTimeField3: TDateTimeField;
    DateTimeField4: TDateTimeField;
    ReiseGESPERRT: TStringField;
    Reisebild: TFDQuery;
    ReiseBUCHUNGSCODE: TStringField;
    ReiseURL1: TStringField;
    ReiseURL2: TStringField;
    ReiseURL3: TStringField;
    ReiseURL4: TStringField;
    paketleistungCAPACITY: TIntegerField;
    paketleistungMINCAPACITY: TIntegerField;
    paketleistungMAXCAPACITY: TIntegerField;
    paketleistungKONTINGENTCODE: TStringField;
    Reisetermintage: TIntegerField;
    paketleistungLEISTUNGSCODE: TStringField;
    preis: TFDQuery;
    paketleistungVONTAG: TIntegerField;
    paketleistungBISTAG: TIntegerField;
    paketleistungVONTAGREF: TStringField;
    ReiseterminSONDERANGEBOT: TStringField;
    ReiseterminSTORNIERT: TStringField;
    ReiseterminGESPERRT: TStringField;
    KonfigurationQuery: TFDQuery;
    ReiseTerminText: TFDQuery;
    Reiseterminsource: TDataSource;
    paketleistungPREISVON: TFloatField;
    paketleistungPREISBIS: TFloatField;
    ReiseHAUPTKATEGORIE: TStringField;
    ReiseterminVW: TIntegerField;
    paketleistungSORTIERUNG: TIntegerField;
    KatalogReiseSprachen: TFDQuery;
    LTraegerSprachen: TFDQuery;
    paketSprachen: TFDQuery;
    PaketLeistungSprachen: TFDQuery;
    ReiseSprachen: TFDQuery;
    paketleistungREFERENZ1: TStringField;
    paketleistungREFERENZ2: TStringField;
    paketleistungBEZEICHNUNG2: TStringField;
    ReiseVERANSTALTER: TStringField;
    paketleistungINKLUSIV: TIntegerField;
    paketleistungPREISOPTION: TIntegerField;
    paketleistungPARAMS: TStringField;
    ReiseFBBIS: TDateTimeField;
    ReiseFBRABATT: TFloatField;
    Reiserabatt: TFDQuery;
    ReisezeitraumMAXBIS: TDateTimeField;
    ReiseSTORNOSTAFFEL: TIntegerField;
    ReiseZUSATZINFO: TStringField;
    paketleistungONLINEBUCHUNG: TStringField;
    PreisQueryPAKETNR: TIntegerField;
    PreisQueryLEISTUNGNR: TIntegerField;
    PreisQueryMARGE: TFloatField;
    PreisQueryPREISOPTION: TIntegerField;
    PreisQueryINKLUSIV: TIntegerField;
    PreisQueryRUNDUNGSOPTION: TIntegerField;
    PreisQueryBEZEICHNUNG: TStringField;
    PreisQueryLEISTUNG: TStringField;
    PreisQueryTYP: TIntegerField;
    PreisQueryVON: TDateTimeField;
    PreisQueryBIS: TDateTimeField;
    PreisQueryPREIS: TFloatField;
    PreisQueryLEISTUNGNR_STAT: TIntegerField;
    ReiseUNTERTITEL: TStringField;
    ReiseTerminBild: TFDQuery;
    procedure ReiseCalcFields(DataSet: TDataSet);
    procedure ReiseterminCalcFields(DataSet: TDataSet);
    procedure paketleistungINKLUSIVGetText(Sender: TField; var Text: string; DisplayText: Boolean);
  private
    { Private-Deklarationen }
    paketCacheXML: String;
    Furl: string;
    FMinXmlSize: Boolean;
    FBereich: String;
    FComInitialisiert: Boolean;
    FVorbereitet: Boolean;
    FBildQuery: TFDQuery; // Lädt T_BILDTEXT.BILD für die Base64-Ausgabe (lazy, Owner = Self)
    function BildAlsBase64(BildNr: Integer): string;
    function BilderInXmlEinsetzen(const Xml: string): string;
    procedure BilderInJsonEinsetzen(Value: TJSONValue);
    procedure MinustageAnwenden;
    procedure KatalogVorbereiten;
    function XmlNachJson(const Xml: string): TJSONObject;
    procedure Seturl(const Value: string);
    procedure InsertPakete(var xml: string);
    function ErmittleBestPreis(XMLDoc: IXMLDocument): string;
    procedure SetMinXmlSize(const Value: Boolean);
    procedure SetBereich(const Value: String);
    procedure SetPaketleistungRedundanzTags(Value: Integer);
    procedure OnvalidateFieldXML(Sender: TObject; Node: IXmlNode);
    procedure Melde(const Text: string);
  public
    { Public-Deklarationen }
    OnNotify: TNotifyEvent;
    procedure AfterConstruction; override;
    destructor Destroy; override;

    // Endpunkte
    procedure Demo;
    procedure get_katalogreise;

    procedure Get_ImageList(xml: string; liste: TStringlist);
    function Get_UpdateUebersicht(Olduebersicht: string; xml: string; DeleteNr: integer = -1; CacheDir: string = 'cache'): string;
    function Get_XMLkatalogreisen(Filter: string): string;
    function Get_XMLkatalog(Filter: string): string;
    function Get_XMLkatalogdetail(Filter: string): string;
    function Get_XMLPaketpreis(Katalogcode: string; Reisecode: string; PaketNr: integer; von, bis: TDateTime): string;
    property url: string read Furl write Seturl;
    Property MinXmlSize: Boolean read FMinXmlSize write SetMinXmlSize; // Das XML Paket wird OHNE Redundanzen erzeugt
    property Bereich: String read FBereich write SetBereich; // (I)ncoming (T)ouristik (default)
  end;


function CreateDataModulKatalogreise(Request: TWebRequest; Response: TWebResponse): TObject;

implementation

uses
  webutils, Winapi.Windows, Winapi.RichEdit, Winapi.ActiveX, StrUtils, Variants, Math, DateUtils,
  System.Generics.Collections; // für Inline-Expansion von TJSONArray/TJSONObject-Zugriffen (H2443)

function CreateDataModulKatalogreise(Request: TWebRequest; Response: TWebResponse): TObject;
begin
  Result := TDataModulKatalogreise.Create(Request, Response);
end;

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}
// =====================================================================================================
// XML-Hilfsroutinen (übernommen aus XMLSupport.pas)
// =====================================================================================================

var
  RichEditModul: HMODULE = 0;

function RtfStreamIn(dwCookie: DWORD_PTR; pbBuff: PByte; cb: Longint; var pcb: Longint): Longint; stdcall;
begin
  try
    pcb := TStream(dwCookie).Read(pbBuff^, cb);
    Result := 0;
  except
    Result := 1;
  end;
end;

function RtfStreamOut(dwCookie: DWORD_PTR; pbBuff: PByte; cb: Longint; var pcb: Longint): Longint; stdcall;
begin
  try
    pcb := TStream(dwCookie).Write(pbBuff^, cb);
    Result := 0;
  except
    Result := 1;
  end;
end;

function rtfToPlain(Sender: TField): string;
// Wandelt den RTF-Inhalt eines Blobfeldes in Klartext um.
// Verwendet dieselbe RichEdit-Komponente wie die VCL (MSFTEDIT.DLL, Klasse RICHEDIT50W), aber direkt
// über die Win32-API ohne Formular: Das unsichtbare Nachrichtenfenster gehört dem aufrufenden Thread,
// dadurch ist die Funktion auch in Webmodulen (ISAPI/Indy, mehrere Threads) einsetzbar.
var
  Wnd: HWND;
  Src, Dst: TBytesStream;
  ES: TEditStream;
  Format: WPARAM;
begin
  Result := '';
  Src := TBytesStream.Create;
  Dst := TBytesStream.Create;
  try
    TBlobField(Sender).SaveToStream(Src);
    if Src.Size = 0 then
      Exit;
    Src.Position := 0;

    // Kein RTF -> als Text einlesen (wie TRichEdit beim Laden)
    if (Src.Size >= 5) and (TEncoding.ANSI.GetString(Src.Bytes, 0, 5) = '{\rtf') then
      Format := SF_RTF
    else
      Format := SF_TEXT;

    Wnd := CreateWindowEx(0, MSFTEDIT_CLASS, nil, ES_MULTILINE, 0, 0, 0, 0, HWND_MESSAGE, 0, HInstance, nil);
    if Wnd = 0 then
      RaiseLastOSError;
    try
      SendMessage(Wnd, EM_EXLIMITTEXT, 0, $7FFFFFF0); // Standardgrenze (32K Zeichen) aufheben, wie TRichEdit

      ES.dwCookie := DWORD_PTR(Src);
      ES.dwError := 0;
      ES.pfnCallback := RtfStreamIn;
      SendMessage(Wnd, EM_STREAMIN, Format, LPARAM(@ES));

      ES.dwCookie := DWORD_PTR(Dst);
      ES.dwError := 0;
      ES.pfnCallback := RtfStreamOut;
      SendMessage(Wnd, EM_STREAMOUT, SF_TEXT or SF_UNICODE, LPARAM(@ES));

      Result := AdjustLineBreaks(TEncoding.Unicode.GetString(Dst.Bytes, 0, Dst.Size), tlbsCRLF);
    finally
      DestroyWindow(Wnd);
    end;
  finally
    Dst.Free;
    Src.Free;
  end;
end;
// Diese Funktion ersetzt alle nicht in XML erlaubten Zeichen
function ReplaceXMLChars(s: string; Ignore: Boolean = False): String;
begin
  result := s;

  // 01.09.2022 / SB / Seit Delphi Alexandria werden Sonderzeichen automatisch ersetzt
  if Ignore then
    Exit;

  result := AnsiReplaceText(result, '&', '&amp;');
  result := AnsiReplaceText(result, '>', '&gt;');
  result := AnsiReplaceText(result, '<', '&lt;');
  result := AnsiReplaceText(result, '"', '&quot;');
  result := AnsiReplaceText(result, '''', '&apos;');

  // KEINE WEITEREN ZEICHEN ERSETZEN!
end;

procedure FindNodeList(curnode: IXmlNode; const nodePath: WideString; liste: TStringlist);
var
  i: Integer;
  Node: IXmlNode;
begin
  for i := 0 to curnode.ChildNodes.count - 1 do
  begin
    Node := curnode.ChildNodes[i];
    if AnsiUppercase(Node.NodeName) = AnsiUppercase(nodePath) then
      if Node.IsTextElement then
        liste.add(Node.NodeName + '=' + Node.text);
    FindNodeList(Node, nodePath, liste);
  end;
end;

function NestedDataSetToXml(const DataSets: array of TDataSet; IDSTRING: string = ''; ValidateField: TValidateFieldEvent = NIL): String;
var
  XMLDoc: IXMLDocument;
  DS: TDataSet;
  rootnode: IXmlNode;
  IDStringlist: TStringlist;

  function MasterDataSet: TDataSet;
  var
    i: Integer;
  begin
    result := nil;
    for i := 0 to High(DataSets) do
      if DataSets[i].DataSource = nil then
      begin
        result := DataSets[i];
        break;
      end;
  end;

  function ScanDataSet(Dataset: TDataSet; curnode: IXmlNode): Boolean;
  // ::: Rekursive Funktion  :::::::

  // Wenn das Dataset im Property TAG den Wert 10 hat, dann werden die Datensätze in einem übergeordneten
  // Knoten "datasetname_collection" geschrieben

  // Attribut "Label" nur wenn vom Feldnamen abweichend
  // Felder mit TAG=-1 werden nicht übertragen
  var
    curdataset: TDataSet;
    c, i: Integer;
    childNode: IXmlNode;
    SubchildNode: IXmlNode;
    tmpNode: IXmlNode;
    Attribfieldname: string;
    Attribvalue: string;

    function NextDataset(DS: TDataSet): TDataSet;
    var
      i: Integer;
    begin
      result := nil;
      for i := 0 to High(DataSets) - 1 do
        if DataSets[i] = DS then
          result := DataSets[i + 1];
    end;

    function ChildDataSet(DS: TDataSet): TDataSet;
    var
      i: Integer;
    begin
      result := nil;
      for i := 0 to High(DataSets) do
        if DataSets[i].DataSource <> nil then
        begin
          if DataSets[i].DataSource.Dataset = DS then
          begin
            result := DataSets[i];
            break;
          end;
        end;
    end;

  begin
    result := true;
    curdataset := Dataset;
    while curdataset <> nil do
    begin

      if curdataset.DataSource = Dataset.DataSource then // Alle Datasets mit der selben Datasource auf der selben Ebene
        with curdataset do
        begin
          curdataset.close;
          curdataset.open;
          curdataset.First;

          tmpNode := curnode;
          if curdataset.tag = 10 then // COLLECTION-KNOTEN ZUFÜGEN
          begin
            childNode := curnode.AddChild(lowercase(curdataset.NAME) + '_collection'); // Tabellenname
            curnode := childNode;
          end;

          while not eof do
          begin
            childNode := curnode.AddChild(lowercase(curdataset.NAME)); // Tabellenname
            DS := curdataset;
            for c := 0 to DS.Fields.count - 1 do // Felder übertragen
            begin
              try
                if DS.Fields[c].tag = -1 then
                  Continue; // Felder mit TAG= -1 werden nicht übertragen

                SubchildNode := childNode.AddChild(lowercase(DS.Fields[c].Fieldname)); // Feldname

                if DS.Fields[c].DataType = ftBlob then
                begin
                  if Uppercase(IDStringlist.values['textformat']) = 'RTF' then
                    SubchildNode.text := Trim(ReplaceXMLChars(DS.Fields[c].asString, True)) // Richtext
                  else
                    SubchildNode.text := Trim(ReplaceXMLChars(rtfToPlain(DS.Fields[c]), True)) // Plaintext
                end
                else if DS.Fields[c].DisplayLabel = '' then
                  SubchildNode.text := ReplaceXMLChars(DS.Fields[c].asString, True)
                else
                  SubchildNode.text := ReplaceXMLChars(DS.Fields[c].DisplayText, True);

                { ggf. Attribute setzen }
                if (DS.Fields[c].DisplayLabel <> DS.Fields[c].Fieldname) then // Label nur wenn vom Feldnamen abweichend
                  SubchildNode.SetAttribute('label', ReplaceXMLChars(DS.Fields[c].DisplayLabel, True));

                { IDStringList Bsp.:  TEXTE=KATEGORIE d.h. der Knoten TEXTE erhält ein Attribut mit dem Namen KATEGORIE, das den Inhalt des Feldes Kategorie enthält }
                if IDStringlist.text <> '' then
                  for i := 0 to IDStringlist.count - 1 do
                  begin
                    Attribfieldname := IDStringlist.Names[i];
                    Attribvalue := IDStringlist.ValueFromIndex[i];
                    if (DS.FindField(Attribfieldname) <> nil) and (DS.FindField(Attribvalue) <> nil) then
                      if AnsiUppercase(DS.Fields[c].Fieldname) = AnsiUppercase(Attribfieldname) then
                        SubchildNode.SetAttribute(Attribvalue, ReplaceXMLChars(DS.Fieldbyname(Attribvalue).asString, True));
                    // Prüfen ob Tabellenknoten ein Attribut bekommen soll
                    if (AnsiUppercase(childNode.NodeName) = AnsiUppercase(Attribfieldname)) and (DS.FindField(Attribvalue) <> nil) then
                      childNode.SetAttribute(Attribvalue, ReplaceXMLChars(DS.Fieldbyname(Attribvalue).asString, True))
                  end;

                // Hier wird die Callbackfunktion "ValidateField" aufgerufen. Parameter: aktuelles Feld und aktueller Knoten
                if assigned(ValidateField) then
                  ValidateField(DS.Fields[c], SubchildNode);
              except
                on E: Exception do
                  raise Exception.Create('Tabelle=' + AnsiUppercase(DS.NAME) + ', Feld=' + AnsiUppercase(DS.Fields[c].Name) + ', Meldung=' + E.Message);
              end;
            end;
            ScanDataSet(ChildDataSet(curdataset), childNode); // Die Detailsätze werden rekursiv angehängt
            Next;
          end;
          curnode := tmpNode;
        end;
      curdataset := NextDataset(curdataset);
    end;
  end;

begin
  result := '';
  IDStringlist := TStringlist.create;
  try
    IDStringlist.text := IDSTRING;
    XMLDoc := TXMLDocument.create(nil);
    XMLDoc.xml.clear;
    XMLDoc.Active := true;

    rootnode := XMLDoc.AddChild('ARCHIV');
    rootnode.SetAttributeNS('stand', '', DateTimeTostr(now));
    DS := MasterDataSet;
    if DS <> nil then
      ScanDataSet(DS, rootnode);

    result := XMLDoc.xml.text;
    result := '<?xml version="1.0"  encoding="UTF-8" ?>' + result; // AnsiToUtf8 entfällt: in Unicode-Delphi wirkungslos (UTF-8 hin und zurück)
  finally
    IDStringlist.free;
  end;
end;

// =====================================================================================================
// Preisberechnung (übernommen aus PreisCalcModul.pas / TKonstanten.pas)
// =====================================================================================================

const
  Wochentage: array [1 .. 7] of string = ('SO', 'MO', 'DI', 'MI', 'DO', 'FR', 'SA');

type
  TPreisRec = record
    Preis: Double;
    Preisindex: string; // Hier werden die Nummern der Datensätze festgehalten, die zur Berechnung benutzt wurden.
    Berechnungsart: string;
    Info: string;
  end;

  TPreisCalculator = class
  private
    FDB: TFDConnection;
    FPreisQuery: TFDQuery;
    FOffsetQuery: TFDQuery;
    function GetStatischeLeistungsnr(ReiseleistungNr: Integer): Integer;
    function BerechneLeistungsPreis_Internal(LeistungsNr: Integer; von, bis: TDateTime; Personen: Integer; CheckOffset: Boolean;
      PreisTyp: string = 'VK'; ForceCheckOffset: Boolean = False; vEKRefNr: Integer = 0; vEKRefTable: string = ''): TPreisRec;
  public
    ErrorIfNull: Boolean;
    constructor Create(ADB: TFDConnection);
    destructor Destroy; override;
    function BerechneLeistungsPreis(LeistungsNr: Integer; von, bis: TDateTime; Personen: Integer; CheckOffset: Boolean;
      PreisTyp: string = 'VK'; ForceCheckOffset: Boolean = False; vEKRefNr: Integer = 0; vEKRefTable: string = ''): TPreisRec;
    function BerechneLeistungspreisVK(Preis: Double; Personen: Integer; marge: Double; preisoption: Integer; inklusiv: Integer;
      rundungsoption: Integer): Double;
  end;

function ZahlRunden(Aufrunden: Boolean; Value: Extended; Digit: Integer): Extended;
// Eine Zahl auf-/abrunden (Hundertstel, Zehntel, Einer, Zehner usw.)
// Wenn Aufrunden true, dann wird aufgerundet, sonst abgerundet
// Digit gibt an wie gerundet wird: 0=Einer, 1=Zehner, 2=Hunderter ... -1=Zehntel, -2=Hundertstel ...
var
  Mode: TFPURoundingMode;
begin
  Mode := GetRoundMode;
  try
    if Aufrunden then
      SetRoundMode(rmUp)
    else
      SetRoundMode(rmDown);
    Result := RoundTo(Value, Digit);
  finally
    SetRoundMode(Mode);
  end;
end;

{ TPreisCalculator }

constructor TPreisCalculator.Create(ADB: TFDConnection);
begin
  inherited Create;
  FDB := ADB;
  ErrorIfNull := False;

  FPreisQuery := TFDQuery.Create(nil);
  FPreisQuery.Connection := FDB;

  FOffsetQuery := TFDQuery.Create(nil);
  FOffsetQuery.Connection := FDB;
  FOffsetQuery.SQL.Text := 'SELECT VONTAG, BISTAG, VONTAGREF FROM T_REISELEISTUNGEN WHERE NR=:NR';
end;

destructor TPreisCalculator.Destroy;
begin
  FOffsetQuery.Free;
  FPreisQuery.Free;
  inherited;
end;

function TPreisCalculator.GetStatischeLeistungsnr(ReiseleistungNr: Integer): Integer;
var
  TmpQuery: TFDQuery;
begin
  Result := 0;
  TmpQuery := TFDQuery.Create(nil);
  try
    TmpQuery.Connection := FDB;
    TmpQuery.sql.Text := 'Select LeistungNr From T_REISELEISTUNGEN where nr=' + inttostr(ReiseleistungNr);
    TmpQuery.Open;
    if not(TmpQuery.eof and TmpQuery.Bof) then
      Result := TmpQuery.FieldByName('LeistungNr').asInteger;
  finally
    TmpQuery.Free;
  end;
end;

function TPreisCalculator.BerechneLeistungsPreis(LeistungsNr: Integer; von, bis: TDateTime; Personen: Integer; CheckOffset: Boolean;
  PreisTyp: string = 'VK'; ForceCheckOffset: Boolean = False; vEKRefNr: Integer = 0; vEKRefTable: string = ''): TPreisRec;
begin
  // Result initialisieren: bei EK mit anderer RefTable wird Result.Preis unten gelesen, bevor es zugewiesen ist
  Result.Preis := 0;
  Result.Preisindex := '';
  Result.Berechnungsart := '';
  Result.Info := '';

  if (PreisTyp = 'EK') and (vEKRefTable <> '') then
  begin
    if (vEKRefTable = 'T_VORGANG') or (vEKRefTable = 'T_KATALOGREISE') then
      Result := BerechneLeistungsPreis_Internal(LeistungsNr, von, bis, Personen, CheckOffset, PreisTyp, ForceCheckOffset, vEKRefNr, vEKRefTable);

    // Wenn T_VORGANG oder T_KATALOGREISE Vertragspreis gefunden wurde: Exit
    if Result.Preis <> 0 then
      exit;

    Result := BerechneLeistungsPreis_Internal(LeistungsNr, von, bis, Personen, CheckOffset, PreisTyp, ForceCheckOffset, 0, 'T_LTRAEGER');
    if Result.Preis <> 0 then
      exit;
  end;

  Result := BerechneLeistungsPreis_Internal(LeistungsNr, von, bis, Personen, CheckOffset, PreisTyp, ForceCheckOffset);
  if Result.Preis = 0 then // NEU laut EW 09.08.2017 LOG 2438 (Wenn kein Preis, im Preis des Leistungsträgers nachsehen)
    Result := BerechneLeistungsPreis_Internal(GetStatischeLeistungsnr(LeistungsNr) * -1, von, bis, Personen, CheckOffset, PreisTyp);
end;

function TPreisCalculator.BerechneLeistungsPreis_Internal(LeistungsNr: Integer; von, bis: TDateTime; Personen: Integer; CheckOffset: Boolean;
  PreisTyp: string = 'VK'; ForceCheckOffset: Boolean = False; vEKRefNr: Integer = 0; vEKRefTable: string = ''): TPreisRec;
// CheckOffset = true: den Offset VONTAG / BISTAG aus T_REISELEISTUNGEN mit einbeziehen
var
  Suchphase: Integer;

  procedure BerechneOffset(vLeistungsNr: Integer; var vvon: TDateTime; var vbis: TDateTime);
  begin
    with FOffsetQuery do
    begin
      if not Assigned(Connection) then
        Connection := FDB;
      if (not active) or (ParamByName('nr').asInteger <> vLeistungsNr) then
      begin
        close;
        ParamByName('nr').asInteger := vLeistungsNr;
        Open
      end;

      if FieldByName('vontagref').asString = 'P' then
      begin
        if ForceCheckOffset then
        begin
          if FieldByName('vontag').asInteger > 0 then
            vvon := vvon + (FieldByName('vontag').asInteger - 1)
          else if FieldByName('vontag').asInteger < 0 then
            vvon := vvon + FieldByName('vontag').asInteger;

          if FieldByName('bistag').asInteger > 0 then
            vbis := vbis - (FieldByName('bistag').asInteger - 1)
          else if FieldByName('bistag').asInteger < 0 then
            vbis := vbis + (FieldByName('bistag').asInteger * (-1));
        end;
      end;

      if FieldByName('vontagref').asString = 'A' then
      begin
        if ForceCheckOffset then
        begin
          if FieldByName('bistag').asInteger > 0 then
            vbis := vvon + (FieldByName('bistag').asInteger - 1)
          else if FieldByName('bistag').asInteger < 0 then
            vbis := vvon + FieldByName('bistag').asInteger;

          if FieldByName('vontag').asInteger > 0 then
            vvon := vvon + (FieldByName('vontag').asInteger - 1)
          else if FieldByName('vontag').asInteger < 0 then
            vvon := vvon + FieldByName('vontag').asInteger;
        end;
      end;

      if FieldByName('vontagref').asString = 'E' then
      begin
        if ForceCheckOffset then
        begin
          if FieldByName('vontag').asInteger > 0 then
            vvon := vbis - (FieldByName('vontag').asInteger - 1)
          else if FieldByName('vontag').asInteger < 0 then
            vvon := vbis + (FieldByName('vontag').asInteger * (-1));

          if FieldByName('bistag').asInteger > 0 then
            vbis := vbis - (FieldByName('bistag').asInteger - 1)
          else if FieldByName('bistag').asInteger < 0 then
            vbis := vbis + (FieldByName('bistag').asInteger * (-1));
        end;
      end;
    end;
  end;

  function CheckWTag(datum: TDateTime; Filter: string): Boolean;
  var
    pfilter: TStringlist;
    i: Integer;
  begin
    Result := true;
    pfilter := TStringlist.Create;
    try
      pfilter.Delimiter := ',';
      pfilter.DelimitedText := Filter;
      if pfilter.Text <> '' then
      begin
        Result := False;
        for i := 0 to pfilter.count - 1 do
          if Wochentage[dayofweek(datum)] = Uppercase(Trim(pfilter[i])) then
          begin
            Result := true;
            break;
          end;
      end;
    finally
      pfilter.Free;
    end;
  end;

  function Checkfilter(v, b: TDateTime; Phase: Integer): Boolean;
  // Diese Funktion prüft den Buchungszeitraum auf den hinterlegten Filter
  var
    cnt: Integer;
  begin
    Result := true;
    with FPreisQuery do
    begin
      // Die Phase dient dazu, die Datensätze zweimal zu prüfen
      // Phase 0 : Es wird nach einer exakten Übereinstimmung des Buchungszeitraumes gesucht
      // Phase 1 : Es wird nach dem nächstmöglichen Zeitraum gesucht

      if Phase = 0 then
        if (DateOf(FieldByName('von').asDateTime) <> v) or (DateOf(FieldByName('bis').asDateTime) <> b) then
        begin
          Result := False;
          exit;
        end;

      if (FieldByName('berechnungsart').asString = 'P') then
      // Bedingungen für Pauschal prüfen
      begin
        // Datum VON und BIS muss exakt dem hinterlegten Zeitraum entsprechen
        if (DateOf(FieldByName('von').asDateTime) <> v) or (DateOf(FieldByName('bis').asDateTime) <> b) then
          Result := False;
      end;

      if (FieldByName('berechnungsart').asString = 'S') then
      // Bedingungen für Saisonal prüfen
      begin
        // Anzahl Tage ermitteln
        cnt := round(b - v + 1);

        Result := (v >= FieldByName('von').asDateTime) and (b <= FieldByName('bis').asDateTime);

        // Prüfen auf max. Anzahl Tage (wenn Maxtage<=0, dann immer True)
        if Result then
          Result := not((cnt > FieldByName('maxtage').asInteger) and (FieldByName('maxtage').asInteger > 0));
        if Result then
          // Prüfen auf min. Anzahl Tage (wenn Mintage<=0, dann immer True)
          Result := not((cnt < FieldByName('mintage').asInteger) and (FieldByName('mintage').asInteger > 0));
        // Prüfen auf Filterbedingung
        if Result then
          if FieldByName('preisfilter').asString <> '' then
            Result := CheckWTag(v, FieldByName('preisfilter').asString);
      end;

      if (FieldByName('berechnungsart').asString = 'U') or (FieldByName('berechnungsart').asString = 'T') then // Preis pro Tag/Nacht
      begin
        // Prüfen ob Anfangsdatum im Zeitraum
        Result := (FieldByName('von').asDateTime <= von) and (FieldByName('bis').asDateTime >= von);
        cnt := round(b - v + 1);
        if (FieldByName('Berechnungsart').asString = 'U') then // Es werden Übernachtungen gezählt
          if cnt > 1 then
            dec(cnt);

        if Result then
          // Prüfen auf max. Anzahl Tage (wenn Maxtage<=0, dann immer True)
          Result := not((cnt > FieldByName('maxtage').asInteger) and (FieldByName('maxtage').asInteger > 0));
        if Result then
          // Prüfen auf min. Anzahl Tage (wenn Mintage<=0, dann immer True)
          Result := not((cnt < FieldByName('mintage').asInteger) and (FieldByName('mintage').asInteger > 0));
      end;
    end;
  end;

  function GetPreis(v, b: TDateTime; Personen: Integer): TPreisRec;
  var
    Solltage: Double;
    IstTage: Double;
    tage: Double;
    datum: TDateTime;
    vBerechnungsart: string;
    vmintage, vmaxtage: Integer;
  begin
    Result.Preis := 0;
    Result.Berechnungsart := FPreisQuery.FieldByName('Berechnungsart').asString;

    Result.Preisindex := '';
    vBerechnungsart := FPreisQuery.FieldByName('Berechnungsart').asString;
    vmintage := -1;
    vmaxtage := -1;

    // ------------------------------------------- Preis pauschal ---------------------------
    if (FPreisQuery.FieldByName('Berechnungsart').asString = 'P') then
    begin
      Result.Preisindex := Result.Preisindex + ' ' + FPreisQuery.FieldByName('Nr').asString;
      Result.Preis := Result.Preis + FPreisQuery.FieldByName('preis').asFloat;
      Result.Info := dateTostr(FPreisQuery.FieldByName('von').asDateTime) + '-' + dateTostr(FPreisQuery.FieldByName('bis').asDateTime) + ', '
        + FPreisQuery.FieldByName('preis').asString + ' EU';
    end;

    // ------------------------------------------- Preis nach Saisonpreis ---------------------------
    if (FPreisQuery.FieldByName('Berechnungsart').asString = 'S') then
    begin
      Result.Preisindex := Result.Preisindex + ' ' + FPreisQuery.FieldByName('Nr').asString;
      Result.Preis := Result.Preis + FPreisQuery.FieldByName('preis').asFloat;
      Result.Info := dateTostr(FPreisQuery.FieldByName('von').asDateTime) + '-' + dateTostr(FPreisQuery.FieldByName('bis').asDateTime) + ', '
        + FPreisQuery.FieldByName('preis').asString + ' EU' + ' MinTage ' + FPreisQuery.FieldByName('Mintage').asString + ' Maxtage ' +
        FPreisQuery.FieldByName('maxtage').asString;
      if FPreisQuery.FieldByName('preisfilter').asString <> '' then
        Result.Info := Result.Info + ' (' + FPreisQuery.FieldByName('preisfilter').asString + ')';
    end;

    // ------------------------------------------- Preis pro Tag/Nacht ---------------------------
    if (FPreisQuery.FieldByName('Berechnungsart').asString = 'T') or (FPreisQuery.FieldByName('Berechnungsart').asString = 'U') then
    begin
      if FPreisQuery.FieldByName('Berechnungsart').asString = 'T' then
        tage := b - v + 1 // Anzahl der Tage berechnen
      else
        tage := MAX(1, b - v); // Anzahl der NÄCHTE berechnen
      datum := von;

      IstTage := 0;
      Solltage := tage;

      while IstTage < Solltage do // ÄUSSERE SCHLEIFE (gesamten Zeitraum in einzelne Tage zerlegen)
      begin
        // Suchen nach passenden Tagen innerhalb der Tabelle T_LPREISE
        with FPreisQuery do
        begin
          first;

          while (not eof) do // INNERE SCHLEIFE
          begin
            if (FieldByName('von').asDateTime <= datum) and (FieldByName('bis').asDateTime >= datum) and
              CheckWTag(datum, FPreisQuery.FieldByName('preisfilter').asString) and
              (FieldByName('berechnungsart').asString = vBerechnungsart) and
              ((FieldByName('mintage').asInteger = 0) or (tage >= FieldByName('mintage').asInteger)) and
              ((FieldByName('maxtage').asInteger = 0) or (tage <= FieldByName('maxtage').asInteger)) and
              ((FieldByName('personen_von').asInteger = 0) or (Personen >= FieldByName('personen_von').asInteger)) and
              ((FieldByName('personen_bis').asInteger = 0) or (Personen <= FieldByName('personen_bis').asInteger)) then
            begin
              break;
            end;
            Next;
          end; // INNERE SCHLEIFE

          if eof then
          begin
            Result.Preis := 0;
            Result.Info := Result.Info + '  ' + Formatdatetime('ddd.dd.mm', datum) + '(???)';
            if ErrorIfNull then
              raise exception.Create('Preis für Folgetage ist nicht definiert')
            else
              break; // Abbruch der äusseren Schleife
          end;

          if (vmintage = -1) and (vmaxtage = -1) then
          begin
            // Nach dem ersten gefundenen Datensatz erfolgt eine Überprüfung auf maximal und minimal zu berechnende Tage
            vmintage := FPreisQuery.FieldByName('berechnungmin').asInteger;
            vmaxtage := FPreisQuery.FieldByName('berechnungmax').asInteger;

            if vmintage > 0 then
              if Solltage < vmintage then
                Solltage := vmintage;
            if vmaxtage > 0 then
              if Solltage > vmaxtage then
                Solltage := vmaxtage;

            if not FPreisQuery.FieldByName('berechnungmin').isnull then
              Result.Berechnungsart := Result.Berechnungsart + ', Min. Berechnet: ' + FPreisQuery.FieldByName('berechnungmin').asString + ' ';
            if not FPreisQuery.FieldByName('berechnungmax').isnull then
              Result.Berechnungsart := Result.Berechnungsart + ', Max. Berechnet: ' + FPreisQuery.FieldByName('berechnungmax').asString + ' ';
          end;
          Result.Preisindex := Result.Preisindex + ' ' + FPreisQuery.FieldByName('Nr').asString;
          Result.Preis := Result.Preis + FPreisQuery.FieldByName('preis').asFloat;
          Result.Info := Result.Info + '  ' + Formatdatetime('ddd.dd.mm', datum) + '(' + FPreisQuery.FieldByName('preis').asString + ' EU)';

          IstTage := IstTage + 1;
          if datum < von + tage - 1 then
            // WICHTIG: Diese Bedingung dient zur Berechnung Bsp. "Buche 3 Zahle 5" (Der letzte Preis wird 3 mal wiederholt)
            // Die Bedingung kann entfernt werden, wenn eine Preisbildung über den definierten Zeitraum verhindert werden soll
            datum := datum + 1;
        end;
      end; // ÄUSSERE SCHLEIFE
    end;
  end;

begin
  if CheckOffset then // Ggf. den Offset VONTAG / BISTAG aus T_REISELEISTUNGEN mit einbeziehen
    BerechneOffset(LeistungsNr, von, bis);

  Result.Preis := 0;
  Result.Preisindex := '';
  Result.Berechnungsart := '';
  Result.Info := 'LeistungNr ist 0';
  if LeistungsNr = 0 then
    exit;

  Result.Info := '';

  with FPreisQuery do
  begin
    Connection := FDB;
    sql.Clear;

    sql.Add(' Select ');
    sql.Add(' LP.bis-LP.von as Tage, ');
    sql.Add(' LP.berechnungsart, ');
    sql.Add(' LP.preisfilter, ');
    sql.Add(' LP.von, ');
    sql.Add(' LP.bis, ');
    sql.Add(' LP.preis, ');
    sql.Add(' LP.berechnungmin, ');
    sql.Add(' LP.berechnungmax, ');
    sql.Add(' LP.maxtage, ');
    sql.Add(' LP.mintage, ');
    sql.Add(' LP.personen_von, ');
    sql.Add(' LP.personen_bis, ');
    sql.Add(' LP.Nr ');
    sql.Add(' from T_LPreise LP');
    if vEKRefTable <> '' then
    begin
      sql.Add(' JOIN T_VERTRAGPOS VP ON VP.NR=LP.VERTRAGNR ');
      sql.Add(' JOIN T_VERTRAG V ON V.NR=VP.VERTRAGNR ');
      sql.Add(' where ');
      sql.Add(' V.REFTABLE=' + QuotedStr(vEKRefTable));
      sql.Add(' and ');
      if vEKRefNr > 0 then
      begin
        sql.Add(' V.REFNR=' + inttostr(vEKRefNr));
        sql.Add(' and ');
      end;
    end
    else
      sql.Add(' where ');

    sql.Add(' LP.typ="' + PreisTyp + '"');
    sql.Add(' and ');
    sql.Add(' LP.LeistungNr=' + inttostr(LeistungsNr));
    sql.Add(' and ');
    sql.Add(' LP.von<=''' + dateTostr(bis) + ''' ');
    sql.Add(' and ');
    sql.Add(' LP.bis>=''' + dateTostr(von) + ''' ');
    sql.Add(' order by 2,3 desc,9 desc,4,5 ');

    // Order by 2     : Reihenfolge nach Berechnungsart P(auschal) S(aison) T(agespreise)
    // Order by 3 desc: Reihenfolge nach Preisfilter (mit Filter zuerst)
    // Order by 9 desc: Reihenfolge nach MAXTAGE (wichtig für Saisonpreisermittlung wenn MINTAGE=-1)
    // Order by 4     : Reihenfolge nach VON (frühestes Datum zuerst)
    // Order by 5     : Reihenfolge nach BIS (frühestes Datum zuerst)

    Open;

    // Zunächst suchen nach gesperrtem Zeitraum
    if Locate('BERECHNUNGSART', 'X', []) then
    begin
      Result.Preis := 0;
      Result.Preisindex := FPreisQuery.FieldByName('Nr').asString;
      Result.Berechnungsart := FPreisQuery.FieldByName('Berechnungsart').asString + ' (gesperrt)';
      Result.Info := 'Die Preisberechnung ist für diesen Zeitraum gesperrt';
      if ErrorIfNull then
        raise exception.Create(Result.Info)
      else
        exit;
    end;

    Suchphase := 0;
    // Die Suchphase dient dazu, die Datensätze zweimal zu prüfen
    // Phase 0 : Es wird nach einer exakten Übereinstimmung des Buchungszeitraumes gesucht
    // Phase 1 : Es wird nach dem nächstmöglichen Zeitraum gesucht
    repeat
      first;
      // Suchen nach Übereinstimmung von Einstiegstag, Filter und Maxtage
      while not eof do
      begin
        if Checkfilter(von, bis, Suchphase) then // geeigneten Zeitraum finden
        begin
          Suchphase := 2;
          break;
        end;
        Next;
      end;
      inc(Suchphase);
    until Suchphase > 1;

    if not eof then
      Result := GetPreis(von, bis, Personen)
    else
    begin
      if eof and Bof then
        Result.Info := 'Es sind keine Preisinformationen für diesen Zeitraum hinterlegt'
      else
      begin
        Result.Info := 'Die hinterlegten Preisinformationen dieses Zeitraums treffen nicht zu. ';
        Result.Info := Result.Info + Formatdatetime('ddd. dd.mm.yy', von) + ' - ' + Formatdatetime('ddd. dd.mm.yy', bis) + '  (' +
          inttostr(round(bis - von + 1)) + '  Tage)' + '  (' + inttostr(round(bis - von)) + '  Nächte)';
      end;
      if ErrorIfNull then
        raise exception.Create(Result.Info);
    end;
  end;
end;

function TPreisCalculator.BerechneLeistungspreisVK(Preis: Double; Personen: Integer; marge: Double; preisoption: Integer; inklusiv: Integer;
  rundungsoption: Integer): Double;
//
// Berechnen des VK aus den Preisoptionen T_REISELEISTUNGEN
//
// WICHTIG: DIESE FUNKTION MUSS DIE SELBEN ERGEBNISSE LIEFERN WIE "ReadPositionspreis() in T_BUCHUNGSMODUL"
//
var
  personenpreis: Double;
  vmarge: Double;

  function Runden(Preis: Double; rundungsoption: Integer): Double;
  var
    o: Integer;
    aufrunden: Boolean;
    d: Integer;
  begin
    if rundungsoption = 5 then
    begin
      Result := (round((Preis * 10)) / 100) * 10; // Kaufm. Runden auf 10 Cent genau
      exit;
    end;

    d := Abs(rundungsoption) mod 10;
    aufrunden := rundungsoption > 0;
    o := Abs(rundungsoption);

    while (Abs(Preis) * 100 < o) and (o > 1) and (o <> 0) do
      o := round(o / 10);
    if o <> Abs(rundungsoption) then
      o := o + d;

    case o of
      1:
        Result := ZahlRunden(aufrunden, Preis, -2); // 1 Cent
      10:
        Result := ZahlRunden(aufrunden, Preis, -1); // 10 Cent
      100:
        Result := ZahlRunden(aufrunden, Preis, 0); // Ganzer Betrag
      1000:
        Result := ZahlRunden(aufrunden, Preis, 1); // 10er Betrag
      10000:
        Result := ZahlRunden(aufrunden, Preis, 2); // 100er Betrag
      100000:
        Result := ZahlRunden(aufrunden, Preis, 3); // 1000er Betrag

      101:
        Result := ZahlRunden(aufrunden, Preis, 1) - 0.1; // 1er-0.1 Betrag
      1001:
        Result := ZahlRunden(aufrunden, Preis, 1) - 1; // 10er-1 Betrag
      10001:
        Result := ZahlRunden(aufrunden, Preis, 2) - 10; // 100-10 Betrag
      100001:
        Result := ZahlRunden(aufrunden, Preis, 3) - 100; // 1000-100 Betrag
    else
      Result := Preis;
    end;
    if Result = 0 then
      Result := Preis;
  end;

begin
  // Marge ermitteln
  vmarge := marge;
  if vmarge = 0 then
    vmarge := 1;

  personenpreis := Preis * vmarge;
  // "Schönrunden" des Personenpreises
  personenpreis := Runden(personenpreis, rundungsoption);

  if preisoption = 1 then // Wenn Gruppenpreis
    if Personen > 0 then
      personenpreis := personenpreis / Personen
    else
      raise exception.Create('Preisberechnung für die Gruppe (0 Pers.) nicht möglich');

  if inklusiv = 1 then
    personenpreis := 0;

  Result := personenpreis;
end;


// =====================================================================================================
{ TDataModulKatalogreise }
// =====================================================================================================

function TDataModulKatalogreise.Get_XMLkatalogdetail(Filter: string): string;
// Diese Funktion erstellt das XML-File einer Reise u.a. für XMLExport.exe
// Webkatalog.exe/detailxml
// http://localhost/webbuchung/webkatalog.exe/detailxml?katalogcode=SOKA&reisecode=PRAG&paketpreise=true
var
  Katalogcode: string;
  Reisecode: string;
  SL: TStringlist;
  format: string;
begin
  format := '';

  SL := TStringlist.create;
  try
    SL.Text := Filter;
    if Uppercase(SL.Values['textformat']) = 'RTF' then
      format := 'TEXTFORMAT=RTF';

    Katalogcode := Copy(AnsiUppercase(SL.Values['katalogcode']), 1, 40);
    Reisecode := Copy(AnsiUppercase(SL.Values['reisecode']), 1, 20);

    Reise.close;
    Reise.ParambyName('katalogcode').asString := Katalogcode;
    Reise.ParambyName('reisecode').asString := Reisecode;
    Reise.open;

    if Uppercase(SL.Values['paketpreise']) = 'TRUE' then
    begin
      preis.DataSource := ReiseSource;
      paketleistung.FieldByName('packagenr').tag := -1;

      paketleistung.FieldByName('LEISTUNGSTRAEGER_NACHNAME').tag := -1;
      paketleistung.FieldByName('LEISTUNGSTRAEGER_NACHNAME2').tag := -1;
      paketleistung.FieldByName('LEISTUNGSTRAEGER_ZUSATZ').tag := -1;

      // Alle Datasets mit Tag 10 werden von einem ..._collection Knoten eingeschlossen
      Reisetermin.tag := 10;
      ReiseTerminText.tag := 10;
      ReiseTerminBild.tag := 10;
      Zustieg.tag := 10;
      Reiserabatt.tag := 10;
      Reisetext.tag := 10;
      Reisebild.tag := 10;
      katalogreisetext.tag := 10;
      Katalogreisebild.tag := 10;
      ltraeger.tag := 10;

      Beschreibung.tag := 10;
      Image.tag := 10;
      paket.tag := 10;
      pakettext.tag := 10;
      paketleistung.tag := 10;
      Leistungsbeschreibung.tag := 10;
      Leistungsimage.tag := 10;
      preis.tag := 10;

      result := NestedDataSetToXml([Reise,
        Reisezeitraum,
        Reisetermin,
        ReiseTerminText,
        ReiseTerminBild,
        Zustieg,
        Reiserabatt,
        Reisetext,
        Reisebild,
        katalogreisetext,
        Katalogreisebild,
        ltraeger,
        Beschreibung,
        Image,
        paket,
        pakettext,
        paketleistung,
        Leistungsbeschreibung,
        Leistungsimage,
        preis],
        'PAKETLEISTUNG=LTRAEGERNR' + #13 + 'PAKETLEISTUNG=REISELEISTUNGNR' + #13 + 'PREIS=TERMINNR' + #13 + 'PAKET=PAKETNR' + #13 + 'REISE=KATALOGREISENR' + #13 + 'REISE=STAND' + #13 + 'DATE=TERMINNR' + #13 + format, OnvalidateFieldXML);

      paket.tag := 0;
      paketleistung.tag := 10;
      paketleistung.FieldByName('internet').tag := -1;
      // Hier werden die Paketpreise eingetragen
      InsertPakete(result);
    end
    else
    begin
      result := NestedDataSetToXml([Reise, Reisezeitraum, Reisetermin, Zustieg, Reisetext, Reisebild, katalogreisetext, Katalogreisebild, ltraeger, Beschreibung, Image, paket, pakettext, paketleistung, Leistungsbeschreibung,
        Leistungsimage],
        'PAKET=PAKETNR' + #13 + 'REISE=KATALOGREISENR' + #13 + 'REISE=STAND' + #13 + format, OnvalidateFieldXML);
    end;
  finally
    SL.free;
  end;
end;

function TDataModulKatalogreise.BildAlsBase64(BildNr: Integer): string;
// Liefert das Bild (T_BILDTEXT.BILD) zur Nummer Base64-kodiert ohne Zeilenumbrüche, '' wenn nicht vorhanden.
begin
  Result := '';
  if FBildQuery = nil then
  begin
    FBildQuery := TFDQuery.Create(Self);
    FBildQuery.Connection := Connection;
    FBildQuery.SQL.Text := 'SELECT BILD FROM T_BILDTEXT WHERE NR = :NR';
    FBildQuery.ParamByName('NR').DataType := ftInteger;
  end;
  FBildQuery.Close;
  FBildQuery.ParamByName('NR').AsInteger := BildNr;
  FBildQuery.Open;
  try
    if not FBildQuery.IsEmpty then
      Result := BlobToBase64(FBildQuery.FieldByName('BILD'));
  finally
    FBildQuery.Close;
  end;
end;

// Bilder werden erst ganz am Ende eingesetzt (nach InsertPakete bzw. nach der JSON-Umwandlung).
// So liegen die Base64-Daten nicht in jedem Zwischenschritt (XML-String, DOMs, JSON) mehrfach im Speicher,
// und Get_XMLkatalogdetail/Get_ImageList liefern weiterhin Bildnummern.
// Bild-Knoten = "bild" mit Geschwister "bildtextref" (alle Bild-Collections, B.NR AS BILD).

function TDataModulKatalogreise.BilderInXmlEinsetzen(const Xml: string): string;

  procedure Durchlaufe(const Node: IXMLNode);
  var
    i: Integer;
    Kind: IXMLNode;
    Nr: Integer;
  begin
    for i := 0 to Node.ChildNodes.Count - 1 do
    begin
      Kind := Node.ChildNodes[i];
      if Kind.NodeType <> ntElement then
        Continue;
      if SameText(Kind.NodeName, 'bild') and (Node.ChildNodes.FindNode('bildtextref') <> nil) then
      begin
        Nr := StrToIntDef(Kind.Text, 0);
        if Nr > 0 then
          Kind.Text := BildAlsBase64(Nr);
      end
      else
        Durchlaufe(Kind);
    end;
  end;

var
  Doc: IXMLDocument;
begin
  Doc := TXMLDocument.Create(nil);
  Doc.LoadFromXML(Xml);
  Doc.Active := True;
  if Doc.DocumentElement <> nil then
    Durchlaufe(Doc.DocumentElement);
  Result := Doc.XML.Text;
end;

procedure TDataModulKatalogreise.BilderInJsonEinsetzen(Value: TJSONValue);
var
  i: Integer;
  Obj: TJSONObject;
  BildPaar: TJSONPair;
  Nr: Integer;
begin
  if Value is TJSONArray then
  begin
    for i := 0 to TJSONArray(Value).Count - 1 do
      BilderInJsonEinsetzen(TJSONArray(Value).Items[i]);
  end
  else if Value is TJSONObject then
  begin
    Obj := TJSONObject(Value);
    BildPaar := Obj.Get('bild');
    if (BildPaar <> nil) and (BildPaar.JsonValue is TJSONString) and (Obj.Get('bildtextref') <> nil) then
    begin
      Nr := StrToIntDef(BildPaar.JsonValue.Value, 0);
      if Nr > 0 then
        BildPaar.JsonValue := TJSONString.Create(BildAlsBase64(Nr)); // Setter gibt den alten Wert frei
    end;
    for i := 0 to Obj.Count - 1 do
      if Obj.Pairs[i] <> BildPaar then
        BilderInJsonEinsetzen(Obj.Pairs[i].JsonValue);
  end;
end;

procedure TDataModulKatalogreise.OnvalidateFieldXML(Sender: TObject; Node: IXmlNode);
var
  NewNode: IXmlNode;
begin
  // Reiseziel
  If (TField(Sender).DataSet = Reise) and (Lowercase(TField(Sender).FieldName) = 'ziel') then
    with ReiseSprachen do
    begin
      open;
      first;
      While not eof do
      begin
        NewNode := Node.ParentNode.AddChild('ziel');
        NewNode.Attributes['LANGUAGE'] := FieldByName('Sprache').asString;
        NewNode.Text := ReplaceXMLChars(FieldByName('bezeichnung').asString, True);
        Next;
      end;
    end;

  // Reisethema
  If (TField(Sender).DataSet = Reise) and (Lowercase(TField(Sender).FieldName) = 'reisethema') then
    with KatalogReiseSprachen do
    begin
      open;
      first;
      While not eof do
      begin
        if UpperCase(FieldByName('BEGRIFFLABEL').AsString) <> 'REISETHEMA' then
        begin
          Next;
          Continue;
        end;
        NewNode := Node.ParentNode.AddChild('reisethema');
        NewNode.Attributes['LANGUAGE'] := FieldByName('Sprache').asString;
        NewNode.Text := ReplaceXMLChars(FieldByName('begriff').asString, True);
        Next;
      end;
    end;

  // Untertitel
  If (TField(Sender).DataSet = Reise) and (Lowercase(TField(Sender).FieldName) = 'untertitel') then
    with KatalogReiseSprachen do
    begin
      open;
      first;
      While not eof do
      begin
        if UpperCase(FieldByName('BEGRIFFLABEL').AsString) <> 'UNTERTITEL' then
        begin
          Next;
          Continue;
        end;
        NewNode := Node.ParentNode.AddChild('untertitel');
        NewNode.Attributes['LANGUAGE'] := FieldByName('Sprache').asString;
        NewNode.Text := ReplaceXMLChars(FieldByName('begriff').asString, True);
        Next;
      end;
    end;

  // Leistungsträger Bezeichnung
  If (TField(Sender).DataSet = ltraeger) and (Lowercase(TField(Sender).FieldName) = 'bezeichnung') then
    with LTraegerSprachen do
    begin
      open;
      first;
      While not eof do
      begin
        NewNode := Node.ParentNode.AddChild('bezeichnung');
        NewNode.Attributes['LANGUAGE'] := FieldByName('Sprache').asString;
        NewNode.Text := ReplaceXMLChars(FieldByName('begriff').asString, True);
        Next;
      end;
    end;

  // Paket Bezeichnung
  If (TField(Sender).DataSet = paket) and (Lowercase(TField(Sender).FieldName) = 'bezeichnung') then
    with paketSprachen do
    begin
      open;
      first;
      While not eof do
      begin
        NewNode := Node.ParentNode.AddChild('bezeichnung');
        NewNode.Attributes['LANGUAGE'] := FieldByName('Sprache').asString;
        NewNode.Text := ReplaceXMLChars(FieldByName('begriff').asString, True);
        Next;
      end;
    end;

  // Paketleistung Bezeichnung
  If (TField(Sender).DataSet = paketleistung) and (Lowercase(TField(Sender).FieldName) = 'leistung') then
    with PaketLeistungSprachen do
    begin
      open;
      first;
      While not eof do
      begin
        NewNode := Node.ParentNode.AddChild('leistung');
        NewNode.Attributes['LANGUAGE'] := FieldByName('Sprache').asString;
        NewNode.Text := ReplaceXMLChars(FieldByName('leistung').asString, True);
        Next;
      end;
    end;

  // Paketleistung - Leistungsträger Bezeichnung
  // LTraegerSprachen hängt per MasterSource an ltraeger. FireDAC würde den hier gesetzten Parameter
  // beim Open mit dem aktuellen ltraeger-Datensatz überschreiben -> Master vorübergehend lösen.
  If (TField(Sender).DataSet = paketleistung) and (Lowercase(TField(Sender).FieldName) = 'leistungstraeger') then
    with LTraegerSprachen do
    begin
      close;
      MasterSource := nil;
      try
        ParambyName('ltraegernr').asInteger := paketleistung.FieldByName('ltraegernr').asInteger;
        open;
        first;
        While not eof do
        begin
          NewNode := Node.ParentNode.AddChild('leistungstraeger');
          NewNode.Attributes['LANGUAGE'] := FieldByName('Sprache').asString;
          NewNode.Text := ReplaceXMLChars(FieldByName('begriff').asString, True);
          Next;
        end;
      finally
        close;
        MasterSource := ltraegersource;
      end;
    end;
end;

procedure TDataModulKatalogreise.paketleistungINKLUSIVGetText(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  if Sender.IsNull then
    Text := '0'
  else
    Text := Sender.asString;
end;

procedure TDataModulKatalogreise.AfterConstruction;
begin
  inherited; // Basisklasse: DFM laden, OnCreate (Verbindung aus config.ini öffnen)
  FMinXmlSize := false;
  FBereich := 'T';
end;

procedure TDataModulKatalogreise.KatalogVorbereiten;
// Wird von jedem Endpunkt vor dem Erzeugen des XML aufgerufen (einmal pro Modul/Request).
begin
  if FVorbereitet then
    Exit;
  FVorbereitet := True;
  // TXMLDocument (MSXML) braucht COM im aufrufenden Thread. In Webserver-Threads (Apache/CGI/Indy) ist COM
  // nicht automatisch initialisiert -> hier selbst initialisieren und im Destruktor wieder freigeben.
  // Das Modul wird pro Request im selben Thread erzeugt, benutzt und freigegeben (siehe DefActionHandler).
  // RPC_E_CHANGED_MODE (Thread bereits in anderem Modell initialisiert) ist unkritisch: COM ist nutzbar.
  FComInitialisiert := Succeeded(CoInitializeEx(nil, COINIT_APARTMENTTHREADED));
  MinustageAnwenden;
end;

destructor TDataModulKatalogreise.Destroy;
begin
  inherited;
  if FComInitialisiert then
    CoUninitialize;
end;

procedure TDataModulKatalogreise.Melde(const Text: string);
// Meldungen über OnNotify weitergeben (keine Dialoge: das Modul läuft auch in Webservern)
var
  SL: TStringlist;
begin
  if not Assigned(OnNotify) then
    Exit;
  SL := TStringlist.create;
  try
    SL.Text := Text;
    OnNotify(SL);
  finally
    SL.free;
  end;
end;

function TDataModulKatalogreise.ErmittleBestPreis(XMLDoc: IXMLDocument): string;
// Diese Funktion durchsucht alle Paketpreise (ausser Zusatzpakete) und ermittelt den günstigsten (AB)Preis.
var
  rootnode: IXmlNode;
  childNode: IXmlNode;
  reiseNode: IXmlNode;
  paketeNode: IXmlNode;
  paketNode: IXmlNode;
  paketpreisnode: IXmlNode;
  preis_collectionNode: IXmlNode;
  j, i: integer;
  curpreis: Double;
  preis: Double;
  PaketNr: string;
  curvon, von, bis, curbis: string;
  paketbezeichnung: string;
  vonDatum, bisDatum: TDateTime;
begin
  preis := 0;
  PaketNr := '';
  result := '';
  curvon := '';
  von := '';
  curbis := '';
  bis := '';
  paketbezeichnung := '';

  rootnode := XMLDoc.DocumentElement;
  if rootnode = nil then
    Exit;
  if rootnode.ChildNodes.count = 0 then
    Exit;

  reiseNode := rootnode.ChildNodes.FindNode('reise');
  if reiseNode = nil then
    Exit;

  preis_collectionNode := reiseNode.ChildNodes.FindNode('preis_collection');
  if preis_collectionNode = nil then
    Exit;

  // Kein pauschales except mehr: fehlende Knoten/Attribute und ungültige Zahlen werden einzeln
  // übersprungen, echte Fehler gehen an den Aufrufer (statt stillschweigend "auf Anfrage").
  for i := 0 to preis_collectionNode.ChildNodes.count - 1 do
  begin
    childNode := preis_collectionNode.ChildNodes[i];
    if Uppercase(childNode.NodeName) <> 'PREIS' then // *PREIS*
      Continue;

    curvon := '';
    curbis := '';
    if childNode.ChildNodes.FindNode('von') <> nil then
      curvon := childNode.ChildNodes.FindNode('von').Text; // Von-Datum merken
    if childNode.ChildNodes.FindNode('bis') <> nil then
      curbis := childNode.ChildNodes.FindNode('bis').Text; // Bis-Datum merken

    paketeNode := childNode.ChildNodes.FindNode('paket_collection');
    if paketeNode = nil then
      Continue;

    for j := 0 to paketeNode.ChildNodes.count - 1 do
    begin
      paketNode := paketeNode.ChildNodes[j];
      if paketNode.NodeType <> ntElement then
        Continue;
      if SameText(VarToStr(paketNode.Attributes['ZUSATZLEISTUNG']), 'TRUE') then
        Continue;
      paketpreisnode := paketNode.ChildNodes.FindNode('paketpreis');
      if (paketpreisnode = nil) or not TryStrToFloat(paketpreisnode.Text, curpreis) then
        Continue;
      if (curpreis > 0) and ((preis = 0) or (curpreis < preis)) then
      begin
        if paketNode.ChildNodes.FindNode('bezeichnung') <> nil then
          paketbezeichnung := paketNode.ChildNodes.FindNode('bezeichnung').Text
        else
          paketbezeichnung := '';
        von := curvon;
        bis := curbis;
        preis := curpreis;
        PaketNr := VarToStr(paketpreisnode.Attributes['paketnr']);
      end;
    end;
  end;

  // Knoten mit günstigstem Paket anfügen
  if preis > 0 then
  begin
    childNode := reiseNode.AddChild('abpreis');
    childNode.AddChild('abreisedatum').Text := von;
    childNode.AddChild('reiseende').Text := bis;
    If TryStrToDate(von, vonDatum) and TryStrToDate(bis, bisDatum) then
      childNode.AddChild('tage').Text := Inttostr(Round(bisDatum - vonDatum) + 1);
    childNode.AddChild('paket').Text := paketbezeichnung;
    childNode.AddChild('paketnr').Text := PaketNr;
    childNode.AddChild('preis').Text := FormatFloat('0.00', preis);
  end;
end;

procedure TDataModulKatalogreise.InsertPakete(var xml: string);
var
  XMLDoc: IXMLDocument;
  rootnode: IXmlNode;
  NotifyString: TStringlist;
  katalogreisenode: IXmlNode;
  datumNode: IXmlNode;
  paketeNode: IXmlNode;
  i, k: integer;
  Katalogcode: string;
  Reisecode: string;
  pxml: string;
  von: string;
  bis: string;
  nlist: IXMLNodelist;
  preis_collectionNode: IXmlNode;
  cnt: integer;
  PaketDoc: IXMLDocument;
  // Die übernommenen Knoten halten ihr Ursprungsdokument nicht fest (TXMLNode.FDocument ist ein
  // einfacher Zeiger). Alle Paketpreis-Dokumente bleiben deshalb bis zum Ende dieser Methode am Leben.
  PaketDocs: IInterfaceList;
  vonDatum, bisDatum: TDateTime;

  function PflichtKnoten(Parent: IXmlNode; const Name: string): IXmlNode;
  begin
    Result := Parent.ChildNodes.FindNode(Name);
    if Result = nil then
      raise Exception.Create('Paketpreise: Knoten "' + Name + '" fehlt im XML der Reise.');
  end;

begin
  XMLDoc := TXMLDocument.create(nil);
  XMLDoc.xml.clear;
  XMLDoc.xml.Text := xml;
  XMLDoc.Active := true;

  rootnode := XMLDoc.DocumentElement;
  if rootnode = nil then
    Exit;

  katalogreisenode := rootnode.ChildNodes.FindNode('reise');
  if katalogreisenode = nil then
    Exit;

  preis_collectionNode := katalogreisenode.ChildNodes.FindNode('preis_collection');
  if preis_collectionNode = nil then
    Exit;

  Katalogcode := PflichtKnoten(katalogreisenode, 'katalogcode').Text;
  Reisecode := PflichtKnoten(katalogreisenode, 'reisecode').Text;
  PaketDocs := TInterfaceList.Create;
  NotifyString := TStringlist.create;
  cnt := preis_collectionNode.ChildNodes.count;
  try
    for i := 0 to preis_collectionNode.ChildNodes.count - 1 do
    begin
      NotifyString.Text := 'Berechne Termin ' + Inttostr(i + 1) + ' von ' + Inttostr(cnt);
      if assigned(OnNotify) then
        OnNotify(NotifyString);
      if Uppercase(preis_collectionNode.ChildNodes[i].NodeName) = 'PREIS' then // *PREIS*
      begin
        datumNode := preis_collectionNode.ChildNodes[i];
        von := PflichtKnoten(datumNode, 'von').Text;
        bis := PflichtKnoten(datumNode, 'bis').Text;
        paketeNode := PflichtKnoten(datumNode, 'paket_collection');
        if not TryStrToDate(von, vonDatum) or not TryStrToDate(bis, bisDatum) then
          raise Exception.Create('Paketpreise: ungültiger Zeitraum "' + von + '" - "' + bis + '".');
        // ---------------------- HIER WIRD DER PREIS ERMITTELT ----------------------
        pxml := Get_XMLPaketpreis(Katalogcode, Reisecode, 0, vonDatum, bisDatum);

        // Header des XML entfernen: nur die Kinder der Wurzel übernehmen
        PaketDoc := TXMLDocument.create(nil);
        PaketDocs.Add(PaketDoc);
        PaketDoc.xml.Text := pxml;
        PaketDoc.Active := true;
        if PaketDoc.DocumentElement <> nil then
        begin
          nlist := PaketDoc.DocumentElement.ChildNodes;
          for k := 0 to nlist.count - 1 do
            paketeNode.ChildNodes.Add(nlist[k]);
        end;
      end;
    end;
  finally
    NotifyString.free;
  end;
  ErmittleBestPreis(XMLDoc);
  xml := XMLDoc.xml.Text;
end;

procedure TDataModulKatalogreise.Get_ImageList(xml: string; liste: TStringlist);
var
  XMLDoc: IXMLDocument;
  rootnode: IXmlNode;
begin
  XMLDoc := TXMLDocument.create(nil);
  XMLDoc.xml.clear;
  XMLDoc.xml.Text := xml;
  XMLDoc.Active := true;
  rootnode := XMLDoc.DocumentElement;
  if rootnode = nil then
    Exit;

  FindNodeList(rootnode, 'bild', liste);
end;

procedure TDataModulKatalogreise.ReiseCalcFields(DataSet: TDataSet);
begin
  DataSet.FieldByName('detailfile').asString := DataSet.FieldByName('katalogreisenr').asString + '.XML';
  DataSet.FieldByName('Stand').asString := DateTimeTostr(now);
  DataSet.FieldByName('Buchungscode').asString := DataSet.FieldByName('katalogcode').asString + '+' + DataSet.FieldByName('reisecode').asString;
end;

procedure TDataModulKatalogreise.ReiseterminCalcFields(DataSet: TDataSet);
begin
  with DataSet do
    FieldByName('tage').asInteger := Round(FieldByName('bis').asDateTime - FieldByName('von').asDateTime) + 1;
end;

function TDataModulKatalogreise.Get_XMLkatalogreisen(Filter: string): string;
begin
  // TODO
  result := '';
end;

function TDataModulKatalogreise.Get_XMLkatalog(Filter: string): string;
// Webkatalog.exe/katalogxml
var
  SL: TStringlist;
  format: string;
begin
  Reise.DataSource := KatalogSource;
  Katalog.close;
  Katalog.open;
  format := '';
  SL := TStringlist.create;
  try
    SL.Text := Filter;
    if Uppercase(SL.Values['textformat']) = 'RTF' then
      format := 'TEXTFORMAT=RTF';

    result := NestedDataSetToXml([Katalog, Reise, Reisetermin, Zustieg, Reisetext, katalogreisetext, ltraeger, Beschreibung, Image, paket, pakettext, paketleistung, Leistungsbeschreibung, Leistungsimage], format);
  finally
    SL.free;
  end;
end;

procedure TDataModulKatalogreise.SetPaketleistungRedundanzTags(Value: Integer);
// Redundante Paketleistungsfelder für das optimierte XML aus- (-1) bzw. wieder einblenden (0)
const
  Felder: array [0 .. 14] of string = ('leistung', 'leistungstraeger', 'ltraegernr', 'leistungnr', 'typ', 'capacity', 'mincapacity',
    'maxcapacity', 'kontingentcode', 'leistungscode', 'vontag', 'bistag', 'vontagref', 'preisvon', 'preisbis');
var
  i: integer;
begin
  for i := Low(Felder) to High(Felder) do
    paketleistung.FieldByName(Felder[i]).tag := Value;
end;

function TDataModulKatalogreise.Get_XMLPaketpreis(Katalogcode: string; Reisecode: string; PaketNr: integer; von, bis: TDateTime): string;
// Webkatalog.exe/Preisexml
var
  xml: string;
  CurPNr: integer;
  paketpreis: Double;
  Reisechanged: Boolean;

  procedure SetXMLPaketpreis(var xml: string; PaketNr: integer; preis: Double);
  var
    XMLDoc: IXMLDocument;
    rootnode: IXmlNode;
    childNode: IXmlNode;
    SubchildNode: IXmlNode;
    NewNode: IXmlNode;
    i, j: integer;
  begin
    XMLDoc := TXMLDocument.create(nil);
    XMLDoc.xml.clear;
    XMLDoc.xml.Text := xml;
    XMLDoc.Active := true;
    rootnode := XMLDoc.DocumentElement;
    if rootnode = nil then
      Exit;
    for i := 0 to rootnode.ChildNodes.count - 1 do
    begin
      childNode := rootnode.ChildNodes[i];
      if (AnsiUppercase(childNode.NodeName) = 'PAKET') then
      begin
        if childNode.ChildNodes.FindNode('bezeichnung') <> nil then
          if Uppercase(Copy(childNode.ChildNodes.FindNode('bezeichnung').Text, 1, 6)) = 'ZUSATZ' then
            childNode.Attributes['ZUSATZLEISTUNG'] := 'true'
          else
            childNode.Attributes['ZUSATZLEISTUNG'] := 'false';

        for j := 0 to childNode.ChildNodes.count - 1 do
        begin
          SubchildNode := childNode.ChildNodes[j];
          if (AnsiUppercase(SubchildNode.NodeName) = 'PAKETNR') then
            if SubchildNode.Text = Inttostr(PaketNr) then
            begin
              NewNode := childNode.ChildNodes['paketpreis'];
              NewNode.Attributes['paketnr'] := PaketNr;
              NewNode.Text := FormatFloat('0.00', preis);
            end;
        end;
      end;
    end;
    xml := XMLDoc.xml.Text;
  end;

  procedure SetXMLLeistungspreis(var xml: string; Leistungnr: integer; preis: Double);
  var
    XMLDoc: IXMLDocument;
    rootnode: IXmlNode;
    NewNode: IXmlNode;
    i, j: integer;
    paketNode: IXmlNode;
    paketleistungnode: IXmlNode;
    reiseleistungnodenr: IXmlNode;
    paketleistung_collectionNode: IXmlNode;
  begin
    XMLDoc := TXMLDocument.create(nil);
    XMLDoc.xml.clear;
    XMLDoc.xml.Text := xml;
    XMLDoc.Active := true;
    rootnode := XMLDoc.DocumentElement;
    if rootnode = nil then
      Exit;

    for i := 0 to rootnode.ChildNodes.count - 1 do
    begin
      paketNode := rootnode.ChildNodes[i];
      if (AnsiUppercase(paketNode.NodeName) = 'PAKET') then
      begin
        paketleistung_collectionNode := paketNode.ChildNodes.FindNode('paketleistung_collection');
        if paketleistung_collectionNode = nil then
          continue;

        for j := 0 to paketleistung_collectionNode.ChildNodes.count - 1 do
        begin
          paketleistungnode := paketleistung_collectionNode.ChildNodes[j];
          if Uppercase(paketleistungnode.NodeName) = 'PAKETLEISTUNG' then
          begin
            // Wenn der Reisezeitraum in der Paketleistung benötigt wird:
            // paketleistungnode.childNodes['von'].Text:=DateTostr(von);
            // paketleistungnode.childNodes['bis'].Text:=DateTostr(bis);
            reiseleistungnodenr := paketleistungnode.ChildNodes.FindNode('reiseleistungnr');
            if reiseleistungnodenr <> nil then
              if reiseleistungnodenr.Text = Inttostr(Leistungnr) then
              begin
                NewNode := paketleistungnode.ChildNodes['leistungspreis'];
                NewNode.Attributes['reiseleistungnr'] := Leistungnr;

                if preis > 1000000 then // früher MessageDlg - im Webserver würde ein Dialog den Request blockieren
                  Melde('Preiswarnung: ' + FloatToStr(preis) + ' / ' + FormatFloat('0.00', preis) + #13 + 'Reiseleistung: ' + IntToStr(Leistungnr));

                NewNode.Text := FormatFloat('0.00', preis);
              end;
          end;
        end;
      end;
    end;
    xml := XMLDoc.xml.Text;
  end;

  procedure OpenPreisQuery(katalogreisenr: integer);
  var
    S: string;
    PreisCalc: TPreisCalculator;
  begin
    S := '';
    S := S + 'SELECT' + #13;
    S := S + 'PAC.NR AS PAKETNR,' + #13;
    S := S + 'RL.NR AS LEISTUNGNR,' + #13;
    S := S + 'RL.MARGE, ' + #13;
    S := S + 'RL.PREISOPTION, ' + #13;
    S := S + 'RL.INKLUSIV, ' + #13;
    S := S + 'RL.RUNDUNGSOPTION, ' + #13;
    S := S + 'PAC.BEZEICHNUNG ,' + #13;
    S := S + 'L.BEZEICHNUNG AS LEISTUNG,' + #13;
    S := S + 'L.TYP,' + #13;
    S := S + 'CAST(''' + DateToStr(von) + ''' AS DATE) AS VON,' + #13;
    S := S + 'CAST(''' + DateToStr(bis) + ''' AS DATE) AS BIS,' + #13;
    S := S + 'CAST(NULL AS NUMERIC(15,2)) AS PREIS,' + #13;
    S := S + 'L.NR AS LEISTUNGNR_STAT' + #13; // FÜR INCOMING: PREIS IST AUCH FÜR DIE STATISCHE LEISTUNG (T_LEISTUNG) HINTERLEGT (mit negativem Wert)
    S := S + 'FROM' + #13;
    S := S + 'T_PACKAGE PAC' + #13;
    S := S + 'JOIN T_PACKAGEDETAIL PD ON PAC.NR=PD.PACKAGENR' + #13;
    S := S + 'JOIN T_REISELEISTUNGEN RL ON RL.NR=PD.REISELEISTUNGENNR' + #13;
    S := S + 'JOIN T_LEISTUNG L ON L.NR=RL.LEISTUNGNR' + #13;
    S := S + 'WHERE' + #13;
    S := S + 'PAC.KATALOGREISENR=' + Inttostr(katalogreisenr) + '' + #13;
    S := S + 'OR ( PAC.KATALOGREISENR=-999 AND UPPER(PAC.BEZEICHNUNG) LIKE "ZUSATZ%")' + #13;
    S := S + 'ORDER BY' + #13;
    S := S + 'PAC.NR' + #13;

    PreisCalc := TPreisCalculator.Create(Connection);
    try
      with PreisQuery do
      begin
        close;
        sql.Text := S;
        open;

        // Preise werden nur im Speicher (CachedUpdates) eingetragen, nie zurückgeschrieben
        first;
        while not eof do
        begin
          Edit;
          // Berechnung EK
          FieldByName('preis').asFloat := PreisCalc.BerechneLeistungsPreis(FieldByName('LEISTUNGNR').asInteger, FieldByName('von').asDateTime, FieldByName('bis').asDateTime, 1, True, 'VK', True).preis;

          If Bereich = 'I' then // FÜR INCOMING:
          begin
            // Wenn kein Preis über die Katalogleistung ermittelt werden kann, dann nochmal im statischen Leistungspreis nachsehen
            IF FieldByName('preis').asFloat = 0 then
              FieldByName('preis').asFloat := PreisCalc.BerechneLeistungsPreis(FieldByName('LEISTUNGNR_STAT').asInteger * -1, FieldByName('von').asDateTime, FieldByName('bis').asDateTime, 1, false).preis;
          end;
          // Berechnung VK
          FieldByName('preis').asFloat := PreisCalc.BerechneLeistungspreisVK(FieldByName('preis').asFloat, 1, FieldByName('marge').asFloat, FieldByName('PREISOPTION').asInteger, FieldByName('Inklusiv').asInteger, FieldByName('RUNDUNGSOPTION').asInteger);

          Post;
          Next;
        end;
      end;
    finally
      PreisCalc.free;
    end;
  end;

begin
  with Reise do
  begin
    Reisechanged := (ParambyName('katalogcode').asString <> Copy(Katalogcode, 1, 40)) OR
      (ParambyName('reisecode').asString <> Copy(Reisecode, 1, 20)) OR
      (not Reise.Active);
    if Reisechanged then
    begin
      close;
      ParambyName('katalogcode').asString := Copy(Katalogcode, 1, 40);
      ParambyName('reisecode').asString := Copy(Reisecode, 1, 20);
      open;
    end
    else
      first;
  end;

  paket.DataSource := nil;
  paket.ParambyName('katalogreisenr').asInteger := Reise.FieldByName('katalogreisenr').asInteger;

  // XML bilden
  // Bei der optimierten Version des XML wird auf redundante Daten in den Paketleistungen verzichtet
  If MinXmlSize then
    SetPaketleistungRedundanzTags(-1);

  if Reisechanged or (paketCacheXML = '') then
  begin
    xml := NestedDataSetToXml([paket, paketleistung], '', OnvalidateFieldXML);
    paketCacheXML := xml;
  end
  else
    xml := paketCacheXML;

  SetPaketleistungRedundanzTags(0);

  // Preise pro Leistung ermitteln
  OpenPreisQuery(Reise.FieldByName('katalogreisenr').asInteger);

  with PreisQuery do
  begin
    first;
    CurPNr := FieldByName('paketnr').asInteger;
    paketpreis := FieldByName('preis').asFloat;

    repeat
      // Leistungspreise eintragen
      SetXMLLeistungspreis(xml, FieldByName('leistungnr').asInteger, FieldByName('preis').asFloat);
      if not eof then
        Next;

      if (CurPNr <> FieldByName('paketnr').asInteger) or eof then
      begin
        // Paketpreise eintragen
        SetXMLPaketpreis(xml, CurPNr, paketpreis);
        CurPNr := FieldByName('paketnr').asInteger;
        paketpreis := 0;
      end;
      paketpreis := paketpreis + FieldByName('preis').asFloat;
    until eof;
  end;

  result := xml;
end;

procedure TDataModulKatalogreise.SetBereich(const Value: String);
begin
  FBereich := Value;
end;

procedure TDataModulKatalogreise.MinustageAnwenden;
// Konfigurierte Minustage in die Querys einsetzen (früher in Setdatabase)
var
  mods: String;
  Wert: String;
  Tage: Integer;
begin
  // DB-Fehler werden nicht mehr verschluckt, sondern an den Aufrufer weitergereicht.
  // Nur ein fehlender, leerer oder nicht numerischer Wert bedeutet "keine Minustage".
  KonfigurationQuery.open;
  try
    if KonfigurationQuery.IsEmpty then
      Exit;
    Wert := Trim(KonfigurationQuery.FieldByName('wert').asString);
  finally
    KonfigurationQuery.close;
  end;
  if not TryStrToInt(Wert, Tage) or (Tage = 0) then
    Exit; // Wenn keine (gültigen) Minustage angegeben, nichts tun
  mods := '"TODAY"-' + IntToStr(Tage);

  // Querys modifizieren
  Reisetermin.sql.Text := Replacetext(Reisetermin.sql.Text, '"TODAY"', mods);
  Katalog.sql.Text := Replacetext(Katalog.sql.Text, '"TODAY"', mods);
  t_leistung.sql.Text := Replacetext(t_leistung.sql.Text, '"TODAY"', mods);
  Zustieg.sql.Text := Replacetext(Zustieg.sql.Text, '"TODAY"', mods);
  Reisezeitraum.sql.Text := Replacetext(Reisezeitraum.sql.Text, '"TODAY"', mods);
  preis.sql.Text := Replacetext(preis.sql.Text, '"TODAY"', mods);
end;

procedure TDataModulKatalogreise.SetMinXmlSize(const Value: Boolean);
begin
  FMinXmlSize := Value;
end;

procedure TDataModulKatalogreise.Seturl(const Value: string);
begin
  Furl := Value;
end;

function TDataModulKatalogreise.Get_UpdateUebersicht(Olduebersicht: string; xml: string; DeleteNr: integer = -1; CacheDir: string = 'cache'): string;
var
  XMLDoc: IXMLDocument;
  rootnode: IXmlNode;
  childNode: IXmlNode;
  NewNode: IXmlNode;
  reiseNode: IXmlNode;
  i: integer;
  katalogreisenr: string;
  delindex: integer;
  detailfile: string;

  function CreatNewDoc: string;
  var
    NewDoc: IXMLDocument;
    newroot: IXmlNode;
  begin
    NewDoc := TXMLDocument.create(nil);
    NewDoc.xml.clear;
    NewDoc.Active := true;
    newroot := NewDoc.AddChild('ARCHIV');
    newroot.SetAttributeNS('stand', '', DateTimeTostr(now));
    result := NewDoc.xml.Text;
    result := '<?xml version="1.0"  encoding="UTF-8" ?>' + result;
  end;

  procedure DelNode(Node: IXmlNode; deletenodename: string);
  var
    DelNode: IXmlNode;
    idx: integer;
  begin
    repeat
      DelNode := Node.ChildNodes.FindNode(deletenodename);
      if DelNode <> nil then
      begin
        idx := Node.ChildNodes.IndexOf(DelNode);
        Node.ChildNodes.Delete(idx);
      end;
    until DelNode = nil;
  end;

begin
  if Olduebersicht = '' then
    Olduebersicht := CreatNewDoc;
  XMLDoc := TXMLDocument.create(nil);
  if DeleteNr = -1 then
  begin
    XMLDoc.xml.clear;
    XMLDoc.xml.Text := xml;
    XMLDoc.Active := true;
    rootnode := XMLDoc.DocumentElement;
    if rootnode = nil then
      Exit;
    for i := 0 to rootnode.ChildNodes.count - 1 do
    begin
      childNode := rootnode.ChildNodes[i];
      if (AnsiUppercase(childNode.NodeName) = 'REISE') then
      begin
        reiseNode := childNode;
        katalogreisenr := VarTostr(reiseNode.Attributes['KATALOGREISENR']);
        NewNode := childNode.CloneNode(true);
      end;
    end;
  end
  else
    katalogreisenr := Inttostr(DeleteNr);
  XMLDoc.Active := false;
  XMLDoc.xml.clear;
  XMLDoc.xml.Text := Olduebersicht;
  XMLDoc.Active := true;
  rootnode := XMLDoc.DocumentElement;
  delindex := -1;
  // Eintrag in reise.xml suchen
  for i := 0 to rootnode.ChildNodes.count - 1 do
  begin
    childNode := rootnode.ChildNodes[i];
    if (AnsiUppercase(childNode.NodeName) = 'REISE') then
    begin
      reiseNode := childNode;
      if katalogreisenr = VarTostr(reiseNode.Attributes['KATALOGREISENR']) then
      begin
        detailfile := reiseNode.ChildNodes.FindNode('detailfile').Text;
        delindex := i;
        break;
      end;
    end;
  end;
  if delindex > -1 then
    rootnode.ChildNodes.Delete(delindex); // Eintrag aus reise.xml entfernen

  if DeleteNr = -1 then
  begin
    DelNode(NewNode, 'zustieg_collection');
    DelNode(NewNode, 'reiserabatt_collection');
    DelNode(NewNode, 'ltraeger_collection');
    DelNode(NewNode, 'reisetermin_collection');
    DelNode(NewNode, 'preis_collection');
    // Neuer Eintrag in reise.xml
    rootnode.ChildNodes.Add(NewNode);
  end
  else
  begin
    // Detailfile löschen
    if (detailfile <> '') and fileexists(CacheDir + '/' + detailfile) then
      System.SysUtils.DeleteFile(CacheDir + '/' + detailfile);
  end;

  rootnode.Attributes['stand'] := DateTimeTostr(now);
  result := XMLDoc.xml.Text;
end;


// =====================================================================================================
// Endpunkte
// =====================================================================================================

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


procedure TDataModulKatalogreise.Demo;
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
  ========================  Endpunkt get_katalogreise  ========================
  Liefert die Detaildaten einer Katalogreise (früher Webkatalog.exe/detailxml)
  wahlweise als XML oder als JSON.

  Aufruf  : POST /ibapi/katalogreise/get_katalogreise
            Content-Type: application/json
            Body    : { "katalogcode": "M27", "reisecode": "2027-AFRI", "paketpreise": "true", "format": "json" }
  Auth    : Bearer-Token (JWT) erforderlich
  Parameter nur im JSON-Body (URL-Parameter werden nicht ausgewertet):
    katalogcode  Pflicht
    reisecode    Pflicht
    textformat   optional, RTF = Texte als RTF (Standard: Klartext)
    paketpreise  optional, true = Pakete mit Preisen
    format       optional, xml (Standard) oder json
    images       optional, true (Standard) = Feld bild enthält das Bild Base64-kodiert,
                 false = Feld bild enthält die Bildnummer

  JSON-Aufbau (aus demselben XML erzeugt):
    - Wurzel ist der Inhalt des ARCHIV-Knotens
    - Attribute als "@NAME", Text neben Attributen als "#text"
    - Knoten "..._collection" werden Arrays, mehrfach vorkommende Knoten ebenso
    - alle Werte sind Strings (wie im XML)

  Bilder (alle ..._collection mit bild/bildtextref, in XML und JSON):
    bild         das Bild aus T_BILDTEXT.BILD, Base64-kodiert (ohne Zeilenumbrüche);
                 bei images=false stattdessen die Bildnummer (wie bildtextref)
    bildtextref  Nummer des Bildes in T_BILDTEXT (NR)
  ============================================================================
*)

procedure TDataModulKatalogreise.get_katalogreise;

  function Param(const Name: string): string;
  begin
    // Parameter kommen ausschließlich aus dem JSON-Body (POST)
    Result := getParamFromBody(Name);
    // Zeilenumbrüche entfernen: der Filter ist eine Zeilenliste (Name=Wert je Zeile)
    Result := Trim(StringReplace(StringReplace(Result, #13, '', [rfReplaceAll]), #10, '', [rfReplaceAll]));
  end;

  procedure Fehler(const Text: string);
  begin
    Response.StatusCode := 400;
    Response.ContentType := 'application/json; charset=utf-8';
    Response.Content := CreateJsonResponse('error', Text);
  end;

var
  Katalogcode, Reisecode, Ausgabe, Filter, Xml: string;
  Bilder: Boolean;
  Json: TJSONObject;
begin
  Katalogcode := Param('katalogcode');
  Reisecode := Param('reisecode');
  Ausgabe := LowerCase(Param('format'));
  if Ausgabe = '' then
    Ausgabe := 'xml';

  if (Katalogcode = '') or (Reisecode = '') then
  begin
    Fehler('Die Parameter katalogcode und reisecode sind im JSON-Body erforderlich.');
    Exit;
  end;
  if (Ausgabe <> 'xml') and (Ausgabe <> 'json') then
  begin
    Fehler('Der Parameter format muss xml oder json sein.');
    Exit;
  end;

  Filter := 'katalogcode=' + Katalogcode + #13 + 'reisecode=' + Reisecode;
  if SameText(Param('textformat'), 'RTF') then
    Filter := Filter + #13 + 'textformat=RTF';
  if SameText(Param('paketpreise'), 'true') then
    Filter := Filter + #13 + 'paketpreise=TRUE';

  // images: Standard true (Bild als Base64), nur "false" liefert wie bisher die Bildnummer
  Bilder := not SameText(Param('images'), 'false');

  KatalogVorbereiten;
  Xml := Get_XMLkatalogdetail(Filter);

  if Ausgabe = 'json' then
  begin
    Json := XmlNachJson(Xml);
    try
      if Bilder then
        BilderInJsonEinsetzen(Json);
    except
      Json.Free;
      raise;
    end;
    SendJson(Json);
  end
  else
  begin
    if Bilder then
      Xml := BilderInXmlEinsetzen(Xml);
    // Das XML hat keine encoding-Angabe und gilt damit als UTF-8 -> explizit als UTF-8-Bytes senden
    Response.StatusCode := 200;
    Response.ContentType := 'application/xml; charset=utf-8';
    Response.ContentStream := TBytesStream.Create(TEncoding.UTF8.GetBytes(Xml));
    Response.FreeContentStream := True;
  end;
end;

function TDataModulKatalogreise.XmlNachJson(const Xml: string): TJSONObject;
// Wandelt das erzeugte XML in ein JSON-Objekt um (Regeln siehe Kommentar zu get_katalogreise).

  function IstCollection(const Node: IXMLNode): Boolean;
  begin
    Result := EndsText('_collection', Node.NodeName);
  end;

  function TextVon(const Node: IXMLNode): string;
  var
    i: Integer;
  begin
    Result := '';
    for i := 0 to Node.ChildNodes.Count - 1 do
      if Node.ChildNodes[i].NodeType in [ntText, ntCData] then
        Result := Result + VarToStr(Node.ChildNodes[i].NodeValue);
  end;

  function HatElementKinder(const Node: IXMLNode): Boolean;
  var
    i: Integer;
  begin
    Result := False;
    for i := 0 to Node.ChildNodes.Count - 1 do
      if Node.ChildNodes[i].NodeType = ntElement then
        Exit(True);
  end;

  function KnotenNachJson(const Node: IXMLNode): TJSONValue;

    procedure KinderEintragen(Ziel: TJSONObject);
    var
      i, j, Anzahl: Integer;
      Name: string;
      Erledigt: TStringList;
      Liste: TJSONArray;
    begin
      // Kinder nach Namen gruppieren (Reihenfolge des ersten Auftretens bleibt erhalten)
      Erledigt := TStringList.Create;
      try
        Erledigt.CaseSensitive := True;
        for i := 0 to Node.ChildNodes.Count - 1 do
        begin
          if Node.ChildNodes[i].NodeType <> ntElement then
            Continue;
          Name := Node.ChildNodes[i].NodeName;
          if Erledigt.IndexOf(Name) >= 0 then
            Continue;
          Erledigt.Add(Name);

          Anzahl := 0;
          for j := i to Node.ChildNodes.Count - 1 do
            if (Node.ChildNodes[j].NodeType = ntElement) and (Node.ChildNodes[j].NodeName = Name) then
              Inc(Anzahl);

          if Anzahl = 1 then
            Ziel.AddPair(Name, KnotenNachJson(Node.ChildNodes[i]))
          else
          begin
            Liste := TJSONArray.Create;
            Ziel.AddPair(Name, Liste);
            for j := i to Node.ChildNodes.Count - 1 do
              if (Node.ChildNodes[j].NodeType = ntElement) and (Node.ChildNodes[j].NodeName = Name) then
                Liste.AddElement(KnotenNachJson(Node.ChildNodes[j]));
          end;
        end;
      finally
        Erledigt.Free;
      end;
    end;

  var
    i: Integer;
    Obj: TJSONObject;
    Liste: TJSONArray;
  begin
    // ..._collection -> Array seiner Kinder (auch wenn leer oder nur ein Eintrag)
    if IstCollection(Node) then
    begin
      Liste := TJSONArray.Create;
      try
        for i := 0 to Node.ChildNodes.Count - 1 do
          if Node.ChildNodes[i].NodeType = ntElement then
            Liste.AddElement(KnotenNachJson(Node.ChildNodes[i]));
      except
        Liste.Free;
        raise;
      end;
      Exit(Liste);
    end;

    // Reiner Textknoten ohne Attribute -> String
    if (Node.AttributeNodes.Count = 0) and not HatElementKinder(Node) then
      Exit(TJSONString.Create(TextVon(Node)));

    Obj := TJSONObject.Create;
    try
      for i := 0 to Node.AttributeNodes.Count - 1 do
        Obj.AddPair('@' + Node.AttributeNodes[i].NodeName, VarToStr(Node.AttributeNodes[i].NodeValue));
      if HatElementKinder(Node) then
        KinderEintragen(Obj)
      else
        Obj.AddPair('#text', TextVon(Node));
    except
      Obj.Free;
      raise;
    end;
    Result := Obj;
  end;

var
  Doc: IXMLDocument;
  Wurzel: TJSONValue;
begin
  Doc := TXMLDocument.Create(nil);
  Doc.ParseOptions := [poPreserveWhiteSpace];
  Doc.LoadFromXML(Xml);
  Doc.Active := True;

  Wurzel := KnotenNachJson(Doc.DocumentElement);
  if Wurzel is TJSONObject then
  begin
    Result := TJSONObject(Wurzel);
    // ARCHIV ohne Reise (unbekannte katalogcode/reisecode): kein leeres "#text" in der Wurzel
    Result.RemovePair('#text').Free;
  end
  else
  begin
    // Wurzel ohne Inhalt/Attribute -> leeres Objekt
    Wurzel.Free;
    Result := TJSONObject.Create;
  end;
end;

initialization
  RichEditModul := LoadLibrary('MSFTEDIT.DLL');

finalization
  if RichEditModul <> 0 then
    FreeLibrary(RichEditModul);


end.
