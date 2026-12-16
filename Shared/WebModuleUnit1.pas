unit WebModuleUnit1;

interface

uses

  ReqMulti,
  web.cgihttp,
  JOSE.Core.JWT,
  JOSE.Core.Builder,
  JOSE.Core.JWK,
  JOSE.Types.JSON,
  uJWTUtils,

  router,

  System.IniFiles,
  System.SysUtils, System.Classes, web.HTTPApp,
  FireDAC.Comp.Client, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Phys.Intf,
  FireDAC.Phys.IB, FireDAC.Phys.IBDef, FireDAC.Phys.IBWrapper,
  FireDAC.UI.Intf, FireDAC.Comp.UI,
  FireDAC.DApt, System.JSON, FireDAC.Stan.Param, System.DateUtils,
  FireDAC.Stan.Async, FireDAC.DApt.Intf, Data.FireDACJsonReflect,

  System.Generics.Collections,

  FireDAC.Comp.DataSet, FireDAC.Stan.Error, FireDAC.Phys, FireDAC.DatS, Data.DB, web.HTTPProd;

type

  TDocEntry = record
    Path: string;
    Markdown: string;
    Method: string;
  end;

  TParsedSQL = record
    SQL: string;
    Params: TDictionary<string, string>;
  end;

  TWebModule1 = class(TWebModule)
    HelpPageProducer: TPageProducer;
    TitlePageProducer: TPageProducer;
    HandbuchPageProducer: TPageProducer;
    procedure WebModuleException(Sender: TObject; E: Exception; var Handled: Boolean);
    procedure WebModuleBeforeDispatch(Sender: TObject; Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
    procedure WebModuleCreate(Sender: TObject);
    procedure DefActionHandler(Sender: TObject; Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
    procedure WebModuleDestroy(Sender: TObject);
    procedure WebModule1WebActionItem1Action(Sender: TObject; Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
    procedure WebModule1WebActionItem2Action(Sender: TObject; Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
    procedure WebModule1WebActionItem3Action(Sender: TObject; Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
    procedure WebModule1WebActionItem4Action(Sender: TObject; Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
    procedure TitlePageProducerHTMLTag(Sender: TObject; Tag: TTag; const TagString: string; TagParams: TStrings; var ReplaceText: string);
    procedure WebModule1HandbuchActionAction(Sender: TObject; Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);

  private
    FRouter: TRouter; // Objectvariable. Wird im  Webmodul erzeugt, und kann so von jedem anderen Modul des Projekts erreicht werden.

    procedure DoCreateToken(Request: TWebRequest; Response: TWebResponse);
    function DoVerifyToken(Request: TWebRequest; Response: TWebResponse): string;
    procedure DoLogin(Request: TWebRequest; Response: TWebResponse);

    function LoadMarkdownDocs(): TList<TDocEntry>;
    function IsLocalRequest(Request: TWebRequest): Boolean;
    function GetUserRolesFromVerifyJson(const AVerifyJson: string): string;
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
  end;

var
  WebModuleClass: TComponentClass = TWebModule1;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

uses
plugin,
webUtils,
DataModulBaseClass,
DataModulSQLClass,
DataModulAddOnClass,
DataModulLoginClass,
DataModulPrintClass,
DataModulAdressenClass,
DataModulTouristikClass,
DataModulAnmietClass,
DataModulSchuelerverkehrClass,
DataModulDispoClass,
DataModulToupacClass,
DataModulFuhrparkClass,
DataModulIncomingClass,
DataModulPublicClass,
DataModulDokumenteClass,
DataModulFibuClass,
DataModulRegistrierungClass,
DataModulStoredProceduresClass,
DataModulFragebogenClass,
DataModulFahrtenplanungClass,
DataModulKatalogreiseClass;


{$R *.dfm}

function TWebModule1.LoadMarkdownDocs(): TList<TDocEntry>;
var
  Lines: TStringList;
  I: Integer;
  Current: TDocEntry;
begin
  Result := TList<TDocEntry>.Create;
  // if not FileExists(FileName) then Exit;

  Lines := TStringList.Create;
  try
    Lines.text := HelpPageProducer.HTMLDoc.text;
    // LoadFromFile(FileName, TEncoding.UTF8);

    Current.Path := '';
    Current.Markdown := '';

    for I := 0 to Lines.Count - 1 do
    begin
      if Lines[I].Trim.StartsWith('#') then
      begin
        if (Current.Path <> '') and (Current.Markdown <> '') then
          Result.Add(Current);
        Current.Path := Lines[I].Trim.Substring(1).Trim;
        Current.Markdown := '';
      end
      else
      begin
        if Current.Markdown <> '' then
          Current.Markdown := Current.Markdown + sLineBreak;
        Current.Markdown := Current.Markdown + Lines[I];
      end;
    end;

    if (Current.Path <> '') and (Current.Markdown <> '') then
      Result.Add(Current);
  finally
    Lines.Free;
  end;
end;

procedure TWebModule1.TitlePageProducerHTMLTag(Sender: TObject; Tag: TTag; const TagString: string; TagParams: TStrings; var ReplaceText: string);
begin

end;

// sehr einfacher Markdown HTML Konverter
function SimpleMarkdownToHTML(const Markdown: string): string;
begin
  Result := Markdown;
  Result := StringReplace(Result, '[*', '<b>', [rfReplaceAll]);
  Result := StringReplace(Result, '*]', '</b>', [rfReplaceAll]);
  Result := StringReplace(Result, '(*', '<span class="sample">', [rfReplaceAll]);
  Result := StringReplace(Result, '*)', '</span>', [rfReplaceAll]);

  Result := StringReplace(Result, '{*', '<div class="codeblock">', [rfReplaceAll]);
  Result := StringReplace(Result, '*}', '</div>', [rfReplaceAll]);

  Result := StringReplace(Result, '<<', '<div class="method">', [rfReplaceAll]);
  Result := StringReplace(Result, '>>', '</div>', [rfReplaceAll]);

  Result := StringReplace(Result, sLineBreak, '<br>', [rfReplaceAll]);
end;

(* *********************************** JWT TOKEN ************************************************************************ *)

procedure TWebModule1.DoCreateToken(Request: TWebRequest; Response: TWebResponse);
var
  User, Role, Token: string;
  minutes_valid: Integer;
begin
  minutes_valid := 900;
  /// ////////////////////Max:: 900 Minuten (15Std.) !!!
  User := Request.QueryFields.Values['user'];
  Role := Request.QueryFields.Values['role'];

  // Wenn Keine "Expire" Minuten ( minutes_valid) in der Configuration hinterlegt, dann wird als default der Wert der variablen  "minutes_valid" verwendet:
  minutes_valid := strToInt(TConfigFile.GetConfigValue('security', 'minutes_valid', intTostr(minutes_valid)));

  Token := TJWTUtils.CreateToken(User, Role, minutes_valid);

  Response.StatusCode := 200;
  Response.Content := Format('{"token":"%s"}', [Token]);
end;

function TWebModule1.DoVerifyToken(Request: TWebRequest; Response: TWebResponse): string;
var
  AuthHeader, Token: string;
  Claims: TJWT;

begin

  Response.ContentType := 'application/json; charset=utf-8';
  try
    Result := '';
    AuthHeader := Request.GetFieldByName('Authorization');
    if AuthHeader.StartsWith('Bearer ', True) then
      Token := AuthHeader.Substring(7)
    else
      Token := Request.QueryFields.Values['token'];

    if Trim(Token) = '' then
    begin
      Response.StatusCode := 401;
      raise Exception.Create('Keine Anmeldedaten verfügbar. Bitte neu anmelden.');
    end;

    if TJWTUtils.VerifyToken(Token, Claims) then
      try
        var RoleVal := Claims.Claims.JSON.Values['role'];
        var RoleJson := 'null';
        if Assigned(RoleVal) and not RoleVal.Null then
          RoleJson := RoleVal.Value;
        Result := Format('{"status":"OK","valid":true,"user":"%s","role":%s}', [Claims.Claims.Subject, RoleJson]);
        exit;
      finally
        Claims.Free;
      end
    else
    begin
      Response.StatusCode := 401;
      raise Exception.Create('Anmeldung ungültig oder abgelaufen. Bitte neu anmelden');
    end;
  except
    on E: Exception do
    begin
      Response.StatusCode := 401;
      raise Exception.Create(E.message);

    end;

  end;
end;

procedure TWebModule1.DoLogin(Request: TWebRequest; Response: TWebResponse);
var
  User, Role, Token: string;
  minutes_valid: Integer;
  DataModulLoginClass: TDataModulLoginClass;
  sl: TStringList;
  loginOK: Boolean;
var
  Obj: TJSONObject;
begin
  DataModulLoginClass := TDataModulLoginClass.Create(Request, Response);
  sl := TStringList.Create;
  sl.StrictDelimiter := True;
  Obj := TJSONObject.Create;

  try
    // Alle zur Bildung der "Role"  Felder:
    loginOK := DataModulLoginClass.login(sl);

    if not loginOK then
    begin
      Response.StatusCode := 401;
      Response.Content := sl.text;
      exit;

    end;

    for var I := 0 to sl.Count - 1 do
      Obj.AddPair(sl.Names[I], sl.ValueFromIndex[I]);
    Role := Obj.ToJSON;

    // Alle zur bildung des Tokens wichtige Felder:
    minutes_valid := 900;
    /// ////////////////////Max:: 900 Minuten (15Std.) !!!
    User := Request.QueryFields.Values['user'];
    // Wenn Keine "Expire" Minuten ( minutes_valid) in der Configuration hinterlegt, dann wird als default der Wert der variablen  "minutes_valid" verwendet:
    minutes_valid := strToInt(TConfigFile.GetConfigValue('security', 'minutes_valid', intTostr(minutes_valid)));
    Token := TJWTUtils.CreateToken(User, Role, minutes_valid);
    Response.StatusCode := 200;

    Response.Content := Format('{"token":"%s"}', [Token]);
  finally
    DataModulLoginClass.Free;
    sl.Free;
    Obj.Free;
  end;

end;

(* *********************************** JWT TOKEN ************************************************************************ *)

procedure TWebModule1.WebModule1HandbuchActionAction(Sender: TObject; Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
begin
  // Localhost-Prüfung
  if not IsLocalRequest(Request) then
  begin
    Response.StatusCode := 403;
    Response.ContentType := 'application/json; charset=utf-8';
    Response.Content := CreateJsonResponse('error', 'Zugriff nur vom lokalen Server erlaubt.');
    Handled := True;
    exit;
  end;

    response.content:=HandbuchPageProducer.HTMLDoc.text
end;

procedure TWebModule1.WebModule1WebActionItem1Action(Sender: TObject; Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
begin
  // Localhost-Prüfung: /createtoken stellt ohne Anmeldung einen Token mit
  // beliebiger Rolle aus und darf deshalb nur lokal erreichbar sein.
  if not IsLocalRequest(Request) then
  begin
    Response.StatusCode := 403;
    Response.ContentType := 'application/json; charset=utf-8';
    Response.Content := CreateJsonResponse('error', 'Zugriff nur vom lokalen Server erlaubt.');
    Handled := True;
    exit;
  end;

  DoCreateToken(Request, Response);

end;

procedure TWebModule1.WebModule1WebActionItem2Action(Sender: TObject; Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
var
  msg: string;
begin
  msg := DoVerifyToken(Request, Response);

  Response.StatusCode := 200;
  Response.ContentType := 'application/json; charset=utf-8';
  Response.Content := msg;
  Handled := True;

end;

procedure TWebModule1.WebModule1WebActionItem3Action(Sender: TObject; Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
begin
  DoLogin(Request, Response)
end;

procedure TWebModule1.WebModule1WebActionItem4Action(Sender: TObject; Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
var
  Docs: TList<TDocEntry>;
  Entry: TDocEntry;
  sb: TStringBuilder;
begin
  // Localhost-Prüfung
  if not IsLocalRequest(Request) then
  begin
    Response.StatusCode := 403;
    Response.ContentType := 'application/json; charset=utf-8';
    Response.Content := CreateJsonResponse('error', 'Zugriff nur vom lokalen Server erlaubt.');
    Handled := True;
    exit;
  end;

  Docs := LoadMarkdownDocs();
  sb := TStringBuilder.Create;

  try
    sb.append('<html><head><title>API Dokumentation</title></head><body>');
    sb.append('<h1>API  Übersicht</h1>');

    sb.Append('<div style="margin: 30px;"> <span style="font-size:60px">📖</span>  <a  href="/ibapi/handbuch"> Entwickler Handbuch anzeigen<a></div>');

    sb.append(StringReplace(FRouter.ListRoutes(), sLineBreak, '<br>', [rfReplaceAll]));
    for Entry in Docs do
    begin
      sb.AppendFormat(' <h2>%s</h2><div>%s</div>', [SimpleMarkdownToHTML(Entry.Path), SimpleMarkdownToHTML(Entry.Markdown)]);
    end;


    sb.Append('<div style="margin: 30px"> <span style="font-size:60px">📖</span>  <a  href="/ibapi/handbuch"> Entwickler Handbuch anzeigen<a></div>');
    sb.append('</body></html>');

    sb.append('    <style>');
    sb.append('body {background-color: white; font-family:arial}');
    sb.append('h1   {color: blue;}');
    sb.append('h2   {background-color:#27CCF5; color: white;font-weight:normal;padding-left:12px;}');
    sb.append('h5   {color: blue;font-weight:bold;font-size:20px}');
    sb.append('.codeblock   {background-color: #dedede;margin:6px;padding:6px; font-family:Courier;font-size:smaller}');

    sb.append('.method{color: green;margin-top:12px;}');
    sb.append('.sample{color: gray;font-style: italic;font-size:smaller;}');

    sb.append('.method::before {content: "METHOD:"; font-weight: bold; color: black;}');

    sb.append('</style>');

    Response.ContentType := 'text/html; charset=utf-8';
    Response.Content := sb.ToString;





    Handled := True;
  finally
    Docs.Free;
    sb.Free;
  end;
end;

procedure TWebModule1.WebModuleBeforeDispatch(Sender: TObject; Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
begin
  try
    // An dieser Stelle wird die TConfigFile-Class initialisiert und ist dammit für alle eingebundenen Module verwendbar.
    TConfigFile.init(Request);
  except
    on E: Exception do
    begin
      Response.StatusCode := 400;
      Response.ReasonString := 'Bad Request';
      Response.ContentType := 'application/json; charset=utf-8';
      Response.Content := CreateJsonResponse('error', E.message);
      Handled := True;
    end;
  end;

  (*
    ******************* Wichtig um bei der Entwicklung CORS- bzw. Preflight Fehler zu verhindern:
  *)


  (* CORS-Header - KORRIGIERT *)
  Response.SetCustomHeader('Access-Control-Allow-Origin', '*');
  Response.SetCustomHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  Response.SetCustomHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization, X-Requested-With, Accept, Accept-Language');
  Response.SetCustomHeader('Access-Control-Allow-Credentials', 'false');
  Response.SetCustomHeader('Access-Control-Max-Age', '86400');
  Response.SetCustomHeader('Vary', 'Origin');



  if SameText(Request.Method, 'OPTIONS') then
  begin
    Response.StatusCode := 200;
    Response.Content := '';
    Handled := True;
  end;
end;

procedure TWebModule1.WebModuleCreate(Sender: TObject);
begin
  FRouter := TRouter.Create;
  (*
    ******************************************************************************
    Hier ist der zentrale Punkt für die Erweiterung des Moduls
    ******************************************************************************

    AddRoute(route, TInstanceFactory, Methode,Auth.required);

    route:            Die bezeichnung der Route, beginnt immer mit /
    TInstanceFactory: Die Function zum Erzeugen der Klasse (globale Function inder datei der entsprechenden Klasse)
    Methode:          Die Methode aus dieser Klasse, die aufgerufen wird
    Auth.required: OPTIONAL Hier wird festgelegt, ob eine Authentifizierung vor der Ausführung der Methode durchgeführt wird. (true wenn erforderlich, false wenn ohne..). Default:true
    LocalOnly:     OPTIONAL Wenn true, ist die Route nur vom localhost erreichbar. Default:false
    Roles:         OPTIONAL Zusaetzlich erlaubte Rollennamen als Komma-Liste, z.B. 'admin,dispo'. Default:''

    Berechtigungen: Jede Route mit Auth=true und LocalOnly=false wird automatisch gegen REGISTRIERUNG.ROLLEN
                   des Benutzers geprueft (eine Rolle bzw. ein Endpunkt pro Zeile, kommt beim Login in den Token).
                   Zugriff, wenn ROLLEN leer ist (= keine Einschraenkung), 'Supervisor' enthaelt, eine der Roles
                   der Route enthaelt oder den Endpunkt selbst nennt (z.B. '/getadressen' oder '/adressen/*'). Sonst 403.
                   Beispiel: FRouter.AddRoute('/adressen/deleteadressen', CreateDataModulAdressen, TDataModulAdressen(nil).deleteAdresse, true, false, 'admin');


  *)

   //API-NUR LOCAL ZUGRIFF
     FRouter.AddRoute('/readteilnehmer', CreateDataModulAddOn, TDataModulAddOn(nil).ReadTeilnehmer, true, true); //Auth=true,LocalOnly=true

  FRouter.AddRoute('/getparams*', CreateDataModulSQL, TDataModulSQL(nil).getparams, false,true);
  FRouter.AddRoute('/getparams/dbonly', CreateDataModulSQL, TDataModulSQL(nil).getparams,false,true);

  FRouter.AddRoute('/select', CreateDataModulSQL, TDataModulSQL(nil).select,true,true);
  FRouter.AddRoute('/select/withblob', CreateDataModulSQL, TDataModulSQL(nil).select,true,true);
  FRouter.AddRoute('/execsql', CreateDataModulSQL, TDataModulSQL(nil).select,true,true);

  FRouter.AddRoute('/update', CreateDataModulSQL, TDataModulSQL(nil).update,true,true);

  FRouter.AddRoute('/filetoblob', CreateDataModulSQL, TDataModulSQL(nil).filetoblob,true,true);
  FRouter.AddRoute('/base64toblob', CreateDataModulSQL, TDataModulSQL(nil).base64toblob,true,true);

  FRouter.AddRoute('/insert', CreateDataModulSQL, TDataModulSQL(nil).insert,true,true);

  FRouter.AddRoute('/delete', CreateDataModulSQL, TDataModulSQL(nil).delete,true,true);

  FRouter.AddRoute('/execute', CreateDataModulSQL, TDataModulSQL(nil).execute,true,true);

  FRouter.AddRoute('/tablestructure', CreateDataModulSQL, TDataModulSQL(nil).TableStructure,true,true);

  FRouter.AddRoute('/print', CreateDataModulPrint, TDataModulPrint(nil).Print,true,false);

  FRouter.AddRoute('/adddemo', CreateDataModulAddOn, TDataModulAddOn(nil).adddemo, true, true); //Auth=true,LocalOnly=true
  FRouter.AddRoute('/adddemopersonal', CreateDataModulAddOn, TDataModulAddOn(nil).adddemopersonal, true, true); //Auth=true,LocalOnly=true


  //Nur als Beispiel für eine Weiterleitung an PHP: FRouter.AddRoute('/getjson', CreateDataModulAddOn, TDataModulAddOn(nil).readjson); // TODO: LocalOnly=true ergänzen

  FRouter.AddRoute('/showroute', CreateDataModulAddOn, TDataModulAddOn(nil).showhtml, false, true); //Auth=false,LocalOnly=true


  FRouter.AddRoute('/calculatedistance', CreateDataModulAddOn, TDataModulAddOn(nil).calculatedistance, true, true); //Auth=true,LocalOnly=true
  FRouter.AddRoute('/travelroute',        CreateDataModulAddOn, TDataModulAddOn(nil).travelroute,   false, true); //Auth=false,LocalOnly=true
  FRouter.AddRoute('/calculateroute',     CreateDataModulAddOn, TDataModulAddOn(nil).calculateroute, true, true); //Auth=true,LocalOnly=true
  FRouter.AddRoute('/ki_getteilnehmer',   CreateDataModulAddOn, TDataModulAddOn(nil).KI_GetTeilnehmer);
  FRouter.AddRoute('/teilnehmerfromcsv', CreateDataModulAddOn, TDataModulAddOn(nil).teilnehmerformcsv);
  FRouter.AddRoute('/getdokument', CreateDataModulAddOn, TDataModulAddOn(nil).getdokument);
  FRouter.AddRoute('/getgeneratorvalue', CreateDataModulAddOn, TDataModulAddOn(nil).getGeneratorValue);
  FRouter.AddRoute('/getfirmenstamm', CreateDataModulAddOn, TDataModulAddOn(nil).getFirmenstamm);
  FRouter.AddRoute('/getpublicendpoints', CreateDataModulAddOn, TDataModulAddOn(nil).getPublicEndpoints, true, true); //Auth=true,LocalOnly=true

  //PUBLIC API: Diese Api können auch von außerhalb des localhost aufgerufen werden

  //ADRESSEN
  FRouter.AddRoute('/adressen/getadressen',         CreateDataModulAdressen, TDataModulAdressen(nil).getAdressen);
  FRouter.AddRoute('/adressen/getadressenfiltered', CreateDataModulAdressen, TDataModulAdressen(nil).getAdressenFiltered);
    FRouter.AddRoute('/adressen/getjoin', CreateDataModulAdressen, TDataModulAdressen(nil).getAdressenJoinedQuery);

  FRouter.AddRoute('/adressen/getadressenbyid',      CreateDataModulAdressen, TDataModulAdressen(nil).getAdresseById);
  FRouter.AddRoute('/adressen/getadressenkey',   CreateDataModulAdressen, TDataModulAdressen(nil).getNextKennziffer);
  FRouter.AddRoute('/adressen/insertadressen',       CreateDataModulAdressen, TDataModulAdressen(nil).insertAdresse);
  FRouter.AddRoute('/adressen/updateadressen',       CreateDataModulAdressen, TDataModulAdressen(nil).updateAdresse);
  FRouter.AddRoute('/adressen/deleteadressen',       CreateDataModulAdressen, TDataModulAdressen(nil).deleteAdresse);

  FRouter.AddRoute('/adressen/getadrkats',          CreateDataModulAdressen, TDataModulAdressen(nil).getAdrkats);
  FRouter.AddRoute('/adressen/getadrkatsfiltered',  CreateDataModulAdressen, TDataModulAdressen(nil).getAdrkatsFiltered);
  FRouter.AddRoute('/adressen/getadrkatsbyid',      CreateDataModulAdressen, TDataModulAdressen(nil).getAdrkatsById);
  FRouter.AddRoute('/adressen/getadrkatskey',       CreateDataModulAdressen, TDataModulAdressen(nil).getAdrkatsKey);
  FRouter.AddRoute('/adressen/insertadrkats',       CreateDataModulAdressen, TDataModulAdressen(nil).insertAdrkats);
  FRouter.AddRoute('/adressen/updateadrkats',       CreateDataModulAdressen, TDataModulAdressen(nil).updateAdrkats);
  FRouter.AddRoute('/adressen/deleteadrkats',       CreateDataModulAdressen, TDataModulAdressen(nil).deleteAdrkats);

  FRouter.AddRoute('/adressen/getzusatztabelle',         CreateDataModulAdressen, TDataModulAdressen(nil).getZusatztabelle);
  FRouter.AddRoute('/adressen/getzusatztabellefiltered', CreateDataModulAdressen, TDataModulAdressen(nil).getZusatztabelleFiltered);
  FRouter.AddRoute('/adressen/getzusatztabellebyid',     CreateDataModulAdressen, TDataModulAdressen(nil).getZusatztabelleById);
  FRouter.AddRoute('/adressen/getzusatztabellekey',      CreateDataModulAdressen, TDataModulAdressen(nil).getZusatztabelleKey);
  FRouter.AddRoute('/adressen/insertzusatztabelle',      CreateDataModulAdressen, TDataModulAdressen(nil).insertZusatztabelle);
  FRouter.AddRoute('/adressen/updatezusatztabelle',      CreateDataModulAdressen, TDataModulAdressen(nil).updateZusatztabelle);
  FRouter.AddRoute('/adressen/deletezusatztabelle',      CreateDataModulAdressen, TDataModulAdressen(nil).deleteZusatztabelle);

  FRouter.AddRoute('/adressen/getcodestabelle',         CreateDataModulAdressen, TDataModulAdressen(nil).getCodestabelle);
  FRouter.AddRoute('/adressen/getcodestabellefiltered', CreateDataModulAdressen, TDataModulAdressen(nil).getCodestabelleFiltered);
  FRouter.AddRoute('/adressen/getcodestabellebyid',     CreateDataModulAdressen, TDataModulAdressen(nil).getCodestabelleById);

  FRouter.AddRoute('/adressen/getkonfiguration',         CreateDataModulAdressen, TDataModulAdressen(nil).getKonfiguration);
  FRouter.AddRoute('/adressen/getkonfigurationfiltered', CreateDataModulAdressen, TDataModulAdressen(nil).getKonfigurationFiltered);
  FRouter.AddRoute('/adressen/getkonfigurationbyid',     CreateDataModulAdressen, TDataModulAdressen(nil).getKonfigurationById);

  FRouter.AddRoute('/adressen/gett_konfiguration',         CreateDataModulAdressen, TDataModulAdressen(nil).getT_Konfiguration);
  FRouter.AddRoute('/adressen/gett_konfigurationfiltered', CreateDataModulAdressen, TDataModulAdressen(nil).getT_KonfigurationFiltered);
  FRouter.AddRoute('/adressen/gett_konfigurationbyid',     CreateDataModulAdressen, TDataModulAdressen(nil).getT_KonfigurationById);

  FRouter.AddRoute('/adressen/getadrtochter',         CreateDataModulAdressen, TDataModulAdressen(nil).getAdrtochter);
  FRouter.AddRoute('/adressen/getadrtochterfiltered', CreateDataModulAdressen, TDataModulAdressen(nil).getAdrtochterFiltered);
  FRouter.AddRoute('/adressen/getadrtochterbyid',     CreateDataModulAdressen, TDataModulAdressen(nil).getAdrtochterById);

  FRouter.AddRoute('/adressen/getadrhistory',         CreateDataModulAdressen, TDataModulAdressen(nil).getAdrhistory);
  FRouter.AddRoute('/adressen/getadrhistoryfiltered', CreateDataModulAdressen, TDataModulAdressen(nil).getAdrhistoryFiltered);
  FRouter.AddRoute('/adressen/getadrhistorybyid',     CreateDataModulAdressen, TDataModulAdressen(nil).getAdrhistoryById);
  FRouter.AddRoute('/adressen/getadrhistorykey',      CreateDataModulAdressen, TDataModulAdressen(nil).getAdrhistoryKey);
  FRouter.AddRoute('/adressen/insertadrhistory',      CreateDataModulAdressen, TDataModulAdressen(nil).insertAdrhistory);
  FRouter.AddRoute('/adressen/updateadrhistory',      CreateDataModulAdressen, TDataModulAdressen(nil).updateAdrhistory);
  FRouter.AddRoute('/adressen/deleteadrhistory',      CreateDataModulAdressen, TDataModulAdressen(nil).deleteAdrhistory);

  FRouter.AddRoute('/adressen/getkontakte',           CreateDataModulAdressen, TDataModulAdressen(nil).getKontakte);
  FRouter.AddRoute('/adressen/getkontaktefiltered',   CreateDataModulAdressen, TDataModulAdressen(nil).getKontakteFiltered);
  FRouter.AddRoute('/adressen/getkontaktebyid',       CreateDataModulAdressen, TDataModulAdressen(nil).getKontakteById);
  FRouter.AddRoute('/adressen/getkontaktekey',        CreateDataModulAdressen, TDataModulAdressen(nil).getKontakteKey);
  FRouter.AddRoute('/adressen/insertkontakte',        CreateDataModulAdressen, TDataModulAdressen(nil).insertKontakte);
  FRouter.AddRoute('/adressen/updatekontakte',        CreateDataModulAdressen, TDataModulAdressen(nil).updateKontakte);
  FRouter.AddRoute('/adressen/deletekontakte',        CreateDataModulAdressen, TDataModulAdressen(nil).deleteKontakte);

  //PUBLIC

  // Token-autorisiert: der Gast ruft ohne Login direkt aus dem Browser auf.
  // Autorisierung steckt im Einladungs-Token, deshalb Auth=false; der Aufruf
  // kommt aus dem Internet, deshalb LocalOnly=false.
  FRouter.AddRoute('/public/getadresse',         CreateDataModulPublic, TDataModulPublic(nil).getAdresseByToken,false,false);    //Auth=false,LocalOnly=false
  FRouter.AddRoute('/public/updateadresse',      CreateDataModulPublic, TDataModulPublic(nil).updateAdresseByToken,false,false); //Auth=false,LocalOnly=false
  FRouter.AddRoute('/public/adresse/abschliessen',       CreateDataModulPublic, TDataModulPublic(nil).abschliessenByToken,false,false);  //Auth=false,LocalOnly=false

  // Neues Passwort per Einladungs-Token. Anderer PURPOSE ('passwort') und
  // andere Tabelle (REGISTRIERUNG) - eine Adress-Einladung kommt hier nicht
  // durch, weil ValidatePublicToken beides vergleicht.
  FRouter.AddRoute('/public/setpasswort',        CreateDataModulPublic, TDataModulPublic(nil).setPasswortByToken,false,false);     //Auth=false,LocalOnly=false

  // Fragebogen per Einladungs-Token ausfüllen. PURPOSE='formular',
  // REFERENCE_TYPE='FORM_KARTEI_HISTORY' - eine Adress- oder Passwort-
  // Einladung kommt hier nicht durch.
  FRouter.AddRoute('/public/getformular',            CreateDataModulPublic, TDataModulPublic(nil).getFormularByToken,false,false);          //Auth=false,LocalOnly=false
  FRouter.AddRoute('/public/saveformular',           CreateDataModulPublic, TDataModulPublic(nil).saveFormularByToken,false,false);         //Auth=false,LocalOnly=false
  FRouter.AddRoute('/public/formular/abschliessen',  CreateDataModulPublic, TDataModulPublic(nil).formularAbschliessenByToken,false,false); //Auth=false,LocalOnly=false


  //TOURISTIK
  FRouter.AddRoute('/touristik/demo',             CreateDataModulTouristik, TDataModulTouristik(nil).Demo);
  FRouter.AddRoute('/touristik/getgebucht',         CreateDataModulTouristik, TDataModulTouristik(nil).getGebucht);
  FRouter.AddRoute('/touristik/getgebuchtfiltered', CreateDataModulTouristik, TDataModulTouristik(nil).getGebuchtFiltered);
  FRouter.AddRoute('/touristik/getgebuchtbyid',     CreateDataModulTouristik, TDataModulTouristik(nil).getGebuchtById);
  FRouter.AddRoute('/touristik/getgebuchtkey',      CreateDataModulTouristik, TDataModulTouristik(nil).getGebuchtKey);
  FRouter.AddRoute('/touristik/insertgebucht',      CreateDataModulTouristik, TDataModulTouristik(nil).insertGebucht);
  FRouter.AddRoute('/touristik/updategebucht',      CreateDataModulTouristik, TDataModulTouristik(nil).updateGebucht);
  FRouter.AddRoute('/touristik/deletegebucht',      CreateDataModulTouristik, TDataModulTouristik(nil).deleteGebucht);


    //FUHRPARK
  FRouter.AddRoute('/fuhrpark/demo',                    CreateDataModulFuhrpark, TDataModulFuhrpark(nil).Demo);
  FRouter.AddRoute('/fuhrpark/getfahrtenbuch',          CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getFahrtenbuch);
  FRouter.AddRoute('/fuhrpark/getfahrtenbuchfiltered',  CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getFahrtenbuchFiltered);
  FRouter.AddRoute('/fuhrpark/getfahrtenbuchbyid',      CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getFahrtenbuchById);
  FRouter.AddRoute('/fuhrpark/getfahrtenbuchkey',       CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getFahrtenbuchKey);
  FRouter.AddRoute('/fuhrpark/insertfahrtenbuch',       CreateDataModulFuhrpark, TDataModulFuhrpark(nil).insertFahrtenbuch);
  FRouter.AddRoute('/fuhrpark/updatefahrtenbuch',       CreateDataModulFuhrpark, TDataModulFuhrpark(nil).updateFahrtenbuch);
  FRouter.AddRoute('/fuhrpark/deletefahrtenbuch',       CreateDataModulFuhrpark, TDataModulFuhrpark(nil).deleteFahrtenbuch);
  FRouter.AddRoute('/fuhrpark/getrepvorgang',           CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getRepvorgang);
  FRouter.AddRoute('/fuhrpark/getrepvorgangfiltered',   CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getRepvorgangFiltered);
  FRouter.AddRoute('/fuhrpark/getrepvorgangbyid',       CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getRepvorgangById);
  FRouter.AddRoute('/fuhrpark/getrepvorgangkey',        CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getRepvorgangKey);
  FRouter.AddRoute('/fuhrpark/insertrepvorgang',        CreateDataModulFuhrpark, TDataModulFuhrpark(nil).insertRepvorgang);
  FRouter.AddRoute('/fuhrpark/updaterepvorgang',        CreateDataModulFuhrpark, TDataModulFuhrpark(nil).updateRepvorgang);
  FRouter.AddRoute('/fuhrpark/deleterepvorgang',        CreateDataModulFuhrpark, TDataModulFuhrpark(nil).deleteRepvorgang);
  FRouter.AddRoute('/fuhrpark/gettankung',              CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getTankung);
  FRouter.AddRoute('/fuhrpark/gettankungfiltered',      CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getTankungFiltered);
  FRouter.AddRoute('/fuhrpark/gettankungbyid',          CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getTankungById);
  FRouter.AddRoute('/fuhrpark/gettankungkey',           CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getTankungKey);
  FRouter.AddRoute('/fuhrpark/inserttankung',           CreateDataModulFuhrpark, TDataModulFuhrpark(nil).insertTankung);
  FRouter.AddRoute('/fuhrpark/updatetankung',           CreateDataModulFuhrpark, TDataModulFuhrpark(nil).updateTankung);
  FRouter.AddRoute('/fuhrpark/deletetankung',           CreateDataModulFuhrpark, TDataModulFuhrpark(nil).deleteTankung);
  FRouter.AddRoute('/fuhrpark/getauslandfahrt',         CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getAuslandfahrt);
  FRouter.AddRoute('/fuhrpark/getauslandfahrtfiltered', CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getAuslandfahrtFiltered);
  FRouter.AddRoute('/fuhrpark/getauslandfahrtbyid',     CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getAuslandfahrtById);
  FRouter.AddRoute('/fuhrpark/getauslandfahrtkey',      CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getAuslandfahrtKey);
  FRouter.AddRoute('/fuhrpark/insertauslandfahrt',      CreateDataModulFuhrpark, TDataModulFuhrpark(nil).insertAuslandfahrt);
  FRouter.AddRoute('/fuhrpark/updateauslandfahrt',      CreateDataModulFuhrpark, TDataModulFuhrpark(nil).updateAuslandfahrt);
  FRouter.AddRoute('/fuhrpark/deleteauslandfahrt',      CreateDataModulFuhrpark, TDataModulFuhrpark(nil).deleteAuslandfahrt);
  FRouter.AddRoute('/fuhrpark/getfahrzeug',             CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getFahrzeug);
  FRouter.AddRoute('/fuhrpark/getfahrzeugfiltered',     CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getFahrzeugFiltered);
  FRouter.AddRoute('/fuhrpark/getfahrzeugbyid',         CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getFahrzeugById);
  FRouter.AddRoute('/fuhrpark/updatefahrzeug',          CreateDataModulFuhrpark, TDataModulFuhrpark(nil).updateFahrzeug);
  FRouter.AddRoute('/fuhrpark/deletefahrzeug',          CreateDataModulFuhrpark, TDataModulFuhrpark(nil).deleteFahrzeug);
  FRouter.AddRoute('/fuhrpark/getland',                 CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getLand);
  FRouter.AddRoute('/fuhrpark/getlandfiltered',         CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getLandFiltered);
  FRouter.AddRoute('/fuhrpark/getlandbyid',             CreateDataModulFuhrpark, TDataModulFuhrpark(nil).getLandById);

    //FIBU
  FRouter.AddRoute('/fibu/demo',                        CreateDataModulFibu, TDataModulFibu(nil).Demo);
  FRouter.AddRoute('/fibu/getbruttolohn',                CreateDataModulFibu, TDataModulFibu(nil).getBruttolohn);
  FRouter.AddRoute('/fibu/getbruttolohnfiltered',        CreateDataModulFibu, TDataModulFibu(nil).getBruttolohnFiltered);
  FRouter.AddRoute('/fibu/getbruttolohnbyid',            CreateDataModulFibu, TDataModulFibu(nil).getBruttolohnById);
  FRouter.AddRoute('/fibu/getbruttolohnkey',             CreateDataModulFibu, TDataModulFibu(nil).getBruttolohnKey);
  FRouter.AddRoute('/fibu/insertbruttolohn',             CreateDataModulFibu, TDataModulFibu(nil).insertBruttolohn);
  FRouter.AddRoute('/fibu/updatebruttolohn',             CreateDataModulFibu, TDataModulFibu(nil).updateBruttolohn);
  FRouter.AddRoute('/fibu/deletebruttolohn',             CreateDataModulFibu, TDataModulFibu(nil).deleteBruttolohn);
  FRouter.AddRoute('/fibu/getgutschein',                 CreateDataModulFibu, TDataModulFibu(nil).getGutschein);
  FRouter.AddRoute('/fibu/getgutscheinfiltered',         CreateDataModulFibu, TDataModulFibu(nil).getGutscheinFiltered);
  FRouter.AddRoute('/fibu/getgutscheinbyid',             CreateDataModulFibu, TDataModulFibu(nil).getGutscheinById);
  FRouter.AddRoute('/fibu/getgutscheinkey',              CreateDataModulFibu, TDataModulFibu(nil).getGutscheinKey);
  FRouter.AddRoute('/fibu/insertgutschein',              CreateDataModulFibu, TDataModulFibu(nil).insertGutschein);
  FRouter.AddRoute('/fibu/updategutschein',              CreateDataModulFibu, TDataModulFibu(nil).updateGutschein);
  FRouter.AddRoute('/fibu/deletegutschein',              CreateDataModulFibu, TDataModulFibu(nil).deleteGutschein);
  FRouter.AddRoute('/fibu/getdevisenkasse',              CreateDataModulFibu, TDataModulFibu(nil).getDevisenkasse);
  FRouter.AddRoute('/fibu/getdevisenkassefiltered',      CreateDataModulFibu, TDataModulFibu(nil).getDevisenkasseFiltered);
  FRouter.AddRoute('/fibu/getdevisenkassebyid',          CreateDataModulFibu, TDataModulFibu(nil).getDevisenkasseById);
  FRouter.AddRoute('/fibu/getdevisenkassekey',           CreateDataModulFibu, TDataModulFibu(nil).getDevisenkasseKey);
  FRouter.AddRoute('/fibu/insertdevisenkasse',           CreateDataModulFibu, TDataModulFibu(nil).insertDevisenkasse);
  FRouter.AddRoute('/fibu/updatedevisenkasse',           CreateDataModulFibu, TDataModulFibu(nil).updateDevisenkasse);
  FRouter.AddRoute('/fibu/deletedevisenkasse',           CreateDataModulFibu, TDataModulFibu(nil).deleteDevisenkasse);
  FRouter.AddRoute('/fibu/getlohnart',                   CreateDataModulFibu, TDataModulFibu(nil).getLohnart);
  FRouter.AddRoute('/fibu/getlohnartfiltered',           CreateDataModulFibu, TDataModulFibu(nil).getLohnartFiltered);
  FRouter.AddRoute('/fibu/getlohnartbyid',               CreateDataModulFibu, TDataModulFibu(nil).getLohnartById);

  FRouter.AddRoute('/fibu/getfibu',                      CreateDataModulFibu, TDataModulFibu(nil).getFibu);
  FRouter.AddRoute('/fibu/getfibufiltered',              CreateDataModulFibu, TDataModulFibu(nil).getFibuFiltered);
  FRouter.AddRoute('/fibu/getfibubyid',                  CreateDataModulFibu, TDataModulFibu(nil).getFibuById);
  FRouter.AddRoute('/fibu/getfibukey',                   CreateDataModulFibu, TDataModulFibu(nil).getFibuKey);
  FRouter.AddRoute('/fibu/insertfibu',                   CreateDataModulFibu, TDataModulFibu(nil).insertFibu);
  FRouter.AddRoute('/fibu/updatefibu',                   CreateDataModulFibu, TDataModulFibu(nil).updateFibu);
  FRouter.AddRoute('/fibu/deletefibu',                   CreateDataModulFibu, TDataModulFibu(nil).deleteFibu);

  FRouter.AddRoute('/fibu/getkonten',                    CreateDataModulFibu, TDataModulFibu(nil).getKonten);
  FRouter.AddRoute('/fibu/getkontenfiltered',            CreateDataModulFibu, TDataModulFibu(nil).getKontenFiltered);
  FRouter.AddRoute('/fibu/getkontenbyid',                CreateDataModulFibu, TDataModulFibu(nil).getKontenById);


  //ANMIET
  FRouter.AddRoute('/anmiet/demo', CreateDataModulAnmiet, TDataModulAnmiet(nil).Demo);
  FRouter.AddRoute('/anmiet/getanmiet',         CreateDataModulAnmiet, TDataModulAnmiet(nil).getAnmiet);
  FRouter.AddRoute('/anmiet/getanmietfiltered',  CreateDataModulAnmiet, TDataModulAnmiet(nil).getAnmietFiltered);
  FRouter.AddRoute('/anmiet/getanmietbyid',      CreateDataModulAnmiet, TDataModulAnmiet(nil).getAnmietById);
  FRouter.AddRoute('/anmiet/getanmietkey',       CreateDataModulAnmiet, TDataModulAnmiet(nil).getAnmietKey);
  FRouter.AddRoute('/anmiet/insertanmiet',       CreateDataModulAnmiet, TDataModulAnmiet(nil).insertAnmiet);
  FRouter.AddRoute('/anmiet/updateanmiet',       CreateDataModulAnmiet, TDataModulAnmiet(nil).updateAnmiet);
  FRouter.AddRoute('/anmiet/deleteanmiet',       CreateDataModulAnmiet, TDataModulAnmiet(nil).deleteAnmiet);
  FRouter.AddRoute('/anmiet/getfundsachen',           CreateDataModulAnmiet, TDataModulAnmiet(nil).getFundsachen);
  FRouter.AddRoute('/anmiet/getfundsachenfiltered',   CreateDataModulAnmiet, TDataModulAnmiet(nil).getFundsachenFiltered);
  FRouter.AddRoute('/anmiet/getfundsachenbyid',       CreateDataModulAnmiet, TDataModulAnmiet(nil).getFundsachenById);
  FRouter.AddRoute('/anmiet/getfundsachenkey',        CreateDataModulAnmiet, TDataModulAnmiet(nil).getFundsachenKey);
  FRouter.AddRoute('/anmiet/insertfundsachen',        CreateDataModulAnmiet, TDataModulAnmiet(nil).insertFundsachen);
  FRouter.AddRoute('/anmiet/insertfundsachenmitbildern', CreateDataModulAnmiet, TDataModulAnmiet(nil).insertFundsachenMitBildern);
  FRouter.AddRoute('/anmiet/updatefundsachen',        CreateDataModulAnmiet, TDataModulAnmiet(nil).updateFundsachen);
  FRouter.AddRoute('/anmiet/deletefundsachen',        CreateDataModulAnmiet, TDataModulAnmiet(nil).deleteFundsachen);
  FRouter.AddRoute('/anmiet/gettransfehr',            CreateDataModulAnmiet, TDataModulAnmiet(nil).getTransfehr);
  FRouter.AddRoute('/anmiet/gettransfehrfiltered',    CreateDataModulAnmiet, TDataModulAnmiet(nil).getTransfehrFiltered);
  FRouter.AddRoute('/anmiet/gettransfehrbyid',        CreateDataModulAnmiet, TDataModulAnmiet(nil).getTransfehrById);
  FRouter.AddRoute('/anmiet/gettransfehrkey',         CreateDataModulAnmiet, TDataModulAnmiet(nil).getTransfehrKey);
  FRouter.AddRoute('/anmiet/inserttransfehr',         CreateDataModulAnmiet, TDataModulAnmiet(nil).insertTransfehr);
  FRouter.AddRoute('/anmiet/updatetransfehr',         CreateDataModulAnmiet, TDataModulAnmiet(nil).updateTransfehr);
  FRouter.AddRoute('/anmiet/deletetransfehr',         CreateDataModulAnmiet, TDataModulAnmiet(nil).deleteTransfehr);

  //SCHUELERVERKEHR
  FRouter.AddRoute('/schuelerverkehr/demo', CreateDataModulSchuelerverkehr, TDataModulSchuelerverkehr(nil).Demo);
  FRouter.AddRoute('/schuelerverkehr/getsv_teilnehmer',         CreateDataModulSchuelerverkehr, TDataModulSchuelerverkehr(nil).getSV_Teilnehmer);
  FRouter.AddRoute('/schuelerverkehr/getsv_teilnehmerfiltered', CreateDataModulSchuelerverkehr, TDataModulSchuelerverkehr(nil).getSV_TeilnehmerFiltered);
  FRouter.AddRoute('/schuelerverkehr/getsv_teilnehmerbyid',     CreateDataModulSchuelerverkehr, TDataModulSchuelerverkehr(nil).getSV_TeilnehmerById);

  //REGISTRIERUNG
  FRouter.AddRoute('/registrierung/getregistrierung',         CreateDataModulRegistrierung, TDataModulRegistrierung(nil).getRegistrierung);
  FRouter.AddRoute('/registrierung/getregistrierungfiltered', CreateDataModulRegistrierung, TDataModulRegistrierung(nil).getRegistrierungFiltered);
  FRouter.AddRoute('/registrierung/getregistrierungbyid',     CreateDataModulRegistrierung, TDataModulRegistrierung(nil).getRegistrierungById);
  FRouter.AddRoute('/registrierung/getregistrierungkey',      CreateDataModulRegistrierung, TDataModulRegistrierung(nil).getRegistrierungKey);
  FRouter.AddRoute('/registrierung/insertregistrierung',      CreateDataModulRegistrierung, TDataModulRegistrierung(nil).insertRegistrierung);
  FRouter.AddRoute('/registrierung/insertregistrierunglocal', CreateDataModulRegistrierung, TDataModulRegistrierung(nil).insertRegistrierungLocal, false, true); //Auth=false,LocalOnly=true
  FRouter.AddRoute('/registrierung/checkusernamelocal',       CreateDataModulRegistrierung, TDataModulRegistrierung(nil).checkUsernameLocal, false, true); //Auth=false,LocalOnly=true
  FRouter.AddRoute('/users/getuserlocal',                     CreateDataModulRegistrierung, TDataModulRegistrierung(nil).getUserLocal, false, true); //Auth=false,LocalOnly=true
  FRouter.AddRoute('/registrierung/updateregistrierung',      CreateDataModulRegistrierung, TDataModulRegistrierung(nil).updateRegistrierung);
  FRouter.AddRoute('/registrierung/deleteregistrierung',      CreateDataModulRegistrierung, TDataModulRegistrierung(nil).deleteRegistrierung);

  FRouter.AddRoute('/registrierung/getusers',                 CreateDataModulRegistrierung, TDataModulRegistrierung(nil).getUsers);
  FRouter.AddRoute('/registrierung/getusersfiltered',         CreateDataModulRegistrierung, TDataModulRegistrierung(nil).getUsersFiltered);
  FRouter.AddRoute('/registrierung/getusersbyid',             CreateDataModulRegistrierung, TDataModulRegistrierung(nil).getUsersById);

  //DISPO
  FRouter.AddRoute('/dispo/demo', CreateDataModulDispo, TDataModulDispo(nil).Demo);
  FRouter.AddRoute('/dispo/geteinsatz', CreateDataModulDispo, TDataModulDispo(nil).getEinsatz,true,false);
  FRouter.AddRoute('/dispo/geteinsatzfiltered', CreateDataModulDispo, TDataModulDispo(nil).getEinsatzFiltered,true,false);
  FRouter.AddRoute('/dispo/geteinsatzbyid', CreateDataModulDispo, TDataModulDispo(nil).getEinsatzById,true,false);
  FRouter.AddRoute('/dispo/getfahrergruppen', CreateDataModulDispo, TDataModulDispo(nil).getfahrergruppen,true,false);
  FRouter.AddRoute('/dispo/getpersonalstamm', CreateDataModulDispo, TDataModulDispo(nil).getpersonalstamm,true,false);
  FRouter.AddRoute('/dispo/getpersonalstammfiltered', CreateDataModulDispo, TDataModulDispo(nil).getpersonalstammfiltered,true,false);
  FRouter.AddRoute('/dispo/updatepersonalstamm', CreateDataModulDispo, TDataModulDispo(nil).updatepersonalstamm,true,false);
  FRouter.AddRoute('/dispo/deletepersonalstamm', CreateDataModulDispo, TDataModulDispo(nil).deletepersonalstamm,true,false);
  FRouter.AddRoute('/dispo/getFreiesPersonal', CreateDataModulDispo, TDataModulDispo(nil).getFreiesPersonal,true,false);

  FRouter.AddRoute('/dispo/geteinsatzarten', CreateDataModulDispo, TDataModulDispo(nil).geteinsatzarten,true,false);
  FRouter.AddRoute('/dispo/getnextEinsatzkey', CreateDataModulDispo, TDataModulDispo(nil).getnextEinsatzkey,true,false);
  FRouter.AddRoute('/dispo/inserteinsatz', CreateDataModulDispo, TDataModulDispo(nil).insertEinsatz,true,false);
  FRouter.AddRoute('/dispo/updateeinsatz', CreateDataModulDispo, TDataModulDispo(nil).updateEinsatz,true,false);
  FRouter.AddRoute('/dispo/deleteeinsatz', CreateDataModulDispo, TDataModulDispo(nil).deleteEinsatz,true,false);
  FRouter.AddRoute('/dispo/getfis_log',         CreateDataModulDispo, TDataModulDispo(nil).getFis_Log,true,false);
  FRouter.AddRoute('/dispo/getfis_logfiltered', CreateDataModulDispo, TDataModulDispo(nil).getFis_LogFiltered,true,false);
  FRouter.AddRoute('/dispo/getfis_logbyid',     CreateDataModulDispo, TDataModulDispo(nil).getFis_LogById,true,false);
  FRouter.AddRoute('/dispo/getfis_logkey',      CreateDataModulDispo, TDataModulDispo(nil).getFis_LogKey,true,false);
  FRouter.AddRoute('/dispo/insertfis_log',      CreateDataModulDispo, TDataModulDispo(nil).insertFis_Log,true,false);
  FRouter.AddRoute('/dispo/updatefis_log',      CreateDataModulDispo, TDataModulDispo(nil).updateFis_Log,true,false);
  FRouter.AddRoute('/dispo/deletefis_log',      CreateDataModulDispo, TDataModulDispo(nil).deleteFis_Log,true,false);
  FRouter.AddRoute('/dispo/getzeitraum',           CreateDataModulDispo, TDataModulDispo(nil).getZeitraum);
  FRouter.AddRoute('/dispo/getzeitraumfiltered',   CreateDataModulDispo, TDataModulDispo(nil).getZeitraumFiltered);
  FRouter.AddRoute('/dispo/getzeitraumbyid',       CreateDataModulDispo, TDataModulDispo(nil).getZeitraumById);

  FRouter.AddRoute('/dispo/geturlaubsantrag',         CreateDataModulDispo, TDataModulDispo(nil).getUrlaubsantrag,true,false);
  FRouter.AddRoute('/dispo/geturlaubsantragfiltered', CreateDataModulDispo, TDataModulDispo(nil).getUrlaubsantragFiltered,true,false);
  FRouter.AddRoute('/dispo/geturlaubsantragbyid',     CreateDataModulDispo, TDataModulDispo(nil).getUrlaubsantragById,true,false);
  FRouter.AddRoute('/dispo/geturlaubsantragkey',      CreateDataModulDispo, TDataModulDispo(nil).getUrlaubsantragKey,true,false);
  FRouter.AddRoute('/dispo/inserturlaubsantrag',      CreateDataModulDispo, TDataModulDispo(nil).insertUrlaubsantrag,true,false);
  FRouter.AddRoute('/dispo/updateurlaubsantrag',      CreateDataModulDispo, TDataModulDispo(nil).updateUrlaubsantrag,true,false);
  FRouter.AddRoute('/dispo/deleteurlaubsantrag',      CreateDataModulDispo, TDataModulDispo(nil).deleteUrlaubsantrag,true,false);

  FRouter.AddRoute('/dispo/getfahrtablauf',         CreateDataModulDispo, TDataModulDispo(nil).getFahrtablauf,true,false);
  FRouter.AddRoute('/dispo/getfahrtablauffiltered', CreateDataModulDispo, TDataModulDispo(nil).getFahrtablaufFiltered,true,false);
  FRouter.AddRoute('/dispo/getfahrtablaufbyid',     CreateDataModulDispo, TDataModulDispo(nil).getFahrtablaufById,true,false);
  FRouter.AddRoute('/dispo/getfahrtablaufkey',      CreateDataModulDispo, TDataModulDispo(nil).getFahrtablaufKey,true,false);
  FRouter.AddRoute('/dispo/insertfahrtablauf',      CreateDataModulDispo, TDataModulDispo(nil).insertFahrtablauf,true,false);
  FRouter.AddRoute('/dispo/updatefahrtablauf',      CreateDataModulDispo, TDataModulDispo(nil).updateFahrtablauf,true,false);
  FRouter.AddRoute('/dispo/deletefahrtablauf',      CreateDataModulDispo, TDataModulDispo(nil).deleteFahrtablauf,true,false);

  FRouter.AddRoute('/dispo/getliniewegeobjekte',         CreateDataModulDispo, TDataModulDispo(nil).getLiniewegeobjekte,true,false);
  FRouter.AddRoute('/dispo/getliniewegeobjektefiltered', CreateDataModulDispo, TDataModulDispo(nil).getLiniewegeobjekteFiltered,true,false);
  FRouter.AddRoute('/dispo/getliniewegeobjektebyid',     CreateDataModulDispo, TDataModulDispo(nil).getLiniewegeobjekteById,true,false);

  FRouter.AddRoute('/dispo/getdispo',         CreateDataModulDispo, TDataModulDispo(nil).getDispo,true,false);
  FRouter.AddRoute('/dispo/getdispofiltered', CreateDataModulDispo, TDataModulDispo(nil).getDispoFiltered,true,false);
  FRouter.AddRoute('/dispo/getdispobyid',     CreateDataModulDispo, TDataModulDispo(nil).getDispoById,true,false);

  FRouter.AddRoute('/dispo/getdispotour',         CreateDataModulDispo, TDataModulDispo(nil).getDispotour,true,false);
  FRouter.AddRoute('/dispo/getdispotourfiltered', CreateDataModulDispo, TDataModulDispo(nil).getDispotourFiltered,true,false);
  FRouter.AddRoute('/dispo/getdispotourbyid',     CreateDataModulDispo, TDataModulDispo(nil).getDispotourById,true,false);

  //TOUPAC
  FRouter.AddRoute('/toupac/demo',                CreateDataModulToupac, TDataModulToupac(nil).Demo);
  FRouter.AddRoute('/toupac/gett_vorgang',          CreateDataModulToupac, TDataModulToupac(nil).getT_Vorgang);
  FRouter.AddRoute('/toupac/gett_vorgangfiltered',  CreateDataModulToupac, TDataModulToupac(nil).getT_VorgangFiltered);
  FRouter.AddRoute('/toupac/gett_vorgangbyid',      CreateDataModulToupac, TDataModulToupac(nil).getT_VorgangById);
  FRouter.AddRoute('/toupac/gett_vorgangkey',       CreateDataModulToupac, TDataModulToupac(nil).getT_VorgangKey);
  FRouter.AddRoute('/toupac/insertt_vorgang',       CreateDataModulToupac, TDataModulToupac(nil).insertT_Vorgang);
  FRouter.AddRoute('/toupac/updatet_vorgang',       CreateDataModulToupac, TDataModulToupac(nil).updateT_Vorgang);
  FRouter.AddRoute('/toupac/deletet_vorgang',       CreateDataModulToupac, TDataModulToupac(nil).deleteT_Vorgang);
  FRouter.AddRoute('/toupac/getf_fahrtauftrag',         CreateDataModulToupac, TDataModulToupac(nil).getF_Fahrtauftrag);
  FRouter.AddRoute('/toupac/getf_fahrtauftragfiltered', CreateDataModulToupac, TDataModulToupac(nil).getF_FahrtauftragFiltered);
  FRouter.AddRoute('/toupac/getf_fahrtauftragbyid',     CreateDataModulToupac, TDataModulToupac(nil).getF_FahrtauftragById);
  FRouter.AddRoute('/toupac/getf_fahrtauftragkey',      CreateDataModulToupac, TDataModulToupac(nil).getF_FahrtauftragKey);
  FRouter.AddRoute('/toupac/insertf_fahrtauftrag',      CreateDataModulToupac, TDataModulToupac(nil).insertF_Fahrtauftrag);
  FRouter.AddRoute('/toupac/updatef_fahrtauftrag',      CreateDataModulToupac, TDataModulToupac(nil).updateF_Fahrtauftrag);
  FRouter.AddRoute('/toupac/deletef_fahrtauftrag',      CreateDataModulToupac, TDataModulToupac(nil).deleteF_Fahrtauftrag);
  FRouter.AddRoute('/toupac/gett_kalender',         CreateDataModulToupac, TDataModulToupac(nil).getT_Kalender,true,false);
  FRouter.AddRoute('/toupac/gett_kalenderfiltered', CreateDataModulToupac, TDataModulToupac(nil).getT_KalenderFiltered,true,false);
  FRouter.AddRoute('/toupac/gett_kalenderbyid',     CreateDataModulToupac, TDataModulToupac(nil).getT_KalenderById,true,false);
  FRouter.AddRoute('/toupac/gett_kalenderkey',      CreateDataModulToupac, TDataModulToupac(nil).getT_KalenderKey,true,false);
  FRouter.AddRoute('/toupac/insertt_kalender',      CreateDataModulToupac, TDataModulToupac(nil).insertT_Kalender,true,false);
  FRouter.AddRoute('/toupac/updatet_kalender',      CreateDataModulToupac, TDataModulToupac(nil).updateT_Kalender,true,false);
  FRouter.AddRoute('/toupac/deletet_kalender',      CreateDataModulToupac, TDataModulToupac(nil).deleteT_Kalender,true,false);
  FRouter.AddRoute('/toupac/gett_positionen',         CreateDataModulToupac, TDataModulToupac(nil).getT_Positionen);
  FRouter.AddRoute('/toupac/gett_positionenfiltered', CreateDataModulToupac, TDataModulToupac(nil).getT_PositionenFiltered);
  FRouter.AddRoute('/toupac/gett_positionenbyid',     CreateDataModulToupac, TDataModulToupac(nil).getT_PositionenById);
  FRouter.AddRoute('/toupac/gett_ticketdaten',         CreateDataModulToupac, TDataModulToupac(nil).getT_Ticketdaten);
  FRouter.AddRoute('/toupac/gett_ticketdatenfiltered', CreateDataModulToupac, TDataModulToupac(nil).getT_TicketdatenFiltered);
  FRouter.AddRoute('/toupac/gett_ticketdatenbyid',     CreateDataModulToupac, TDataModulToupac(nil).getT_TicketdatenById);
  FRouter.AddRoute('/toupac/gett_ltraeger',         CreateDataModulToupac, TDataModulToupac(nil).getT_Ltraeger);
  FRouter.AddRoute('/toupac/gett_ltraegerfiltered', CreateDataModulToupac, TDataModulToupac(nil).getT_LtraegerFiltered);
  FRouter.AddRoute('/toupac/gett_ltraegerbyid',     CreateDataModulToupac, TDataModulToupac(nil).getT_LtraegerById);
  FRouter.AddRoute('/toupac/gett_ltraegerkey',      CreateDataModulToupac, TDataModulToupac(nil).getT_LtraegerKey);
  FRouter.AddRoute('/toupac/insertt_ltraeger',      CreateDataModulToupac, TDataModulToupac(nil).insertT_Ltraeger);
  FRouter.AddRoute('/toupac/updatet_ltraeger',      CreateDataModulToupac, TDataModulToupac(nil).updateT_Ltraeger);
  FRouter.AddRoute('/toupac/deletet_ltraeger',      CreateDataModulToupac, TDataModulToupac(nil).deleteT_Ltraeger);
  FRouter.AddRoute('/toupac/gett_katalogreise',         CreateDataModulToupac, TDataModulToupac(nil).getT_Katalogreise);
  FRouter.AddRoute('/toupac/gett_katalogreisefiltered', CreateDataModulToupac, TDataModulToupac(nil).getT_KatalogreiseFiltered);
  FRouter.AddRoute('/toupac/gett_katalogreisebyid',     CreateDataModulToupac, TDataModulToupac(nil).getT_KatalogreiseById);
  FRouter.AddRoute('/toupac/gett_katalogreisekey',      CreateDataModulToupac, TDataModulToupac(nil).getT_KatalogreiseKey);
  FRouter.AddRoute('/toupac/insertt_katalogreise',      CreateDataModulToupac, TDataModulToupac(nil).insertT_Katalogreise);
  FRouter.AddRoute('/toupac/updatet_katalogreise',      CreateDataModulToupac, TDataModulToupac(nil).updateT_Katalogreise);
  FRouter.AddRoute('/toupac/gett_reise',         CreateDataModulToupac, TDataModulToupac(nil).getT_Reise);
  FRouter.AddRoute('/toupac/gett_reisefiltered', CreateDataModulToupac, TDataModulToupac(nil).getT_ReiseFiltered);
  FRouter.AddRoute('/toupac/gett_reisebyid',     CreateDataModulToupac, TDataModulToupac(nil).getT_ReiseById);
  FRouter.AddRoute('/toupac/gett_reisekey',      CreateDataModulToupac, TDataModulToupac(nil).getT_ReiseKey);
  FRouter.AddRoute('/toupac/insertt_reise',      CreateDataModulToupac, TDataModulToupac(nil).insertT_Reise);
  FRouter.AddRoute('/toupac/updatet_reise',      CreateDataModulToupac, TDataModulToupac(nil).updateT_Reise);
  FRouter.AddRoute('/toupac/gett_reiseleistungen',         CreateDataModulToupac, TDataModulToupac(nil).getT_Reiseleistungen);
  FRouter.AddRoute('/toupac/gett_reiseleistungenfiltered', CreateDataModulToupac, TDataModulToupac(nil).getT_ReiseleistungenFiltered);
  FRouter.AddRoute('/toupac/gett_reiseleistungenbyid',     CreateDataModulToupac, TDataModulToupac(nil).getT_ReiseleistungenById);
  FRouter.AddRoute('/toupac/gett_reiseleistungenkey',      CreateDataModulToupac, TDataModulToupac(nil).getT_ReiseleistungenKey);
  FRouter.AddRoute('/toupac/insertt_reiseleistungen',      CreateDataModulToupac, TDataModulToupac(nil).insertT_Reiseleistungen);
  FRouter.AddRoute('/toupac/updatet_reiseleistungen',      CreateDataModulToupac, TDataModulToupac(nil).updateT_Reiseleistungen);
  FRouter.AddRoute('/toupac/deletet_reiseleistungen',      CreateDataModulToupac, TDataModulToupac(nil).deleteT_Reiseleistungen);
  FRouter.AddRoute('/toupac/gett_leistung',         CreateDataModulToupac, TDataModulToupac(nil).getT_Leistung);
  FRouter.AddRoute('/toupac/gett_leistungfiltered', CreateDataModulToupac, TDataModulToupac(nil).getT_LeistungFiltered);
  FRouter.AddRoute('/toupac/gett_leistungbyid',     CreateDataModulToupac, TDataModulToupac(nil).getT_LeistungById);
  FRouter.AddRoute('/toupac/gett_leistungkey',      CreateDataModulToupac, TDataModulToupac(nil).getT_LeistungKey);
  FRouter.AddRoute('/toupac/insertt_leistung',      CreateDataModulToupac, TDataModulToupac(nil).insertT_Leistung);
  FRouter.AddRoute('/toupac/updatet_leistung',      CreateDataModulToupac, TDataModulToupac(nil).updateT_Leistung);
  FRouter.AddRoute('/toupac/deletet_leistung',      CreateDataModulToupac, TDataModulToupac(nil).deleteT_Leistung);
  FRouter.AddRoute('/toupac/gett_termine',         CreateDataModulToupac, TDataModulToupac(nil).getT_Termine);
  FRouter.AddRoute('/toupac/gett_terminefiltered', CreateDataModulToupac, TDataModulToupac(nil).getT_TermineFiltered);
  FRouter.AddRoute('/toupac/gett_terminebyid',     CreateDataModulToupac, TDataModulToupac(nil).getT_TermineById);
  FRouter.AddRoute('/toupac/gett_terminekey',      CreateDataModulToupac, TDataModulToupac(nil).getT_TermineKey);
  FRouter.AddRoute('/toupac/insertt_termine',      CreateDataModulToupac, TDataModulToupac(nil).insertT_Termine);
  FRouter.AddRoute('/toupac/updatet_termine',      CreateDataModulToupac, TDataModulToupac(nil).updateT_Termine);
  FRouter.AddRoute('/toupac/deletet_termine',      CreateDataModulToupac, TDataModulToupac(nil).deleteT_Termine);
  FRouter.AddRoute('/toupac/gett_reisedetail',         CreateDataModulToupac, TDataModulToupac(nil).getT_Reisedetail);
  FRouter.AddRoute('/toupac/gett_reisedetailfiltered', CreateDataModulToupac, TDataModulToupac(nil).getT_ReisedetailFiltered);
  FRouter.AddRoute('/toupac/gett_reisedetailbyid',     CreateDataModulToupac, TDataModulToupac(nil).getT_ReisedetailById);
  FRouter.AddRoute('/toupac/gett_reisedetailkey',      CreateDataModulToupac, TDataModulToupac(nil).getT_ReisedetailKey);
  FRouter.AddRoute('/toupac/insertt_reisedetail',      CreateDataModulToupac, TDataModulToupac(nil).insertT_Reisedetail);
  FRouter.AddRoute('/toupac/updatet_reisedetail',      CreateDataModulToupac, TDataModulToupac(nil).updateT_Reisedetail);
  FRouter.AddRoute('/toupac/deletet_reisedetail',      CreateDataModulToupac, TDataModulToupac(nil).deleteT_Reisedetail);
  FRouter.AddRoute('/toupac/gett_package',             CreateDataModulToupac, TDataModulToupac(nil).getT_Package);
  FRouter.AddRoute('/toupac/gett_packagefiltered',     CreateDataModulToupac, TDataModulToupac(nil).getT_PackageFiltered);
  FRouter.AddRoute('/toupac/gett_packagebyid',         CreateDataModulToupac, TDataModulToupac(nil).getT_PackageById);
  FRouter.AddRoute('/toupac/gett_packagekey',          CreateDataModulToupac, TDataModulToupac(nil).getT_PackageKey);
  FRouter.AddRoute('/toupac/insertt_package',          CreateDataModulToupac, TDataModulToupac(nil).insertT_Package);
  FRouter.AddRoute('/toupac/updatet_package',          CreateDataModulToupac, TDataModulToupac(nil).updateT_Package);
  FRouter.AddRoute('/toupac/deletet_package',          CreateDataModulToupac, TDataModulToupac(nil).deleteT_Package);
  FRouter.AddRoute('/toupac/gett_packagedetail',         CreateDataModulToupac, TDataModulToupac(nil).getT_Packagedetail);
  FRouter.AddRoute('/toupac/gett_packagedetailfiltered', CreateDataModulToupac, TDataModulToupac(nil).getT_PackagedetailFiltered);
  FRouter.AddRoute('/toupac/gett_packagedetailbyid',     CreateDataModulToupac, TDataModulToupac(nil).getT_PackagedetailById);
  FRouter.AddRoute('/toupac/gett_packagedetailkey',      CreateDataModulToupac, TDataModulToupac(nil).getT_PackagedetailKey);
  FRouter.AddRoute('/toupac/insertt_packagedetail',      CreateDataModulToupac, TDataModulToupac(nil).insertT_Packagedetail);
  FRouter.AddRoute('/toupac/updatet_packagedetail',      CreateDataModulToupac, TDataModulToupac(nil).updateT_Packagedetail);
  FRouter.AddRoute('/toupac/deletet_packagedetail',      CreateDataModulToupac, TDataModulToupac(nil).deleteT_Packagedetail);
  FRouter.AddRoute('/toupac/gett_katalog',             CreateDataModulToupac, TDataModulToupac(nil).getT_Katalog);
  FRouter.AddRoute('/toupac/gett_katalogfiltered',     CreateDataModulToupac, TDataModulToupac(nil).getT_KatalogFiltered);
  FRouter.AddRoute('/toupac/gett_katalogbyid',         CreateDataModulToupac, TDataModulToupac(nil).getT_KatalogById);
  FRouter.AddRoute('/toupac/gett_katalogkey',          CreateDataModulToupac, TDataModulToupac(nil).getT_KatalogKey);
  FRouter.AddRoute('/toupac/insertt_katalog',          CreateDataModulToupac, TDataModulToupac(nil).insertT_Katalog);
  FRouter.AddRoute('/toupac/updatet_katalog',          CreateDataModulToupac, TDataModulToupac(nil).updateT_Katalog);
  FRouter.AddRoute('/toupac/deletet_katalog',          CreateDataModulToupac, TDataModulToupac(nil).deleteT_Katalog);
  FRouter.AddRoute('/toupac/gett_agenturen',           CreateDataModulToupac, TDataModulToupac(nil).getT_Agenturen);
  FRouter.AddRoute('/toupac/gett_agenturenfiltered',   CreateDataModulToupac, TDataModulToupac(nil).getT_AgenturenFiltered);
  FRouter.AddRoute('/toupac/gett_agenturenbyid',       CreateDataModulToupac, TDataModulToupac(nil).getT_AgenturenById);
  FRouter.AddRoute('/toupac/gett_agenturenkey',        CreateDataModulToupac, TDataModulToupac(nil).getT_AgenturenKey);
  FRouter.AddRoute('/toupac/insertt_agenturen',        CreateDataModulToupac, TDataModulToupac(nil).insertT_Agenturen);
  FRouter.AddRoute('/toupac/updatet_agenturen',        CreateDataModulToupac, TDataModulToupac(nil).updateT_Agenturen);
  FRouter.AddRoute('/toupac/deletet_agenturen',        CreateDataModulToupac, TDataModulToupac(nil).deleteT_Agenturen);
  FRouter.AddRoute('/toupac/gett_lpreise',             CreateDataModulToupac, TDataModulToupac(nil).getT_Lpreise);
  FRouter.AddRoute('/toupac/gett_lpreisefiltered',     CreateDataModulToupac, TDataModulToupac(nil).getT_LpreiseFiltered);
  FRouter.AddRoute('/toupac/gett_lpreisebyid',         CreateDataModulToupac, TDataModulToupac(nil).getT_LpreiseById);
  FRouter.AddRoute('/toupac/gett_lpreisekey',          CreateDataModulToupac, TDataModulToupac(nil).getT_LpreiseKey);
  FRouter.AddRoute('/toupac/insertt_lpreise',          CreateDataModulToupac, TDataModulToupac(nil).insertT_Lpreise);
  FRouter.AddRoute('/toupac/updatet_lpreise',          CreateDataModulToupac, TDataModulToupac(nil).updateT_Lpreise);
  FRouter.AddRoute('/toupac/deletet_lpreise',          CreateDataModulToupac, TDataModulToupac(nil).deleteT_Lpreise);



  //DOKUMENTE
  FRouter.AddRoute('/dokumente/demo',                CreateDataModulDokumente, TDataModulDokumente(nil).Demo);
  FRouter.AddRoute('/dokumente/getvorlagen',         CreateDataModulDokumente, TDataModulDokumente(nil).getVorlagen);
  FRouter.AddRoute('/dokumente/getvorlagenfiltered', CreateDataModulDokumente, TDataModulDokumente(nil).getVorlagenFiltered);
  FRouter.AddRoute('/dokumente/getvorlagenbyid',     CreateDataModulDokumente, TDataModulDokumente(nil).getVorlagenById);
  FRouter.AddRoute('/dokumente/getvorlagenkey',      CreateDataModulDokumente, TDataModulDokumente(nil).getVorlagenKey);
  FRouter.AddRoute('/dokumente/insertvorlagen',      CreateDataModulDokumente, TDataModulDokumente(nil).insertVorlagen);
  FRouter.AddRoute('/dokumente/updatevorlagen',      CreateDataModulDokumente, TDataModulDokumente(nil).updateVorlagen);
  FRouter.AddRoute('/dokumente/deletevorlagen',      CreateDataModulDokumente, TDataModulDokumente(nil).deleteVorlagen);
  FRouter.AddRoute('/dokumente/uploaddokument',         CreateDataModulDokumente, TDataModulDokumente(nil).uploadDokument);
  FRouter.AddRoute('/dokumente/gett_bildtext',          CreateDataModulDokumente, TDataModulDokumente(nil).getT_Bildtext);
  FRouter.AddRoute('/dokumente/gett_bildtextfiltered',  CreateDataModulDokumente, TDataModulDokumente(nil).getT_BildtextFiltered);
  FRouter.AddRoute('/dokumente/gett_bildtextbyid',      CreateDataModulDokumente, TDataModulDokumente(nil).getT_BildtextById);
  FRouter.AddRoute('/dokumente/getbildtextfiltered',    CreateDataModulDokumente, TDataModulDokumente(nil).getBildtextFiltered);
  FRouter.AddRoute('/dokumente/getbildtextbyid',        CreateDataModulDokumente, TDataModulDokumente(nil).getBildtextById);
  FRouter.AddRoute('/dokumente/insertt_bildtext',       CreateDataModulDokumente, TDataModulDokumente(nil).insertT_Bildtext);
  FRouter.AddRoute('/dokumente/updatet_bildtext',       CreateDataModulDokumente, TDataModulDokumente(nil).updateT_Bildtext);
  FRouter.AddRoute('/dokumente/deletet_bildtext',       CreateDataModulDokumente, TDataModulDokumente(nil).deleteT_Bildtext);

  //INCOMING
  FRouter.AddRoute('/incoming/demo',           CreateDataModulIncoming, TDataModulIncoming(nil).Demo);
  FRouter.AddRoute('/incoming/gett_teilnehmer',         CreateDataModulIncoming, TDataModulIncoming(nil).getTeilnehmer);
  FRouter.AddRoute('/incoming/gett_teilnehmerfiltered', CreateDataModulIncoming, TDataModulIncoming(nil).getTeilnehmerFiltered);
  FRouter.AddRoute('/incoming/gett_teilnehmerbyid',     CreateDataModulIncoming, TDataModulIncoming(nil).getTeilnehmerById);
  FRouter.AddRoute('/incoming/gett_teilnehmernextnr', CreateDataModulIncoming, TDataModulIncoming(nil).getT_TeilnehmerNextNr);
  FRouter.AddRoute('/incoming/insertt_teilnehmer',    CreateDataModulIncoming, TDataModulIncoming(nil).insertT_Teilnehmer);
  FRouter.AddRoute('/incoming/updatet_teilnehmer',    CreateDataModulIncoming, TDataModulIncoming(nil).updateT_Teilnehmer);
  FRouter.AddRoute('/incoming/deletet_teilnehmer',    CreateDataModulIncoming, TDataModulIncoming(nil).deleteT_Teilnehmer);
  FRouter.AddRoute('/incoming/gett_check',         CreateDataModulIncoming, TDataModulIncoming(nil).getT_Check);
  FRouter.AddRoute('/incoming/gett_checkfiltered', CreateDataModulIncoming, TDataModulIncoming(nil).getT_CheckFiltered);
  FRouter.AddRoute('/incoming/gett_checkbyid',     CreateDataModulIncoming, TDataModulIncoming(nil).getT_CheckById);

  //STOREDPROCEDURES
  FRouter.AddRoute('/storedprocedures/demo',         CreateDataModulStoredProcedures, TDataModulStoredProcedures(nil).Demo);
  FRouter.AddRoute('/storedprocedures/sp_zahlungen', CreateDataModulStoredProcedures, TDataModulStoredProcedures(nil).SP_Zahlungen);
  FRouter.AddRoute('/storedprocedures/buildgsfibu',     CreateDataModulStoredProcedures, TDataModulStoredProcedures(nil).BuildGSFibu);
  FRouter.AddRoute('/storedprocedures/gutscheinstorno', CreateDataModulStoredProcedures, TDataModulStoredProcedures(nil).GutscheinStorno);
  FRouter.AddRoute('/storedprocedures/gegenbuchen',     CreateDataModulStoredProcedures, TDataModulStoredProcedures(nil).GegenBuchen);

  //FRAGEBOGEN
  FRouter.AddRoute('/fragebogen/demo', CreateDataModulFragebogen, TDataModulFragebogen(nil).Demo);

  // Kartei-Konfiguration (FORM_KARTEI, FORM_PAT_PROPERTY) für die interne
  // Angular-Anwendung. Auth=true, LocalOnly=false (Standard).
  FRouter.AddRoute('/fragebogen/getkartei',              CreateDataModulFragebogen, TDataModulFragebogen(nil).getKartei);
  FRouter.AddRoute('/fragebogen/insertkartei',           CreateDataModulFragebogen, TDataModulFragebogen(nil).insertKartei);
  FRouter.AddRoute('/fragebogen/updatekartei',           CreateDataModulFragebogen, TDataModulFragebogen(nil).updateKartei);
  FRouter.AddRoute('/fragebogen/deletekartei',           CreateDataModulFragebogen, TDataModulFragebogen(nil).deleteKartei);
  FRouter.AddRoute('/fragebogen/copykartei',             CreateDataModulFragebogen, TDataModulFragebogen(nil).copyKartei);
  FRouter.AddRoute('/fragebogen/getpropertiesforkartei', CreateDataModulFragebogen, TDataModulFragebogen(nil).getPropertiesForKartei);
  FRouter.AddRoute('/fragebogen/insertproperty',         CreateDataModulFragebogen, TDataModulFragebogen(nil).insertProperty);
  FRouter.AddRoute('/fragebogen/updateproperty',         CreateDataModulFragebogen, TDataModulFragebogen(nil).updateProperty);
  FRouter.AddRoute('/fragebogen/deleteproperty',         CreateDataModulFragebogen, TDataModulFragebogen(nil).deleteProperty);

  //FAHRTENPLANUNG
  FRouter.AddRoute('/fahrtenplanung/gett_z_planung',         CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_Planung);
  FRouter.AddRoute('/fahrtenplanung/gett_z_planungfiltered', CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_PlanungFiltered);
  FRouter.AddRoute('/fahrtenplanung/gett_z_planungbyid',     CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_PlanungById);
  FRouter.AddRoute('/fahrtenplanung/gett_z_planungkey',      CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_PlanungKey);
  FRouter.AddRoute('/fahrtenplanung/insertt_z_planung',      CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).insertT_Z_Planung);
  FRouter.AddRoute('/fahrtenplanung/updatet_z_planung',      CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).updateT_Z_Planung);
  FRouter.AddRoute('/fahrtenplanung/deletet_z_planung',      CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).deleteT_Z_Planung);
  FRouter.AddRoute('/fahrtenplanung/gett_z_reise',           CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_Reise);
  FRouter.AddRoute('/fahrtenplanung/gett_z_reisefiltered',   CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_ReiseFiltered);
  FRouter.AddRoute('/fahrtenplanung/gett_z_reisebyid',       CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_ReiseById);
  FRouter.AddRoute('/fahrtenplanung/gett_z_reisekey',        CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_ReiseKey);
  FRouter.AddRoute('/fahrtenplanung/insertt_z_reise',        CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).insertT_Z_Reise);
  FRouter.AddRoute('/fahrtenplanung/updatet_z_reise',        CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).updateT_Z_Reise);
  FRouter.AddRoute('/fahrtenplanung/deletet_z_reise',        CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).deleteT_Z_Reise);
  FRouter.AddRoute('/fahrtenplanung/gett_z_fahrzeug',         CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_Fahrzeug);
  FRouter.AddRoute('/fahrtenplanung/gett_z_fahrzeugfiltered', CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_FahrzeugFiltered);
  FRouter.AddRoute('/fahrtenplanung/gett_z_fahrzeugbyid',     CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_FahrzeugById);
  FRouter.AddRoute('/fahrtenplanung/gett_z_fahrzeugkey',      CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_FahrzeugKey);
  FRouter.AddRoute('/fahrtenplanung/insertt_z_fahrzeug',      CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).insertT_Z_Fahrzeug);
  FRouter.AddRoute('/fahrtenplanung/updatet_z_fahrzeug',      CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).updateT_Z_Fahrzeug);
  FRouter.AddRoute('/fahrtenplanung/deletet_z_fahrzeug',      CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).deleteT_Z_Fahrzeug);
  FRouter.AddRoute('/fahrtenplanung/gett_z_weg',              CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_Weg);
  FRouter.AddRoute('/fahrtenplanung/gett_z_wegfiltered',      CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_WegFiltered);
  FRouter.AddRoute('/fahrtenplanung/gett_z_wegbyid',          CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_WegById);
  FRouter.AddRoute('/fahrtenplanung/gett_z_wegkey',           CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_WegKey);
  FRouter.AddRoute('/fahrtenplanung/insertt_z_weg',           CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).insertT_Z_Weg);
  FRouter.AddRoute('/fahrtenplanung/updatet_z_weg',           CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).updateT_Z_Weg);
  FRouter.AddRoute('/fahrtenplanung/deletet_z_weg',           CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).deleteT_Z_Weg);
  FRouter.AddRoute('/fahrtenplanung/gett_z_einteilung',         CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_Einteilung);
  FRouter.AddRoute('/fahrtenplanung/gett_z_einteilungfiltered', CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_EinteilungFiltered);
  FRouter.AddRoute('/fahrtenplanung/gett_z_einteilungbyid',     CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_EinteilungById);
  FRouter.AddRoute('/fahrtenplanung/gett_z_einteilungkey',      CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Z_EinteilungKey);
  FRouter.AddRoute('/fahrtenplanung/insertt_z_einteilung',      CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).insertT_Z_Einteilung);
  FRouter.AddRoute('/fahrtenplanung/updatet_z_einteilung',      CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).updateT_Z_Einteilung);
  FRouter.AddRoute('/fahrtenplanung/deletet_z_einteilung',      CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).deleteT_Z_Einteilung);
  FRouter.AddRoute('/fahrtenplanung/gett_knoten',               CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Knoten);
  FRouter.AddRoute('/fahrtenplanung/gett_knotenfiltered',       CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_KnotenFiltered);
  FRouter.AddRoute('/fahrtenplanung/gett_knotenbyid',           CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_KnotenById);
  FRouter.AddRoute('/fahrtenplanung/gett_knotenkey',            CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_KnotenKey);
  FRouter.AddRoute('/fahrtenplanung/insertt_knoten',            CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).insertT_Knoten);
  FRouter.AddRoute('/fahrtenplanung/updatet_knoten',            CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).updateT_Knoten);
  FRouter.AddRoute('/fahrtenplanung/deletet_knoten',            CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).deleteT_Knoten);
  FRouter.AddRoute('/fahrtenplanung/gett_knotenhalt',           CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Knotenhalt);
  FRouter.AddRoute('/fahrtenplanung/gett_knotenhaltfiltered',   CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_KnotenhaltFiltered);
  FRouter.AddRoute('/fahrtenplanung/gett_knotenhaltbyid',       CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_KnotenhaltById);
  FRouter.AddRoute('/fahrtenplanung/gett_knotenhaltkey',        CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_KnotenhaltKey);
  FRouter.AddRoute('/fahrtenplanung/insertt_knotenhalt',        CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).insertT_Knotenhalt);
  FRouter.AddRoute('/fahrtenplanung/updatet_knotenhalt',        CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).updateT_Knotenhalt);
  FRouter.AddRoute('/fahrtenplanung/deletet_knotenhalt',        CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).deleteT_Knotenhalt);
  FRouter.AddRoute('/fahrtenplanung/gett_zustiege',             CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Zustiege);
  FRouter.AddRoute('/fahrtenplanung/gett_zustiegefiltered',     CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_ZustiegeFiltered);
  FRouter.AddRoute('/fahrtenplanung/gett_zustiegebyid',         CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_ZustiegeById);
  FRouter.AddRoute('/fahrtenplanung/gett_zustiegekey',          CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_ZustiegeKey);
  FRouter.AddRoute('/fahrtenplanung/insertt_zustiege',          CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).insertT_Zustiege);
  FRouter.AddRoute('/fahrtenplanung/updatet_zustiege',          CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).updateT_Zustiege);
  FRouter.AddRoute('/fahrtenplanung/deletet_zustiege',          CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).deleteT_Zustiege);
  FRouter.AddRoute('/fahrtenplanung/gett_haltestelle',          CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_Haltestelle);
  FRouter.AddRoute('/fahrtenplanung/gett_haltestellefiltered',  CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_HaltestelleFiltered);
  FRouter.AddRoute('/fahrtenplanung/gett_haltestellebyid',      CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_HaltestelleById);
  FRouter.AddRoute('/fahrtenplanung/gett_haltestellekey',       CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).getT_HaltestelleKey);
  FRouter.AddRoute('/fahrtenplanung/insertt_haltestelle',       CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).insertT_Haltestelle);
  FRouter.AddRoute('/fahrtenplanung/updatet_haltestelle',       CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).updateT_Haltestelle);
  FRouter.AddRoute('/fahrtenplanung/deletet_haltestelle',       CreateDataModulFahrtenplanung, TDataModulFahrtenplanung(nil).deleteT_Haltestelle);

  //KATALOGREISE
  FRouter.AddRoute('/katalogreise/demo',            CreateDataModulKatalogreise, TDataModulKatalogreise(nil).Demo);
  // Katalogreise-Details (frueher Webkatalog.exe/detailxml) als XML oder JSON (Parameter format). Auth=true, LocalOnly=false (Standard).
  FRouter.AddRoute('/katalogreise/get_katalogreise', CreateDataModulKatalogreise, TDataModulKatalogreise(nil).get_katalogreise);

