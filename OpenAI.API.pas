unit OpenAI.API;

interface

uses
  System.Classes, System.SysUtils, System.Net.HttpClient, System.Net.URLClient,
  System.Net.Mime, System.JSON, System.Generics.Collections, OpenAI.Errors,
  OpenAI.API.Params, OpenAI.JSON, OpenAI.Streams, OpenAI.WebSocket;

type
  TOpenAIAPI = class;

  {$IF RTLVersion < 35.0}
  TURLClientHelper = class helper for TURLClient
  public
    const
      DefaultConnectionTimeout = 60000;
      DefaultSendTimeout = 60000;
      DefaultResponseTimeout = 60000;
  end;
  {$ENDIF}

  OpenAIException = class(Exception)
  private
    FCode: Int64;
    FParam: string;
    FType: string;
    FErrorCode: string;
    FHTTPStatus: Integer;
    FRequestId: string;
  public
    property &Type: string read FType write FType;
    /// Legacy numeric code. Use ErrorCode and HTTPStatus for API errors.
    property Code: Int64 read FCode write FCode;
    property ErrorCode: string read FErrorCode write FErrorCode;
    property HTTPStatus: Integer read FHTTPStatus write FHTTPStatus;
    property RequestId: string read FRequestId write FRequestId;
    property Param: string read FParam write FParam;
    constructor Create(const Text, &Type: string; const Param: string = ''; Code: Int64 = -1); reintroduce;
  end;

  OpenAIExceptionAPI = class(Exception);

  OpenAIExceptionTimeout = class(OpenAIExceptionAPI);

  /// <summary>
  /// An InvalidRequestError indicates that your request was malformed or
  // missing some required parameters, such as a token or an input.
  // This could be due to a typo, a formatting error, or a logic error in your code.
  /// </summary>
  OpenAIExceptionInvalidRequestError = class(OpenAIException);

  /// <summary>
  /// A `RateLimitError` indicates that you have hit your assigned rate limit.
  /// This means that you have sent too many tokens or requests in a given period of time,
  /// and our services have temporarily blocked you from sending more.
  /// </summary>
  OpenAIExceptionRateLimitError = class(OpenAIException);

  /// <summary>
  /// An `AuthenticationError` indicates that your API key or token was invalid,
  /// expired, or revoked. This could be due to a typo, a formatting error, or a security breach.
  /// </summary>
  OpenAIExceptionAuthenticationError = class(OpenAIException);

  /// <summary>
  /// This error message indicates that your account is not part of an organization
  /// </summary>
  OpenAIExceptionPermissionError = class(OpenAIException);

  /// <summary>
  /// This error message indicates that our servers are experiencing high
  /// traffic and are unable to process your request at the moment
  /// </summary>
  OpenAIExceptionTryAgain = class(OpenAIException);

  OpenAIExceptionInvalidResponse = class(OpenAIException);

  OpenAIPrepareException = class(OpenAIException);

  IAPIPrepare = interface
    ['{10B51102-8D50-40F5-AD6D-E44D9B22A56F}']
    procedure PrepareQuery(API: TOpenAIAPI);
  end;

  IRequestCancellation = interface
    ['{47E3B87C-9F66-44D4-9EC6-C946AA273A7E}']
    procedure Cancel;
    function IsCancelled: Boolean;
    procedure Attach(const Request: IURLRequest);
    procedure Detach;
  end;

  TRequestCancellation = class(TInterfacedObject, IRequestCancellation)
  private
    FCancelled, FWatching: Boolean;
    FRequest: IURLRequest;
  public
    procedure Cancel;
    function IsCancelled: Boolean;
    procedure Attach(const Request: IURLRequest);
    procedure Detach;
  end;

  TAPIRequestContext = class
    Headers: TNetHeaders;
    Status: Integer;
    Cancellation: IRequestCancellation;
  end;

  {$WARNINGS OFF}
  TOpenAIAPI = class
  public
    const
      URL_BASE = 'https://api.openai.com/v1';
  private
    FToken: string;
    FBaseUrl: string;
    FOrganization: string;
    FProject: string;
    FContexts: TObjectDictionary<Cardinal, TAPIRequestContext>;
    function Context: TAPIRequestContext;
    function GetLastHeaders: TNetHeaders;
    function GetLastStatus: Integer;
    function GetCancellation: IRequestCancellation;
    procedure SetCancellation(const Value: IRequestCancellation);
  private
    FMaxRetries: Integer;
    FRetryDelay: Integer;

    FIsAzure: Boolean;
    FAzureApiVersion: string;
    FAzureDeployment: string;
    FCustomHeaders: TNetHeaders;
    FProxySettings: TProxySettings;
    FConnectionTimeout: Integer;
    FSendTimeout: Integer;
    FResponseTimeout: Integer;
    FAssistantsVersion: string;
    FDisableBearerPrefix: Boolean;
    FPrepare: IAPIPrepare;
    FDisableTokenCheck: Boolean;
    procedure SetToken(const Value: string);
    procedure SetBaseUrl(const Value: string);
    procedure SetOrganization(const Value: string);
    procedure ParseAndRaiseError(Error: TError; Code: Int64);
    procedure ParseError(const Code: Int64; const ResponseText: string);
    procedure SetCustomHeaders(const Value: TNetHeaders);
    procedure SetProxySettings(const Value: TProxySettings);
    procedure SetConnectionTimeout(const Value: Integer);
    procedure SetResponseTimeout(const Value: Integer);
    procedure SetSendTimeout(const Value: Integer);
    procedure SetDisableTokenCheck(const Value: Boolean);
  protected
    procedure CaptureResponse(Status: Integer; const Headers: TNetHeaders);
    function GetHeaders: TNetHeaders; virtual;
    /// Single transport hook; responses and errors preserve HTTP metadata.
    function Send(const Method, Path: string; Body, Response: TStream; const Headers: TNetHeaders; Event: TReceiveDataCallback = nil): Integer; virtual;
    function GetRequestURL(const Path: string): string;
    function Get(const Path: string; Response: TStream): Integer; overload;
    function Delete(const Path: string; Response: TStream): Integer; overload;
    function Post(const Path: string; Response: TStream): Integer; overload;
    function Post(const Path: string; Body: TJSONObject; Response: TStream; OnReceiveData: TReceiveDataCallback = nil): Integer; overload;
    function Post(const Path: string; Body: TMultipartFormData; Response: TStream): Integer; overload;
    function ParseResponse<T: class, constructor>(const Code: Int64; const ResponseText: string): T;
    procedure CheckAPI;
    procedure CheckStreamError(const Message: TSSEMessage);
    function SendStream(const Method, Path: string; Body: TStream; const Headers: TNetHeaders; Event: TSSEEvent; RequireTerminal: Boolean): Boolean;
  public
    /// Raw text/SDP endpoints and multipart responses that are not JSON.
    /// Page is borrowed during the callback; clone any values retained by the caller.
    procedure EachPage(const Path: string; Event: TProc<TJSONResource>; ParamProc: TProc<TListParams> = nil; const ExtraHeaders: TNetHeaders = nil);
    function ListAll(const Path: string; ParamProc: TProc<TListParams> = nil; const ExtraHeaders: TNetHeaders = nil): TJSONResource;
    function WaitFor<TResult: TJSONResource, constructor>(const Path: string; const TerminalStatuses: TArray<string>; TimeoutMS: Integer = 120000; IntervalMS: Integer = 1000): TResult;
    function RequestText(const Method, Path: string; Body: TStream; const ContentType: string; const ExtraHeaders: TNetHeaders = nil): string;
    function GetClient: THTTPClient; virtual;
    function ConnectWebSocket(const Path: string; Transport: IWebSocketTransport = nil): TOpenAIWebSocket;
    class function EncodePath(const Value: string): string; static;
    class function MergeHeaders(const Base, Extra: TNetHeaders): TNetHeaders; static;
    function ResponseHeader(const Name: string): string;
    function Request<TResult: class, constructor; TParams: TJSONParam>(const Method, Path: string; ParamProc: TProc<TParams> = nil; const ExtraHeaders: TNetHeaders = nil): TResult;
    function RequestStream<TParams: TJSONParam>(const Method, Path: string; ParamProc: TProc<TParams>; Event: TSSEEvent; const ExtraHeaders: TNetHeaders = nil; RequireTerminal: Boolean = True): Boolean;
    function PostFormStream<TParams: TMultipartFormData, constructor>(const Path: string; ParamProc: TProc<TParams>; Event: TSSEEvent; RequireTerminal: Boolean = True): Boolean;
    function Get<TResult: class, constructor>(const Path: string): TResult; overload;
    function Get<TResult: class, constructor; TParams: TJSONParam>(const Path: string; ParamProc: TProc<TParams>): TResult; overload;
    procedure GetFile(const Path: string; Response: TStream; const ExtraHeaders: TNetHeaders = nil); overload;
    function Delete<TResult: class, constructor>(const Path: string): TResult; overload;
    function Post<TParams: TJSONParam>(const Path: string; ParamProc: TProc<TParams>; Response: TStream; Event: TReceiveDataCallback = nil): Boolean; overload;
    function Post<TResult: class, constructor; TParams: TJSONParam>(const Path: string; ParamProc: TProc<TParams>): TResult; overload;
    function Post<TResult: class, constructor>(const Path: string): TResult; overload;
    function PostForm<TResult: class, constructor; TParams: TMultipartFormData, constructor>(const Path: string; ParamProc: TProc<TParams>): TResult; overload;
  public
    constructor Create; overload;
    constructor Create(const AToken: string); overload;
    destructor Destroy; override;
    property Token: string read FToken write SetToken;
    property BaseUrl: string read FBaseUrl write SetBaseUrl;
    property Organization: string read FOrganization write SetOrganization;
    property Project: string read FProject write FProject;
    property LastResponseHeaders: TNetHeaders read GetLastHeaders;
    property LastHTTPStatus: Integer read GetLastStatus;
    /// Cancellation and response metadata are scoped to the calling thread.
    property Cancellation: IRequestCancellation read GetCancellation write SetCancellation;
    /// Retries are opt-in; streaming requests are never replayed.
    property MaxRetries: Integer read FMaxRetries write FMaxRetries;
    property RetryDelay: Integer read FRetryDelay write FRetryDelay;
    property ProxySettings: TProxySettings read FProxySettings write SetProxySettings;
    /// <summary> Property to set/get the ConnectionTimeout. Value is in milliseconds.
    ///  -1 - Infinite timeout. 0 - platform specific timeout. Supported by Windows, Linux, Android platforms. </summary>
    property ConnectionTimeout: Integer read FConnectionTimeout write SetConnectionTimeout;
    /// <summary> Property to set/get the SendTimeout. Value is in milliseconds.
    ///  -1 - Infinite timeout. 0 - platform specific timeout. Supported by Windows, macOS platforms. </summary>
    property SendTimeout: Integer read FSendTimeout write SetSendTimeout;
    /// <summary> Property to set/get the ResponseTimeout. Value is in milliseconds.
    ///  -1 - Infinite timeout. 0 - platform specific timeout. Supported by all platforms. </summary>
    property ResponseTimeout: Integer read FResponseTimeout write SetResponseTimeout;
    property IsAzure: Boolean read FIsAzure write FIsAzure;
    property DisableBearerPrefix: Boolean read FDisableBearerPrefix write FDisableBearerPrefix;
    property AzureApiVersion: string read FAzureApiVersion write FAzureApiVersion;
    property AzureDeployment: string read FAzureDeployment write FAzureDeployment;
    property CustomHeaders: TNetHeaders read FCustomHeaders write SetCustomHeaders;
    /// <summary>
    /// Example: v1, v2, ...
    /// </summary>
    property AssistantsVersion: string read FAssistantsVersion write FAssistantsVersion;
    property Prepare: IAPIPrepare read FPrepare write FPrepare;
    property DisableTokenCheck: Boolean read FDisableTokenCheck write SetDisableTokenCheck;
  end;
  {$WARNINGS ON}

  TOpenAIAPIRoute = class
  private
    FAPI: TOpenAIAPI;
    procedure SetAPI(const Value: TOpenAIAPI);
  public
    property API: TOpenAIAPI read FAPI write SetAPI;
    constructor CreateRoute(AAPI: TOpenAIAPI); reintroduce;
  end;

