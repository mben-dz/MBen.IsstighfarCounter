unit API.Android.Permissions;

interface

uses
  System.Classes,
  System.SysUtils,
  System.Types,
  System.UITypes,
  System.Permissions,
  System.Generics.Collections,
  FMX.DialogService,
  Androidapi.Jni,
  Androidapi.Helpers,
  Androidapi.JNIBridge,
  Androidapi.JNI.GraphicsContentViewText,
  Androidapi.JNI.Os,
  Androidapi.JNI.JavaTypes,
  API.Android.Permissions.Interfaces;

type
  TcProc<T> = reference to procedure (const aArg: T);

  /// <summary>
  ///   Procedure for internal logging.
  /// </summary>
  TLoggerProc = TcProc<string>;

  TAndroidPermissions = class(TInterfacedObject, iAndroidPermissions)
  private
    class var
    FManifestPermissions: TStringDynArray;
    const
    PERMISSION_PREFIX = 'android.permission.';
  private
    FPermissionList: TList<string>;
    FNotInManifest: TList<string>;
    FToRequest: TList<string>;
    FPermissions: TArray<string>;
    FOnRequestPermsResult: TPermissionsResultProc;

    FLogger: TLoggerProc;

    procedure Log(const aLogMsg: string);
    function AddPerm(const aPermission: string): iAndroidPermissions;
    class function GetPermissionName(const aFullPermissionName: string): string; static; inline;

    // Manifest verification
    class function GetPermissionsFromManifest: TStringDynArray; static;
    class function IsPermissionInManifest(const aPermission: string): Boolean; static; inline;

    // Callbacks for PermissionsService
    procedure DoPermissionRequestResult(
      Sender: TObject;
      const APermissions: TClassicStringDynArray;
      const AGrantResults: TClassicPermissionStatusDynArray);

    procedure DoDisplayRationale(
      Sender: TObject;
      const APermissions: TClassicStringDynArray;
      const APostRationaleProc: TProc);

  public
    class constructor Create;
    constructor Create;
    destructor Destroy; override;
    class function New: iAndroidPermissions;
    function SetLogger(const aLogger: TLoggerProc): iAndroidPermissions;

    function CAMERA: iAndroidPermissions;
    function READ_EXTERNAL_STORAGE: iAndroidPermissions;
    function WRITE_EXTERNAL_STORAGE: iAndroidPermissions;
    function ACCESS_COARSE_LOCATION: iAndroidPermissions;
    function ACCESS_FINE_LOCATION: iAndroidPermissions;
    function BLUETOOTH: iAndroidPermissions;
    function BLUETOOTH_ADMIN: iAndroidPermissions;
    function BLUETOOTH_SCAN: iAndroidPermissions;
    function BLUETOOTH_ADVERTISE: iAndroidPermissions;
    function BLUETOOTH_CONNECT: iAndroidPermissions;
    function VIBRATE: iAndroidPermissions;

    procedure CheckAndRequest(const aOnRequestPermsResult: TPermissionsResultProc = nil);
    procedure RequestAllFromManifest(const aOnRequestPermsResult: TPermissionsResultProc = nil);
  end;

function IsPermGranted(const aPermission: string): Boolean;

implementation

function IsPermGranted(const aPermission: string): Boolean;
var
  LMsg, LPermName: string;
begin
  Result := False;

  LPermName := TAndroidPermissions.GetPermissionName(aPermission);
  LMsg :=
  '''
   ⚠ INCOMPLETE: Permission [%s] is missed from manifest !
   Required manifest declarations:
   └─> <uses-permission android:name="%s" />
  ''';

  if TAndroidPermissions.IsPermissionInManifest(aPermission) then
    Result := PermissionsService.IsPermissionGranted(aPermission)
    else
    TDialogService.ShowMessage(Format(LMsg, [LPermName, aPermission]),
    procedure(const AResult: TModalResult)
    begin

    end);
end;

{ TAndroidPermissions }

class function TAndroidPermissions.GetPermissionsFromManifest: TStringDynArray;
var
  LPackageManager: JPackageManager;
  LPackageInfo: JPackageInfo;
  LPermissions: TList<string>;
  I: Integer;
