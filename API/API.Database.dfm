object dmDatabase: TdmDatabase
  OnCreate = DataModuleCreate
  Height = 294
  Width = 346
  PixelsPerInch = 144
  object fdConnection: TFDConnection
    Params.Strings = (
      'DriverID=SQLite')
    LoginPrompt = False
    Transaction = fdTransaction
    Left = 60
    Top = 26
  end
  object fdTransaction: TFDTransaction
    Connection = fdConnection
    Left = 216
    Top = 26
  end
  object DriverSqlite: TFDPhysSQLiteDriverLink
    Left = 60
    Top = 146
  end
  object fdWaitCursor: TFDGUIxWaitCursor
    Provider = 'FMX'
    Left = 216
    Top = 146
  end
end