implementation

uses
  REST.Json, System.NetConsts, System.Math, System.Diagnostics,
  OpenAI.Utils.JSON.Cleaner;

procedure TOpenAIAPI.EachPage(const Path: string; Event: TProc<TJSONResource>; ParamProc: TProc<TListParams>; const ExtraHeaders: TNetHeaders);
var
  Params: TListParams;
  Page: TJSONResource;
  Next, Key: string;
  Seen: TDictionary<string, Boolean>;
  Backwards: Boolean;
begin
  Params := TListParams.Create;
  Seen := TDictionary<string, Boolean>.Create;
  try
    if Assigned(ParamProc) then
      ParamProc(Params);
    Backwards := Params.JSON.GetValue('before') <> nil;
    for Key in ['after', 'before', 'page'] do
      if Params.JSON.GetValue(Key) <> nil then
        Seen.AddOrSetValue(Key + ':' + Params.JSON.GetValue(Key).Value, True);
    repeat
      if (Cancellation <> nil) and Cancellation.IsCancelled then
        raise EAbort.Create('Request cancelled');
      Page := Request<TJSONResource, TListParams>('GET', Path,
        procedure(P: TListParams)
        begin
          P.JSON := Params.JSON.Clone as TJSONObject;
        end, ExtraHeaders);
      try
        if Assigned(Event) then
          Event(Page);
        if not Page.HasMore and (Page.NextPage = '') then
          Break;
        Next := Page.NextPage;
        if Next <> '' then
        begin
          Key := 'page';
          Params.Page(Next);
        end
        else if Backwards then
        begin
          Key := 'before';
          Next := Page.FirstId;
          Params.Before(Next);
        end
        else
        begin
          Key := 'after';
          Next := Page.LastId;
          Params.After(Next);
        end;
        if (Next = '') or Seen.ContainsKey(Key + ':' + Next) then
          raise OpenAIExceptionInvalidResponse.Create('Pagination cursor did not advance', '', '', LastHTTPStatus);
        Seen.Add(Key + ':' + Next, True);
      finally
        Page.Free;
      end;
    until False;
  finally
    Seen.Free;
    Params.Free;
  end;
