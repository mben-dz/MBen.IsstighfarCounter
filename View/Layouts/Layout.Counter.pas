unit Layout.Counter;

interface

uses
  System.SysUtils,
  System.UITypes,
  System.Types,
  System.Classes,
  System.Variants,
  System.Math,
  FMX.Types,
  FMX.Graphics,
  FMX.Controls,
  FMX.Forms,
  FMX.Dialogs,
  FMX.StdCtrls,
  FMX.Objects,
  FMX.Layouts,
  FMX.Effects,
  FMX.Controls.Presentation,
  API.Interfaces,
  API.Service,
  FMX.Platform,
  System.Skia,
  FMX.Skia, API.SoundLib
  {$IFDEF ANDROID}
, API.Android.Permissions.Interfaces
  {$ENDIF};

type
  TLytCounter = class(TFrame)
    rctBackground: TRectangle;
    lytTopBar: TLayout;
    lblGoal: TLabel;
    LytInputs: TLayout;
    PaintBoxInputs: TPaintBox;
    GridPnlBtns: TGridPanelLayout;
    CircleBtn: TCircle;
    CircleBtnRate: TCircle;
    LblRate: TLabel;
    CircleBtnVibrate: TCircle;
    LblBtnVibrate: TLabel;
    CircleBtnTheme: TCircle;
    LblBtnTheme: TLabel;
    CircleBtnReset: TCircle;
    LblReset: TLabel;
    EffectGlowInnerBtnReset: TInnerGlowEffect;
    EffectGlowInnerBtnRate: TInnerGlowEffect;
    EffectGlowInnerBtnVibrate: TInnerGlowEffect;
    EffectGlowInnerBtnTheme: TInnerGlowEffect;
    SKImgBGOutline: TSkAnimatedImage;
    ImgBG: TImage;
    rctScreen: TRectangle;
    seScreenShadow: TShadowEffect;
    skLblCounter: TSkLabel;
    skLblCounterOverly: TSkLabel;
    EffectGlowInnerCounter: TInnerGlowEffect;
    ImgBottom: TImage;

    procedure btnVibrateClick(Sender: TObject);
    procedure crlResetButtonClick(Sender: TObject);
    procedure btnThemeClick(Sender: TObject);
    procedure CircleBtnRateClick(Sender: TObject);
    procedure PaintBoxInputsPaint(Sender: TObject; Canvas: TCanvas);
    procedure PaintBoxInputsMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Single);
    procedure PaintBoxInputsMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Single);
    procedure PaintBoxInputsMouseLeave(Sender: TObject);
  private
    FService: ICounterService;
    FVibrationEnabled,
    FSoundEnabled: Boolean;
    FThemeDark: Boolean;
    FFS: TFormatSettings;
    fSoundClick: TResSoundPlayer;
    fSoundCountClick: TResSoundPlayer;

    // Virtual Button State
    FBtnCenter: TPointF;
    FBtnRadius: Single;
    FIsPressed: Boolean;

    {$IFDEF ANDROID}
    FPerm: iAndroidPermissions;
    function GetPerm: iAndroidPermissions;
    property Permissions: iAndroidPermissions read GetPerm;
    {$ENDIF}

    function GetSoundClick: TResSoundPlayer;
    function GetSoundCountClick: TResSoundPlayer;

    procedure UpdateUI;
    procedure TriggerVibration;
    procedure ApplyTheme;
    procedure DrawVirtualButton(ACanvas: TCanvas; aTheme: TThemeSwitcher = tsDark);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    property SoundClick: TResSoundPlayer read GetSoundClick;
    property SoundCountClick: TResSoundPlayer read GetSoundCountClick;

  end;

implementation

{$R *.fmx}

uses
  API.FMX.Helpers, API.bass
  {$IFDEF ANDROID}
  , Androidapi.JNI.GraphicsContentViewText, Androidapi.JNIBridge,
    Androidapi.JNI.JavaTypes, Androidapi.Helpers, Androidapi.JNI.Os,
    API.Android.Permissions
  {$ENDIF}
  ;

function TLytCounter.GetSoundClick: TResSoundPlayer;
begin
  if not Assigned(fSoundClick) then
    fSoundClick := TResSoundPlayer.Create('ClickedMP3');

  Result := fSoundClick;
end;

