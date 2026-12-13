inherited DataModulKatalogreise: TDataModulKatalogreise
  Height = 679
  Width = 1149
  inherited Connection: TFDConnection
    FormatOptions.AssignedValues = [fvMapRules]
    FormatOptions.OwnMapRules = True
    FormatOptions.MapRules = <
      item
        SourceDataType = dtDateTimeStamp
        TargetDataType = dtDateTime
      end
      item
        SourceDataType = dtBCD
        TargetDataType = dtDouble
      end
      item
        SourceDataType = dtFmtBCD
        TargetDataType = dtDouble
      end
      item
        SourceDataType = dtWideString
        TargetDataType = dtAnsiString
      end>
    ResourceOptions.AssignedValues = [rvMacroCreate, rvMacroExpand, rvEscapeExpand, rvCmdExecTimeout, rvDirectExecute, rvAutoConnect, rvSilentMode, rvKeepConnection]
    ResourceOptions.MacroCreate = False
    ResourceOptions.MacroExpand = False
    ResourceOptions.EscapeExpand = False
  end
  object Reise: TFDQuery
    OnCalcFields = ReiseCalcFields
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    KA.BEZEICHNUNG AS KATALOG,'
      '    KA.JAHR AS KATALOGJAHR,'
      '    R.LAND,'
      '    R.REGION,'
      '    R.SUCHBEGRIFF,'
      '    R.BEZEICHNUNG AS ZIEL,'
      '    KR.REISETHEMA,'
      '    KR.UNTERTITEL,'
      '    KR.KATEGORIE,'
      '    KR.INTERNET,'
      
        '    CASE KR.STATUS WHEN 0 THEN '#39'NEIN'#39' WHEN 1 THEN '#39'JA'#39' ELSE '#39'NEI' +
        'N'#39' END AS GESPERRT,'
      '    KA.CODE AS KATALOGCODE,'
      '    KR.CODE AS REISECODE,'
      '    KR.BEFKATEGORIE,'
      '    KR.ANGEBOT,'
      '    KR.STATUS AS REISESTAUS,'
      '    KR.MINIMUMPERS,'
      '    KR.MAXIMUMPERS,'
      '    KR.YKOORD,'
      '    KR.XKOORD,'
      '    R.NR AS REISENR,'
      '    KR.NR AS KATALOGREISENR,'
      '    KR.URL1,'
      '    KR.URL2,'
      '    KR.URL3,'
      '    KR.URL4,'
      '    KR.HAUPTKATEGORIE,'
      '    KR.VERANSTALTER,'
      '    KR.FBBIS,'
      '    KR.FBRABATT,'
      '    KR.STORNOSTAFFEL,'
      '    KR.ZUSATZINFO'
      '    FROM'
      '    T_KATALOGREISE KR'
      '    JOIN T_REISE R ON R.NR=KR.REISENR'
      '    JOIN T_KATALOG KA ON KA.NR=KR.KATALOGNR'
      'WHERE'
      '    KA.CODE=:KATALOGCODE'
      '    AND'
      '    KR.CODE=:REISECODE')
    Left = 12
    Top = 368
    ParamData = <
      item
        Name = 'KATALOGCODE'
        ParamType = ptInput
      end
      item
        Name = 'REISECODE'
        ParamType = ptInput
      end>
    object ReiseSTAND: TStringField
      Tag = -1
      FieldKind = fkCalculated
      FieldName = 'STAND'
      Size = 40
      Calculated = True
    end
    object ReiseKATALOG: TStringField
      FieldName = 'KATALOG'
      Origin = 'T_KATALOG.BEZEICHNUNG'
      FixedChar = True
      Size = 60
    end
    object ReiseKATALOGJAHR: TIntegerField
      FieldName = 'KATALOGJAHR'
      Origin = 'T_KATALOG.JAHR'
    end
    object ReiseLAND: TStringField
      FieldName = 'LAND'
      Origin = 'T_REISE.LAND'
      FixedChar = True
      Size = 60
    end
    object ReiseREGION: TStringField
      FieldName = 'REGION'
      Origin = 'T_REISE.REGION'
      FixedChar = True
      Size = 60
    end
    object ReiseSUCHBEGRIFF: TStringField
      FieldName = 'SUCHBEGRIFF'
      Origin = 'T_REISE.SUCHBEGRIFF'
      FixedChar = True
      Size = 200
    end
    object ReiseZIEL: TStringField
      FieldName = 'ZIEL'
      Origin = 'T_REISE.BEZEICHNUNG'
      FixedChar = True
      Size = 60
    end
    object ReiseREISETHEMA: TStringField
      FieldName = 'REISETHEMA'
      Origin = 'T_KATALOGREISE.REISETHEMA'
      FixedChar = True
      Size = 200
    end
    object ReiseKATEGORIE: TBlobField
      FieldName = 'KATEGORIE'
      Origin = 'T_KATALOGREISE.KATEGORIE'
      ProviderFlags = [pfInUpdate]
      Size = 8
    end
    object ReiseINTERNET: TStringField
      FieldName = 'INTERNET'
      Origin = 'T_KATALOGREISE.INTERNET'
      FixedChar = True
      Size = 4
    end
    object ReiseGESPERRT: TStringField
      FieldName = 'GESPERRT'
      ProviderFlags = []
      FixedChar = True
      Size = 4
    end
    object ReiseKATALOGCODE: TStringField
      FieldName = 'KATALOGCODE'
      Origin = 'T_KATALOG.CODE'
      FixedChar = True
      Size = 40
    end
    object ReiseREISECODE: TStringField
      FieldName = 'REISECODE'
      Origin = 'T_KATALOGREISE.CODE'
      FixedChar = True
    end
    object ReiseBUCHUNGSCODE: TStringField
      FieldKind = fkCalculated
      FieldName = 'BUCHUNGSCODE'
      Size = 80
      Calculated = True
    end
    object ReiseBEFKATEGORIE: TStringField
      FieldName = 'BEFKATEGORIE'
      Origin = 'T_KATALOGREISE.BEFKATEGORIE'
      FixedChar = True
      Size = 60
    end
    object ReiseANGEBOT: TStringField
      FieldName = 'ANGEBOT'
      Origin = 'T_KATALOGREISE.ANGEBOT'
      FixedChar = True
      Size = 4
    end
    object ReiseREISESTAUS: TIntegerField
      FieldName = 'REISESTAUS'
      Origin = 'T_KATALOGREISE.STATUS'
    end
    object ReiseMINIMUMPERS: TIntegerField
      FieldName = 'MINIMUMPERS'
      Origin = 'T_KATALOGREISE.MINIMUMPERS'
    end
    object ReiseMAXIMUMPERS: TIntegerField
      FieldName = 'MAXIMUMPERS'
      Origin = 'T_KATALOGREISE.MAXIMUMPERS'
    end
    object ReiseYKOORD: TStringField
      FieldName = 'YKOORD'
      Origin = 'T_KATALOGREISE.YKOORD'
      FixedChar = True
    end
    object ReiseXKOORD: TStringField
      FieldName = 'XKOORD'
      Origin = 'T_KATALOGREISE.XKOORD'
      FixedChar = True
    end
    object ReiseREISENR: TIntegerField
      FieldName = 'REISENR'
      Origin = 'T_REISE.NR'
      Required = True
    end
    object ReiseKATALOGREISENR: TIntegerField
      FieldName = 'KATALOGREISENR'
      Origin = 'T_KATALOGREISE.NR'
      Required = True
    end
    object ReiseDETAILFILE: TStringField
      FieldKind = fkCalculated
      FieldName = 'DETAILFILE'
      Size = 120
      Calculated = True
    end
    object ReiseURL1: TStringField
      FieldName = 'URL1'
      Origin = 'T_KATALOGREISE.URL1'
      Size = 240
    end
    object ReiseURL2: TStringField
      FieldName = 'URL2'
      Origin = 'T_KATALOGREISE.URL2'
      Size = 240
    end
    object ReiseURL3: TStringField
      FieldName = 'URL3'
      Origin = 'T_KATALOGREISE.URL3'
      Size = 240
    end
    object ReiseURL4: TStringField
      FieldName = 'URL4'
      Origin = 'T_KATALOGREISE.URL4'
      Size = 240
    end
    object ReiseHAUPTKATEGORIE: TStringField
      FieldName = 'HAUPTKATEGORIE'
      Origin = 'T_KATALOGREISE.HAUPTKATEGORIE'
      FixedChar = True
      Size = 60
    end
    object ReiseVERANSTALTER: TStringField
      FieldName = 'VERANSTALTER'
      Origin = 'T_KATALOGREISE.VERANSTALTER'
      FixedChar = True
      Size = 10
    end
    object ReiseFBBIS: TDateTimeField
      FieldName = 'FBBIS'
      Origin = 'T_KATALOGREISE.FBBIS'
    end
    object ReiseFBRABATT: TFloatField
      FieldName = 'FBRABATT'
      Origin = 'T_KATALOGREISE.FBRABATT'
    end
    object ReiseSTORNOSTAFFEL: TIntegerField
      FieldName = 'STORNOSTAFFEL'
    end
    object ReiseZUSATZINFO: TStringField
      FieldName = 'ZUSATZINFO'
      Size = 32000
    end
    object ReiseUNTERTITEL: TStringField
      FieldName = 'UNTERTITEL'
      Origin = 'T_KATALOGREISE.UNTERTITEL'
      FixedChar = True
      Size = 200
    end
  end
  object Reisetext: TFDQuery
    MasterSource = ReiseSource
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    B.TEXT,'
      '    B.KATEGORIE,'
      '    B.BILDINDEX AS IDX,'
      '    B.NR AS BILDTEXTREF,'
      '    D.SPRACHE'
      'FROM'
      '    T_BILDTEXT B'
      '    JOIN T_REISEDETAIL D ON B.REFNR=D.NR'
      'WHERE'
      '    B.REFTABLE='#39'T_REISEDETAIL'#39
      '    AND'
      '    D.REISENR=:REISENR'
      '    AND'
      '    B.TEXT IS NOT NULL'
      '  ORDER'
      '  BY '
      ' D.SPRACHE,'
      ' B.BILDINDEX')
    Left = 277
    Top = 336
    ParamData = <
      item
        Name = 'REISENR'
        ParamType = ptInput
      end>
  end
  object ReiseSource: TDataSource
    DataSet = Reise
    Left = 36
    Top = 428
  end
  object katalogreisetext: TFDQuery
    MasterSource = ReiseSource
    MasterFields = 'KATALOGREISENR;KATALOGREISENR'
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    B.TEXT,'
      '    B.KATEGORIE,'
      '    B.BILDINDEX AS IDX,'
      '    B.NR AS BILDTEXTREF,'
      '    B.SPRACHE'
      'FROM'
      '    T_BILDTEXT B'
      'WHERE'
      '    B.REFTABLE='#39'T_KATALOGREISE'#39
      '    AND'
      '    B.REFNR=:KATALOGREISENR'
      '    AND'
      '    B.TEXT IS NOT NULL'
      '    AND'
      '    B.BILDINDEX>=0'
      'UNION'
      'SELECT'
      '    B2.TEXT,'
      '    B2.KATEGORIE,'
      '    B2.BILDINDEX AS IDX,'
      '    B2.NR AS BILDTEXTREF,'
      '    T.SPRACHE'
      'FROM'
      '    T_TRANSLATION T'
      
        '    JOIN T_BILDTEXT B2 ON B2.REFTABLE="T_TRANSLATION" AND B2.REF' +
        'NR=T.NR'
      'WHERE'
      '    T.REFTABLE="T_KATALOGREISE"'
      '    AND'
      '    T.BEGRIFFLABEL="REISETHEMA"'
      '    AND'
      '    T.REFNR=:KATALOGREISENR'
      '    AND'
      '    B2.TEXT IS NOT NULL'
      '    AND'
      '    B2.BILDINDEX>=0'
      'ORDER BY'
      '    4,'
      '    3')
    Left = 425
    Top = 340
    ParamData = <
      item
        Name = 'KATALOGREISENR'
        DataType = ftInteger
        ParamType = ptInput
        Value = Null
      end
      item
        Name = 'KATALOGREISENR'
        DataType = ftInteger
        ParamType = ptInput
        Value = Null
      end>
  end
  object ltraeger: TFDQuery
    MasterSource = ReiseSource
    MasterFields = 'KATALOGREISENR'
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    DISTINCT LTR.NR AS LTRAEGERNR,'
      '    RL.KATALOGREISENR ,'
      '    LTR.TYP ,'
      '    LTR.BEZEICHNUNG,'
      '    LTR.ORT,'
      '    LTR.LAND,'
      '    LTR.KLASSE,'
      '    LTR.KATEGORIE,'
      '    LTR.KENNZIFFER,'
      '    LTR.SUCHBEGRIFF,'
      '    A.ANREDE AS ADRESSE_ANREDE,'
      '    A.TITEL AS ADRESSE_TITEL,'
      '    A.NAME2 AS ADRESSE_NAME2,'
      '    A.NAME1 AS ADRESSE_NAME1,'
      '    A.LAND AS ADRESSE_LAND,'
      '    A.PLZ AS ADRESSE_PLZ,'
      '    A.ORT AS ADRESSE_ORT,'
      '    A.STRASSE AS ADRESSE_STRASSE,'
      '    A.XKOORD,'
      '    A.YKOORD'
      'FROM'
      '    T_PACKAGE PCK'
      '    JOIN T_PACKAGEDETAIL PCD ON PCK.NR= PCD.PACKAGENR'
      '    JOIN T_REISELEISTUNGEN RL ON RL.NR=PCD.REISELEISTUNGENNR'
      '    JOIN T_LEISTUNG LE ON LE.NR=RL.LEISTUNGNR'
      '    JOIN T_LTRAEGER LTR ON LTR.NR=LE.LTRAEGER'
      '    LEFT OUTER JOIN ADRESSEN A ON A.KENNZIFFER=LTR.KENNZIFFER'
      'WHERE'
      
        '    ((PCK.BUCHBAR IS NULL OR PCK.BUCHBAR<2)   AND ( PCK.KATALOGR' +
        'EISENR=:KATALOGREISENR)) OR ((PCK.KATALOGREISENR=-999) AND (UPPE' +
        'R(PCK.BEZEICHNUNG) LIKE "ZUSATZ%"))'
      'ORDER BY'
      '    LTR.TYP,'
      '    LTR.BEZEICHNUNG')
    Left = 557
    Top = 348
    ParamData = <
      item
        Name = 'KATALOGREISENR'
        DataType = ftInteger
        ParamType = ptInput
        Value = Null
      end>
  end
  object ltraegersource: TDataSource
    DataSet = ltraeger
    Left = 409
    Top = 428
  end
  object paket: TFDQuery
    MasterSource = ReiseSource
    MasterFields = 'KATALOGREISENR'
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    P.NR as PAKETNR,'
      '    P.BEZEICHNUNG'
      'FROM'
      '    T_PACKAGE P'
      'WHERE'
      '  ('
      ' ( P.KATALOGREISENR=:KATALOGREISENR)'
      '   OR'
      
        '   ( P.KATALOGREISENR=-999    AND    UPPER(P.BEZEICHNUNG) LIKE "' +
        'ZUSATZ%")'
      '   )'
      '    AND'
      '    ((P.BUCHBAR IS NULL) OR  (P.BUCHBAR<2))'
      ''
      'ORDER'
      'BY'
      ' P.BEZEICHNUNG')
    Left = 697
    Top = 384
    ParamData = <
      item
        Name = 'KATALOGREISENR'
        DataType = ftInteger
        ParamType = ptInput
        Value = Null
      end>
    object IntegerField1: TIntegerField
      FieldName = 'PAKETNR'
      Origin = 'T_PACKAGE.NR'
      Required = True
    end
    object IBStringField1: TStringField
      FieldName = 'BEZEICHNUNG'
      Origin = 'T_PACKAGE.BEZEICHNUNG'
      FixedChar = True
      Size = 120
    end
  end
  object paketleistung: TFDQuery
    Tag = 10
    MasterSource = paketsource
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    PD.PACKAGENR,'
      '    LT.NR AS LTRAEGERNR,'
      '    L.NR AS LEISTUNGNR,'
      '    PD.REISELEISTUNGENNR AS REISELEISTUNGNR,'
      '    LT.BEZEICHNUNG AS LEISTUNGSTRAEGER,'
      '    ADR.NAME2 AS LEISTUNGSTRAEGER_NACHNAME,'
      '    ADR.NAME3 AS LEISTUNGSTRAEGER_NACHNAME2,'
      '    ADR.NAMENSZUSATZ AS LEISTUNGSTRAEGER_ZUSATZ,'
      '    L.BEZEICHNUNG AS LEISTUNG,'
      '    L.TYP,'
      '    L.CAPACITY,'
      '    L.MINCAPACITY,'
      '    L.MAXCAPACITY,'
      '    L.KONTINGENTCODE,'
      '    RL.CODE AS LEISTUNGSCODE,'
      '    RL.INTERNET,'
      '    RL.VONTAG,'
      '    RL.BISTAG,'
      '    RL.VONTAGREF,'
      '    L.PREISVON,'
      '    L.PREISBIS,'
      '    RL.SORTIERUNG,'
      '    RL.REFERENZ1,'
      '    RL.REFERENZ2,'
      '    RL.BEZEICHNUNG2,'
      '    RL.INKLUSIV,'
      '    RL.PREISOPTION,'
      '    RL.PARAMS,'
      '    RL.ONLINEBUCHUNG'
      'FROM'
      '    T_PACKAGEDETAIL PD'
      '    JOIN T_REISELEISTUNGEN RL ON RL.NR= PD.REISELEISTUNGENNR'
      '    JOIN T_LEISTUNG L ON L.NR=RL.LEISTUNGNR'
      '    JOIN T_LTRAEGER LT ON LT.NR=L.LTRAEGER'
      '    LEFT OUTER JOIN ADRESSEN ADR ON LT.KENNZIFFER=ADR.KENNZIFFER'
      'WHERE'
      '    PD.PACKAGENR=:PAKETNR'
      'ORDER BY'
      '    LT.BEZEICHNUNG ,'
      '    LT.NR,'
      '    L.BEZEICHNUNG')
    Left = 809
    Top = 376
    ParamData = <
      item
        Name = 'PAKETNR'
        ParamType = ptInput
      end>
    object paketleistungPACKAGENR: TIntegerField
      Tag = -1
      FieldName = 'PACKAGENR'
      Origin = 'T_PACKAGEDETAIL.PACKAGENR'
    end
    object paketleistungLTRAEGERNR: TIntegerField
      FieldName = 'LTRAEGERNR'
      Origin = 'T_LTRAEGER.NR'
      Required = True
    end
    object paketleistungLEISTUNGNR: TIntegerField
      FieldName = 'LEISTUNGNR'
      Origin = 'T_LEISTUNG.NR'
      Required = True
    end
    object paketleistungREISELEISTUNGNR: TIntegerField
      FieldName = 'REISELEISTUNGNR'
      Origin = 'T_PACKAGEDETAIL.REISELEISTUNGENNR'
    end
    object paketleistungLEISTUNGSTRAEGER: TStringField
      FieldName = 'LEISTUNGSTRAEGER'
      Origin = 'T_LTRAEGER.BEZEICHNUNG'
      FixedChar = True
      Size = 40
    end
    object paketleistungLEISTUNGSTRAEGER_NACHNAME: TStringField
      FieldName = 'LEISTUNGSTRAEGER_NACHNAME'
      Origin = 'ADRESSEN.NAME2'
      FixedChar = True
      Size = 30
    end
    object paketleistungLEISTUNGSTRAEGER_NACHNAME2: TStringField
      FieldName = 'LEISTUNGSTRAEGER_NACHNAME2'
      Origin = 'ADRESSEN.NAME3'
      FixedChar = True
      Size = 30
    end
    object paketleistungLEISTUNGSTRAEGER_ZUSATZ: TStringField
      FieldName = 'LEISTUNGSTRAEGER_ZUSATZ'
      Origin = 'ADRESSEN.NAMENSZUSATZ'
      FixedChar = True
      Size = 60
    end
    object paketleistungLEISTUNG: TStringField
      FieldName = 'LEISTUNG'
      Origin = 'T_LEISTUNG.BEZEICHNUNG'
      FixedChar = True
      Size = 200
    end
    object paketleistungTYP: TIntegerField
      FieldName = 'TYP'
      Origin = 'T_LEISTUNG.TYP'
    end
    object paketleistungCAPACITY: TIntegerField
      FieldName = 'CAPACITY'
      Origin = 'T_LEISTUNG.CAPACITY'
    end
    object paketleistungMINCAPACITY: TIntegerField
      FieldName = 'MINCAPACITY'
      Origin = 'T_LEISTUNG.MINCAPACITY'
    end
    object paketleistungMAXCAPACITY: TIntegerField
      FieldName = 'MAXCAPACITY'
      Origin = 'T_LEISTUNG.MAXCAPACITY'
    end
    object paketleistungKONTINGENTCODE: TStringField
      FieldName = 'KONTINGENTCODE'
      Origin = 'T_LEISTUNG.KONTINGENTCODE'
      FixedChar = True
    end
    object paketleistungLEISTUNGSCODE: TStringField
      FieldName = 'LEISTUNGSCODE'
      Origin = 'T_REISELEISTUNGEN.CODE'
      FixedChar = True
      Size = 120
    end
    object paketleistungINTERNET: TStringField
      FieldName = 'INTERNET'
      Origin = 'T_REISELEISTUNGEN.INTERNET'
      FixedChar = True
      Size = 4
    end
    object paketleistungVONTAG: TIntegerField
      FieldName = 'VONTAG'
      Origin = 'T_REISELEISTUNGEN.VONTAG'
    end
    object paketleistungBISTAG: TIntegerField
      FieldName = 'BISTAG'
      Origin = 'T_REISELEISTUNGEN.BISTAG'
    end
    object paketleistungVONTAGREF: TStringField
      FieldName = 'VONTAGREF'
      Origin = 'T_REISELEISTUNGEN.VONTAGREF'
      FixedChar = True
      Size = 1
    end
    object paketleistungPREISVON: TFloatField
      FieldName = 'PREISVON'
      Origin = 'T_LEISTUNG.PREISVON'
    end
    object paketleistungPREISBIS: TFloatField
      FieldName = 'PREISBIS'
      Origin = 'T_LEISTUNG.PREISBIS'
    end
    object paketleistungSORTIERUNG: TIntegerField
      FieldName = 'SORTIERUNG'
      Origin = 'T_REISELEISTUNGEN.SORTIERUNG'
    end
    object paketleistungREFERENZ1: TStringField
      FieldName = 'REFERENZ1'
      Origin = 'T_REISELEISTUNGEN.REFERENZ1'
      FixedChar = True
      Size = 60
    end
    object paketleistungREFERENZ2: TStringField
      FieldName = 'REFERENZ2'
      Origin = 'T_REISELEISTUNGEN.REFERENZ2'
      FixedChar = True
      Size = 60
    end
    object paketleistungBEZEICHNUNG2: TStringField
      FieldName = 'BEZEICHNUNG2'
      Origin = 'T_REISELEISTUNGEN.BEZEICHNUNG2'
      Size = 200
    end
    object paketleistungINKLUSIV: TIntegerField
      FieldName = 'INKLUSIV'
      Origin = 'T_REISELEISTUNGEN.INKLUSIV'
      OnGetText = paketleistungINKLUSIVGetText
    end
    object paketleistungPREISOPTION: TIntegerField
      FieldName = 'PREISOPTION'
      Origin = 'T_REISELEISTUNGEN.PREISOPTION'
      OnGetText = paketleistungINKLUSIVGetText
    end
    object paketleistungPARAMS: TStringField
      FieldName = 'PARAMS'
      Origin = 'T_REISELEISTUNGEN.PARAMS'
      Size = 40
    end
    object paketleistungONLINEBUCHUNG: TStringField
      FieldName = 'ONLINEBUCHUNG'
      Origin = 'T_REISELEISTUNGEN.ONLINEBUCHUNG'
      FixedChar = True
      Size = 4
    end
  end
  object paketsource: TDataSource
    DataSet = paket
    Left = 677
    Top = 440
  end
  object Beschreibung: TFDQuery
    MasterSource = ltraegersource
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    B.TEXT,'
      '    B.KATEGORIE,'
      '    B.BILDINDEX AS IDX,'
      '    B.NR AS BILDTEXTREF,'
      '    B.SPRACHE'
      'FROM'
      '    T_BILDTEXT B'
      'WHERE'
      '    B.REFTABLE='#39'T_LTRAEGER'#39
      '    AND'
      '    B.REFNR=:LTRAEGERNR'
      '    AND'
      '    B.TEXT IS NOT NULL'
      'UNION'
      'SELECT'
      '    B2.TEXT,'
      '    B2.KATEGORIE,'
      '    B2.BILDINDEX AS IDX,'
      '    B2.NR AS BILDTEXTREF,'
      '    T.SPRACHE'
      'FROM'
      '    T_TRANSLATION T'
      
        '    JOIN T_BILDTEXT B2 ON B2.REFTABLE="T_TRANSLATION" AND B2.REF' +
        'NR=T.NR'
      'WHERE'
      '    T.REFTABLE="T_LTRAEGER"'
      '    AND'
      '    T.BEGRIFFLABEL="BEZEICHNUNG"'
      '    AND'
      '    T.REFNR=:LTRAEGERNR'
      '    AND'
      '    B2.TEXT IS NOT NULL'
      '    AND'
      '    B2.BILDINDEX>=0'
      'ORDER BY'
      '    4,'
      '    3')
    Left = 605
    Top = 372
    ParamData = <
      item
        Name = 'LTRAEGERNR'
        ParamType = ptInput
      end
      item
        Name = 'LTRAEGERNR'
        ParamType = ptInput
      end>
  end
  object Image: TFDQuery
    MasterSource = ltraegersource
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    B.NR AS BILD,'
      '    B.KATEGORIE,'
      '    B.BILDINDEX AS IDX,'
      '    B.NR AS BILDTEXTREF,'
      '    B.COPR,'
      '    B.URHEBER,'
      '    B.EXTERNE_ID,'
      '    B.NUTZUNGSRECHT_BIS,'
      '    B.SPRACHE'
      'FROM'
      '    T_BILDTEXT B'
      'WHERE'
      '    B.REFTABLE='#39'T_LTRAEGER'#39
      '    AND'
      '    B.REFNR=:LTRAEGERNR'
      '    AND'
      '    B.BILD CONTAINING("'#255#216'")'
      '  ORDER'
      '  BY B.BILDINDEX'
      '')
    Left = 653
    Top = 344
    ParamData = <
      item
        Name = 'LTRAEGERNR'
        ParamType = ptInput
      end>
  end
  object Leistungsbeschreibung: TFDQuery
    MasterSource = paketleistungSource
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    LD.SPRACHE,'
      '    B.TEXT,'
      '    B.BILDINDEX AS IDX,'
      '    B.KATEGORIE,'
      '    B.NR AS BILDTEXTREF'
      'FROM'
      '    T_LDEFINITION LD'
      
        '     JOIN T_BILDTEXT B ON (LD.NR=B.REFNR AND B.REFTABLE='#39'T_LDEFI' +
        'NITION'#39' AND B.TEXT IS NOT NULL)'
      'WHERE'
      '    LD.LEISTUNGNR=:LEISTUNGNR'
      'ORDER BY'
      '    LD.SPRACHE,'
      '    B.BILDINDEX')
    Left = 921
    Top = 384
    ParamData = <
      item
        Name = 'LEISTUNGNR'
        ParamType = ptInput
      end>
  end
  object paketleistungSource: TDataSource
    DataSet = paketleistung
    Left = 797
    Top = 440
  end
  object Leistungsimage: TFDQuery
    MasterSource = paketleistungSource
    MasterFields = 'LEISTUNGNR'
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    LD.SPRACHE,'
      '    B.NR AS BILD,'
      '    B.BILDINDEX AS IDX,'
      '    B.KATEGORIE,'
      '    B.NR AS BILDTEXTREF,'
      '    B.COPR,'
      '    B.URHEBER,'
      '    B.EXTERNE_ID,'
      '    B.NUTZUNGSRECHT_BIS'
      'FROM'
      '    T_BILDTEXT B'
      '    JOIN T_LDEFINITION LD ON LD.NR=B.REFNR'
      'WHERE'
      '    B.REFTABLE='#39'T_LDEFINITION'#39
      '    AND'
      '    LD.LEISTUNGNR=:LEISTUNGNR'
      '    AND'
      '    B.BILD CONTAINING("'#255#216'")'
      '  ORDER'
      '  BY B.BILDINDEX')
    Left = 958
    Top = 340
    ParamData = <
      item
        Name = 'LEISTUNGNR'
        DataType = ftInteger
        ParamType = ptInput
        Value = Null
      end>
  end
  object Reisetermin: TFDQuery
    OnCalcFields = ReiseterminCalcFields
    MasterSource = ReiseSource
    MasterFields = 'KATALOGREISENR'
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    T.VON,'
      '    T.BIS,'
      '    T.NR AS TERMINNR,'
      '    T.SONDERANGEBOT,'
      '    T.STORNIERT,'
      '    T.GESPERRT,'
      '    T.VW'
      'FROM'
      ''
      '    T_TERMINE T'
      'WHERE'
      '    T.KATALOGREISENR=:KATALOGREISENR'
      '    AND'
      '    T.BIS>="TODAY"'
      '    AND'
      '    (T.INTERNET IS NULL OR T.INTERNET<>"NEIN")'
      'ORDER BY'
      '    T.VON')
    Left = 153
    Top = 340
    ParamData = <
      item
        Name = 'KATALOGREISENR'
        DataType = ftInteger
        ParamType = ptInput
      end>
    object DateTimeField1: TDateTimeField
      FieldName = 'VON'
      Origin = 'T_TERMINE.VON'
      DisplayFormat = 'ddd. dd.mm.yy'
    end
    object DateTimeField2: TDateTimeField
      FieldName = 'BIS'
      Origin = 'T_TERMINE.BIS'
      DisplayFormat = 'ddd. dd.mm.yy'
    end
    object Reisetermintage: TIntegerField
      FieldKind = fkCalculated
      FieldName = 'tage'
      Calculated = True
    end
    object ReiseterminTERMINNR: TIntegerField
      FieldName = 'TERMINNR'
      Origin = 'T_TERMINE.NR'
      Required = True
    end
    object ReiseterminSONDERANGEBOT: TStringField
      FieldName = 'SONDERANGEBOT'
      Origin = 'T_TERMINE.SONDERANGEBOT'
      FixedChar = True
      Size = 4
    end
    object ReiseterminSTORNIERT: TStringField
      FieldName = 'STORNIERT'
      Origin = 'T_TERMINE.STORNIERT'
      FixedChar = True
      Size = 4
    end
    object ReiseterminGESPERRT: TStringField
      FieldName = 'GESPERRT'
      Origin = 'T_TERMINE.GESPERRT'
      FixedChar = True
      Size = 4
    end
    object ReiseterminVW: TIntegerField
      FieldName = 'VW'
      Origin = 'T_TERMINE.VW'
    end
  end
  object pakettext: TFDQuery
    MasterSource = paketsource
    MasterFields = 'PAKETNR;PAKETNR'
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    B.TEXT,'
      '    B.KATEGORIE,'
      '    B.BILDINDEX AS IDX,'
      '    B.SPRACHE'
      'FROM'
      '    T_BILDTEXT B'
      'WHERE'
      '    B.REFTABLE='#39'T_PACKAGE'#39
      '    AND'
      '    B.REFNR=:PAKETNR'
      '    AND'
      '    B.TEXT IS NOT NULL'
      'UNION'
      'SELECT'
      '    B2.TEXT,'
      '    B2.KATEGORIE,'
      '    B2.BILDINDEX AS IDX,'
      '    T.SPRACHE'
      'FROM'
      '    T_TRANSLATION T'
      
        '    JOIN T_BILDTEXT B2 ON B2.REFTABLE="T_TRANSLATION" AND B2.REF' +
        'NR=T.NR'
      'WHERE'
      '    T.REFTABLE="T_PACKAGE"'
      '    AND'
      '    T.BEGRIFFLABEL="BEZEICHNUNG"'
      '    AND'
      '    T.REFNR=:PAKETNR'
      '    AND'
      '    B2.TEXT IS NOT NULL'
      '    AND'
      '    B2.BILDINDEX>=0'
      'ORDER BY'
      '    4,'
      '    3')
    Left = 741
    Top = 344
    ParamData = <
      item
        Name = 'PAKETNR'
        DataType = ftInteger
        ParamType = ptInput
        Value = Null
      end
      item
        Name = 'PAKETNR'
        DataType = ftInteger
        ParamType = ptInput
        Value = Null
      end>
  end
  object Katalog: TFDQuery
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    KRE.INTERNET,'
      '    KRE.NR AS KATALOGREISENR,'
      '    KAT.BEZEICHNUNG AS KATALOG,'
      '    KAT.CODE AS KATALOGCODE,'
      '    KRE.CODE AS REISECODE,'
      '    REI.LAND AS LAND,'
      '    REI.BEZEICHNUNG AS REISEZIEL,'
      '    KRE.REISETHEMA,'
      '    KRE.KATEGORIE'
      'FROM'
      '    T_KATALOG KAT'
      '    JOIN T_KATALOGREISE KRE ON KAT.NR=KRE.KATALOGNR'
      '    JOIN T_REISE REI ON REI.NR=KRE.REISENR'
      'WHERE'
      
        '    EXISTS (SELECT T.NR FROM T_TERMINE T WHERE T.KATALOGREISENR=' +
        'KRE.NR AND T.BIS >="TODAY"  AND  (T.INTERNET IS NULL OR T.INTERN' +
        'ET<>"NEIN"))'
      '    AND'
      
        '    EXISTS (SELECT PC.NR FROM T_PACKAGE PC WHERE  (PC.BUCHBAR IS' +
        ' NULL OR PC.BUCHBAR<2)  AND ( PC.KATALOGREISENR=KRE.NR))'
      '    AND'
      '    (KAT.INTERN="NEIN" OR KAT.INTERN IS NULL)'
      'ORDER BY'
      '    REI.LAND,'
      '    REI.BEZEICHNUNG')
    Left = 12
    Top = 172
  end
  object KatalogSource: TDataSource
    DataSet = Katalog
    Left = 112
    Top = 180
  end
  object PreisQuery: TFDQuery
    CachedUpdates = True
    Connection = Connection
    UpdateOptions.AssignedValues = [uvEUpdate, uvCheckReadOnly]
    UpdateOptions.CheckReadOnly = False
    SQL.Strings = (
      'SELECT'
      '    PAC.NR AS PAKETNR,'
      '    RL.NR AS LEISTUNGNR,'
      '    RL.MARGE,'
      '    RL.PREISOPTION,'
      '    RL.INKLUSIV,'
      '    RL.RUNDUNGSOPTION,'
      '    PAC.BEZEICHNUNG ,'
      '    L.BEZEICHNUNG AS LEISTUNG,'
      '    L.TYP,'
      '    CAST('#39'01.04.2022'#39' AS DATE) AS VON,'
      '    CAST('#39'05.04.2022'#39' AS DATE) AS BIS,'
      '    CAST(NULL AS NUMERIC(15,2)) AS PREIS,'
      '    L.NR AS LEISTUNGNR_STAT'
      'FROM'
      '    T_PACKAGE PAC'
      '    JOIN T_PACKAGEDETAIL PD ON PAC.NR=PD.PACKAGENR'
      '    JOIN T_REISELEISTUNGEN RL ON RL.NR=PD.REISELEISTUNGENNR'
      '    JOIN T_LEISTUNG L ON L.NR=RL.LEISTUNGNR'
      'WHERE'
      
        '    PAC.KATALOGREISENR=130 OR ( PAC.KATALOGREISENR=-999 AND UPPE' +
        'R(PAC.BEZEICHNUNG) LIKE "ZUSATZ%")'
      'ORDER BY'
      '    PAC.NR')
    Left = 705
    Top = 556
    object PreisQueryPAKETNR: TIntegerField
      FieldName = 'PAKETNR'
      Origin = 'T_PACKAGE.NR'
      Required = True
    end
    object PreisQueryLEISTUNGNR: TIntegerField
      FieldName = 'LEISTUNGNR'
      Origin = 'T_REISELEISTUNGEN.NR'
      Required = True
    end
    object PreisQueryMARGE: TFloatField
      FieldName = 'MARGE'
      Origin = 'T_REISELEISTUNGEN.MARGE'
    end
    object PreisQueryPREISOPTION: TIntegerField
      FieldName = 'PREISOPTION'
      Origin = 'T_REISELEISTUNGEN.PREISOPTION'
    end
    object PreisQueryINKLUSIV: TIntegerField
      FieldName = 'INKLUSIV'
      Origin = 'T_REISELEISTUNGEN.INKLUSIV'
    end
    object PreisQueryRUNDUNGSOPTION: TIntegerField
      FieldName = 'RUNDUNGSOPTION'
      Origin = 'T_REISELEISTUNGEN.RUNDUNGSOPTION'
    end
    object PreisQueryBEZEICHNUNG: TStringField
      FieldName = 'BEZEICHNUNG'
      Origin = 'T_PACKAGE.BEZEICHNUNG'
      FixedChar = True
      Size = 120
    end
    object PreisQueryLEISTUNG: TStringField
      FieldName = 'LEISTUNG'
      Origin = 'T_LEISTUNG.BEZEICHNUNG'
      FixedChar = True
      Size = 200
    end
    object PreisQueryTYP: TIntegerField
      FieldName = 'TYP'
      Origin = 'T_LEISTUNG.TYP'
    end
    object PreisQueryVON: TDateTimeField
      FieldName = 'VON'
      ProviderFlags = []
    end
    object PreisQueryBIS: TDateTimeField
      FieldName = 'BIS'
      ProviderFlags = []
    end
    object PreisQueryPREIS: TFloatField
      FieldName = 'PREIS'
      ProviderFlags = []
    end
    object PreisQueryLEISTUNGNR_STAT: TIntegerField
      FieldName = 'LEISTUNGNR_STAT'
      Origin = 'T_LEISTUNG.NR'
      Required = True
    end
  end
  object t_leistung: TFDQuery
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    DISTINCT L.NR AS LEISTUNGNR,'
      '    L.BEZEICHNUNG'
      'FROM'
      '    T_KATALOG KAT'
      '    JOIN T_KATALOGREISE KRE ON KAT.NR=KRE.KATALOGNR'
      '    JOIN T_PACKAGE PK ON PK.KATALOGREISENR=KRE.NR'
      '    JOIN T_PACKAGEDETAIL PD ON PD.PACKAGENR=PK.NR'
      '    JOIN T_REISELEISTUNGEN RL ON RL.NR=PD.REISELEISTUNGENNR'
      '    JOIN T_LEISTUNG L ON L.NR=RL.LEISTUNGNR'
      'WHERE'
      
        '    ((EXISTS (SELECT T.NR FROM T_TERMINE T WHERE T.KATALOGREISEN' +
        'R=KRE.NR AND T.BIS >="TODAY")) OR KRE.NR=-999)'
      '    AND'
      '    (KAT.INTERN="NEIN" OR KAT.INTERN IS NULL)'
      'ORDER BY'
      '    L.NR')
    Left = 32
    Top = 576
  end
  object t_leistungsource: TDataSource
    DataSet = t_leistung
    Left = 32
    Top = 628
  end
  object LeistungText: TFDQuery
    MasterSource = t_leistungsource
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    LD.SPRACHE,'
      '    B.TEXT,'
      '    B.BILDINDEX AS IDX,'
      '    B.KATEGORIE'
      'FROM'
      '    T_BILDTEXT B'
      '    JOIN T_LDEFINITION LD ON LD.NR=B.REFNR'
      'WHERE'
      '    B.REFTABLE='#39'T_LDEFINITION'#39
      '    AND'
      '    LD.LEISTUNGNR=:LEISTUNGNR'
      '    AND'
      '    B.TEXT IS NOT NULL')
    Left = 112
    Top = 580
    ParamData = <
      item
        Name = 'LEISTUNGNR'
        ParamType = ptInput
      end>
  end
  object Leistungbild: TFDQuery
    MasterSource = t_leistungsource
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    LD.SPRACHE,'
      '    B.NR AS BILD,'
      '    B.BILDINDEX AS IDX,'
      '    B.KATEGORIE,'
      '    B.COPR,'
      '    B.URHEBER,'
      '    B.EXTERNE_ID,'
      '    B.NUTZUNGSRECHT_BIS'
      'FROM'
      '    T_BILDTEXT B'
      '    JOIN T_LDEFINITION LD ON LD.NR=B.REFNR'
      'WHERE'
      '    B.REFTABLE='#39'T_LDEFINITION'#39
      '    AND'
      '    LD.LEISTUNGNR=:LEISTUNGNR'
      '    AND'
      '    B.BILD CONTAINING("'#255#216#255#224'")')
    Left = 196
    Top = 580
    ParamData = <
      item
        Name = 'LEISTUNGNR'
        ParamType = ptInput
      end>
  end
  object Zustieg: TFDQuery
    MasterSource = ReiseSource
    MasterFields = 'KATALOGREISENR'
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    T.NR AS TERMINNR,'
      '    T.VON,'
      '    KH.NR AS KNOTENHALTNR,'
      '    H.ORT,'
      '    H.STRASSE,'
      '    H.BEZEICHNUNG,'
      '    KH.DATUM,'
      '    KH.ZEIT,'
      '    KH.ZUSCHLAG,'
      '    KH.INTERNET AS NOT_INTERNET,'
      '    H.XKOORD,'
      '    H.YKOORD,'
      '    KN.NR AS KNOTENNR,'
      '    KN.ORT AS KNOTENBEZEICHNUNG,'
      '    H.PLZ'
      'FROM'
      '    T_TERMINE T'
      '    JOIN T_ZUBRINGERTERMINE ZT ON ZT.TERMIN=T.NR'
      '    JOIN T_ZUBRINGER ZU ON ZT.ZUBRINGER=ZU.NR'
      '    JOIN T_KNOTEN KN ON KN.ZUBRINGER=ZU.NR'
      '    JOIN T_KNOTENHALT KH ON KH.KNOTEN=KN.NR'
      '    JOIN T_HALTESTELLE H ON KH.HALT=H.NR'
      'WHERE'
      '    T.KATALOGREISENR=:KATALOGREISENR'
      '    AND'
      '    KN.ZIELKNOTEN IS NOT NULL'
      '    AND'
      '    T.BIS>="TODAY"'
      '    AND'
      '   (T.INTERNET IS NULL OR T.INTERNET<>"NEIN") '
      '   order by'
      '    KN.ORT,'
      '    KN.NR,'
      ''
      '    KH.DATUM,'
      '    H.ORT')
    Left = 217
    Top = 368
    ParamData = <
      item
        Name = 'KATALOGREISENR'
        DataType = ftInteger
        ParamType = ptInput
        Value = Null
      end>
  end
  object Katalogreisebild: TFDQuery
    MasterSource = ReiseSource
    MasterFields = 'KATALOGREISENR'
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    B.NR AS BILD,'
      '    B.BILDINDEX AS IDX,'
      '    B.KATEGORIE,'
      '    B.NR AS BILDTEXTREF,'
      '    B.COPR,'
      '    B.URHEBER,'
      '    B.EXTERNE_ID,'
      '    B.NUTZUNGSRECHT_BIS,'
      '    B.SPRACHE'
      'FROM'
      '    T_BILDTEXT B'
      'WHERE'
      '    B.REFTABLE='#39'T_KATALOGREISE'#39
      '    AND'
      '    B.REFNR=:KATALOGREISENR'
      '    AND'
      '    B.BILD CONTAINING("'#255#216'")'
      'ORDER'
      'BY B.BILDINDEX'
      '')
    Left = 497
    Top = 372
    ParamData = <
      item
        Name = 'KATALOGREISENR'
        DataType = ftInteger
        ParamType = ptInput
      end>
  end
  object Reisezeitraum: TFDQuery
    MasterSource = ReiseSource
    MasterFields = 'KATALOGREISENR'
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    Min(T.VON) as VON,'
      '    Max(T.VON) AS BIS,'
      '    Max(T.BIS) AS MAXBIS'
      'FROM'
      '    T_TERMINE T'
      'WHERE'
      '    T.KATALOGREISENR=:KATALOGREISENR'
      '    AND'
      '   (T.INTERNET IS NULL OR T.INTERNET<>"NEIN") '
      '    AND'
      '    T.BIS>="TODAY"')
    Left = 85
    Top = 368
    ParamData = <
      item
        Name = 'KATALOGREISENR'
        DataType = ftInteger
        ParamType = ptInput
      end>
    object DateTimeField3: TDateTimeField
      FieldName = 'VON'
      Origin = 'T_TERMINE.VON'
    end
    object DateTimeField4: TDateTimeField
      FieldName = 'BIS'
      Origin = 'T_TERMINE.BIS'
    end
    object ReisezeitraumMAXBIS: TDateTimeField
      FieldName = 'MAXBIS'
    end
  end
  object Reisebild: TFDQuery
    MasterSource = ReiseSource
    MasterFields = 'REISENR'
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    B.NR AS BILD,'
      '    B.BILDINDEX AS IDX,'
      '    B.KATEGORIE,'
      '    B.NR AS BILDTEXTREF,'
      '    B.COPR,'
      '    B.URHEBER,'
      '    B.EXTERNE_ID,'
      '    B.NUTZUNGSRECHT_BIS,'
      '    B.SPRACHE'
      'FROM'
      '    T_BILDTEXT B'
      '    JOIN T_REISEDETAIL D ON B.REFNR=D.NR'
      'WHERE'
      '    B.REFTABLE='#39'T_REISEDETAIL'#39
      '    AND'
      '    D.REISENR=:REISENR'
      '  AND'
      '    B.BILD CONTAINING("'#255#216'")'
      '  ORDER'
      '  BY B.BILDINDEX'
      '')
    Left = 341
    Top = 372
    ParamData = <
      item
        Name = 'REISENR'
        DataType = ftInteger
        ParamType = ptInput
        Value = Null
      end>
  end
  object preis: TFDQuery
    MasterSource = ReiseSource
    MasterFields = 'KATALOGREISENR'
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '   T.NR AS TERMINNR,'
      '    T.VON,'
      '    T.BIS,'
      '    T.SONDERANGEBOT, '
      '    CAST(NULL as CHAR(1))  as paket_collection'
      ''
      'FROM'
      ''
      '    T_TERMINE T'
      'WHERE'
      '    T.KATALOGREISENR=:KATALOGREISENR'
      '    AND'
      '    T.BIS>="TODAY"'
      '    AND'
      '   (T.INTERNET IS NULL OR T.INTERNET<>"NEIN") '
      'ORDER BY'
      '    T.VON')
    Left = 1060
    Top = 344
    ParamData = <
      item
        Name = 'KATALOGREISENR'
        DataType = ftInteger
        ParamType = ptInput
      end>
  end
  object KonfigurationQuery: TFDQuery
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    WERT'
      'FROM'
      '    T_KONFIGURATION'
      'WHERE'
      '    UPPER(KATEGORIE)="INTERNET"'
      '    AND'
      '    BEREICH="MINUSTAGE"')
    Left = 44
    Top = 108
  end
  object ReiseTerminText: TFDQuery
    MasterSource = Reiseterminsource
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    B.TEXT,'
      '    B.KATEGORIE,'
      '    B.BILDINDEX AS IDX,'
      '    B.NR AS BILDTEXTREF,'
      '    B.SPRACHE'
      'FROM'
      '    T_BILDTEXT B'
      'WHERE'
      '    B.REFTABLE='#39'T_TERMINE'#39
      '    AND'
      '   B.REFNR=:TERMINNR'
      '    AND'
      '    B.TEXT IS NOT NULL'
      '  ORDER'
      '  BY B.BILDINDEX')
    Left = 217
    Top = 292
    ParamData = <
      item
        Name = 'TERMINNR'
        ParamType = ptInput
      end>
  end
  object Reiseterminsource: TDataSource
    DataSet = Reisetermin
    Left = 164
    Top = 408
  end
  object KatalogReiseSprachen: TFDQuery
    MasterSource = ReiseSource
    MasterFields = 'KATALOGREISENR'
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    BEGRIFFLABEL,'
      '    SPRACHE,'
      '    BEGRIFF'
      'FROM'
      '    T_TRANSLATION'
      'WHERE'
      '    REFTABLE='#39'T_KATALOGREISE'#39
      '    AND'
      '    BEGRIFFLABEL IN ('#39'REISETHEMA'#39', '#39'UNTERTITEL'#39')'
      '    AND'
      '    REFNR=:KATALOGREISENR'
      'ORDER BY SPRACHE')
    Left = 300
    Top = 248
    ParamData = <
      item
        Name = 'KATALOGREISENR'
        DataType = ftInteger
        ParamType = ptInput
        Value = Null
      end>
  end
  object LTraegerSprachen: TFDQuery
    MasterSource = ltraegersource
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    BEGRIFFLABEL,'
      '    SPRACHE,'
      '    BEGRIFF'
      'FROM'
      '    T_TRANSLATION'
      'WHERE'
      '    REFTABLE='#39'T_LTRAEGER'#39
      '    AND'
      '    BEGRIFFLABEL='#39'BEZEICHNUNG'#39
      '    AND'
      '    REFNR=:LTRAEGERNR'
      'ORDER BY SPRACHE')
    Left = 576
    Top = 256
    ParamData = <
      item
        Name = 'LTRAEGERNR'
        ParamType = ptInput
      end>
  end
  object paketSprachen: TFDQuery
    MasterSource = paketsource
    MasterFields = 'PAKETNR'
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    BEGRIFFLABEL,'
      '    SPRACHE,'
      '    BEGRIFF'
      'FROM'
      '    T_TRANSLATION'
      'WHERE'
      '    REFTABLE='#39'T_PACKAGE'#39
      '    AND'
      '    BEGRIFFLABEL='#39'BEZEICHNUNG'#39
      '    AND'
      '    REFNR=:PAKETNR'
      'ORDER BY SPRACHE')
    Left = 744
    Top = 260
    ParamData = <
      item
        Name = 'PAKETNR'
        DataType = ftInteger
        ParamType = ptInput
        Value = Null
      end>
  end
  object PaketLeistungSprachen: TFDQuery
    MasterSource = paketleistungSource
    MasterFields = 'LEISTUNGNR'
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    LD.SPRACHE,'
      '    LD.BEZEICHNUNG AS LEISTUNG'
      'FROM'
      '    T_LDEFINITION LD'
      'WHERE'
      '    LD.LEISTUNGNR=:LEISTUNGNR'
      'ORDER BY'
      '    LD.SPRACHE')
    Left = 880
    Top = 260
    ParamData = <
      item
        Name = 'LEISTUNGNR'
        DataType = ftInteger
        ParamType = ptInput
        Value = Null
      end>
  end
  object ReiseSprachen: TFDQuery
    MasterSource = ReiseSource
    MasterFields = 'REISENR'
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    SPRACHE,'
      '    BEZEICHNUNG'
      'FROM'
      '    T_REISEDETAIL'
      'WHERE'
      '    REISENR=:REISENR'
      'ORDER BY'
      '    SPRACHE')
    Left = 68
    Top = 252
    ParamData = <
      item
        Name = 'REISENR'
        DataType = ftInteger
        ParamType = ptInput
        Value = Null
      end>
  end
  object Reiserabatt: TFDQuery
    MasterSource = ReiseSource
    MasterFields = 'KATALOGREISENR'
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    R.NR,'
      '    R.BEZEICHNUNG,'
      '    R.REFERENZ,'
      '    R.REF_TAGE,'
      '    R.REF_DATUM,'
      '    R.BERECHNUNG,'
      '    R.ART,'
      '    R.WERT,'
      '    R.PERSONENVON,'
      '    R.PERSONENBIS,'
      '    R.INTERNET,'
      '    R.GUELTIG_VON,'
      '    R.GUELTIG_BIS'
      'FROM'
      '    T_REISERABATT R'
      'WHERE'
      '    R.REFNR = :KATALOGREISENR'
      '    AND'
      '    R.REFTABLE = '#39'T_KATALOGREISE'#39
      '    AND'
      '    R.INTERNET IS NOT NULL'
      '    AND'
      '    R.INTERNET = '#39'JA'#39
      'ORDER BY'
      '    R.NR')
    Left = 272
    Top = 424
    ParamData = <
      item
        Name = 'KATALOGREISENR'
        DataType = ftInteger
        ParamType = ptInput
        Value = Null
      end>
  end
  object ReiseTerminBild: TFDQuery
    MasterSource = Reiseterminsource
    MasterFields = 'TERMINNR'
    Connection = Connection
    SQL.Strings = (
      'SELECT'
      '    B.NR AS BILD,'
      '    B.BILDINDEX AS IDX,'
      '    B.KATEGORIE,'
      '    B.NR AS BILDTEXTREF,'
      '    B.COPR,'
      '    B.URHEBER,'
      '    B.EXTERNE_ID,'
      '    B.NUTZUNGSRECHT_BIS,'
      '    B.SPRACHE'
      'FROM'
      '    T_BILDTEXT B'
      'WHERE'
      '    B.REFTABLE='#39'T_TERMINE'#39
      '    AND'
      '    B.REFNR=:TERMINNR'
      '    AND'
      '    B.BILD CONTAINING("'#255#216'")'
      'ORDER'
      '    BY B.BILDINDEX'
      '')
    Left = 425
    Top = 260
    ParamData = <
      item
        Name = 'TERMINNR'
        DataType = ftInteger
        ParamType = ptInput
        Value = Null
      end>
  end
end