end;

function TOpenAIAPI.ListAll(const Path: string; ParamProc: TProc<TListParams>; const ExtraHeaders: TNetHeaders): TJSONResource;
var
  Items: TJSONArray;
  JSON: TJSONObject;
begin
  Items := TJSONArray.Create;
  try
    EachPage(Path,
      procedure(Page: TJSONResource)
      var
        Data: TJSONValue;
      begin
        Data := Page.Value('data');
        if not (Data is TJSONArray) then
          raise EConvertError.Create('Expected a paginated data array');
        for var Value in TJSONArray(Data) do
          Items.AddElement(Value.Clone as TJSONValue);
      end, ParamProc, ExtraHeaders);
    JSON := TJSONObject.Create;
    try
      JSON.AddPair('data', Items);
      Items := nil;
      JSON.AddPair('has_more', TJSONFalse.Create);
      Result := TJSONResource.Create;
      try
        Result.LoadJSON(JSON.ToJSON);
      except
        Result.Free;
        raise;
      end;
    finally
      JSON.Free;
    end;
  finally
    Items.Free;
  end;
end;

function TOpenAIAPI.WaitFor<TResult>(const Path: string; const TerminalStatuses: TArray<string>; TimeoutMS, IntervalMS: Integer): TResult;
var
  Watch: TStopwatch;
  Status: string;
  Elapsed, Delay: Integer;
  Done: Boolean;
begin
  if (TimeoutMS < 0) or (IntervalMS < 1) or (Length(TerminalStatuses) = 0) then
    raise EArgumentException.Create('Invalid polling options');
  Watch := TStopwatch.StartNew;
  repeat
    if (Cancellation <> nil) and Cancellation.IsCancelled then
      raise EAbort.Create('Request cancelled');
    Result := Get<TResult>(Path);
    Done := False;
    try
      if Result.Status = '' then
        raise EConvertError.Create('Polling response has no status');
      for Status in TerminalStatuses do
        if SameText(Result.Status, Status) then
        begin
          Done := True;
          Break;
        end;
      if Done then
        Exit;
    finally
      if not Done then
        Result.Free;
    end;
    if Watch.ElapsedMilliseconds >= TimeoutMS then
      raise OpenAIExceptionTimeout.Create('Polling timed out');
    Delay := Min(Int64(IntervalMS), TimeoutMS - Watch.ElapsedMilliseconds);
    Elapsed := 0;
    while Elapsed < Delay do
    begin
      if (Cancellation <> nil) and Cancellation.IsCancelled then
        raise EAbort.Create('Request cancelled');
      TThread.Sleep(Cardinal(Min(50, Delay - Elapsed)));
      Inc(Elapsed, 50);
    end;
  until False;
end;

function TOpenAIAPI.RequestText(const Method, Path: string; Body: TStream; const ContentType: string; const ExtraHeaders: TNetHeaders): string;
var
  Response: TStringStream;
  Code: Integer;
begin
  Response := TStringStream.Create('', TEncoding.UTF8);
  try
    Code := Send(Method, Path, Body, Response,
      MergeHeaders(GetHeaders, ExtraHeaders) + [TNetHeader.Create('Content-Type', ContentType)]);
    if (Code < 200) or (Code > 299) then
      ParseError(Code, Response.DataString);
    Result := Response.DataString;
  finally
    Response.Free;
  end;
end;

function TOpenAIAPI.ConnectWebSocket(const Path: string; Transport: IWebSocketTransport): TOpenAIWebSocket;
var
  URL: string;
  Headers: TNetHeaders;
