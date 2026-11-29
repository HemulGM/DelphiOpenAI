unit OpenAI.WebSocket;

interface

uses
  System.SysUtils, System.Net.URLClient, OpenAI.API.Params, OpenAI.JSON;

type
  TWebSocketSettings = record
    Proxy: TProxySettings;
    ConnectionTimeout, SendTimeout, ResponseTimeout: Integer;
    class function Defaults: TWebSocketSettings; static;
  end;

  IWebSocketSettings = interface
    ['{EEB97A2D-FEA8-4FEC-8488-FA5417DC5D0C}']
    procedure Configure(const Settings: TWebSocketSettings);
  end;

  /// Implement this interface to supply a WebSocket backend on another platform.
  IWebSocketTransport = interface
    ['{8FCFF120-897A-4D09-A94A-8331C48BD33A}']
    procedure Connect(const URL: string; const Headers: TNetHeaders);
    procedure SendText(const Text: string);
    function ReceiveText: string;
    procedure Close;
  end;

  /// Synchronous connection. Receive and Send must be serialized by the caller.
  TOpenAIWebSocket = class
  private
    FTransport: IWebSocketTransport;
  public
    constructor Create(const URL: string; const Headers: TNetHeaders; Transport: IWebSocketTransport = nil); overload;
    constructor Create(const URL: string; const Headers: TNetHeaders; Transport: IWebSocketTransport; const Settings: TWebSocketSettings); overload;
    destructor Destroy; override;
    procedure Send(Params: TJSONParam); overload;
    procedure Send(const EventType: string; ParamProc: TProc<TJSONParam> = nil); overload;
    /// Caller owns the returned event, including error events.
    function Receive: TJSONResource;
    procedure Close;
  end;

implementation

{$IFDEF MSWINDOWS}
uses
  Winapi.Windows, Winapi.WinHTTP;

type
  TWinHTTPWebSocket = class(TInterfacedObject, IWebSocketTransport, IWebSocketSettings)
  private
    FSession, FConnection, FSocket: HINTERNET;
    FSettings: TWebSocketSettings;
  public
    procedure Configure(const Settings: TWebSocketSettings);
    destructor Destroy; override;
    procedure Connect(const URL: string; const Headers: TNetHeaders);
    procedure SendText(const Text: string);
    function ReceiveText: string;
    procedure Close;
  end;

{$WARN SYMBOL_PLATFORM OFF}
function WinHttpWebSocketCompleteUpgrade(Request: HINTERNET; Context: NativeUInt): HINTERNET; stdcall; external 'winhttp.dll' delayed;

function WinHttpWebSocketSend(Socket: HINTERNET; BufferType: DWORD; Buffer: Pointer; BufferLength: DWORD): DWORD; stdcall; external 'winhttp.dll' delayed;

function WinHttpWebSocketReceive(Socket: HINTERNET; Buffer: Pointer; BufferLength: DWORD; var BytesRead, BufferType: DWORD): DWORD; stdcall; external 'winhttp.dll' delayed;

function WinHttpWebSocketClose(Socket: HINTERNET; Status: Word; Reason: Pointer; ReasonLength: DWORD): DWORD; stdcall; external 'winhttp.dll' delayed;

{$WARN SYMBOL_PLATFORM ON}

procedure CheckWinHTTP(Success: Boolean);
begin
  if not Success then
    RaiseLastOSError;
end;

procedure TWinHTTPWebSocket.Configure(const Settings: TWebSocketSettings);
begin
  FSettings := Settings;
end;

procedure TWinHTTPWebSocket.Connect(const URL: string; const Headers: TNetHeaders);
var
  URI: TURI;
  Request: HINTERNET;
  Target, HeaderText: string;
  Header: TNetHeader;
  Port: Integer;
  Flags, Status, Size: DWORD;
  ProxyName, Bypass: string;
