unit OpenAI.Chat.Functions.Samples;

interface

uses
  System.SysUtils, OpenAI.Chat.Functions;

type
  TChatFunctionWeather = class(TChatFunction)
  protected
    function GetDescription: string; override;
    function GetName: string; override;
    function GetParameters: string; override;
  public
    constructor Create; override;
    function Execute(const Args: string): string; override;
  end;

implementation

uses
  System.JSON, OpenAI.API.Params;

{ TChatFunctionWeather }

constructor TChatFunctionWeather.Create;
begin
  inherited;
end;

function TChatFunctionWeather.Execute(const Args: string): string;
var
  JSON: TJSONObject;
  Location: string;
  UnitKind: string;
begin
  Result := '';
  Location := '';
  UnitKind := '';
  // Parse arguments
  try
    JSON := TJSONObject.ParseJSONValue(Args) as TJSONObject;
    if Assigned(JSON) then
    try
      Location := JSON.GetValue('location', '');
      UnitKind := JSON.GetValue('unit', '');
    finally
      JSON.Free;
    end;
  except
    Location := '';
  end;
  // Invalid arguments
  if Location.IsEmpty then
    Exit;

  // Generate the function result with the same builder used for requests.
  Result := TJSONParam.Create.Add('location', Location).Add('unit', UnitKind)
    .Add('temperature', 72).Add('forecast', TArray<string>.Create('sunny', 'windy')).ToJsonString(True);
end;

function TChatFunctionWeather.GetDescription: string;
begin
  Result := 'Get the current weather in a given location';
end;

function TChatFunctionWeather.GetName: string;
begin
  Result := 'get_current_weather';
end;

function TChatFunctionWeather.GetParameters: string;
begin
  Result := TJSONParam.Create.Add('type', 'object')
    .AddOwned('properties', TJSONParam.Create
      .AddOwned('location', TJSONParam.Create.Add('type', 'string')
      .Add('description', 'The city and state, e.g. San Francisco, CA'))
      .AddOwned('unit', TJSONParam.Create.Add('type', 'string')
        .Add('enum', TArray<string>.Create('celsius', 'fahrenheit'))))
    .Add('required', TArray<string>.Create('location')).ToJsonString(True);
end;

end.