end;

procedure TWebModule1.WebModuleDestroy(Sender: TObject);
begin
  FRouter.Free;
end;

procedure TWebModule1.WebModuleException(Sender: TObject; E: Exception; var Handled: Boolean);
begin
  Response.ContentType := 'application/json;';
  if (E is EFDDBEngineException) then
    Response.StatusCode := 400
  else if Response.StatusCode < 400 then
    // Sonst bliebe der Standardstatus 200 und der Client hielte die Fehlermeldung für einen Erfolg.
    // Ein vom Handler bereits gesetzter Fehlerstatus (z.B. 401 aus DoVerifyToken) bleibt erhalten.
    Response.StatusCode := 500;

  Response.Content := CreateJsonResponse('error', E.message);
  Handled := True; // verhindert Standardfehlermeldung
end;

function TWebModule1.IsLocalRequest(Request: TWebRequest): Boolean;
var
  sAddr: string;
begin
  sAddr := Trim(Request.RemoteAddr);

  Response.SetCustomHeader('X-Debug-RemoteAddr', sAddr);

  Result := (sAddr = '127.0.0.1') or      // IPv4
            (sAddr = '::1') or              // IPv6
            (sAddr = '0:0:0:0:0:0:0:1') or        // IPv6 (Langform, Standalone-CGI)
            (sAddr = '::ffff:127.0.0.1');   // IPv4-mapped IPv6
