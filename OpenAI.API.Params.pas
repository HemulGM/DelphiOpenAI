unit OpenAI.API.Params;

interface

uses
  System.Classes, System.JSON, System.SysUtils, System.Types, System.RTTI,
  REST.JsonReflect, REST.Json.Interceptors, System.Generics.Collections;

type
  TJSONInterceptorStringToString = class(TJSONInterceptor)
    constructor Create; reintroduce;
  protected
    RTTI: TRttiContext;
  end;

type
  TJSONParam = class
  private
    FJSON: TJSONObject;
    procedure SetJSON(const Value: TJSONObject);
    function GetCount: Integer;
  public
    constructor Create; virtual;
    destructor Destroy; override;
    function Add(const Key: string; const Value: string): TJSONParam; overload; virtual;
    function Add(const Key: string; const Value: Int64): TJSONParam; overload; virtual;
    function AddNull(const Key: string): TJSONParam;
    /// Copies the nested object, then releases the supplied builder.
    function AddOwned(const Key: string; Value: TJSONParam): TJSONParam;
    function Add(const Key: string; const Value: Integer): TJSONParam; overload; virtual;
    function Add(const Key: string; const Value: Extended): TJSONParam; overload; virtual;
    function Add(const Key: string; const Value: Boolean): TJSONParam; overload; virtual;
    function Add(const Key: string; const Value: TDateTime; Format: string): TJSONParam; overload; virtual;
    function Add(const Key: string; const Value: TJSONValue): TJSONParam; overload; virtual;
    /// Clones Value. Caller retains ownership of the builder.
    function Add(const Key: string; const Value: TJSONParam): TJSONParam; overload; virtual;
    function Add(const Key: string; Value: TArray<string>): TJSONParam; overload; virtual;
    function Add(const Key: string; Value: TArray<Integer>): TJSONParam; overload; virtual;
    function Add(const Key: string; Value: TArray<TArray<Integer>>): TJSONParam; overload; virtual;
    function Add(const Key: string; Value: TArray<Extended>): TJSONParam; overload; virtual;
    function Add(const Key: string; Value: TArray<TJSONValue>): TJSONParam; overload; virtual;
    /// Consumes all builders on success; callers retain them when insertion fails.
    function Add(const Key: string; Value: TArray<TJSONParam>): TJSONParam; overload; virtual;
    function DetachJSON: TJSONObject;
    function GetOrCreateObject(const Name: string): TJSONObject;
    function GetOrCreate<T: TJSONValue, constructor>(const Name: string): T;
    procedure Delete(const Key: string); virtual;
    procedure Clear; virtual;
    property Count: Integer read GetCount;
    property JSON: TJSONObject read FJSON write SetJSON;
    function ToJsonString(FreeObject: Boolean = False): string; virtual;
    function ToStringPairs: TArray<TPair<string, string>>;
    function ToStream: TStringStream;
  end;

const
  DATE_FORMAT = 'YYYY-MM-DD';
  TIME_FORMAT = 'HH:NN:SS';
  DATE_TIME_FORMAT = DATE_FORMAT + ' ' + TIME_FORMAT;

implementation

uses
  System.DateUtils;

function JSONContains(Root, Value: TJSONValue): Boolean;
begin
  if Root = Value then
    Exit(True);
  if Root is TJSONObject then
    for var Pair in TJSONObject(Root) do
      if JSONContains(Pair.JsonValue, Value) then
        Exit(True);
  if Root is TJSONArray then
    for var Item in TJSONArray(Root) do
      if JSONContains(Item, Value) then
        Exit(True);
  Result := False;
end;

function JSONOverlaps(Left, Right: TJSONValue): Boolean;
begin
  if (Left = nil) or (Right = nil) then
    Exit(False);
  if JSONContains(Left, Right) then
    Exit(True);
  if Right is TJSONObject then
    for var Pair in TJSONObject(Right) do
      if JSONOverlaps(Left, Pair.JsonValue) then
        Exit(True);
  if Right is TJSONArray then
    for var Item in TJSONArray(Right) do
      if JSONOverlaps(Left, Item) then
        Exit(True);
  Result := False;
end;

{ TJSONInterceptorStringToString }

constructor TJSONInterceptorStringToString.Create;
begin
  ConverterType := ctString;
  ReverterType := rtString;
end;

{ TJSONParam }

