unit OpenAI.Webhooks;

interface

uses
  System.SysUtils, System.JSON, System.Classes, OpenAI.API, OpenAI.API.Params,
  OpenAI.JSON, System.Hash, System.NetEncoding, System.DateUtils,
  System.Net.URLClient;

type
  TWebhookParams = class(TJSONParam)
  public
    function Name(const Value: string): TWebhookParams;
    function Url(const Value: string): TWebhookParams;
    function EventTypes(const Value: TArray<string>): TWebhookParams;
  end;

  EInvalidWebhookSignature = class(Exception);

  TWebhookVerifier = class
  public
    /// Verify the original UTF-8 body before deserialization; reject replayed deliveries.
    class procedure Verify(const Body, Secret: string; const Headers: TNetHeaders; ToleranceSeconds: Integer = 300; NowUnix: Int64 = 0); static;
    class function Unwrap(const Body, Secret: string; const Headers: TNetHeaders; ToleranceSeconds: Integer = 300; NowUnix: Int64 = 0): TJSONResource; static;
  end;

  TWebhooksRoute = class(TOpenAIAPIRoute)
  public
    function Create(ParamProc: TProc<TWebhookParams> = nil): TJSONResource;
    function List(ParamProc: TProc<TListParams> = nil): TJSONResource;
    function Retrieve(const WebhookId: string): TJSONResource;
    function Modify(const WebhookId: string; ParamProc: TProc<TWebhookParams> = nil): TJSONResource;
    function Delete(const WebhookId: string): TJSONResource;
    function RotateSecret(const WebhookId: string): TJSONResource;
    function Test(const WebhookId: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
  end;

implementation

function FindHeader(const Headers: TNetHeaders; const Name: string): string;
var
  H: TNetHeader;
begin
  Result := '';
  for H in Headers do
    if SameText(H.Name, Name) then
      Exit(H.Value);
end;

class procedure TWebhookVerifier.Verify(const Body, Secret: string; const Headers: TNetHeaders; ToleranceSeconds: Integer; NowUnix: Int64);
var
  Id, Timestamp, Signature, KeyText, Expected, Part: string;
  Unix: Int64;
  Key: TBytes;
  Difference, I: Integer;
begin
  if ToleranceSeconds < 0 then
    raise EArgumentException.Create('Negative webhook tolerance');
  Id := FindHeader(Headers, 'webhook-id');
  Timestamp := FindHeader(Headers, 'webhook-timestamp');
  Signature := FindHeader(Headers, 'webhook-signature');
  if (Id = '') or (Signature = '') or not TryStrToInt64(Timestamp, Unix) then
    raise EInvalidWebhookSignature.Create('Missing or invalid webhook headers');
  if NowUnix = 0 then
    NowUnix := DateTimeToUnix(TTimeZone.local.ToUniversalTime(Now), True);
  if (Unix < NowUnix - ToleranceSeconds) or (Unix > NowUnix + ToleranceSeconds) then
    raise EInvalidWebhookSignature.Create('Webhook timestamp outside tolerance');
  KeyText := Secret;
  if KeyText.StartsWith('whsec_') then
    KeyText := KeyText.Substring(6);
  try
    Key := TNetEncoding.Base64.DecodeStringToBytes(KeyText);
  except
    raise EInvalidWebhookSignature.Create('Invalid webhook signing secret');
  end;
  if Length(Key) = 0 then
    raise EInvalidWebhookSignature.Create('Empty webhook signing secret');
  Expected := TNetEncoding.Base64.EncodeBytesToString(THashSHA2.GetHMACAsBytes(
      TEncoding.UTF8.GetBytes(Id + '.' + Timestamp + '.' + Body), Key));
  for Part in Signature.Split([' ']) do
    if Part.StartsWith('v1,') and (Length(Part) = Length(Expected) + 3) then
    begin
      Difference := 0;
      for I := 1 to Length(Expected) do
        Difference := Difference or (Ord(Expected[I]) xor Ord(Part[I + 3]));
      if Difference = 0 then
        Exit;
    end;
  raise EInvalidWebhookSignature.Create('Webhook signature does not match');
end;

class function TWebhookVerifier.Unwrap(const Body, Secret: string; const Headers: TNetHeaders; ToleranceSeconds: Integer; NowUnix: Int64): TJSONResource;
begin
  Verify(Body, Secret, Headers, ToleranceSeconds, NowUnix);
  Result := TJSONResource.Create;
  try
    Result.LoadJSON(Body);
  except
    Result.Free;
    raise;
  end;
end;

function TWebhookParams.Name(const Value: string): TWebhookParams;
begin
  Result := TWebhookParams(Add('name', Value));
end;

function TWebhookParams.Url(const Value: string): TWebhookParams;
begin
  Result := TWebhookParams(Add('url', Value));
end;

function TWebhookParams.EventTypes(const Value: TArray<string>): TWebhookParams;
begin
  Result := TWebhookParams(Add('event_types', Value));
end;

function TWebhooksRoute.Create(ParamProc: TProc<TWebhookParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TWebhookParams>('POST', 'webhook_endpoints', ParamProc);
end;

function TWebhooksRoute.List(ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'webhook_endpoints', ParamProc);
end;

function TWebhooksRoute.Retrieve(const WebhookId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'webhook_endpoints/' + TOpenAIAPI.EncodePath(WebhookId));
end;

function TWebhooksRoute.Modify(const WebhookId: string; ParamProc: TProc<TWebhookParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TWebhookParams>('POST', 'webhook_endpoints/' + TOpenAIAPI.EncodePath(WebhookId), ParamProc);
end;

function TWebhooksRoute.Delete(const WebhookId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'webhook_endpoints/' + TOpenAIAPI.EncodePath(WebhookId));
end;

function TWebhooksRoute.RotateSecret(const WebhookId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'webhook_endpoints/' + TOpenAIAPI.EncodePath(WebhookId) + '/rotate_secret');
end;

function TWebhooksRoute.Test(const WebhookId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'webhook_endpoints/' + TOpenAIAPI.EncodePath(WebhookId) + '/test', ParamProc);
end;

end.