begin
  Headers := GetHeaders;
  URL := GetRequestURL(Path);
  if URL.StartsWith('https://', True) then
    URL := 'wss://' + URL.Substring(8)
  else if URL.StartsWith('http://', True) then
    URL := 'ws://' + URL.Substring(7)
  else
    raise EArgumentException.Create('Expected an HTTP API base URL');
  var Settings: TWebSocketSettings;
  Settings.Proxy := ProxySettings;
  Settings.ConnectionTimeout := ConnectionTimeout;
  Settings.SendTimeout := SendTimeout;
  Settings.ResponseTimeout := ResponseTimeout;
  Result := TOpenAIWebSocket.Create(URL, Headers, Transport, Settings);
end;

class function TOpenAIAPI.MergeHeaders(const Base, Extra: TNetHeaders): TNetHeaders;
var
  Header: TNetHeader;
  I: Integer;
  Found: Boolean;
begin
  Result := Copy(Base);
  for Header in Extra do
  begin
    Found := False;
    for I := 0 to High(Result) do
      if SameText(Result[I].Name, Header.Name) then
      begin
        Result[I] := Header;
        Found := True;
        Break;
      end;
    if not Found then
      Result := Result + [Header];
  end;
end;

class function TOpenAIAPI.EncodePath(const Value: string): string;
var
  B: Byte;
begin
  Result := '';
  for B in TEncoding.UTF8.GetBytes(Value) do
    if ((B >= 65) and (B <= 90)) or ((B >= 97) and (B <= 122)) or
      ((B >= 48) and (B <= 57)) or (B in [45, 46, 95, 126]) then
      Result := Result + Char(B)
    else
      Result := Result + '%' + IntToHex(B, 2);
end;

function TOpenAIAPI.ResponseHeader(const Name: string): string;
var
  Header: TNetHeader;
begin
  Result := '';
  for Header in GetLastHeaders do
    if SameText(Header.Name, Name) then
      Exit(Header.Value);
end;

function TOpenAIAPI.Context: TAPIRequestContext;
begin
  TMonitor.Enter(Self);
  try
    if not FContexts.TryGetValue(TThread.CurrentThread.ThreadID, Result) then
    begin
      Result := TAPIRequestContext.Create;
      FContexts.Add(TThread.CurrentThread.ThreadID, Result);
    end;
  finally
    TMonitor.Exit(Self);
  end;
end;

function TOpenAIAPI.GetLastHeaders: TNetHeaders;
begin
  Result := Copy(Context.Headers);
end;

function TOpenAIAPI.GetLastStatus: Integer;
begin
  Result := Context.Status;
end;

procedure TOpenAIAPI.CaptureResponse(Status: Integer; const Headers: TNetHeaders);
begin
  Context.Status := Status;
  Context.Headers := Copy(Headers);
end;

function TOpenAIAPI.GetCancellation: IRequestCancellation;
begin
  Result := Context.Cancellation;
end;

procedure TOpenAIAPI.SetCancellation(const Value: IRequestCancellation);
begin
  Context.Cancellation := Value;
end;

procedure TRequestCancellation.Cancel;
var
  StartWatch: Boolean;
  KeepAlive: IRequestCancellation;
begin
  TMonitor.Enter(Self);
  try
    FCancelled := True;
    StartWatch := (FRequest <> nil) and not FWatching;
    if StartWatch then
      FWatching := True;
    if FRequest <> nil then
      FRequest.Cancel;
  finally
    TMonitor.Exit(Self);
  end;
  if StartWatch then
  begin
    KeepAlive := Self;
    // The RTL resets the native cancelled flag when execution starts.
    // Repeat cancellation until Detach closes that small startup race.
    TThread.CreateAnonymousThread(
      procedure
      begin
        if KeepAlive = nil then
          Exit;
        repeat
          TMonitor.Enter(Self);
          try
            if FRequest = nil then
            begin
              FWatching := False;
              Exit;
            end;
            FRequest.Cancel;
          finally
            TMonitor.Exit(Self);
          end;
          TThread.Sleep(10);
        until False;
      end).Start;
  end;
end;

function TRequestCancellation.IsCancelled: Boolean;
begin
  TMonitor.Enter(Self);
  try
    Result := FCancelled;
  finally
    TMonitor.Exit(Self);
  end;
end;

procedure TRequestCancellation.Attach(const Request: IURLRequest);
begin
  TMonitor.Enter(Self);
  try
    FRequest := Request;
    if FCancelled then
      FRequest.Cancel;
  finally
    TMonitor.Exit(Self);
  end;
end;

procedure TRequestCancellation.Detach;
begin
  TMonitor.Enter(Self);
  try
    FRequest := nil;
  finally
    TMonitor.Exit(Self);
  end;
end;

function TOpenAIAPI.Send(const Method, Path: string; Body, Response: TStream; const Headers: TNetHeaders; Event: TReceiveDataCallback): Integer;
var
  Client: THTTPClient;
  Reply: IHTTPResponse;
  Request: IHTTPRequest;
  Attempt, Delay, Elapsed: Integer;
  Token: IRequestCancellation;
  BodyPosition, ResponsePosition: Int64;
  SafeToRetry: Boolean;
begin
  CaptureResponse(0, nil);
  Token := Cancellation;
  BodyPosition := 0;
  if Assigned(Body) then
    BodyPosition := Body.Position;
  ResponsePosition := Response.Position;
  Attempt := 0;
  SafeToRetry := SameText(Method, 'GET') or SameText(Method, 'HEAD') or
    SameText(Method, 'OPTIONS') or SameText(Method, 'PUT') or SameText(Method, 'DELETE');
  repeat
    if (Token <> nil) and Token.IsCancelled then
      Exit(0);
    Client := GetClient;
    try
      Client.ReceiveDataCallback := Event;
      Request := Client.GetRequest(Method, GetRequestURL(Path));
      Request.SourceStream := Body;
      if Token <> nil then
        Token.Attach(Request);
      try
        if (Token <> nil) and Token.IsCancelled then
          Exit(0);
        try
          Reply := Client.Execute(Request, Response, Headers);
          CaptureResponse(Reply.StatusCode, Reply.Headers);
          Result := Reply.StatusCode;
        except
          if (Token <> nil) and Token.IsCancelled then
            Exit(0);
          raise;
        end;
      finally
        if Token <> nil then
          Token.Detach;
        Request := nil;
      end;
    finally
      Client.Free;
    end;
    if Assigned(Event) or not SafeToRetry or (Attempt >= FMaxRetries) or
      not ((Result = 408) or (Result = 429) or (Result = 500) or (Result = 502) or (Result = 503) or (Result = 504)) then
      Break;
    Inc(Attempt);
    Delay := StrToIntDef(ResponseHeader('retry-after'), 0);
    if Delay > 0 then
      Delay := Min(Delay, 30) * 1000
    else
      Delay := Min(Max(FRetryDelay, 0), 30000 div (1 shl Min(Attempt - 1, 6))) * (1 shl Min(Attempt - 1, 6));
    Elapsed := 0;
    while Elapsed < Delay do
    begin
      if (Token <> nil) and Token.IsCancelled then
        Exit(0);
      TThread.Sleep(Cardinal(Min(50, Delay - Elapsed)));
      Inc(Elapsed, 50);
    end;
    if Assigned(Body) then
      Body.Position := BodyPosition;
    Response.Size := ResponsePosition;
    Response.Position := ResponsePosition;
  until False;