begin
  try
    LPackageManager := TAndroidHelper.Context.getPackageManager;
    LPackageInfo    := LPackageManager.getPackageInfo(
      TAndroidHelper.Context.getPackageName, TJPackageManager.JavaClass.GET_PERMISSIONS);

    LPermissions := TList<string>.Create;
    try
      if Assigned(LPackageInfo.requestedPermissions) then
      begin
        for I := 0 to LPackageInfo.requestedPermissions.Length - 1 do
          LPermissions.Add(JStringToString(LPackageInfo.requestedPermissions.Items[I]));
      end;
      Result := LPermissions.ToArray;
    finally
      LPermissions.Free;
    end;
  except
    SetLength(Result, 0);
  end;
end;

class function TAndroidPermissions.IsPermissionInManifest(
  const aPermission: string): Boolean;
var
  I: Integer;
begin
  Result := False;

  for I := 0 to High(FManifestPermissions) do
  begin
    if FManifestPermissions[I] = aPermission then
    begin
      Result := True;
      Exit;
    end;
  end;
end;

class constructor TAndroidPermissions.Create;
begin
  FManifestPermissions := GetPermissionsFromManifest;
end;

constructor TAndroidPermissions.Create;
begin
  FPermissionList := TList<string>.Create;
  FNotInManifest  := TList<string>.Create;
  FToRequest      := TList<string>.Create;
  FPermissions    := [];
end;

class function TAndroidPermissions.New: iAndroidPermissions;
begin
  Result := TAndroidPermissions.Create;
end;

destructor TAndroidPermissions.Destroy;
begin
  FPermissionList.Free;
  FNotInManifest.Free;
  FToRequest.Free;
  inherited;
end;

function TAndroidPermissions.AddPerm(
  const aPermission: string): iAndroidPermissions;
begin
  if not FPermissionList.Contains(aPermission) then begin
    FPermissionList.Add(aPermission);
    FPermissions := [];
    FPermissions := FPermissionList.ToArray;
  end;

  Result := Self;
end;

function TAndroidPermissions.SetLogger(
  const aLogger: TLoggerProc): iAndroidPermissions;
begin
  FLogger := aLogger;
  Result := Self;
end;

procedure TAndroidPermissions.Log(const aLogMsg: string);
begin
  if Assigned(FLogger) then
    FLogger(aLogMsg);
end;

class function TAndroidPermissions.GetPermissionName(
  const aFullPermissionName: string): string;
begin
  // Remove 'android.permission.' prefix for cleaner logging
  if aFullPermissionName.StartsWith(PERMISSION_PREFIX) then
    Result := aFullPermissionName.Substring(Length(PERMISSION_PREFIX))
  else
    Result := aFullPermissionName;
end;

procedure TAndroidPermissions.DoPermissionRequestResult(Sender: TObject;
  const APermissions: TClassicStringDynArray;
  const AGrantResults: TClassicPermissionStatusDynArray);
var
  LIndex: Integer;
  LResult: TPermissionStatus;
  LPerm, LPermName: string;
  LAllGranted: Boolean;
begin
  LAllGranted := True;

  for LIndex := 0 to Length(APermissions) - 1 do
  begin
    LPerm     := APermissions[LIndex];
    LPermName := GetPermissionName(LPerm);
    LResult   := AGrantResults[LIndex];

    case LResult of
      TPermissionStatus.Granted: begin
        Log('  ✓ GRANTED: ' + LPermName);
      end;
      TPermissionStatus.Denied: begin
        Log('  ✗ DENIED: ' + LPermName);
        Log('     └─ Reason: User rejected permission');

        LAllGranted := False;
      end;
    end;
  end;

  TThread.Queue(nil, procedure begin
    if Assigned(FOnRequestPermsResult) then begin
      FOnRequestPermsResult(LAllGranted);
    end;
  end);
end;

procedure TAndroidPermissions.DoDisplayRationale(Sender: TObject;
  const APermissions: TClassicStringDynArray;
  const APostRationaleProc: TProc);

begin
  if Assigned(APostRationaleProc) then
    APostRationaleProc;
end;

procedure TAndroidPermissions.CheckAndRequest(const aOnRequestPermsResult: TPermissionsResultProc);
var
  LPerm, LPermName: string;
  I: Integer;
  LTempList: TList<string>;
