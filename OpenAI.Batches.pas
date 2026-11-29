unit OpenAI.Batches;

interface

uses
  System.SysUtils, System.JSON, System.Classes, OpenAI.API, OpenAI.API.Params,
  OpenAI.JSON;

type
  TBatchParams = class(TJSONParam)
  public
    constructor Create; override;
    function InputFileId(const Value: string): TBatchParams;
    function Endpoint(const Value: string): TBatchParams;
    function CompletionWindow(const Value: string): TBatchParams;
    function Metadata(const Value: TJSONParam): TBatchParams;
    function OutputExpiresAfter(const Value: TJSONParam): TBatchParams;
  end;

  TBatchesRoute = class(TOpenAIAPIRoute)
  public
    function Create(ParamProc: TProc<TBatchParams> = nil): TJSONResource;
    function List(ParamProc: TProc<TListParams> = nil): TJSONResource;
    function Retrieve(const BatchId: string): TJSONResource;
    function Cancel(const BatchId: string): TJSONResource;
  end;

implementation

constructor TBatchParams.Create;
begin
  inherited;
  CompletionWindow('24h');
end;

function TBatchParams.InputFileId(const Value: string): TBatchParams;
begin
  Result := TBatchParams(Add('input_file_id', Value));
end;

function TBatchParams.Endpoint(const Value: string): TBatchParams;
begin
  Result := TBatchParams(Add('endpoint', Value));
end;

function TBatchParams.CompletionWindow(const Value: string): TBatchParams;
begin
  Result := TBatchParams(Add('completion_window', Value));
end;

function TBatchParams.Metadata(const Value: TJSONParam): TBatchParams;
begin
  Result := TBatchParams(Add('metadata', Value));
end;

function TBatchParams.OutputExpiresAfter(const Value: TJSONParam): TBatchParams;
begin
  Result := TBatchParams(Add('output_expires_after', Value));
end;

function TBatchesRoute.Create(ParamProc: TProc<TBatchParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TBatchParams>('POST', 'batches', ParamProc);
end;

function TBatchesRoute.List(ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'batches', ParamProc);
end;

function TBatchesRoute.Retrieve(const BatchId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'batches/' + TOpenAIAPI.EncodePath(BatchId));
end;

function TBatchesRoute.Cancel(const BatchId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'batches/' + TOpenAIAPI.EncodePath(BatchId) + '/cancel');
end;

end.