end;

function TOpenAIAPI.Request<TResult, TParams>(const Method, Path: string; ParamProc: TProc<TParams>; const ExtraHeaders: TNetHeaders): TResult;
var
  Params: TParams;
  Response, Body: TStringStream;
  Pair: TPair<string, string>;
  Target, Separator: string;
  Code: Integer;
  Headers: TNetHeaders;
begin
  Params := TParams.Create;
  Response := TStringStream.Create('', TEncoding.UTF8);
  Body := nil;
  try
    if Assigned(ParamProc) then
      ParamProc(Params);
    Target := Path;
    Headers := MergeHeaders(GetHeaders, ExtraHeaders);
    if SameText(Method, 'GET') or SameText(Method, 'DELETE') then
    begin
      for Pair in Params.ToStringPairs do
      begin
        if Target.Contains('?') then
          Separator := '&'
        else
          Separator := '?';
        Target := Target + Separator + EncodePath(Pair.Key) + '=' + EncodePath(Pair.Value);
      end;
    end
    else
    begin
      Body := Params.ToStream;
      Headers := Headers + [TNetHeader.Create('Content-Type', 'application/json')];
    end;
    Code := Send(Method, Target, Body, Response, Headers);
    Result := ParseResponse<TResult>(Code, Response.DataString);
  finally
    Body.Free;
    Response.Free;
    Params.Free;
  end;
end;

function TOpenAIAPI.SendStream(const Method, Path: string; Body: TStream; const Headers: TNetHeaders; Event: TSSEEvent; RequireTerminal: Boolean): Boolean;
var
  Parser: TSSEParser;
  Response: TSSEStream;
  Code, Count: Integer;
  PendingError: string;
  Token: IRequestCancellation;
  Terminal: Boolean;
begin
  Count := 0;
  PendingError := '';
  Token := Cancellation;
  Terminal := False;
  Parser := TSSEParser.Create(
    procedure(const Message: TSSEMessage; var Cancel: Boolean)
    var
      Parsed, ErrorValue: TJSONValue;
      Kind: string;
      Wrapper: TJSONParam;
    begin
      Inc(Count);
      if (Token <> nil) and Token.IsCancelled then
      begin
        Cancel := True;
        Exit;
      end;
      Parsed := nil;
      if Message.Data <> '[DONE]' then
      begin
        Parsed := TJSONObject.ParseJSONValue(Message.Data);
        if not (Parsed is TJSONObject) then
        begin
          Parsed.Free;
          raise OpenAIExceptionInvalidResponse.Create('Invalid SSE JSON event', '', '', 200);
        end;
      end;
      try
        Kind := Message.Event;
        ErrorValue := nil;
        if Parsed is TJSONObject then
        begin
          Kind := TJSONObject(Parsed).GetValue<string>('type', Kind);
          ErrorValue := Parsed.FindValue('error');
          if Kind = 'response.failed' then
            ErrorValue := Parsed.FindValue('response.error');
        end;
        if (ErrorValue is TJSONObject) or (Kind = 'error') then
        begin
          Wrapper := TJSONParam.Create;
          try
            if ErrorValue is TJSONObject then
              Wrapper.Add('error', ErrorValue.Clone as TJSONValue)
            else
              Wrapper.Add('error', Parsed.Clone as TJSONValue);
            PendingError := Wrapper.ToJsonString;
          finally
            Wrapper.Free;
          end;
          Cancel := True;
          Exit;
        end;
        if (Message.Data = '[DONE]') or (Kind = 'response.completed') or
          (Kind = 'response.incomplete') or (Kind = 'image_generation.completed') or
          (Kind = 'image_edit.completed') or (Kind = 'transcript.text.done') or
          (Kind = 'transcript.done') or (Kind = 'speech.audio.done') then
          Terminal := True;
        if Assigned(Event) then
          Event(Message, Cancel);
      finally
        Parsed.Free;
      end;
    end);
  Response := TSSEStream.Create(Parser);
  try
    try
      Code := Send(Method, Path, Body, Response, Headers,
        procedure(const Sender: TObject; AContentLength, AReadCount: Int64; var AAbort: Boolean)
        begin
          AAbort := Parser.Cancelled or ((Token <> nil) and Token.IsCancelled);
        end);
    except
      if PendingError <> '' then
        ParseError(200, PendingError);
      if Parser.Cancelled or ((Token <> nil) and Token.IsCancelled) then
        Exit(False);
      raise;
    end;
    if PendingError <> '' then
      ParseError(Code, PendingError);
    if (Token <> nil) and Token.IsCancelled then
      Exit(False);
    if Parser.Cancelled then
      Exit(False);
    if (Code < 200) or (Code > 299) then
      ParseError(Code, Response.ErrorText);
    if (ResponseHeader('Content-Type') <> '') and
      not ResponseHeader('Content-Type').ToLower.StartsWith('text/event-stream') then
      raise OpenAIExceptionInvalidResponse.Create('Expected text/event-stream', '', '', Code);
    Parser.Finish;
    if PendingError <> '' then
      ParseError(Code, PendingError);
    if Parser.Cancelled then
      Exit(False);
    if Count = 0 then
      raise OpenAIExceptionInvalidResponse.Create('Expected SSE events', '', '', Code);
    if RequireTerminal and not Terminal then
      raise OpenAIExceptionInvalidResponse.Create('SSE stream ended before its terminal event', '', '', Code);
    Result := True;
  finally
    Response.Free;
    Parser.Free;
  end;