function TLytCounter.GetSoundCountClick: TResSoundPlayer;
begin
  if not Assigned(fSoundCountClick) then
    fSoundCountClick := TResSoundPlayer.Create('Count_Click_OGG');

  Result := fSoundCountClick;
end;

constructor TLytCounter.Create(AOwner: TComponent);
begin inherited;

  FService := TCounterService.Create;
  FVibrationEnabled := True;
  FThemeDark := True;
  FIsPressed := False;

  // Initial UI Setup
  skLblCounter.Words[0].Font.Families := 'Digital Dismay';
  skLblCounterOverly.Words[0].Font.Families := 'Digital Dismay';

  FFS := TFormatSettings.Create;
  FFS.ThousandSeparator := ' ';
  FFS.DecimalSeparator  := ',';

  skLblCounter.Text := FormatFloat('00,000', 0, FFS);
  skLblCounterOverly.Text := FormatFloat('#,##0', 0, FFS);

  ApplyTheme;
  UpdateUI;

  {$IFDEF ANDROID}
//  Permissions.VIBRATE.CheckAndRequest;
  Permissions.RequestAllFromManifest;
  {$ENDIF}

  fSoundClick := nil;
end;

procedure TLytCounter.ApplyTheme;
begin
  // Theme logic can be expanded here
  if FThemeDark then begin
    rctBackground.SetGradient($FF201722, $FF1E1A29);

    rctScreen.SetGradient($C858D8D5, $C8A39D56);
    rctScreen.SetGradient($C8000000, $C8000000, False);
    seScreenShadow.ShadowColor := TAlphaColorRec.Aliceblue;
    skLblCounter.Words[0].FontColor := $64254B14;
    skLblCounter.Words[0].Decorations.StrokeColor := $9685956E;
    skLblCounterOverly.Words[0].FontColor := TAlphaColors.Black;
    skLblCounterOverly.Words[0].Decorations.StrokeColor := $FF67FF00;

    CircleBtnTheme.SetGradient($FF3A3E3E, $FF41A3D7);
    CircleBtnTheme.SetGradient($FF53D7F0, $FFBEFBC7, False);
    EffectGlowInnerBtnTheme.GlowColor := $C81CE923;

    CircleBtnVibrate.SetGradient($FF3A3E3E, $FF41A3D7);
    CircleBtnVibrate.SetGradient($FF53D7F0, $FFBEFBC7, False);
    EffectGlowInnerBtnVibrate.GlowColor := $C81CE923;

    CircleBtnRate.SetGradient($FF3A3E3E, $FF41A3D7);
    CircleBtnRate.SetGradient($FF53D7F0, $FFBEFBC7, False);
    EffectGlowInnerBtnRate.GlowColor := $C81CE923;

    CircleBtnReset.SetGradient($DC543877, $DC17093D);
    CircleBtnReset.SetGradient($FF9D77C3, $FF9296D8, False);
    EffectGlowInnerBtnReset.GlowColor := $C81CE923;

    lblGoal.TextSettings.FontColor := TAlphaColors.Ghostwhite;

    ImgBottom.Bitmap.LoadFromResourceName('Chebka_White');
  end
  else begin
    rctBackground.SetGradient($FFC3C8E3, $FFE1D5F7);

    rctScreen.SetGradient($FFD6D0FC, $FF929FEC);
    rctScreen.SetGradient($FF5B29CC, $FF043241, False);
    seScreenShadow.ShadowColor := TAlphaColorRec.Darkblue;
    skLblCounter.Words[0].FontColor := $64C3D6F2;
    skLblCounter.Words[0].Decorations.StrokeColor := $96476771;
    skLblCounterOverly.Words[0].FontColor := $FF1E0BA2;
    skLblCounterOverly.Words[0].Decorations.StrokeColor := $FFCCD1F7;

    CircleBtnTheme.SetGradient($FF523DDF, $FF9C90F0);
    CircleBtnTheme.SetGradient($FF282978, $FF7F3BED, False);
    EffectGlowInnerBtnTheme.GlowColor := TAlphaColorRec.Black;

    CircleBtnVibrate.SetGradient($FF523DDF, $FF9C90F0);
    CircleBtnVibrate.SetGradient($FF282978, $FF7F3BED, False);
    EffectGlowInnerBtnVibrate.GlowColor := TAlphaColorRec.Black;

    CircleBtnRate.SetGradient($FF523DDF, $FF9C90F0);
    CircleBtnRate.SetGradient($FF282978, $FF7F3BED, False);
    EffectGlowInnerBtnRate.GlowColor := TAlphaColorRec.Black;

    CircleBtnReset.SetGradient($FF523DDF, $FF9C90F0);
    CircleBtnReset.SetGradient($FF282978, $FF7F3BED, False);
    EffectGlowInnerBtnReset.GlowColor := TAlphaColorRec.Black;

    lblGoal.TextSettings.FontColor := $FF7F3BED;

    ImgBottom.Bitmap.LoadFromResourceName('Chebka_Black');
  end;

  PaintBoxInputs.Repaint;
