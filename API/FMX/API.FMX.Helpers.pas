unit API.FMX.Helpers;

interface

uses
  System.Classes,
  System.Types,
  System.UITypes,
  FMX.Types,
  FMX.Objects,
  FMX.Graphics,
  FMX.Ani;

type

  TBitmapHelper = class helper for FMX.Graphics.TBitmap
    procedure LoadFromResourceName(const aResName: string);
  end;

  TShapeHelper = class helper for TShape
  public
    procedure SetColor(const aColor: TAlphaColor);
    procedure SetGradient(const aColor, aColor1: TAlphaColor; aIsFill: Boolean = True);
    procedure PressEffect(
      AScaleDown: Single = 0.95;
      ADuration: Single = 0.12);
  end;

implementation


{ TBitmapHelper }

procedure TBitmapHelper.LoadFromResourceName(const aResName: string);
var
  LBmpStream: TCustomMemoryStream;
begin
  Self.Clear(TAlphaColors.Null);
  LBmpStream := TResourceStream.Create(HInstance, aResName, RT_RCDATA);
  try
    Self.LoadFromStream(LBmpStream);
  finally
    LBmpStream.Free;
  end;
end;

{ TShapeHelper }

procedure TShapeHelper.PressEffect(
  AScaleDown: Single;
  ADuration: Single);
var
  AnimScaleDown: TFloatAnimation;
  AnimScaleUp: TFloatAnimation;
begin
  Opacity := 0.5;
  // Scale down animation
  AnimScaleDown := TFloatAnimation.Create(Self);
  AnimScaleDown.Parent := Self;
  AnimScaleDown.PropertyName := 'Scale.X';
  AnimScaleDown.StartValue := 1.0;
  AnimScaleDown.StopValue := AScaleDown;
  AnimScaleDown.Duration := ADuration;
  AnimScaleDown.Interpolation := TInterpolationType.Quadratic;
  AnimScaleDown.AutoReverse := False;

  // Scale up animation (will start after scale down)
  AnimScaleUp := TFloatAnimation.Create(Self);
  AnimScaleUp.Parent := Self;
  AnimScaleUp.PropertyName := 'Scale.X';
  AnimScaleUp.StartValue := AScaleDown;
  AnimScaleUp.StopValue := 1.0;
  AnimScaleUp.Duration := ADuration;
  AnimScaleUp.Interpolation := TInterpolationType.Quadratic;
  AnimScaleUp.Delay := ADuration; // Start after scale down finishes

  // Also animate Y scale
  var LAnimY := TFloatAnimation.Create(Self);
  try
    LAnimY.Parent := Self;
    LAnimY.PropertyName := 'Scale.Y';
    LAnimY.StartValue := 1.0;
    LAnimY.StopValue := AScaleDown;
    LAnimY.Duration := ADuration;
    LAnimY.Interpolation := TInterpolationType.Quadratic;
  finally
    LAnimY.Start;
  end;

  var LAnimX := TFloatAnimation.Create(Self);
  try
    LAnimX.Parent := Self;
    LAnimX.PropertyName := 'Scale.Y';
    LAnimX.StartValue := AScaleDown;
    LAnimX.StopValue := 1.0;
    LAnimX.Duration := ADuration;
    LAnimX.Interpolation := TInterpolationType.Quadratic;
    LAnimX.Delay := ADuration;
  finally
    LAnimX.Start;
  end;

  AnimScaleDown.Start;
  AnimScaleUp.Start;

  Opacity := 1;
end;

procedure TShapeHelper.SetColor(const AColor: TAlphaColor);
begin
  Self.Fill.Color := AColor;
end;

procedure TShapeHelper.SetGradient(const aColor, aColor1: TAlphaColor; aIsFill: Boolean);
begin
  if aIsFill then begin
    Self.Fill.Gradient.Color  := aColor;
    Self.Fill.Gradient.Color1 := aColor1;
  end else begin
    Self.Stroke.Gradient.Color  := aColor;
    Self.Stroke.Gradient.Color1 := aColor1;
  end;
end;

end.