end;

function TOpenAIAPI.RequestStream<TParams>(const Method, Path: string; ParamProc: TProc<TParams>; Event: TSSEEvent; const ExtraHeaders: TNetHeaders; RequireTerminal: Boolean): Boolean;
var
  Params: TParams;
  Body: TStringStream;
  Target, Separator: string;
  Pair: TPair<string, string>;
begin
  Params := TParams.Create;
  Body := nil;
  try
    if Assigned(ParamProc) then
      ParamProc(Params);
    Target := Path;
    if SameText(Method, 'GET') then
      for Pair in Params.ToStringPairs do
      begin
        if Target.Contains('?') then
          Separator := '&'
        else
          Separator := '?';
        Target := Target + Separator + EncodePath(Pair.Key) + '=' + EncodePath(Pair.Value);
      end
    else
      Body := Params.ToStream;
    Result := SendStream(Method, Target, Body,
      MergeHeaders(GetHeaders, ExtraHeaders) + [TNetHeader.Create('Content-Type', 'application/json'),
        TNetHeader.Create('Accept', 'text/event-stream')], Event, RequireTerminal);
  finally
    Body.Free;
    Params.Free;
  end;
end;

function TOpenAIAPI.PostFormStream<TParams>(const Path: string; ParamProc: TProc<TParams>; Event: TSSEEvent; RequireTerminal: Boolean): Boolean;
var
  Params: TParams;
begin
  Params := TParams.Create;
  try
    if Assigned(ParamProc) then
      ParamProc(Params);
    Result := SendStream('POST', Path, Params.Stream,
      GetHeaders + [TNetHeader.Create('Content-Type', Params.MimeTypeHeader),
        TNetHeader.Create('Accept', 'text/event-stream')], Event, RequireTerminal);
  finally
    Params.Free;
  end;
end;

constructor TOpenAIAPI.Create;
begin
  inherited;
  FContexts := TObjectDictionary<Cardinal, TAPIRequestContext>.Create([doOwnsValues]);
  // Defaults
  FConnectionTimeout := TURLClient.DefaultConnectionTimeout;
  FSendTimeout := TURLClient.DefaultSendTimeout;
  FResponseTimeout := TURLClient.DefaultResponseTimeout;
  FToken := '';
  FBaseUrl := URL_BASE;
  FIsAzure := False;
  FDisableBearerPrefix := False;
  FAzureApiVersion := '';
  FAzureDeployment := '';
  FDisableTokenCheck := False;
  FRetryDelay := 500;
end;

constructor TOpenAIAPI.Create(const AToken: string);
begin
  Create;
  Token := AToken;
end;

destructor TOpenAIAPI.Destroy;
begin
  FContexts.Free;
  inherited;
end;

function TOpenAIAPI.Post(const Path: string; Body: TJSONObject; Response: TStream; OnReceiveData: TReceiveDataCallback): Integer;
var
  Stream: TStringStream;
begin
  Stream := TStringStream.Create(Body.ToJSON, TEncoding.UTF8);
  try
    Result := Send('POST', Path, Stream, Response,
      GetHeaders + [TNetHeader.Create('Content-Type', 'application/json')], OnReceiveData);
  finally
    Stream.Free;
  end;
end;

function TOpenAIAPI.Get(const Path: string; Response: TStream): Integer;
begin
  Result := Send('GET', Path, nil, Response, GetHeaders);
end;

function TOpenAIAPI.Post(const Path: string; Body: TMultipartFormData; Response: TStream): Integer;
begin
  Result := Send('POST', Path, Body.Stream, Response,
    GetHeaders + [TNetHeader.Create('Content-Type', Body.MimeTypeHeader)]);
end;

function TOpenAIAPI.Post(const Path: string; Response: TStream): Integer;
begin
  Result := Send('POST', Path, nil, Response, GetHeaders);
end;

function TOpenAIAPI.Post<TResult, TParams>(const Path: string; ParamProc: TProc<TParams>): TResult;
var
  Response: TStringStream;
  Params: TParams;
  Code: Integer;
begin
  Response := TStringStream.Create('', TEncoding.UTF8);
  Params := TParams.Create;
  try
    if Assigned(ParamProc) then
      ParamProc(Params);
    Code := Post(Path, Params.JSON, Response);
    Result := ParseResponse<TResult>(Code, Response.DataString);
  finally
    Params.Free;
    Response.Free;
  end;
end;

function TOpenAIAPI.Post<TParams>(const Path: string; ParamProc: TProc<TParams>; Response: TStream; Event: TReceiveDataCallback): Boolean;
var
  Params: TParams;
  Code: Integer;
  Strings: TStringStream;
begin
  Params := TParams.Create;
  try
    if Assigned(ParamProc) then
      ParamProc(Params);
    Code := Post(Path, Params.JSON, Response, Event);
    case Code of
      200..299:
        Result := True;
    else
      Result := False;
      if Response is TStringStream then
        ParseError(Code, TStringStream(Response).DataString)
      else
      begin
        Strings := TStringStream.Create;
        try
          Response.Position := 0;
          Strings.LoadFromStream(Response);
          ParseError(Code, Strings.DataString);
        finally
          Strings.Free;
        end;
      end;
    end;
  finally
    Params.Free;
  end;
end;

function TOpenAIAPI.Post<TResult>(const Path: string): TResult;
var
  Response: TStringStream;
  Code: Integer;
begin
  Response := TStringStream.Create('', TEncoding.UTF8);
  try
    Code := Post(Path, Response);
    Result := ParseResponse<TResult>(Code, Response.DataString);
  finally
    Response.Free;
  end;
end;

function TOpenAIAPI.Delete(const Path: string; Response: TStream): Integer;
begin
  Result := Send('DELETE', Path, nil, Response, GetHeaders);
end;

function TOpenAIAPI.Delete<TResult>(const Path: string): TResult;
var
  Response: TStringStream;
  Code: Integer;