end;

function TWebModule1.GetUserRolesFromVerifyJson(const AVerifyJson: string): string;
var
  Obj: TJSONObject;
  RoleObj: TJSONValue;
begin
  // Liest role.rollen (Komma-Liste) aus dem Ergebnis von DoVerifyToken.
  // Kein Token / ungueltiges JSON / keine Rollen -> '' (= keine Rollen).
  Result := '';
  if AVerifyJson = '' then
    exit;
  Obj := ParseJSONObject(AVerifyJson);
  if Obj = nil then
    exit;
  try
    RoleObj := Obj.GetValue('role');
    if RoleObj is TJSONObject then
      Result := TJSONObject(RoleObj).GetValue<string>('rollen', '');
  finally
    FreeAndNil(Obj);
  end;
end;

procedure TWebModule1.DefActionHandler(Sender: TObject; Request: TWebRequest; Response: TWebResponse; var Handled: Boolean);
var
  Factory:    TInstanceFactory;
  MethodCode: Pointer;
  Obj:        TObject;
  H:          TRouteHandler;
  PathInfo:   string;
  VerifyJson: string;
  RouteRoles: string;
begin
  PathInfo := Request.PathInfo;
  VerifyJson := '';

  if (Trim(PathInfo) = '') or (Trim(PathInfo) = '/') then
  begin
    Response.ContentType := 'text/html; charset=utf-8';
    Response.Content := TitlePageProducer.HTMLDoc.text;
    exit;

  end;

  Response.ContentType := 'application/json; charset=utf-8';
  try

    if FRouter.IsAuthRequired(ExcludeLastSlash(lowercase(PathInfo))) then
      VerifyJson := DoVerifyToken(Request, Response) // Prüfen auf gültige Authentifizierung

  except
    on E: Exception do
    begin
      Response.ContentType := 'application/json; charset=utf-8';
      Response.Content := CreateJsonResponse('error', E.message);
      exit;
    end;
  end;

  // Localhost-Prüfung
  if FRouter.IsLocalOnly(ExcludeLastSlash(lowercase(PathInfo))) then
    if not IsLocalRequest(Request) then
    begin
      Response.StatusCode := 403;
      Response.Content := CreateJsonResponse('error', 'Zugriff nur vom lokalen Server erlaubt.');
      Handled := True;
      exit;
    end;

  // Rollen-Prüfung: alle angemeldeten, nicht-lokalen Routen sowie Routen mit
  // explizit hinterlegten Rollen. Ohne geprüften Token gibt es bei Routen mit
  // Rollen keinen Zugriff (leere Benutzerrollen bedeuten sonst "alles erlaubt").
  RouteRoles := FRouter.GetRoles(ExcludeLastSlash(lowercase(PathInfo)));
  if (RouteRoles <> '') or
     (FRouter.IsAuthRequired(ExcludeLastSlash(lowercase(PathInfo))) and
      not FRouter.IsLocalOnly(ExcludeLastSlash(lowercase(PathInfo)))) then
    if ((RouteRoles <> '') and (VerifyJson = '')) or
       not HasRouteAccess(GetUserRolesFromVerifyJson(VerifyJson), RouteRoles, ExcludeLastSlash(lowercase(PathInfo))) then
    begin
      Response.StatusCode := 403;
      Response.Content := CreateJsonResponse('error', 'Keine Berechtigung für diesen Endpunkt.');
      Handled := True;
      exit;
    end;

  if FRouter.FindRoute(PathInfo, Factory, MethodCode) then
  begin
    Obj := Factory(Request, Response); // DataModule erzeugen
    CurrentRouter := FRouter; // fuer Handler, die die Routentabelle lesen
    try
      // Handler dynamisch binden
      TMethod(H).Code := MethodCode;
      TMethod(H).Data := Obj;
      H(); // Parameterloser Aufruf
    finally
      CurrentRouter := nil;
      Obj.Free;
    end;
    Handled := True;
  end
  else
  begin
    Response.StatusCode := 404;
    Response.Content := CreateJsonResponse('error', 'Dieser Pfad (' + PathInfo + ') wurde nicht gefunden.');
    Handled := True;
  end;
end;

end.

