unit API.Android.Permissions.Interfaces;

interface

uses
  System.SysUtils,
  System.Permissions;

type
  /// <summary>
  ///   Procedure for detailed permission results.
  /// </summary>
  TPermissionsResultProc = TProc<Boolean>;

  iAndroidPermissions = interface
    ['{0C80000B-2F3E-4C99-8012-34567890ABCD}']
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

const
  cCAMERA = 'android.permission.CAMERA';
  cREAD_EXTERNAL_STORAGE = 'android.permission.READ_EXTERNAL_STORAGE';
  cWRITE_EXTERNAL_STORAGE = 'android.permission.WRITE_EXTERNAL_STORAGE';
  cACCESS_COARSE_LOCATION = 'android.permission.ACCESS_COARSE_LOCATION';
  cACCESS_FINE_LOCATION = 'android.permission.ACCESS_FINE_LOCATION';
  cBLUETOOTH = 'android.permission.BLUETOOTH';
  cBLUETOOTH_ADMIN = 'android.permission.BLUETOOTH_ADMIN';
  cBLUETOOTH_SCAN = 'android.permission.BLUETOOTH_SCAN';
  cBLUETOOTH_ADVERTISE = 'android.permission.BLUETOOTH_ADVERTISE';
  cBLUETOOTH_CONNECT = 'android.permission.BLUETOOTH_CONNECT';
  cVIBRATE = 'android.permission.VIBRATE';

implementation

end.