function TJSONParam.Add(const Key, Value: string): TJSONParam;
begin
  Delete(Key);
  FJSON.AddPair(Key, Value);
  Result := Self;
end;

function TJSONParam.Add(const Key: string; const Value: TJSONValue): TJSONParam;
begin
  if Value = nil then
    raise EArgumentNilException.Create('Value');
  if FJSON.GetValue(Key) = Value then
    Exit(Self);
  if JSONOverlaps(FJSON, Value) then
    raise EArgumentException.Create('JSON value already belongs to this builder; pass a clone');
  Delete(Key);
  FJSON.AddPair(Key, Value);
  Result := Self;
end;

function TJSONParam.Add(const Key: string; const Value: TJSONParam): TJSONParam;
begin
  if (Value = nil) or (Value.JSON = nil) then
    raise EArgumentNilException.Create('Value');
  Add(Key, TJSONValue(Value.JSON.Clone));
  Result := Self;
end;

function TJSONParam.Add(const Key: string; const Value: TDateTime; Format: string): TJSONParam;
begin
  if Format.IsEmpty then
    Format := DATE_TIME_FORMAT;
  Add(Key, FormatDateTime(Format, System.DateUtils.TTimeZone.local.ToUniversalTime(Value)));
  Result := Self;
end;

function TJSONParam.Add(const Key: string; const Value: Boolean): TJSONParam;
begin
  Add(Key, TJSONBool.Create(Value));
  Result := Self;
end;

function TJSONParam.AddNull(const Key: string): TJSONParam;
begin
  Result := Add(Key, TJSONNull.Create);
end;

function TJSONParam.AddOwned(const Key: string; Value: TJSONParam): TJSONParam;
begin
  if Value = Self then
    raise EArgumentException.Create('A builder cannot consume itself');
  try
    Result := Add(Key, Value);
  finally
    Value.Free;
  end;
end;

function TJSONParam.Add(const Key: string; const Value: Int64): TJSONParam;
begin
  Result := Add(Key, TJSONNumber.Create(Value));
end;

function TJSONParam.Add(const Key: string; const Value: Integer): TJSONParam;
begin
  Add(Key, TJSONNumber.Create(Value));
  Result := Self;
end;

function TJSONParam.Add(const Key: string; const Value: Extended): TJSONParam;
begin
  Add(Key, TJSONNumber.Create(Value));
  Result := Self;
end;

function TJSONParam.Add(const Key: string; Value: TArray<TJSONValue>): TJSONParam;
var
  JArr: TJSONArray;
  I, J: Integer;
begin
  for I := 0 to High(Value) do
  begin
    if Value[I] = nil then
      raise EArgumentNilException.Create('Array value');
    if JSONOverlaps(FJSON, Value[I]) then
      raise EArgumentException.Create('JSON array value already belongs to this builder');
    for J := 0 to I - 1 do
      if JSONOverlaps(Value[I], Value[J]) then
        raise EArgumentException.Create('JSON array values overlap ownership');
  end;
  JArr := TJSONArray.Create;
  try
    for var Item in Value do
      JArr.AddElement(Item);
    Result := Add(Key, JArr);
  except
    JArr.Free;
    raise;
  end;
end;

function TJSONParam.Add(const Key: string; Value: TArray<TJSONParam>): TJSONParam;
var
  JArr: TJSONArray;
  Item: TJSONParam;
  I, J: Integer;
begin
  // Transfer builder ownership only after successful insertion.
  for I := 0 to High(Value) do
  begin
    if Value[I] = Self then
      raise EArgumentException.Create('A builder array cannot consume its parent');
    if (Value[I] = nil) or (Value[I].JSON = nil) then
      raise EArgumentException.Create('Missing JSON array builder');
    for J := 0 to I - 1 do
      if Value[I] = Value[J] then
        raise EArgumentException.Create('Duplicate owned JSON array builder');
  end;
  JArr := TJSONArray.Create;
  try
    for Item in Value do
      JArr.AddElement(Item.JSON.Clone as TJSONValue);
    Result := Add(Key, JArr);
  except
    JArr.Free;
    raise;
  end;
  for Item in Value do
    Item.Free;
end;

function TJSONParam.Add(const Key: string; Value: TArray<TArray<Integer>>): TJSONParam;
var
  JArr, JArrInner: TJSONArray;
  InnerItem: Integer;
  Item: TArray<Integer>;