end;

procedure TLytCounter.CircleBtnRateClick(Sender: TObject);
begin
  SoundClick.Play;
  CircleBtnRate.PressEffect;
  // Rate logic

end;

procedure TLytCounter.btnVibrateClick(Sender: TObject);
begin
//  FVibrationEnabled := not FVibrationEnabled;
//  if FVibrationEnabled then
//    CircleBtnVibrate.Opacity := 1.0
//  else
//    CircleBtnVibrate.Opacity := 0.5;

  SoundClick.Play;

  case TControl(Sender).Tag of
    0: begin
      FVibrationEnabled := False;
      FSoundEnabled := True;
      LblBtnVibrate.Text := '';
      TControl(Sender).Tag := 1;
    end;
    1: begin
      FSoundEnabled := False;
      LblBtnVibrate.Text := '';
      TControl(Sender).Tag := 2;
    end;
    2: begin
      FVibrationEnabled := True;
      FSoundEnabled := False;
      LblBtnVibrate.Text := '';
      TControl(Sender).Tag := 0;
    end;
  end;
end;

procedure TLytCounter.btnThemeClick(Sender: TObject);
begin
  SoundClick.Play;
  CircleBtnTheme.PressEffect;

  FThemeDark := not FThemeDark;
  ApplyTheme;
end;

procedure TLytCounter.crlResetButtonClick(Sender: TObject);
begin
  CircleBtnReset.PressEffect;
  FService.SaveSession;
  FService.Reset;
  TriggerVibration;
  SoundClick.Play;
  UpdateUI;
end;

// --- Virtual Button Logic ---

procedure TLytCounter.PaintBoxInputsPaint(Sender: TObject; Canvas: TCanvas);
begin
  DrawVirtualButton(Canvas);
end;

destructor TLytCounter.Destroy;
begin
  fSoundClick.Free;
  inherited;
end;

procedure TLytCounter.DrawVirtualButton(ACanvas: TCanvas; aTheme: TThemeSwitcher);
var
  LRect: TRectF;
  LGradient: TGradient;
  LStateRadius: Single;