begin
  Response := TStringStream.Create('', TEncoding.UTF8);
  try
    Code := Delete(Path, Response);
    Result := ParseResponse<TResult>(Code, Response.DataString);
  finally
    Response.Free;
  end;
end;

function TOpenAIAPI.PostForm<TResult, TParams>(const Path: string; ParamProc: TProc<TParams>): TResult;
var
  Response: TStringStream;
  Params: TParams;
  Code: Integer;
begin
  Response := TStringStream.Create('', TEncoding.UTF8);
  Params := TParams.Create;
  try
    if Assigned(ParamProc) then
      ParamProc(Params);
    Code := Post(Path, Params, Response);
    Result := ParseResponse<TResult>(Code, Response.DataString);
  finally
    Params.Free;
    Response.Free;
  end;
end;

function TOpenAIAPI.Get<TResult, TParams>(const Path: string; ParamProc: TProc<TParams>): TResult;
var
  Response: TStringStream;
  Params: TParams;
  Pair: TPair<string, string>;
  Code: Integer;
  Pairs: TArray<string>;
  QPath: string;
begin
  Response := TStringStream.Create('', TEncoding.UTF8);
  Params := TParams.Create;
  try
    if Assigned(ParamProc) then
      ParamProc(Params);
    Pairs := [];
    for Pair in Params.ToStringPairs do
      Pairs := Pairs + [EncodePath(Pair.Key) + '=' + EncodePath(Pair.Value)];
    QPath := Path;
    if Length(Pairs) > 0 then
      if QPath.Contains('?') then
        QPath := QPath + '&' + string.Join('&', Pairs)
      else
        QPath := QPath + '?' + string.Join('&', Pairs);
    Code := Get(QPath, Response);
    Result := ParseResponse<TResult>(Code, Response.DataString);
  finally
    Params.Free;
    Response.Free;
  end;
end;

function TOpenAIAPI.Get<TResult>(const Path: string): TResult;
var
  Response: TStringStream;
  Code: Integer;
begin
  Response := TStringStream.Create('', TEncoding.UTF8);
  try
    Code := Get(Path, Response);
    Result := ParseResponse<TResult>(Code, Response.DataString);
  finally
    Response.Free;
  end;
end;

function TOpenAIAPI.GetClient: THTTPClient;
begin
  Result := THTTPClient.Create;
  Result.ProxySettings := FProxySettings;
  Result.ConnectionTimeout := FConnectionTimeout;
  Result.ResponseTimeout := FResponseTimeout;
  {$IF RTLVersion >= 35.0}
  Result.SendTimeout := FSendTimeout;
  {$ENDIF}
  Result.AcceptCharSet := 'utf-8';
end;

procedure TOpenAIAPI.GetFile(const Path: string; Response: TStream; const ExtraHeaders: TNetHeaders);
var
  Code: Integer;
  Text: TStringStream;
begin
  Code := Send('GET', Path, nil, Response, MergeHeaders(GetHeaders, ExtraHeaders));
  if (Code < 200) or (Code > 299) then
  begin
    Text := TStringStream.Create('', TEncoding.UTF8);
    try
      Response.Position := 0;
      Text.CopyFrom(Response, 0);
      ParseError(Code, Text.DataString);
    finally
      Text.Free;
    end;
  end;
end;

function TOpenAIAPI.GetHeaders: TNetHeaders;
begin
  CheckAPI;
  Result := FCustomHeaders;
  if IsAzure then
    Result := Result + [TNetHeader.Create('api-key', FToken)]
  else if DisableBearerPrefix then
    Result := Result + [TNetHeader.Create('Authorization', FToken)]
  else
    Result := Result + [TNetHeader.Create('Authorization', 'Bearer ' + FToken)];
  if not FOrganization.IsEmpty then
    Result := Result + [TNetHeader.Create('OpenAI-Organization', FOrganization)];
  if not FProject.IsEmpty then
    Result := Result + [TNetHeader.Create('OpenAI-Project', FProject)];
  if not FAssistantsVersion.IsEmpty then
    Result := Result + [TNetHeader.Create('OpenAI-Beta', 'assistants=' + FAssistantsVersion)];
end;

function TOpenAIAPI.GetRequestURL(const Path: string): string;
var
  Separator: string;
begin
  Result := FBaseURL.TrimRight(['/']) + '/';
  if IsAzure and not AzureDeployment.IsEmpty then
    Result := Result + EncodePath(AzureDeployment) + '/';
  Result := Result + Path;
  if IsAzure and not AzureApiVersion.IsEmpty then
  begin
    if Result.Contains('?') then
      Separator := '&'
    else
      Separator := '?';
    Result := Result + Separator + 'api-version=' + EncodePath(AzureApiVersion);
  end;
end;

procedure TOpenAIAPI.CheckStreamError(const Message: TSSEMessage);
var
  Parsed, ErrorValue: TJSONValue;
  Wrapper: TJSONParam;
begin
  if (Message.Data = '') or (Message.Data = '[DONE]') then
    Exit;
  Parsed := TJSONObject.ParseJSONValue(Message.Data);
  try
    if not (Parsed is TJSONObject) then
      Exit;
    ErrorValue := Parsed.FindValue('error');
    if ErrorValue is TJSONObject then
      ParseError(200, Message.Data);
    if (Message.Event = 'error') or
      (TJSONObject(Parsed).GetValue<string>('type', '') = 'error') then
    begin
      Wrapper := TJSONParam.Create;
      try
        Wrapper.Add('error', Parsed.Clone as TJSONValue);
        ParseError(200, Wrapper.ToJsonString);
      finally
        Wrapper.Free;
      end;
    end;
  finally
    Parsed.Free;
  end;
end;

procedure TOpenAIAPI.CheckAPI;
begin
  if Assigned(FPrepare) then
    FPrepare.PrepareQuery(Self);
  if not FDisableTokenCheck and FToken.IsEmpty then
    raise OpenAIExceptionAPI.Create('Token is empty!');
  if FBaseUrl.IsEmpty then
    raise OpenAIExceptionAPI.Create('Base url is empty!');
end;