begin
  JArr := TJSONArray.Create;
  for Item in Value do
  begin
    JArrInner := TJSONArray.Create;
    for InnerItem in Item do
      JArrInner.Add(InnerItem);
    JArr.Add(JArrInner);
  end;

  Add(Key, JArr);
  Result := Self;
end;

function TJSONParam.Add(const Key: string; Value: TArray<Extended>): TJSONParam;
var
  JArr: TJSONArray;
  Item: Extended;
begin
  JArr := TJSONArray.Create;
  for Item in Value do
    JArr.Add(Item);

  Add(Key, JArr);
  Result := Self;
end;

function TJSONParam.Add(const Key: string; Value: TArray<Integer>): TJSONParam;
var
  JArr: TJSONArray;
  Item: Integer;
begin
  JArr := TJSONArray.Create;
  for Item in Value do
    JArr.Add(Item);

  Add(Key, JArr);
  Result := Self;
end;

function TJSONParam.Add(const Key: string; Value: TArray<string>): TJSONParam;
var
  JArr: TJSONArray;
  Item: string;
begin
  JArr := TJSONArray.Create;
  for Item in Value do
    JArr.Add(Item);

  Add(Key, JArr);
  Result := Self;
end;

procedure TJSONParam.Clear;
begin
  FJSON.Free;
  FJSON := TJSONObject.Create;
end;

constructor TJSONParam.Create;
begin
  FJSON := TJSONObject.Create;
end;

procedure TJSONParam.Delete(const Key: string);
var
  Item: TJSONPair;
begin
  Item := FJSON.RemovePair(Key);
  if Assigned(Item) then
    Item.Free;
end;

destructor TJSONParam.Destroy;
begin
  if Assigned(FJSON) then
    FJSON.Free;
  inherited;
end;

function TJSONParam.GetCount: Integer;
begin
  Result := FJSON.Count;
end;

function TJSONParam.GetOrCreate<T>(const Name: string): T;
begin
  if not FJSON.TryGetValue<T>(Name, Result) then
  begin
    if FJSON.GetValue(Name) <> nil then
      raise EConvertError.CreateFmt('JSON field %s has an incompatible type', [Name]);
    Result := T.Create;
    FJSON.AddPair(Name, Result);
  end;
end;

function TJSONParam.GetOrCreateObject(const Name: string): TJSONObject;
begin
  Result := GetOrCreate<TJSONObject>(Name);
end;

function TJSONParam.DetachJSON: TJSONObject;
begin
  Result := FJSON;
  FJSON := nil;
end;

procedure TJSONParam.SetJSON(const Value: TJSONObject);
begin
  if FJSON <> Value then
  begin
    if (Value <> nil) and JSONOverlaps(FJSON, Value) then
      raise EArgumentException.Create('Cannot adopt a child of the current JSON object; pass a clone');
    FJSON.Free;
    FJSON := Value;
  end;
end;

function TJSONParam.ToJsonString(FreeObject: Boolean): string;
begin
  Result := FJSON.ToJSON;
  if FreeObject then
    Free;
end;

function TJSONParam.ToStream: TStringStream;
begin
  Result := TStringStream.Create('', TEncoding.UTF8);
  try
    Result.WriteString(ToJsonString);
    Result.Position := 0;
  except
    Result.Free;
    raise;
  end;
end;

function QueryValue(Value: TJSONValue): string;
begin
  if Value is TJSONString then
    Result := Value.Value
  else
    Result := Value.ToJSON;
end;

function TJSONParam.ToStringPairs: TArray<TPair<string, string>>;

  procedure Append(const Name: string; Value: TJSONValue);
  var
    Pair: TJSONPair;
    Item: TJSONValue;
  begin
    if Value is TJSONObject then
      for Pair in TJSONObject(Value) do
        Append(Name + '[' + Pair.JsonString.Value + ']', Pair.JsonValue)
    else if Value is TJSONArray then
      for Item in TJSONArray(Value) do
        Append(Name + '[]', Item)
    else if not (Value is TJSONNull) then
      Result := Result + [TPair<string, string>.Create(Name, QueryValue(Value))];
  end;

var
  Pair: TJSONPair;
begin
  Result := nil;
  for Pair in FJSON do
    Append(Pair.JsonString.Value, Pair.JsonValue);
end;

end.

