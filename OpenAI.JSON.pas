unit OpenAI.JSON;

interface

uses
  System.Generics.Collections, System.SysUtils, System.JSON, OpenAI.API.Params;

type
  /// Owns an unmodified API object, including fields and item types added by the server.
  TJSONResource = class
  private
    FJSON: TJSONObject;
    FData: TArray<TJSONResource>;
    function GetId: string;
    function GetObject: string;
    function GetStatus: string;
    function GetData: TArray<TJSONResource>;
    function GetHasMore: Boolean;
    function GetFirstId: string;
    function GetLastId: string;
  public
    procedure LoadJSON(const Text: string); virtual;
    function StringValue(const Path: string; const Default: string = ''): string;
    function IntegerValue(const Path: string; Default: Int64 = 0): Int64;
    function BooleanValue(const Path: string; Default: Boolean = False): Boolean;
    function Value(const Path: string): TJSONValue;
    function ToJSON: string;
    destructor Destroy; override;
    /// Borrowed read-only view; use LoadJSON to replace data and invalidate child caches.
    property JSON: TJSONObject read FJSON;
    property Id: string read GetId;
    property &Object: string read GetObject;
    property Status: string read GetStatus;
    /// Items are owned by this resource.
    property Data: TArray<TJSONResource> read GetData;
    property HasMore: Boolean read GetHasMore;
    property FirstId: string read GetFirstId;
    property LastId: string read GetLastId;
    function NextPage: string;
  end;

  TListParams = class(TJSONParam)
    function After(const Value: string): TListParams;
    function Before(const Value: string): TListParams;
    function Page(const Value: string): TListParams;
    function Limit(const Value: Integer): TListParams;
    function Order(const Value: string): TListParams;
  end;

implementation

procedure TJSONResource.LoadJSON(const Text: string);
var
  Parsed: TJSONValue;
  Item: TJSONResource;
begin
  Parsed := TJSONObject.ParseJSONValue(Text);
  if not (Parsed is TJSONObject) then
  begin
    Parsed.Free;
    raise EConvertError.Create('Expected an API JSON object');
  end;
  for Item in FData do
    Item.Free;
  FData := nil;
  FJSON.Free;
  FJSON := TJSONObject(Parsed);
end;

destructor TJSONResource.Destroy;
var
  Item: TJSONResource;
begin
  for Item in FData do
    Item.Free;
  FJSON.Free;
  inherited;
end;

function TJSONResource.Value(const Path: string): TJSONValue;
begin
  Result := nil;
  if Assigned(FJSON) then
    Result := FJSON.FindValue(Path);
end;

function TJSONResource.StringValue(const Path, Default: string): string;
var
  V: TJSONValue;
begin
  V := Value(Path);
  if (V = nil) or (V is TJSONNull) then
    Exit(Default);
  Result := V.Value;
end;

function TJSONResource.IntegerValue(const Path: string; Default: Int64): Int64;
begin
  Result := StrToInt64Def(StringValue(Path), Default);
end;

function TJSONResource.BooleanValue(const Path: string; Default: Boolean): Boolean;
var
  V: TJSONValue;
begin
  V := Value(Path);
  if V is TJSONBool then
    Result := TJSONBool(V).AsBoolean
  else
    Result := Default;
end;

function TJSONResource.GetData: TArray<TJSONResource>;
var
  V: TJSONValue;
  Items: TArray<TJSONResource>;
  Item: TJSONResource;
  I: Integer;
begin
  V := Value('data');
  if (FData = nil) and (V is TJSONArray) then
  begin
    SetLength(Items, TJSONArray(V).Count);
    try
      for I := 0 to High(Items) do
      begin
        Items[I] := TJSONResource.Create;
        Items[I].LoadJSON(TJSONArray(V).Items[I].ToJSON);
      end;
      FData := Items;
      Items := nil;
    finally
      for Item in Items do
        Item.Free;
    end;
  end;
  Result := FData;
end;

function TJSONResource.NextPage: string;
begin
  Result := StringValue('next_page');
end;

function TListParams.Page(const Value: string): TListParams;
begin
  Result := TListParams(Add('page', Value));
end;

function TJSONResource.GetId: string;
begin
  Result := StringValue('id');
end;

function TJSONResource.GetObject: string;
begin
  Result := StringValue('object');
end;

function TJSONResource.GetStatus: string;
begin
  Result := StringValue('status');
end;

function TJSONResource.GetHasMore: Boolean;
begin
  Result := BooleanValue('has_more');
end;

function TJSONResource.GetFirstId: string;
begin
  Result := StringValue('first_id');
end;

function TJSONResource.GetLastId: string;
begin
  Result := StringValue('last_id');
end;

function TJSONResource.ToJSON: string;
begin
  if Assigned(FJSON) then
    Result := FJSON.ToJSON
  else
    Result := '{}';
end;

function TListParams.After(const Value: string): TListParams;
begin
  Result := TListParams(Add('after', Value));
end;

function TListParams.Before(const Value: string): TListParams;
begin
  Result := TListParams(Add('before', Value));
end;

function TListParams.Limit(const Value: Integer): TListParams;
begin
  Result := TListParams(Add('limit', Value));
end;

function TListParams.Order(const Value: string): TListParams;
begin
  Result := TListParams(Add('order', Value));
end;

end.