begin
  // Calculate center and radius based on PaintBox size
  FBtnCenter := PointF(PaintBoxInputs.Width / 2, PaintBoxInputs.Height / 2);
  // Radius is half of the smaller dimension minus some margin
  FBtnRadius := Min(PaintBoxInputs.Width, PaintBoxInputs.Height) / 2 - 10;

  // Adjust radius for press effect (shrink slightly)
  if FIsPressed then
    LStateRadius := FBtnRadius * 0.95
  else
    LStateRadius := FBtnRadius;

  LRect := TRectF.Create(FBtnCenter.X - LStateRadius, FBtnCenter.Y - LStateRadius,
                         FBtnCenter.X + LStateRadius, FBtnCenter.Y + LStateRadius);

  ACanvas.BeginScene;
  try
    // 1. Draw Outer Shadow / Glow
    ACanvas.Fill.Kind := TBrushKind.Solid;
    if FIsPressed then
      ACanvas.Fill.Color := $40000000 // Darker shadow when pressed
    else
      ACanvas.Fill.Color := $60000000;

    ACanvas.FillEllipse(TRectF.Create(LRect.Left + 4, LRect.Top + 6, LRect.Right + 4, LRect.Bottom + 6), 1);

    // 2. Draw Main Button Body (Gradient)
    LGradient := TGradient.Create;
    try
      if FIsPressed then
      begin
        // Darker / Active Gradient
        if FThemeDark then begin
          LGradient.Color := $C8205060;
          LGradient.Color1 := $C84090A0;
        end else begin
          LGradient.Color := $C8402DC4;
          LGradient.Color1 := $DC6B59E7;
        end;
      end
      else
      begin
      // Normal Gradient (Teal/Blueish)
        if FThemeDark then begin
          LGradient.Color := $B430677F;
          LGradient.Color1 := $B465B9BB;
        end else begin
          LGradient.Color := $C8523DDF;
          LGradient.Color1 := $DC9C90F0;
        end;
      end;

      // Radial Gradient for 3D effect
      LGradient.Style := TGradientStyle.Radial;
      LGradient.StartPosition.Point := PointF(0.3, 0.3); // Highlight offset
      LGradient.StopPosition.Point := PointF(1.0, 1.0);

      ACanvas.Fill.Kind := TBrushKind.Gradient;
      ACanvas.Fill.Gradient := LGradient;
      ACanvas.FillEllipse(LRect, 1);
    finally
      LGradient.Free;
    end;

    // 3. Draw Border / Ring
    ACanvas.Stroke.Kind := TBrushKind.Gradient;
    LGradient := TGradient.Create;
    try
      if FThemeDark then begin
        LGradient.Color := $C898C0F6;
        LGradient.Color1 := $C891A0E5;
      end else begin
        LGradient.Color := $FF282978;
        LGradient.Color1 := $FF7F3BED;
      end;
      LGradient.StartPosition.Point := PointF(0, 0);
      LGradient.StopPosition.Point := PointF(0, 1);

      ACanvas.Stroke.Gradient := LGradient;
      ACanvas.Stroke.Thickness := 6;
      ACanvas.DrawEllipse(LRect, 1);
    finally
      LGradient.Free;
    end;

    // 4. Inner Gloss/Highlight (Top)
    if not FIsPressed then
    begin
      ACanvas.Fill.Kind := TBrushKind.Solid;
      ACanvas.Fill.Color := $40FFFFFF; // Semi-transparent white
      ACanvas.FillEllipse(TRectF.Create(LRect.Left + 20, LRect.Top + 10,
                                        LRect.Right - 20, LRect.Top + (LRect.Height / 2)), 0.6);
    end;

  finally
    ACanvas.EndScene;
  end;
end;

procedure TLytCounter.PaintBoxInputsMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Single);
begin
  if Button <> TMouseButton.mbLeft then Exit;

  // Check if click is inside the circular button
  if FBtnCenter.Distance(PointF(X, Y)) <= FBtnRadius then
  begin
    FIsPressed := True;
    // InvalidateRect is better for performance than Repaint if supported properly,
    // but Repaint ensures immediate visual feedback in FMX.
    PaintBoxInputs.Repaint;

    // Logic
    FService.Increment;
    if FVibrationEnabled then TriggerVibration;

    if FSoundEnabled then
      SoundCountClick.Play;

    UpdateUI;
  end;
end;

procedure TLytCounter.PaintBoxInputsMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Single);
begin
  if FIsPressed then
  begin
    FIsPressed := False;
    PaintBoxInputs.Repaint;
  end;
end;

procedure TLytCounter.PaintBoxInputsMouseLeave(Sender: TObject);
begin
  if FIsPressed then
  begin
    FIsPressed := False;
    PaintBoxInputs.Repaint;
  end;
end;


// --- End Virtual Button Logic ---

{$IFDEF ANDROID}
function TLytCounter.GetPerm: iAndroidPermissions;
begin
  if not Assigned(FPerm) then
    FPerm := TAndroidPermissions.New;
  Result := FPerm;
end;
{$ENDIF}

procedure TLytCounter.TriggerVibration;
{$IFDEF ANDROID}
var
  LVib: JVibrator;
{$ENDIF}
begin
{$IFDEF ANDROID}
  if FVibrationEnabled then
  begin
    if not IsPermGranted(cVIBRATE) then Exit;

    LVib := TJVibrator.Wrap((TAndroidHelper.Context.getSystemService(
      TJContext.JavaClass.VIBRATOR_SERVICE) as ILocalObject).GetObjectID);
    if Assigned(LVib) then
      LVib.vibrate(80); // Short, crisp vibration for game-like feel
  end;
{$ENDIF}
end;

procedure TLytCounter.UpdateUI;
begin
  skLblCounterOverly.Text := FormatFloat('#,##0', FService.GetCurrentCount, FFS);
  lblGoal.Text := Format('  Daily Total: %d / 30000', [FService.GetDailyTotal + FService.GetCurrentCount]);
end;

end.
