unit OpenAI.Responses;

interface

uses
  System.Generics.Collections, System.SysUtils, System.JSON, OpenAI.API,
  OpenAI.API.Params, OpenAI.JSON, OpenAI.Streams, OpenAI.WebSocket;

type
  TResponseParams = class(TJSONParam)
  public
    function Model(const Value: string): TResponseParams;
    function Input(const Value: string): TResponseParams; overload;
    function Input(const Value: TArray<TJSONParam>): TResponseParams; overload;
    function ToolChoice(const Value: TJSONParam): TResponseParams; overload;
    function Instructions(const Value: string): TResponseParams;
    function MaxOutputTokens(const Value: Integer): TResponseParams;
    function PreviousResponseId(const Value: string): TResponseParams;
    function Conversation(const Value: string): TResponseParams;
    function Background(const Value: Boolean): TResponseParams;
    function Store(const Value: Boolean): TResponseParams;
    function Stream(const Value: Boolean): TResponseParams;
    function Include(const Value: TArray<string>): TResponseParams;
    function Metadata(const Value: TJSONParam): TResponseParams;
    function Reasoning(const Value: TJSONParam): TResponseParams;
    function Text(const Value: TJSONParam): TResponseParams;
    function Tools(const Value: TArray<TJSONParam>): TResponseParams;
    function ToolChoice(const Value: string): TResponseParams; overload;
    function ParallelToolCalls(const Value: Boolean): TResponseParams;
    function MaxToolCalls(const Value: Integer): TResponseParams;
    function Temperature(const Value: Single): TResponseParams;
    function TopP(const Value: Single): TResponseParams;
    function TopLogprobs(const Value: Integer): TResponseParams;
    function ServiceTier(const Value: string): TResponseParams;
    function SafetyIdentifier(const Value: string): TResponseParams;
    function PromptCacheKey(const Value: string): TResponseParams;
    function PromptCacheOptions(const Value: TJSONParam): TResponseParams;
    function ContextManagement(const Value: TArray<TJSONParam>): TResponseParams;
    function Moderation(const Value: TJSONParam): TResponseParams;
    function Truncation(const Value: string): TResponseParams;
    function StreamOptions(const Value: TJSONParam): TResponseParams;
    function Prompt(const Value: TJSONParam): TResponseParams;
  end;

  TResponseItem = class(TJSONParam)
  public
    function ItemType(const Value: string): TResponseItem;
    function Role(const Value: string): TResponseItem;
    function Content(const Value: TArray<TJSONParam>): TResponseItem;
    function Text(const Value: string): TResponseItem;
    function ImageUrl(const Value: string): TResponseItem;
    function FileId(const Value: string): TResponseItem;
    function FileData(const Value: string): TResponseItem;
    function Filename(const Value: string): TResponseItem;
    function Detail(const Value: string): TResponseItem;
    function CallId(const Value: string): TResponseItem;
    function Output(const Value: string): TResponseItem;
    function Phase(const Value: string): TResponseItem;
    function EncryptedContent(const Value: string): TResponseItem;
    function Id(const Value: string): TResponseItem;
    function Name(const Value: string): TResponseItem;
    function Arguments(const Value: string): TResponseItem;
    function Input(const Value: string): TResponseItem;
    function Status(const Value: string): TResponseItem;
  end;

  TResponseReasoningParams = class(TJSONParam)
  public
    function Effort(const Value: string): TResponseReasoningParams;
    function Mode(const Value: string): TResponseReasoningParams;
    function Context(const Value: string): TResponseReasoningParams;
    function Summary(const Value: string): TResponseReasoningParams;
  end;

  TResponseToolParams = class(TJSONParam)
  public
    function ToolType(const Value: string): TResponseToolParams;
    function Name(const Value: string): TResponseToolParams;
    function Description(const Value: string): TResponseToolParams;
    function Parameters(const Value: TJSONValue): TResponseToolParams;
    function strict(const Value: Boolean): TResponseToolParams;
    function Async(const Value: Boolean): TResponseToolParams;
    function VectorStoreIds(const Value: TArray<string>): TResponseToolParams;
    function ServerLabel(const Value: string): TResponseToolParams;
    function ServerUrl(const Value: string): TResponseToolParams;
    function RequireApproval(const Value: string): TResponseToolParams;
    function AllowedTools(const Value: TArray<string>): TResponseToolParams;
    function Model(const Value: string): TResponseToolParams;
  end;

  TResponse = class(TJSONResource)
  private
    FOutput: TArray<TJSONResource>;
    function GetOutput: TArray<TJSONResource>;
    function GetOutputText: string;
    function GetInputTokens: Int64;
    function GetOutputTokens: Int64;
    function GetTotalTokens: Int64;
  public
    procedure LoadJSON(const Text: string); override;
    destructor Destroy; override;
    property Output: TArray<TJSONResource> read GetOutput;
    property OutputText: string read GetOutputText;
    property InputTokens: Int64 read GetInputTokens;
    property OutputTokens: Int64 read GetOutputTokens;
    property TotalTokens: Int64 read GetTotalTokens;
  end;

  TResponseEventKind = (Unknown, Created, InProgress, OutputItemAdded, OutputItemDone,
    TextDelta, TextDone, FunctionArgumentsDelta, FunctionArgumentsDone,
    CustomInputDelta, CustomInputDone, Completed, Failed, Incomplete, Error);

  TResponseStreamEvent = class(TJSONResource)
  private
    function GetKind: TResponseEventKind;
    function GetDelta: string;
    function GetOutputIndex: Integer;
  public
    property Kind: TResponseEventKind read GetKind;
    property Delta: string read GetDelta;
    property OutputIndex: Integer read GetOutputIndex;
    function IsTerminal: Boolean;
  end;
  /// Event is borrowed for the duration of the callback.

  TResponseEvent = reference to procedure(Event: TResponseStreamEvent; var Cancel: Boolean);

  TResponseToolHandler = reference to function(Call: TJSONResource): string;

  TResponseAccumulator = class
  private
    FText: string;
    FResponse: TResponse;
    FItems: TObjectDictionary<Integer, TJSONParam>;
    function GetText: string;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Feed(Event: TResponseStreamEvent);
    function TakeResponse: TResponse;
    function ToolCalls: TArray<TJSONResource>;
    property Text: string read GetText;
    property Response: TResponse read FResponse;
  end;

  TResponsesRoute = class(TOpenAIAPIRoute)
  public
    function Connect(Transport: IWebSocketTransport = nil): TOpenAIWebSocket;
    function Create(ParamProc: TProc<TResponseParams>): TResponse;
    function CreateStream(ParamProc: TProc<TResponseParams>; Event: TSSEEvent): Boolean;
    function CreateStreamTyped(ParamProc: TProc<TResponseParams>; Event: TResponseEvent): Boolean;
    function CreateStreamResult(ParamProc: TProc<TResponseParams>; Event: TResponseEvent = nil): TResponse;
    function RunTools(ParamProc: TProc<TResponseParams>; Handler: TResponseToolHandler; MaxRounds: Integer = 16; Event: TResponseEvent = nil): TResponse;
    function Retrieve(const ResponseId: string; ParamProc: TProc<TJSONParam> = nil): TResponse;
    function RetrieveStream(const ResponseId: string; Event: TSSEEvent; ParamProc: TProc<TJSONParam> = nil): Boolean;
    function Delete(const ResponseId: string): TJSONResource;
    function Cancel(const ResponseId: string): TResponse;
    function WaitFor(const ResponseId: string; TimeoutMS: Integer = 120000; IntervalMS: Integer = 1000): TResponse;
    function ListInputItems(const ResponseId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function CountInputTokens(ParamProc: TProc<TResponseParams>): TJSONResource;
    function Compact(ParamProc: TProc<TResponseParams>): TResponse;
  end;

implementation

uses
  System.Generics.Defaults;

function TResponseParams.Truncation(const Value: string): TResponseParams;
begin
  Result := TResponseParams(Add('truncation', Value));
end;

function TResponseParams.StreamOptions(const Value: TJSONParam): TResponseParams;
begin
  Result := TResponseParams(Add('stream_options', Value));
end;

function TResponseParams.Prompt(const Value: TJSONParam): TResponseParams;
begin
  Result := TResponseParams(Add('prompt', Value));
end;

function TResponseItem.Id(const Value: string): TResponseItem;
begin
  Result := TResponseItem(Add('id', Value));
end;

function TResponseItem.Name(const Value: string): TResponseItem;
begin
  Result := TResponseItem(Add('name', Value));
end;

function TResponseItem.Arguments(const Value: string): TResponseItem;
begin
  Result := TResponseItem(Add('arguments', Value));
end;

function TResponseItem.Input(const Value: string): TResponseItem;
begin
  Result := TResponseItem(Add('input', Value));
end;

function TResponseItem.Status(const Value: string): TResponseItem;
begin
  Result := TResponseItem(Add('status', Value));
end;

function TResponsesRoute.Connect(Transport: IWebSocketTransport): TOpenAIWebSocket;
begin
  Result := API.ConnectWebSocket('responses', Transport);
end;

function TResponseParams.Model(const Value: string): TResponseParams;
begin
  Result := TResponseParams(Add('model', Value));
end;

function TResponseParams.Input(const Value: string): TResponseParams;
begin
  Result := TResponseParams(Add('input', Value));
end;

function TResponseParams.Instructions(const Value: string): TResponseParams;
begin
  Result := TResponseParams(Add('instructions', Value));
end;

function TResponseParams.MaxOutputTokens(const Value: Integer): TResponseParams;
begin
  Result := TResponseParams(Add('max_output_tokens', Value));
end;

function TResponseParams.PreviousResponseId(const Value: string): TResponseParams;
begin
  Result := TResponseParams(Add('previous_response_id', Value));
end;

function TResponseParams.Conversation(const Value: string): TResponseParams;
begin
  Result := TResponseParams(Add('conversation', Value));
end;

function TResponseParams.Background(const Value: Boolean): TResponseParams;
begin
  Result := TResponseParams(Add('background', Value));
end;

function TResponseParams.Store(const Value: Boolean): TResponseParams;
begin
  Result := TResponseParams(Add('store', Value));
end;

function TResponseParams.Stream(const Value: Boolean): TResponseParams;
begin
  Result := TResponseParams(Add('stream', Value));
end;

function TResponseParams.Include(const Value: TArray<string>): TResponseParams;
begin
  Result := TResponseParams(Add('include', Value));
end;

function TResponseParams.Metadata(const Value: TJSONParam): TResponseParams;
begin
  Result := TResponseParams(Add('metadata', Value));
end;

function TResponseParams.Reasoning(const Value: TJSONParam): TResponseParams;
begin
  Result := TResponseParams(Add('reasoning', Value));
end;

function TResponseParams.Text(const Value: TJSONParam): TResponseParams;
begin
  Result := TResponseParams(Add('text', Value));
end;

function TResponseParams.Tools(const Value: TArray<TJSONParam>): TResponseParams;
begin
  Result := TResponseParams(Add('tools', Value));
end;

function TResponseParams.ToolChoice(const Value: string): TResponseParams;
begin
  Result := TResponseParams(Add('tool_choice', Value));
end;

function TResponseParams.ParallelToolCalls(const Value: Boolean): TResponseParams;
begin
  Result := TResponseParams(Add('parallel_tool_calls', Value));
end;

function TResponseParams.MaxToolCalls(const Value: Integer): TResponseParams;
begin
  Result := TResponseParams(Add('max_tool_calls', Value));
end;

function TResponseParams.Temperature(const Value: Single): TResponseParams;
begin
  Result := TResponseParams(Add('temperature', Value));
end;

function TResponseParams.TopP(const Value: Single): TResponseParams;
begin
  Result := TResponseParams(Add('top_p', Value));
end;

function TResponseParams.TopLogprobs(const Value: Integer): TResponseParams;
begin
  Result := TResponseParams(Add('top_logprobs', Value));
end;

function TResponseParams.ServiceTier(const Value: string): TResponseParams;
begin
  Result := TResponseParams(Add('service_tier', Value));
end;

function TResponseParams.SafetyIdentifier(const Value: string): TResponseParams;
begin
  Result := TResponseParams(Add('safety_identifier', Value));
end;

function TResponseParams.PromptCacheKey(const Value: string): TResponseParams;
begin
  Result := TResponseParams(Add('prompt_cache_key', Value));
end;

function TResponseParams.PromptCacheOptions(const Value: TJSONParam): TResponseParams;
begin
  Result := TResponseParams(Add('prompt_cache_options', Value));
end;

function TResponseParams.ContextManagement(const Value: TArray<TJSONParam>): TResponseParams;
begin
  Result := TResponseParams(Add('context_management', Value));
end;

function TResponseParams.Moderation(const Value: TJSONParam): TResponseParams;
begin
  Result := TResponseParams(Add('moderation', Value));
end;

function TResponseItem.ItemType(const Value: string): TResponseItem;
begin
  Result := TResponseItem(Add('type', Value));
end;

function TResponseItem.Role(const Value: string): TResponseItem;
begin
  Result := TResponseItem(Add('role', Value));
end;

function TResponseItem.Content(const Value: TArray<TJSONParam>): TResponseItem;
begin
  Result := TResponseItem(Add('content', Value));
end;

function TResponseItem.Text(const Value: string): TResponseItem;
begin
  Result := TResponseItem(Add('text', Value));
end;

function TResponseItem.ImageUrl(const Value: string): TResponseItem;
begin
  Result := TResponseItem(Add('image_url', Value));
end;

function TResponseItem.FileId(const Value: string): TResponseItem;
begin
  Result := TResponseItem(Add('file_id', Value));
end;

function TResponseItem.FileData(const Value: string): TResponseItem;
begin
  Result := TResponseItem(Add('file_data', Value));
end;

function TResponseItem.Filename(const Value: string): TResponseItem;
begin
  Result := TResponseItem(Add('filename', Value));
end;

function TResponseItem.Detail(const Value: string): TResponseItem;
begin
  Result := TResponseItem(Add('detail', Value));
end;

function TResponseItem.CallId(const Value: string): TResponseItem;
begin
  Result := TResponseItem(Add('call_id', Value));
end;

function TResponseItem.Output(const Value: string): TResponseItem;
begin
  Result := TResponseItem(Add('output', Value));
end;

function TResponseItem.Phase(const Value: string): TResponseItem;
begin
  Result := TResponseItem(Add('phase', Value));
end;

function TResponseItem.EncryptedContent(const Value: string): TResponseItem;
begin
  Result := TResponseItem(Add('encrypted_content', Value));
end;

function TResponseReasoningParams.Effort(const Value: string): TResponseReasoningParams;
begin
  Result := TResponseReasoningParams(Add('effort', Value));
end;

function TResponseReasoningParams.Mode(const Value: string): TResponseReasoningParams;
begin
  Result := TResponseReasoningParams(Add('mode', Value));
end;

function TResponseReasoningParams.Context(const Value: string): TResponseReasoningParams;
begin
  Result := TResponseReasoningParams(Add('context', Value));
end;

function TResponseReasoningParams.Summary(const Value: string): TResponseReasoningParams;
begin
  Result := TResponseReasoningParams(Add('summary', Value));
end;

function TResponseToolParams.ToolType(const Value: string): TResponseToolParams;
begin
  Result := TResponseToolParams(Add('type', Value));
end;

function TResponseToolParams.Name(const Value: string): TResponseToolParams;
begin
  Result := TResponseToolParams(Add('name', Value));
end;

function TResponseToolParams.Description(const Value: string): TResponseToolParams;
begin
  Result := TResponseToolParams(Add('description', Value));
end;

function TResponseToolParams.Parameters(const Value: TJSONValue): TResponseToolParams;
begin
  Result := TResponseToolParams(Add('parameters', Value));
end;

function TResponseToolParams.strict(const Value: Boolean): TResponseToolParams;
begin
  Result := TResponseToolParams(Add('strict', Value));
end;

function TResponseToolParams.Async(const Value: Boolean): TResponseToolParams;
begin
  Result := TResponseToolParams(Add('async', Value));
end;

function TResponseToolParams.VectorStoreIds(const Value: TArray<string>): TResponseToolParams;
begin
  Result := TResponseToolParams(Add('vector_store_ids', Value));
end;

function TResponseToolParams.ServerLabel(const Value: string): TResponseToolParams;
begin
  Result := TResponseToolParams(Add('server_label', Value));
end;

function TResponseToolParams.ServerUrl(const Value: string): TResponseToolParams;
begin
  Result := TResponseToolParams(Add('server_url', Value));
end;

function TResponseToolParams.RequireApproval(const Value: string): TResponseToolParams;
begin
  Result := TResponseToolParams(Add('require_approval', Value));
end;

function TResponseToolParams.AllowedTools(const Value: TArray<string>): TResponseToolParams;
begin
  Result := TResponseToolParams(Add('allowed_tools', Value));
end;

function TResponseToolParams.Model(const Value: string): TResponseToolParams;
begin
  Result := TResponseToolParams(Add('model', Value));
end;

function TResponseParams.Input(const Value: TArray<TJSONParam>): TResponseParams;
begin
  Result := TResponseParams(Add('input', Value));
end;

function TResponseParams.ToolChoice(const Value: TJSONParam): TResponseParams;
begin
  Result := TResponseParams(Add('tool_choice', Value));
end;

procedure TResponse.LoadJSON(const Text: string);
var
  Item: TJSONResource;
begin
  for Item in FOutput do
    Item.Free;
  FOutput := nil;
  inherited;
end;

destructor TResponse.Destroy;
var
  Item: TJSONResource;
begin
  for Item in FOutput do
    Item.Free;
  inherited;
end;

function TResponse.GetOutput: TArray<TJSONResource>;
var
  V: TJSONValue;
  I: Integer;
  Items: TArray<TJSONResource>;
  Item: TJSONResource;
begin
  V := Value('output');
  if (FOutput = nil) and (V is TJSONArray) then
  begin
    SetLength(Items, TJSONArray(V).Count);
    try
      for I := 0 to High(Items) do
      begin
        Items[I] := TJSONResource.Create;
        Items[I].LoadJSON(TJSONArray(V).Items[I].ToJSON);
      end;
      FOutput := Items;
      Items := nil;
    finally
      for Item in Items do
        Item.Free;
    end;
  end;
  Result := FOutput;
end;

function TResponse.GetOutputText: string;
var
  Item: TJSONResource;
  Content, Part: TJSONValue;
begin
  Result := '';
  for Item in Output do
    if Item.StringValue('type') = 'message' then
    begin
      Content := Item.Value('content');
      if Content is TJSONArray then
        for Part in TJSONArray(Content) do
          if (Part is TJSONObject) and (TJSONObject(Part).GetValue<string>('type', '') = 'output_text') then
            Result := Result + TJSONObject(Part).GetValue<string>('text', '');
    end;
end;

function TResponse.GetInputTokens: Int64;
begin
  Result := IntegerValue('usage.input_tokens');
end;

function TResponse.GetOutputTokens: Int64;
begin
  Result := IntegerValue('usage.output_tokens');
end;

function TResponse.GetTotalTokens: Int64;
begin
  Result := IntegerValue('usage.total_tokens');
end;

function TResponsesRoute.Create(ParamProc: TProc<TResponseParams>): TResponse;
begin
  Result := API.Post<TResponse, TResponseParams>('responses', ParamProc);
end;

function TResponsesRoute.CreateStream(ParamProc: TProc<TResponseParams>; Event: TSSEEvent): Boolean;
begin
  Result := API.RequestStream<TResponseParams>('POST', 'responses',
    procedure(Params: TResponseParams)
    begin
      if Assigned(ParamProc) then
        ParamProc(Params);
      Params.Stream(True);
    end, Event);
end;

function TResponsesRoute.Retrieve(const ResponseId: string; ParamProc: TProc<TJSONParam>): TResponse;
begin
  Result := API.Get<TResponse, TJSONParam>('responses/' + TOpenAIAPI.EncodePath(ResponseId), ParamProc);
end;

function TResponsesRoute.RetrieveStream(const ResponseId: string; Event: TSSEEvent; ParamProc: TProc<TJSONParam>): Boolean;
begin
  Result := API.RequestStream<TJSONParam>('GET', 'responses/' + TOpenAIAPI.EncodePath(ResponseId) + '?stream=true', ParamProc, Event);
end;

function TResponsesRoute.Delete(const ResponseId: string): TJSONResource;
begin
  Result := API.Delete<TJSONResource>('responses/' + TOpenAIAPI.EncodePath(ResponseId));
end;

function TResponsesRoute.Cancel(const ResponseId: string): TResponse;
begin
  Result := API.Post<TResponse>('responses/' + TOpenAIAPI.EncodePath(ResponseId) + '/cancel');
end;

function TResponsesRoute.ListInputItems(const ResponseId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Get<TJSONResource, TListParams>('responses/' + TOpenAIAPI.EncodePath(ResponseId) + '/input_items', ParamProc);
end;

function TResponsesRoute.CountInputTokens(ParamProc: TProc<TResponseParams>): TJSONResource;
begin
  Result := API.Post<TJSONResource, TResponseParams>('responses/input_tokens', ParamProc);
end;

function TResponsesRoute.Compact(ParamProc: TProc<TResponseParams>): TResponse;
begin
  Result := API.Post<TResponse, TResponseParams>('responses/compact', ParamProc);
end;

function TResponsesRoute.WaitFor(const ResponseId: string; TimeoutMS, IntervalMS: Integer): TResponse;
begin
  Result := API.WaitFor<TResponse>('responses/' + TOpenAIAPI.EncodePath(ResponseId),
    ['completed', 'failed', 'cancelled', 'incomplete'], TimeoutMS, IntervalMS);
end;

function TResponseStreamEvent.GetKind: TResponseEventKind;
var
  Name: string;
begin
  Name := StringValue('type');
  Result := TResponseEventKind.Unknown;
  if Name = 'response.created' then
    Exit(TResponseEventKind.Created);
  if Name = 'response.in_progress' then
    Exit(TResponseEventKind.InProgress);
  if Name = 'response.output_item.added' then
    Exit(TResponseEventKind.OutputItemAdded);
  if Name = 'response.output_item.done' then
    Exit(TResponseEventKind.OutputItemDone);
  if Name = 'response.output_text.delta' then
    Exit(TResponseEventKind.TextDelta);
  if Name = 'response.output_text.done' then
    Exit(TResponseEventKind.TextDone);
  if Name = 'response.function_call_arguments.delta' then
    Exit(TResponseEventKind.FunctionArgumentsDelta);
  if Name = 'response.function_call_arguments.done' then
    Exit(TResponseEventKind.FunctionArgumentsDone);
  if Name = 'response.custom_tool_call_input.delta' then
    Exit(TResponseEventKind.CustomInputDelta);
  if Name = 'response.custom_tool_call_input.done' then
    Exit(TResponseEventKind.CustomInputDone);
  if Name = 'response.completed' then
    Exit(TResponseEventKind.Completed);
  if Name = 'response.failed' then
    Exit(TResponseEventKind.Failed);
  if Name = 'response.incomplete' then
    Exit(TResponseEventKind.Incomplete);
  if Name = 'error' then
    Exit(TResponseEventKind.Error);
end;

function TResponseStreamEvent.GetDelta: string;
begin
  Result := StringValue('delta');
end;

function TResponseStreamEvent.GetOutputIndex: Integer;
begin
  Result := IntegerValue('output_index', -1);
end;

function TResponseStreamEvent.IsTerminal: Boolean;
begin
  Result := Kind in [TResponseEventKind.Completed, TResponseEventKind.Failed, TResponseEventKind.Incomplete, TResponseEventKind.Error];
end;

constructor TResponseAccumulator.Create;
begin
  inherited;
  FItems := TObjectDictionary<Integer, TJSONParam>.Create([doOwnsValues]);
end;

destructor TResponseAccumulator.Destroy;
begin
  FItems.Free;
  FResponse.Free;
  inherited;
end;

function TResponseAccumulator.GetText: string;
begin
  if FResponse <> nil then
    Result := FResponse.OutputText
  else
    Result := FText;
end;

procedure TResponseAccumulator.Feed(Event: TResponseStreamEvent);
var
  Item: TJSONValue;
  Params: TJSONParam;
  Key: string;
begin
  if Event.Kind = TResponseEventKind.TextDelta then
    FText := FText + Event.Delta;
  if Event.Kind in [TResponseEventKind.OutputItemAdded, TResponseEventKind.OutputItemDone] then
  begin
    Item := Event.Value('item');
    if Item is TJSONObject then
    begin
      Params := TJSONParam.Create;
      try
        Params.JSON := Item.Clone as TJSONObject;
        FItems.AddOrSetValue(Event.OutputIndex, Params);
      except
        Params.Free;
        raise;
      end;
    end;
  end;
  if Event.Kind in [TResponseEventKind.FunctionArgumentsDelta, TResponseEventKind.FunctionArgumentsDone,
      TResponseEventKind.CustomInputDelta, TResponseEventKind.CustomInputDone] then
    if FItems.TryGetValue(Event.OutputIndex, Params) then
    begin
      if Event.Kind in [TResponseEventKind.FunctionArgumentsDelta, TResponseEventKind.FunctionArgumentsDone] then
        Key := 'arguments'
      else
        Key := 'input';
      if Event.Kind in [TResponseEventKind.FunctionArgumentsDelta, TResponseEventKind.CustomInputDelta] then
        Params.Add(Key, Params.JSON.GetValue<string>(Key, '') + Event.Delta)
      else
        Params.Add(Key, Event.StringValue(Key));
    end;
  if Event.IsTerminal then
  begin
    Item := Event.Value('response');
    if Item is TJSONObject then
    begin
      if FResponse = nil then
        FResponse := TResponse.Create;
      FResponse.LoadJSON(Item.ToJSON);
    end;
  end;
end;

function TResponseAccumulator.TakeResponse: TResponse;
begin
  Result := FResponse;
  FResponse := nil;
end;

function TResponseAccumulator.ToolCalls: TArray<TJSONResource>;
var
  Item: TJSONParam;
  Resource: TJSONResource;
  Indices: TArray<Integer>;
  Index: Integer;

  procedure Append(const Text: string);
  begin
    Resource := TJSONResource.Create;
    Result := Result + [Resource];
    Resource.LoadJSON(Text);
  end;

begin
  Result := nil;
  try
    if FResponse <> nil then
    begin
      for var FinalItem in FResponse.Output do
        if (FinalItem.StringValue('type') = 'function_call') or (FinalItem.StringValue('type') = 'custom_tool_call') then
          Append(FinalItem.ToJSON);
    end
    else
    begin
      Indices := FItems.Keys.ToArray;
      TArray.Sort<Integer>(Indices);
      for Index in Indices do
      begin
        Item := FItems[Index];
        if (Item.JSON.GetValue<string>('type', '') = 'function_call') or (Item.JSON.GetValue<string>('type', '') = 'custom_tool_call') then
          Append(Item.ToJsonString);
      end;
    end;
  except
    for Resource in Result do
      Resource.Free;
    raise;
  end;
end;

function TResponsesRoute.CreateStreamTyped(ParamProc: TProc<TResponseParams>; Event: TResponseEvent): Boolean;
begin
  Result := CreateStream(ParamProc,
    procedure(const Message: TSSEMessage; var Cancel: Boolean)
    var
      Parsed: TResponseStreamEvent;
    begin
      if Message.Data = '[DONE]' then
        Exit;
      Parsed := TResponseStreamEvent.Create;
      try
        Parsed.LoadJSON(Message.Data);
        if Assigned(Event) then
          Event(Parsed, Cancel);
      finally
        Parsed.Free;
      end;
    end);
end;

function TResponsesRoute.CreateStreamResult(ParamProc: TProc<TResponseParams>; Event: TResponseEvent): TResponse;
var
  Accumulator: TResponseAccumulator;
  Success: Boolean;
begin
  Accumulator := TResponseAccumulator.Create;
  try
    Success := CreateStreamTyped(ParamProc,
      procedure(Item: TResponseStreamEvent; var Cancel: Boolean)
      begin
        Accumulator.Feed(Item);
        if Assigned(Event) then
          Event(Item, Cancel);
      end);
    if not Success then
      raise EAbort.Create('Response stream cancelled');
    Result := Accumulator.TakeResponse;
    if Result = nil then
      raise OpenAIExceptionInvalidResponse.Create('Stream has no final response', '', '', API.LastHTTPStatus);
  finally
    Accumulator.Free;
  end;
end;

function TResponsesRoute.RunTools(ParamProc: TProc<TResponseParams>; Handler: TResponseToolHandler; MaxRounds: Integer; Event: TResponseEvent): TResponse;
var
  Params: TResponseParams;
  Round: Integer;
  Outputs, History, Include: TJSONArray;
  Call: TJSONResource;
  Output: TJSONParam;
  ManualHistory, HasCalls: Boolean;
  Response: TResponse;
begin
  if not Assigned(Handler) then
    raise EArgumentNilException.Create('Handler');
  if MaxRounds < 1 then
    raise EArgumentException.Create('Invalid tool round limit');
  Params := TResponseParams.Create;
  History := nil;
  Outputs := nil;
  Response := nil;
  try
    if Assigned(ParamProc) then
      ParamProc(Params);
    ManualHistory := not Params.JSON.GetValue<Boolean>('store', True);
    if ManualHistory then
    begin
      History := TJSONArray.Create;
      var Input := Params.JSON.GetValue('input');
      if Input is TJSONArray then
      begin
        History.Free;
        History := Input.Clone as TJSONArray;
      end
      else if Input is TJSONString then
      begin
        Output := TJSONParam.Create;
        try
          Output.Add('role', 'user').Add('content', Input.Value);
          History.AddElement(Output.JSON.Clone as TJSONValue);
        finally
          Output.Free;
        end;
      end;
      Include := TJSONArray.Create;
      var Existing := Params.JSON.GetValue('include');
      if Existing is TJSONArray then
      begin
        Include.Free;
        Include := Existing.Clone as TJSONArray;
      end;
      Include.Add('reasoning.encrypted_content');
      Params.Add('include', Include);
    end;
    for Round := 0 to MaxRounds do
    begin
      if (API.Cancellation <> nil) and API.Cancellation.IsCancelled then
        raise EAbort.Create('Tool run cancelled');
      if Assigned(Event) then
        Response := CreateStreamResult(
          procedure(P: TResponseParams)
          begin
            P.JSON := Params.JSON.Clone as TJSONObject;
          end, Event)
      else
        Response := Create(
          procedure(P: TResponseParams)
          begin
            P.JSON := Params.JSON.Clone as TJSONObject;
          end);
      HasCalls := False;
      Outputs := TJSONArray.Create;
      for Call in Response.Output do
      begin
        if ManualHistory then
          History.AddElement(Call.JSON.Clone as TJSONValue);
        if (Call.StringValue('type') <> 'function_call') and (Call.StringValue('type') <> 'custom_tool_call') then
          Continue;
        HasCalls := True;
        if (API.Cancellation <> nil) and API.Cancellation.IsCancelled then
          raise EAbort.Create('Tool run cancelled');
        if Round = MaxRounds then
          raise EInvalidOpException.Create('Tool call round limit exceeded');
        Output := TJSONParam.Create;
        try
          if Call.StringValue('type') = 'custom_tool_call' then
            Output.Add('type', 'custom_tool_call_output')
          else
            Output.Add('type', 'function_call_output');
          Output.Add('call_id', Call.StringValue('call_id')).Add('output', Handler(Call));
          Outputs.AddElement(Output.JSON.Clone as TJSONValue);
        finally
          Output.Free;
        end;
      end;
      if not HasCalls then
      begin
        Result := Response;
        Response := nil;
        Exit;
      end;
      if ManualHistory then
      begin
        for var Value in Outputs do
          History.AddElement(Value.Clone as TJSONValue);
        Params.Add('input', History.Clone as TJSONValue);
      end
      else
      begin
        if Params.JSON.GetValue('conversation') = nil then
          Params.PreviousResponseId(Response.Id);
        Params.Add('input', Outputs.Clone as TJSONValue);
      end;
      Outputs.Free;
      Outputs := nil;
      Response.Free;
      Response := nil;
    end;
    raise EInvalidOpException.Create('Tool call round limit exceeded');
  finally
    Response.Free;
    Outputs.Free;
    History.Free;
    Params.Free;
  end;
end;

end.

