unit Main.View;

interface

uses
  System.SysUtils,
  System.Types,
  System.UITypes,
  System.Classes,
  System.Variants,
  FMX.Types,
  FMX.Controls,
  FMX.Forms,
  FMX.Graphics,
  FMX.Dialogs,
  FMX.Layouts,
  Layout.Counter;

type
  TMainView = class(TForm)
    lytContainer: TLayout;
    procedure FormCreate(Sender: TObject);
  private
    FLytCounter: TLytCounter;
  public
    { Public declarations }
  end;

var
  MainView: TMainView;

implementation

{$R *.fmx}

procedure TMainView.FormCreate(Sender: TObject);
begin
  // Embed the Counter Layout
  FLytCounter := TLytCounter.Create(Self);
  FLytCounter.Parent := lytContainer;
  FLytCounter.Align := TAlignLayout.Client;
end;

end.
