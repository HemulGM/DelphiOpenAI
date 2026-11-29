unit OpenAI.Live;

interface

uses
  System.SysUtils, System.JSON, System.Classes, OpenAI.API, OpenAI.API.Params,
  OpenAI.JSON, OpenAI.WebSocket;

type
  TLiveParams = class(TJSONParam)
  public
    function Session(const Value: TJSONParam): TLiveParams;
    function Transport(const Value: TJSONParam): TLiveParams;
  end;

  TLiveRoute = class(TOpenAIAPIRoute)
  public
    function Connect(Transport: IWebSocketTransport = nil): TOpenAIWebSocket;
    function ConnectSideband(const SessionId: string; Transport: IWebSocketTransport = nil): TOpenAIWebSocket;
    function ConnectFork(const SessionId: string; Transport: IWebSocketTransport = nil): TOpenAIWebSocket;
    procedure DownloadRecording(const SessionId: string; Stream: TStream);
    function Create(ParamProc: TProc<TLiveParams> = nil): TJSONResource;
    function Fork(const SessionId: string; ParamProc: TProc<TLiveParams> = nil): TJSONResource;
    function Accept(const SessionId: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function Hangup(const SessionId: string): TJSONResource;
    function Reject(const SessionId: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function Refer(const SessionId: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
  end;

implementation

function TLiveRoute.Connect(Transport: IWebSocketTransport): TOpenAIWebSocket;
begin
  Result := API.ConnectWebSocket('live/sessions', Transport);
end;

function TLiveRoute.ConnectSideband(const SessionId: string; Transport: IWebSocketTransport): TOpenAIWebSocket;
begin
  Result := API.ConnectWebSocket('live/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/attach', Transport);
end;

function TLiveRoute.ConnectFork(const SessionId: string; Transport: IWebSocketTransport): TOpenAIWebSocket;
begin
  Result := API.ConnectWebSocket('live/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/fork', Transport);
end;

procedure TLiveRoute.DownloadRecording(const SessionId: string; Stream: TStream);
begin
  API.GetFile('live/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/content', Stream);
end;

function TLiveParams.Session(const Value: TJSONParam): TLiveParams;
begin
  Result := TLiveParams(Add('session', Value));
end;

function TLiveParams.Transport(const Value: TJSONParam): TLiveParams;
begin
  Result := TLiveParams(Add('transport', Value));
end;

function TLiveRoute.Create(ParamProc: TProc<TLiveParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TLiveParams>('POST', 'live/sessions', ParamProc);
end;

function TLiveRoute.Fork(const SessionId: string; ParamProc: TProc<TLiveParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TLiveParams>('POST', 'live/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/fork', ParamProc);
end;

function TLiveRoute.Accept(const SessionId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'live/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/accept', ParamProc);
end;

function TLiveRoute.Hangup(const SessionId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'live/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/hangup');
end;

function TLiveRoute.Reject(const SessionId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'live/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/reject', ParamProc);
end;

function TLiveRoute.Refer(const SessionId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'live/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/refer', ParamProc);
end;

end.

