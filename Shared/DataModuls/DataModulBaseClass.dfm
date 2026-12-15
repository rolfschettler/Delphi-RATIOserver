object DataModulBaseClass: TDataModulBaseClass
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 600
  Width = 800
  PixelsPerInch = 120
  object Query: TFDQuery
    Connection = Connection
    FetchOptions.AssignedValues = [evItems, evRowsetSize, evUnidirectional]
    FetchOptions.Unidirectional = True
    FetchOptions.RowsetSize = 1000
    ResourceOptions.AssignedValues = [rvSilentMode]
    ResourceOptions.SilentMode = True
    UpdateOptions.AssignedValues = [uvEDelete, uvEInsert, uvEUpdate, uvCountUpdatedRecords, uvCheckRequired, uvCheckReadOnly, uvCheckUpdatable]
    UpdateOptions.EnableDelete = False
    UpdateOptions.EnableInsert = False
    UpdateOptions.EnableUpdate = False
    UpdateOptions.CountUpdatedRecords = False
    UpdateOptions.CheckRequired = False
    UpdateOptions.CheckReadOnly = False
    UpdateOptions.CheckUpdatable = False
    SQL.Strings = (
      '')
    Left = 260
    Top = 23
  end
  object Connection: TFDConnection
    Params.Strings = (
      'Port=0'
      'Password=masterkey'
      'SQLDialect=1'
      'DriverID=IB')
    FetchOptions.AssignedValues = [evRowsetSize]
    FetchOptions.RowsetSize = 100
    ResourceOptions.AssignedValues = [rvCmdExecTimeout, rvDirectExecute, rvAutoConnect, rvSilentMode, rvKeepConnection]
    ResourceOptions.DirectExecute = True
    ResourceOptions.SilentMode = True
    ResourceOptions.AutoConnect = False
    UpdateOptions.AssignedValues = [uvEDelete, uvEInsert, uvEUpdate, uvCountUpdatedRecords, uvCheckRequired, uvCheckReadOnly, uvCheckUpdatable]
    UpdateOptions.EnableDelete = False
    UpdateOptions.EnableInsert = False
    UpdateOptions.EnableUpdate = False
    UpdateOptions.CountUpdatedRecords = False
    UpdateOptions.CheckRequired = False
    UpdateOptions.CheckReadOnly = False
    UpdateOptions.CheckUpdatable = False
    LoginPrompt = False
    Left = 110
    Top = 233
  end
end
