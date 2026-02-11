program IstighfarCounter;

{$R *.dres}

uses
  System.StartUpCopy,
  FMX.Forms,
  FMX.Skia,
  FMX.Types,
  System.Classes,
  System.Types,
  System.SysUtils,
  API.bass in 'API\BassLib\API.bass.pas',
  API.BassResMgr in 'API\BassLib\API.BassResMgr.pas',
  API.SoundLib in 'API\BassLib\API.SoundLib.pas',
  API.Interfaces in 'API\API.Interfaces.pas',
  API.Service in 'API\API.Service.pas',
  {$IFDEF ANDROID}
  API.Android.Permissions.Interfaces in 'API\Permissions\API.Android.Permissions.Interfaces.pas',
  API.Android.Permissions in 'API\Permissions\API.Android.Permissions.pas',
  {$ENDIF }
  API.FMX.Helpers in 'API\FMX\API.FMX.Helpers.pas',
  API.Database in 'API\API.Database.pas' {dmDatabase: TDataModule},
  Main.View in 'Main.View.pas' {MainView},
  Layout.Counter in 'View\Layouts\Layout.Counter.pas' {LytCounter: TFrame};

{$R *.res}

procedure RegisterFontFromRCDATA(const aFontResName: string);
var
  LFontStream: TResourceStream;
begin
//  if TResourceStream.FindResource(HInstance, PChar(aFontResName), RT_RCDATA) = 0 then Exit;

  LFontStream := TResourceStream.Create(HInstance, aFontResName, RT_RCDATA);
  try
    TSkDefaultProviders.RegisterTypeface(LFontStream);
  finally
    FreeAndNil(LFontStream);
  end;
end;

begin
  GlobalUseSkia := True;
  ReportMemoryLeaksOnShutdown := True;

  // Register fonts if they exist in resources
  RegisterFontFromRCDATA('DigitalFont');
  RegisterFontFromRCDATA('SegoeFluentIcons');

  Application.Initialize;
  Application.FormFactor.Orientations := [TFormOrientation.Portrait];

  // Create Database Module first
  Application.CreateForm(TdmDatabase, dmDatabase);
  Application.CreateForm(TMainView, MainView);
  Application.Run;
end.

