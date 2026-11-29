unit OpenAI.Realtime;

interface

uses
  System.SysUtils, System.JSON, System.Classes, OpenAI.API, OpenAI.API.Params,
  OpenAI.JSON, OpenAI.WebSocket, System.Net.Mime;

type
  TRealtimeCallResult = record
    SDP, Location, CallId: string;
  end;

  TRealtimeCallParams = class(TMultipartFormData)
  public
    constructor Create; reintroduce;
    function SDP(const Value: string): TRealtimeCallParams;
    function Session(const Value: TJSONParam): TRealtimeCallParams;
  end;

  TRealtimeSessionParams = class(TJSONParam)
  public
    function Session(const Value: TJSONParam): TRealtimeSessionParams;
    function ExpiresAfter(const Value: TJSONParam): TRealtimeSessionParams;
  end;

  TRealtimeEventParams = class(TJSONParam)
  public
    function EventType(const Value: string): TRealtimeEventParams;
    function EventId(const Value: string): TRealtimeEventParams;
    function Session(const Value: TJSONParam): TRealtimeEventParams;
    function Response(const Value: TJSONParam): TRealtimeEventParams;
    function Item(const Value: TJSONParam): TRealtimeEventParams;
    function Audio(const Value: string): TRealtimeEventParams;
    function CallId(const Value: string): TRealtimeEventParams;
  end;

  TRealtimeRoute = class(TOpenAIAPIRoute)
  public
    function CreateCall(ParamProc: TProc<TRealtimeCallParams>): TRealtimeCallResult;
    function CreateTranslationCall(const SDP: string): TRealtimeCallResult;
    function ConnectTranslation(const Model: string; Transport: IWebSocketTransport = nil): TOpenAIWebSocket;
    function CreateTranslationClientSecret(ParamProc: TProc<TRealtimeSessionParams>): TJSONResource;
    function Connect(const Model: string; Transport: IWebSocketTransport = nil): TOpenAIWebSocket;
    function ConnectCall(const CallId: string; Transport: IWebSocketTransport = nil): TOpenAIWebSocket;
    function CreateClientSecret(ParamProc: TProc<TRealtimeSessionParams> = nil): TJSONResource;
    function AcceptCall(const CallId: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function HangupCall(const CallId: string): TJSONResource;
    function RejectCall(const CallId: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function ReferCall(const CallId: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
  end;

implementation

constructor TRealtimeCallParams.Create;
begin
  inherited Create(True);
end;

function TRealtimeCallParams.SDP(const Value: string): TRealtimeCallParams;
begin
  AddField('sdp', Value);
  Result := Self;
end;

function TRealtimeCallParams.Session(const Value: TJSONParam): TRealtimeCallParams;
begin
  AddField('session', Value.ToJsonString, 'application/json');
  Result := Self;
end;

function CallResult(API: TOpenAIAPI; const Answer: string): TRealtimeCallResult;
begin
  Result.SDP := Answer;
  Result.Location := API.ResponseHeader('Location');
  Result.CallId := Result.Location.Substring(Result.Location.LastIndexOf('/') + 1);
end;

function TRealtimeRoute.CreateCall(ParamProc: TProc<TRealtimeCallParams>): TRealtimeCallResult;
var
  Params: TRealtimeCallParams;
  Answer: string;
begin
  Params := TRealtimeCallParams.Create;
  try
    if Assigned(ParamProc) then
      ParamProc(Params);
    Answer := API.RequestText('POST', 'realtime/calls', Params.Stream, Params.MimeTypeHeader);
    Result := CallResult(API, Answer);
  finally
    Params.Free;
  end;
end;

function TRealtimeRoute.CreateTranslationCall(const SDP: string): TRealtimeCallResult;
var
  Body: TStringStream;
begin
  Body := TStringStream.Create(SDP, TEncoding.UTF8);
  try
    Result := CallResult(API, API.RequestText('POST', 'realtime/translations/calls', Body, 'application/sdp'));
  finally
    Body.Free;
  end;
end;

function TRealtimeRoute.ConnectTranslation(const Model: string; Transport: IWebSocketTransport): TOpenAIWebSocket;
begin
  Result := API.ConnectWebSocket('realtime/translations?model=' + TOpenAIAPI.EncodePath(Model), Transport);
end;

function TRealtimeRoute.CreateTranslationClientSecret(ParamProc: TProc<TRealtimeSessionParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TRealtimeSessionParams>('POST', 'realtime/translations/client_secrets', ParamProc);
end;

function TRealtimeRoute.Connect(const Model: string; Transport: IWebSocketTransport): TOpenAIWebSocket;
begin
  Result := API.ConnectWebSocket('realtime?model=' + TOpenAIAPI.EncodePath(Model), Transport);
end;

function TRealtimeRoute.ConnectCall(const CallId: string; Transport: IWebSocketTransport): TOpenAIWebSocket;
begin
  Result := API.ConnectWebSocket('realtime?call_id=' + TOpenAIAPI.EncodePath(CallId), Transport);
end;

function TRealtimeSessionParams.Session(const Value: TJSONParam): TRealtimeSessionParams;
begin
  Result := TRealtimeSessionParams(Add('session', Value));
end;

function TRealtimeSessionParams.ExpiresAfter(const Value: TJSONParam): TRealtimeSessionParams;
begin
  Result := TRealtimeSessionParams(Add('expires_after', Value));
end;

function TRealtimeEventParams.EventType(const Value: string): TRealtimeEventParams;
begin
  Result := TRealtimeEventParams(Add('type', Value));
end;

function TRealtimeEventParams.EventId(const Value: string): TRealtimeEventParams;
begin
  Result := TRealtimeEventParams(Add('event_id', Value));
end;

function TRealtimeEventParams.Session(const Value: TJSONParam): TRealtimeEventParams;
begin
  Result := TRealtimeEventParams(Add('session', Value));
end;

function TRealtimeEventParams.Response(const Value: TJSONParam): TRealtimeEventParams;
begin
  Result := TRealtimeEventParams(Add('response', Value));
end;

function TRealtimeEventParams.Item(const Value: TJSONParam): TRealtimeEventParams;
begin
  Result := TRealtimeEventParams(Add('item', Value));
end;

function TRealtimeEventParams.Audio(const Value: string): TRealtimeEventParams;
begin
  Result := TRealtimeEventParams(Add('audio', Value));
end;

function TRealtimeEventParams.CallId(const Value: string): TRealtimeEventParams;
begin
  Result := TRealtimeEventParams(Add('call_id', Value));
end;

function TRealtimeRoute.CreateClientSecret(ParamProc: TProc<TRealtimeSessionParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TRealtimeSessionParams>('POST', 'realtime/client_secrets', ParamProc);
end;

function TRealtimeRoute.AcceptCall(const CallId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'realtime/calls/' + TOpenAIAPI.EncodePath(CallId) + '/accept', ParamProc);
end;

function TRealtimeRoute.HangupCall(const CallId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'realtime/calls/' + TOpenAIAPI.EncodePath(CallId) + '/hangup');
end;

function TRealtimeRoute.RejectCall(const CallId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'realtime/calls/' + TOpenAIAPI.EncodePath(CallId) + '/reject', ParamProc);
end;

function TRealtimeRoute.ReferCall(const CallId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'realtime/calls/' + TOpenAIAPI.EncodePath(CallId) + '/refer', ParamProc);
end;

end.