procedure TOpenAIAPI.ParseAndRaiseError(Error: TError; Code: Int64);
var
  E: OpenAIException;
begin
  case Code of
    429:
      E := OpenAIExceptionRateLimitError.Create(Error.Message, Error.&Type, Error.Param, Code);
    400, 404, 415, 422:
      E := OpenAIExceptionInvalidRequestError.Create(Error.Message, Error.&Type, Error.Param, Code);
    401:
      E := OpenAIExceptionAuthenticationError.Create(Error.Message, Error.&Type, Error.Param, Code);
    403:
      E := OpenAIExceptionPermissionError.Create(Error.Message, Error.&Type, Error.Param, Code);
    408, 409, 500, 502, 503, 504:
      E := OpenAIExceptionTryAgain.Create(Error.Message, Error.&Type, Error.Param, Code);
  else
    E := OpenAIException.Create(Error.Message, Error.&Type, Error.Param, Code);
  end;
  E.ErrorCode := Error.ErrorCode;
  E.HTTPStatus := Code;
  E.RequestId := ResponseHeader('x-request-id');
  raise E;
end;

procedure TOpenAIAPI.ParseError(const Code: Int64; const ResponseText: string);
var
  Parsed, ErrorValue: TJSONValue;
  Error: TError;
begin
  if (Code = 0) and (Cancellation <> nil) and Cancellation.IsCancelled then
    raise EAbort.Create('Request cancelled');
  Parsed := TJSONObject.ParseJSONValue(ResponseText);
  Error := TError.Create;
  try
    Error.Message := 'HTTP ' + Code.ToString + ': ' + ResponseText;
    if Parsed is TJSONObject then
    begin
      ErrorValue := Parsed.FindValue('error');
      if ErrorValue is TJSONObject then
      begin
        Error.Message := TJSONObject(ErrorValue).GetValue<string>('message', Error.Message);
        Error.&Type := TJSONObject(ErrorValue).GetValue<string>('type', '');
        if Assigned(ErrorValue.FindValue('param')) and not (ErrorValue.FindValue('param') is TJSONNull) then
          Error.Param := ErrorValue.FindValue('param').Value;
        if Assigned(ErrorValue.FindValue('code')) and not (ErrorValue.FindValue('code') is TJSONNull) then
          Error.ErrorCode := ErrorValue.FindValue('code').Value;
      end;
    end;
    ParseAndRaiseError(Error, Code);
  finally
    Error.Free;
    Parsed.Free;
  end;
end;

function TOpenAIAPI.ParseResponse<T>(const Code: Int64; const ResponseText: string): T;
var
  JO: TJSONObject;
  {$IF CompilerVersion <= 35}
  ClearedJSON: string; // fix for Delphi < 11 versions
  {$ENDIF}
begin
  Result := nil;
  if (Code < 200) or (Code > 299) then
    ParseError(Code, ResponseText);
  if T.InheritsFrom(TJSONResource) then
  begin
    Result := T.Create;
    try
      if (Code = 204) and (ResponseText.Trim = '') then
        TJSONResource(Result).LoadJSON('{}')
      else
        TJSONResource(Result).LoadJSON(ResponseText);
    except
      Result.Free;
      raise;
    end;
    Exit;
  end;
  {$IF CompilerVersion <= 35}
  ClearedJSON := TJSONCleaner<T>.New.CleanJSON(ResponseText);
  {$ENDIF}
  var Parsed := TJSONObject.ParseJSONValue(ResponseText);
  if not (Parsed is TJSONObject) then
  begin
    Parsed.Free;
    raise OpenAIExceptionInvalidResponse.Create('Expected an API JSON object', '', '', Code);
  end;
  JO := TJSONObject(Parsed);
  try
    try
      {$IF CompilerVersion <= 35}
      Result := T.Create;
      var CleanObject := TJSONObject.ParseJSONValue(ClearedJSON) as TJSONObject;
      try
        TJson.JsonToObject(Result, CleanObject);
      finally
        CleanObject.Free;
      end;
      {$ELSE}
      Result := T.Create;
      TJson.JsonToObject(Result, JO);
      {$ENDIF}
    except
      on E: Exception do
      begin
        Result.Free;
        raise OpenAIExceptionInvalidResponse.Create('Invalid API response: ' + E.Message, '', '', Code);
      end;
    end;
  finally
    JO.Free;
  end;
  if not Assigned(Result) then
    raise OpenAIExceptionInvalidResponse.Create('Empty or invalid response', '', '', Code);
end;

procedure TOpenAIAPI.SetBaseUrl(const Value: string);
begin
  FBaseUrl := Value;
end;

procedure TOpenAIAPI.SetConnectionTimeout(const Value: Integer);
begin
  FConnectionTimeout := Value;
end;

procedure TOpenAIAPI.SetCustomHeaders(const Value: TNetHeaders);
begin
  FCustomHeaders := Value;
end;

procedure TOpenAIAPI.SetDisableTokenCheck(const Value: Boolean);
begin
  FDisableTokenCheck := Value;
end;

procedure TOpenAIAPI.SetOrganization(const Value: string);
begin
  FOrganization := Value;
end;

procedure TOpenAIAPI.SetProxySettings(const Value: TProxySettings);
begin
  FProxySettings := Value;
end;

procedure TOpenAIAPI.SetResponseTimeout(const Value: Integer);
begin
  FResponseTimeout := Value;
end;

procedure TOpenAIAPI.SetSendTimeout(const Value: Integer);
begin
  FSendTimeout := Value;
end;

procedure TOpenAIAPI.SetToken(const Value: string);
begin
  FToken := Value;
end;

{ OpenAIException }

constructor OpenAIException.Create(const Text, &Type, Param: string; Code: Int64);
begin
  inherited Create(Text);
  Self.&Type := &Type;
  Self.Code := Code;
  Self.Param := Param;
end;

{ TOpenAIAPIRoute }

constructor TOpenAIAPIRoute.CreateRoute(AAPI: TOpenAIAPI);
begin
  inherited Create;
  FAPI := AAPI;
end;

procedure TOpenAIAPIRoute.SetAPI(const Value: TOpenAIAPI);
begin
  FAPI := Value;
end;

end.