begin
  Close;
  URI := TURI.Create(URL);
  if not SameText(URI.Scheme, 'wss') and not SameText(URI.Scheme, 'ws') then
    raise EArgumentException.Create('Expected a ws or wss URL');
  Request := nil;
  try
    if FSettings.Proxy.Host <> '' then
    begin
      ProxyName := FSettings.Proxy.Host;
      if FSettings.Proxy.Port > 0 then
        ProxyName := ProxyName + ':' + FSettings.Proxy.Port.ToString;
      Bypass := '';
      FSession := WinHttpOpen('DelphiOpenAI', WINHTTP_ACCESS_TYPE_NAMED_PROXY, PWideChar(ProxyName), PWideChar(Bypass), 0);
    end
    else
      FSession := WinHttpOpen('DelphiOpenAI', WINHTTP_ACCESS_TYPE_DEFAULT_PROXY, nil, nil, 0);
    CheckWinHTTP(FSession <> nil);
    CheckWinHTTP(WinHttpSetTimeouts(FSession, FSettings.ConnectionTimeout, FSettings.ConnectionTimeout, FSettings.SendTimeout, FSettings.ResponseTimeout));
    Port := URI.Port;
    if Port <= 0 then
      if SameText(URI.Scheme, 'wss') then
        Port := 443
      else
        Port := 80;
    FConnection := WinHttpConnect(FSession, PWideChar(URI.Host), Port, 0);
    CheckWinHTTP(FConnection <> nil);
    Target := URI.Path;
    if Target = '' then
      Target := '/';
    if URI.Query <> '' then
      Target := Target + '?' + URI.Query;
    Flags := 0;
    if SameText(URI.Scheme, 'wss') then
      Flags := WINHTTP_FLAG_SECURE;
    Request := WinHttpOpenRequest(FConnection, 'GET', PWideChar(Target), nil, nil, nil, Flags);
    CheckWinHTTP(Request <> nil);
    CheckWinHTTP(WinHttpSetOption(Request, 114 {UPGRADE_TO_WEB_SOCKET}, nil, 0));
    if FSettings.Proxy.UserName <> '' then
    begin
      CheckWinHTTP(WinHttpSetOption(Request, WINHTTP_OPTION_PROXY_USERNAME, PWideChar(FSettings.Proxy.UserName), Length(FSettings.Proxy.UserName) * SizeOf(Char)));
      CheckWinHTTP(WinHttpSetOption(Request, WINHTTP_OPTION_PROXY_PASSWORD, PWideChar(FSettings.Proxy.Password), Length(FSettings.Proxy.Password) * SizeOf(Char)));
    end;
    HeaderText := '';
    for Header in Headers do
    begin
      if Header.Name.Contains(#13) or Header.Name.Contains(#10) or
        Header.Value.Contains(#13) or Header.Value.Contains(#10) then
        raise EArgumentException.Create('Invalid WebSocket header');
      HeaderText := HeaderText + Header.Name + ': ' + Header.Value + #13#10;
    end;
    CheckWinHTTP(WinHttpSendRequest(Request, PWideChar(HeaderText), Length(HeaderText), nil, 0, 0, 0));
    CheckWinHTTP(WinHttpReceiveResponse(Request, nil));
    Size := SizeOf(Status);
    CheckWinHTTP(WinHttpQueryHeaders(Request, WINHTTP_QUERY_STATUS_CODE or WINHTTP_QUERY_FLAG_NUMBER,
        nil, @Status, Size, nil));
    if Status <> 101 then
      raise EInvalidOpException.CreateFmt('WebSocket handshake: HTTP %d', [Status]);
    FSocket := WinHttpWebSocketCompleteUpgrade(Request, 0);
    CheckWinHTTP(FSocket <> nil);
  except
    if Request <> nil then
      WinHttpCloseHandle(Request);
    Close;
    raise;
  end;
  if Request <> nil then
    WinHttpCloseHandle(Request);
end;

procedure TWinHTTPWebSocket.SendText(const Text: string);
var
  Bytes: TBytes;
  Code: DWORD;
begin
  if FSocket = nil then
    raise EInvalidOpException.Create('WebSocket is closed');
  Bytes := TEncoding.UTF8.GetBytes(Text);
  Code := WinHttpWebSocketSend(FSocket, 2 {UTF8_MESSAGE}, Pointer(Bytes), Length(Bytes));
  if Code <> 0 then
    RaiseLastOSError(Code);
end;

function TWinHTTPWebSocket.ReceiveText: string;
var
  Buffer: array[0..16383] of Byte;
  Bytes: TBytes;
  Count, Kind, Code: DWORD;
  Offset: Integer;
begin
  if FSocket = nil then
    raise EInvalidOpException.Create('WebSocket is closed');
  Bytes := nil;
  repeat
    Code := WinHttpWebSocketReceive(FSocket, @Buffer, SizeOf(Buffer), Count, Kind);
    if Code <> 0 then
      RaiseLastOSError(Code);
    if Kind = 4 then
    begin
      Close;
      raise EInvalidOpException.Create('WebSocket closed by peer');
    end;
    if (Kind <> 2) and (Kind <> 3) then
      raise EConvertError.Create('Expected a UTF-8 WebSocket event');
    Offset := Length(Bytes);
    SetLength(Bytes, Offset + Integer(Count));
    if Count > 0 then
      Move(Buffer[0], Bytes[Offset], Count);
  until Kind = 2;
  Result := TEncoding.UTF8.GetString(Bytes);
end;

procedure TWinHTTPWebSocket.Close;
begin
  if FSocket <> nil then
  begin
    WinHttpWebSocketClose(FSocket, 1000, nil, 0);
    WinHttpCloseHandle(FSocket);
    FSocket := nil;
  end;
  if FConnection <> nil then
    WinHttpCloseHandle(FConnection);
  if FSession <> nil then
    WinHttpCloseHandle(FSession);
  FConnection := nil;
  FSession := nil;
end;

destructor TWinHTTPWebSocket.Destroy;
begin
  Close;
  inherited;
end;
{$ENDIF}

class function TWebSocketSettings.Defaults: TWebSocketSettings;
begin
  Result := Default(TWebSocketSettings);
  Result.ConnectionTimeout := 30000;
  Result.SendTimeout := 30000;
  Result.ResponseTimeout := 60000;
end;

constructor TOpenAIWebSocket.Create(const URL: string; const Headers: TNetHeaders; Transport: IWebSocketTransport);
begin
  Create(URL, Headers, Transport, TWebSocketSettings.Defaults);
end;

constructor TOpenAIWebSocket.Create(const URL: string; const Headers: TNetHeaders; Transport: IWebSocketTransport; const Settings: TWebSocketSettings);
var
  Configurable: IWebSocketSettings;
begin
  inherited Create;
  FTransport := Transport;
  if FTransport = nil then
  begin
    {$IFDEF MSWINDOWS}
    FTransport := TWinHTTPWebSocket.Create;
    {$ELSE}
    raise ENotSupportedException.Create('Supply an IWebSocketTransport for this platform');
    {$ENDIF}
  end;
  if Supports(FTransport, IWebSocketSettings, Configurable) then
    Configurable.Configure(Settings);
  FTransport.Connect(URL, Headers);
end;

destructor TOpenAIWebSocket.Destroy;
begin
  Close;
  inherited;
end;

procedure TOpenAIWebSocket.Close;
begin
  if FTransport <> nil then
    FTransport.Close;
end;

procedure TOpenAIWebSocket.Send(Params: TJSONParam);
begin
  if Params = nil then
    raise EArgumentNilException.Create('Params');
  FTransport.SendText(Params.ToJsonString);
end;

procedure TOpenAIWebSocket.Send(const EventType: string; ParamProc: TProc<TJSONParam>);
var
  Params: TJSONParam;
begin
  Params := TJSONParam.Create;
  try
    if Assigned(ParamProc) then
      ParamProc(Params);
    Params.Add('type', EventType);
    Send(Params);
  finally
    Params.Free;
  end;
end;

function TOpenAIWebSocket.Receive: TJSONResource;
begin
  Result := TJSONResource.Create;
  try
    Result.LoadJSON(FTransport.ReceiveText);
  except
    Result.Free;
    raise;
  end;
end;

end.