begin
  FNotInManifest.Clear;

  if FPermissionList.Count = 0 then
    Log('  ⚠ No permissions in list to check.');

  for LPerm in FPermissionList do
  begin
    LPermName := GetPermissionName(LPerm);

    // Check if permission is in manifest
    if not IsPermissionInManifest(LPerm) then
    begin
      Log('  ⚠ NOT_IN_MANIFEST: ' + LPermName);
      Log('     └─ Action: Add to AndroidManifest.xml');
      FNotInManifest.Add(LPerm);
    end
    // Check if already granted
    else if IsPermGranted(LPerm) then
    begin
      Log('  ✓ GRANTED: ' + LPermName);
    end
    // Permission needs to be requested
    else
    begin
      Log('  ⏳ PENDING: ' + LPermName);
      Log('     └─ Status: Will request from system');
      FToRequest.Add(LPerm);
    end;
  end;

  // If nothing to request, call callback immediately
  if FToRequest.Count = 0 then
  begin
    if FNotInManifest.Count > 0 then
    begin
      Log('⚠ INCOMPLETE: Some permissions missing from manifest.');
      Log('');
      Log('Required manifest declarations:');
      for LPerm in FNotInManifest do
        Log('  <uses-permission android:name="' + LPerm + '" />');
    end
    else
    begin
      Log('✓ SUCCESS: All permissions are either granted or not required.');
    end;
    Log('');

    Exit;
  end;

  // Reorder FToRequest to match manifest order..
  LTempList := TList<string>.Create;
  try
    for LPerm in FManifestPermissions do
    begin
      for I := 0 to FToRequest.Count - 1 do
      begin
        if LPerm = FToRequest[I] then
        begin
          LTempList.Add(LPerm);
          Break;
        end;
      end;
    end;

    FToRequest.Clear;
    FToRequest.AddRange(LTempList);
  finally
    LTempList.Free;
  end;

  PermissionsService.RequestPermissions(FToRequest.ToArray,
  DoPermissionRequestResult, DoDisplayRationale);

end;

function TAndroidPermissions.CAMERA: iAndroidPermissions; begin AddPerm(cCAMERA); end;
function TAndroidPermissions.READ_EXTERNAL_STORAGE: iAndroidPermissions; begin AddPerm(cREAD_EXTERNAL_STORAGE); end;
procedure TAndroidPermissions.RequestAllFromManifest(
  const aOnRequestPermsResult: TPermissionsResultProc);
var
  LPerm: string;
  LToRequest: TList<string>;
begin
  LToRequest := TList<string>.Create;
  try
    for LPerm in FManifestPermissions do begin
      if not PermissionsService.IsPermissionGranted(LPerm) then begin
        if not LToRequest.Contains(LPerm) then
          LToRequest.Add(LPerm);
      end;
    end;
    PermissionsService.RequestPermissions(LToRequest.ToArray,
    DoPermissionRequestResult, DoDisplayRationale);

  finally
    LToRequest.Free;
  end;
end;

function TAndroidPermissions.WRITE_EXTERNAL_STORAGE: iAndroidPermissions; begin AddPerm(cWRITE_EXTERNAL_STORAGE); end;
function TAndroidPermissions.ACCESS_COARSE_LOCATION: iAndroidPermissions; begin AddPerm(cACCESS_COARSE_LOCATION); end;
function TAndroidPermissions.ACCESS_FINE_LOCATION: iAndroidPermissions; begin AddPerm(cACCESS_FINE_LOCATION); end;
function TAndroidPermissions.BLUETOOTH: iAndroidPermissions; begin AddPerm(cBLUETOOTH); end;
function TAndroidPermissions.BLUETOOTH_ADMIN: iAndroidPermissions; begin AddPerm(cBLUETOOTH_ADMIN); end;
function TAndroidPermissions.BLUETOOTH_SCAN: iAndroidPermissions; begin AddPerm(cBLUETOOTH_SCAN); end;
function TAndroidPermissions.BLUETOOTH_ADVERTISE: iAndroidPermissions; begin AddPerm(cBLUETOOTH_ADVERTISE); end;
function TAndroidPermissions.BLUETOOTH_CONNECT: iAndroidPermissions; begin AddPerm(cBLUETOOTH_CONNECT); end;
function TAndroidPermissions.VIBRATE: iAndroidPermissions; begin AddPerm(cVIBRATE); end;

end.
