unit API.Database;

interface

uses
  System.SysUtils,
  System.Classes,
  FireDAC.Stan.Intf,
  FireDAC.Stan.Option,
  FireDAC.Stan.Error,
  FireDAC.DApt,
  FireDAC.DApt.Intf,
  FireDAC.UI.Intf,
  FireDAC.Phys.Intf,
  FireDAC.Stan.Def,
  FireDAC.Stan.Pool,
  FireDAC.Stan.Async,
  FireDAC.Phys,
  FireDAC.Phys.SQLite,
  FireDAC.Phys.SQLiteWrapper.Stat,
  FireDAC.Phys.SQLiteDef,
  FireDAC.Stan.ExprFuncs,
  FireDAC.FMXUI.Wait,
  FireDAC.Comp.Client,
  FireDAC.Comp.UI,
  System.IOUtils,
  Data.DB;

type
  TdmDatabase = class(TDataModule)
    fdConnection: TFDConnection;
    fdTransaction: TFDTransaction;
    DriverSqlite: TFDPhysSQLiteDriverLink;
    fdWaitCursor: TFDGUIxWaitCursor;
    procedure DataModuleCreate(Sender: TObject);
  private
    procedure ConfigureConnection;
    procedure CreateTables;
  public
    function GetConnection: TFDConnection;
  end;

var
  dmDatabase: TdmDatabase;

implementation

{%CLASSGROUP 'FMX.Controls.TControl'}

{$R *.dfm}

procedure TdmDatabase.DataModuleCreate(Sender: TObject);
begin
  ConfigureConnection;
  CreateTables;
end;

procedure TdmDatabase.ConfigureConnection;
var
  LPath: string;
begin
  {$IFDEF ANDROID}
  LPath := TPath.Combine(TPath.GetDocumentsPath, 'istighfar.db');
  {$ELSE}
  LPath := TPath.Combine(ExtractFilePath(ParamStr(0)), 'istighfar.db');
  {$ENDIF}

  fdConnection.Params.Clear;
  fdConnection.Params.Add('DriverID=SQLite');
  fdConnection.Params.Add('Database=' + LPath);
  fdConnection.Params.Add('LockingMode=Normal');
  fdConnection.LoginPrompt := False;

  try
    fdConnection.Connected := True;
  except
    on E: Exception do
      // Log error in production
//      Console.WriteLine(E.Message);
  end;
end;

procedure TdmDatabase.CreateTables;
begin
  if not fdConnection.Connected then Exit;

  fdConnection.ExecSQL(
    'CREATE TABLE IF NOT EXISTS Sessions (' +
    'ID INTEGER PRIMARY KEY AUTOINCREMENT, ' +
    'CountValue INTEGER, ' +
    'Target INTEGER, ' +
    'SessionDate DATETIME DEFAULT CURRENT_TIMESTAMP)');
end;

function TdmDatabase.GetConnection: TFDConnection;
begin
  Result := fdConnection;
end;

end.
