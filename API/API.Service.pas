unit API.Service;

interface

uses
  API.Interfaces,
  API.Database,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  System.SysUtils,
  Data.DB,
  API.SoundLib;

type
  TThemeSwitcher = (tsDark, tsLight);

  TCounterService = class(TInterfacedObject, ICounterService)
  private
    FCurrentCount: Integer;
    FConnection: TFDConnection;
    fSoundBeepAlert: TResSoundPlayer;
    function GetSoundBeepAlert: TResSoundPlayer;
    property SoundBeepAlert: TResSoundPlayer read GetSoundBeepAlert;
  public
    constructor Create;
    function GetCurrentCount: Integer;
    function SetCurrentCount(const aValue: Integer): ICounterService;
    function Increment: Integer;
    function Reset: ICounterService;
    function SaveSession: Boolean;
    function GetDailyTotal: Integer;
  end;

implementation
uses
  API.bass;

function TCounterService.GetSoundBeepAlert: TResSoundPlayer;
begin
  if not Assigned(fSoundBeepAlert) then
    fSoundBeepAlert := TResSoundPlayer.Create('Beep_Alert_OGG');

  Result := fSoundBeepAlert;
end;

constructor TCounterService.Create;
begin
  FConnection := dmDatabase.GetConnection;
  FCurrentCount := 0;
end;

function TCounterService.GetCurrentCount: Integer;
begin
  Result := FCurrentCount;
end;

function TCounterService.SetCurrentCount(const aValue: Integer): ICounterService;
begin
  FCurrentCount := aValue;
  Result := Self;
end;

function TCounterService.Increment: Integer;
begin
  Inc(FCurrentCount);
  Result := FCurrentCount;

  if (FCurrentCount > 0) and (FCurrentCount mod 100 = 0) then
    SoundBeepAlert.Play;
end;

function TCounterService.Reset: ICounterService;
begin
  FCurrentCount := 0;
  Result := Self;
end;

function TCounterService.SaveSession: Boolean;
var
  LQuery: TFDQuery;
begin
  Result := False;
  if FCurrentCount = 0 then Exit;

  FConnection.StartTransaction;
  LQuery := TFDQuery.Create(nil);
  try
    try
      LQuery.Connection := FConnection;
      LQuery.SQL.Text := 'INSERT INTO Sessions (CountValue, Target, SessionDate) VALUES (:Count, :Target, :Date)';
      LQuery.ParamByName('Count').AsInteger := FCurrentCount;
      LQuery.ParamByName('Target').AsInteger := 30000; // Daily Goal
      LQuery.ParamByName('Date').AsDateTime := Now;
      LQuery.ExecSQL;
      FConnection.Commit;
      Result := True;
    except
      FConnection.Rollback;
      raise;
    end;
  finally
    LQuery.Free;
  end;
end;

function TCounterService.GetDailyTotal: Integer;
var
  LQuery: TFDQuery;
begin
  Result := 0;
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConnection;
    LQuery.SQL.Text := 'SELECT SUM(CountValue) as Total FROM Sessions WHERE date(SessionDate) = date(''now'')';
    LQuery.Open;
    if not LQuery.FieldByName('Total').IsNull then
      Result := LQuery.FieldByName('Total').AsInteger;
  finally
    LQuery.Free;
  end;
end;

end.