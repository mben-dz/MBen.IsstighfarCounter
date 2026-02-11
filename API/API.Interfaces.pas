unit API.Interfaces;

interface

type
  // Model Entity
  TIsighfarSession = record
    ID: Integer;
    Count: Integer;
    Target: Integer;
    Date: TDateTime;
  end;

  // Service Interface
  ICounterService = interface
    ['{A1B2C3D4-E5F6-4789-8012-34567890ABCD}']
    function GetCurrentCount: Integer;
    function SetCurrentCount(const aValue: Integer): ICounterService;
    function Increment: Integer;
    function Reset: ICounterService;
    function SaveSession: Boolean;
    function GetDailyTotal: Integer;
  end;

implementation

end.