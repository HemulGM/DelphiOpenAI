unit OpenAI.VectorStores;

interface

uses
  System.SysUtils, System.JSON, System.Classes, OpenAI.API, OpenAI.API.Params,
  OpenAI.JSON;

type
  TVectorStoreParams = class(TJSONParam)
  public
    function Name(const Value: string): TVectorStoreParams;
    function FileIds(const Value: TArray<string>): TVectorStoreParams;
    function Metadata(const Value: TJSONParam): TVectorStoreParams;
    function ExpiresAfter(const Value: TJSONParam): TVectorStoreParams;
    function ChunkingStrategy(const Value: TJSONParam): TVectorStoreParams;
  end;

  TVectorStoreFileParams = class(TJSONParam)
  public
    function FileId(const Value: string): TVectorStoreFileParams;
    function FileIds(const Value: TArray<string>): TVectorStoreFileParams;
    function Files(const Value: TArray<TJSONParam>): TVectorStoreFileParams;
    function Attributes(const Value: TJSONParam): TVectorStoreFileParams;
    function ChunkingStrategy(const Value: TJSONParam): TVectorStoreFileParams;
  end;

  TVectorStoreSearchParams = class(TJSONParam)
  public
    function Query(const Value: string): TVectorStoreSearchParams; overload;
    function Query(const Value: TArray<string>): TVectorStoreSearchParams; overload;
    function MaxNumResults(const Value: Integer): TVectorStoreSearchParams;
    function Filters(const Value: TJSONParam): TVectorStoreSearchParams;
    function RankingOptions(const Value: TJSONParam): TVectorStoreSearchParams;
    function RewriteQuery(const Value: Boolean): TVectorStoreSearchParams;
  end;

  TVectorStoresRoute = class(TOpenAIAPIRoute)
  public
    function Create(ParamProc: TProc<TVectorStoreParams> = nil): TJSONResource;
    function List(ParamProc: TProc<TListParams> = nil): TJSONResource;
    function Retrieve(const VectorStoreId: string): TJSONResource;
    function Modify(const VectorStoreId: string; ParamProc: TProc<TVectorStoreParams> = nil): TJSONResource;
    function Delete(const VectorStoreId: string): TJSONResource;
    function Search(const VectorStoreId: string; ParamProc: TProc<TVectorStoreSearchParams> = nil): TJSONResource;
    function CreateFile(const VectorStoreId: string; ParamProc: TProc<TVectorStoreFileParams> = nil): TJSONResource;
    function ListFiles(const VectorStoreId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveFile(const VectorStoreId: string; const FileId: string): TJSONResource;
    function ModifyFile(const VectorStoreId: string; const FileId: string; ParamProc: TProc<TVectorStoreFileParams> = nil): TJSONResource;
    function DeleteFile(const VectorStoreId: string; const FileId: string): TJSONResource;
    function FileContent(const VectorStoreId: string; const FileId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function CreateFileBatch(const VectorStoreId: string; ParamProc: TProc<TVectorStoreFileParams> = nil): TJSONResource;
    function RetrieveFileBatch(const VectorStoreId: string; const BatchId: string): TJSONResource;
    function CancelFileBatch(const VectorStoreId: string; const BatchId: string): TJSONResource;
    function ListFileBatchFiles(const VectorStoreId: string; const BatchId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
  end;

implementation

function TVectorStoreSearchParams.Query(const Value: TArray<string>): TVectorStoreSearchParams;
begin
  Result := TVectorStoreSearchParams(Add('query', Value));
end;

function TVectorStoreParams.Name(const Value: string): TVectorStoreParams;
begin
  Result := TVectorStoreParams(Add('name', Value));
end;

function TVectorStoreParams.FileIds(const Value: TArray<string>): TVectorStoreParams;
begin
  Result := TVectorStoreParams(Add('file_ids', Value));
end;

function TVectorStoreParams.Metadata(const Value: TJSONParam): TVectorStoreParams;
begin
  Result := TVectorStoreParams(Add('metadata', Value));
end;

function TVectorStoreParams.ExpiresAfter(const Value: TJSONParam): TVectorStoreParams;
begin
  Result := TVectorStoreParams(Add('expires_after', Value));
end;

function TVectorStoreParams.ChunkingStrategy(const Value: TJSONParam): TVectorStoreParams;
begin
  Result := TVectorStoreParams(Add('chunking_strategy', Value));
end;

function TVectorStoreFileParams.FileId(const Value: string): TVectorStoreFileParams;
begin
  Result := TVectorStoreFileParams(Add('file_id', Value));
end;

function TVectorStoreFileParams.FileIds(const Value: TArray<string>): TVectorStoreFileParams;
begin
  Result := TVectorStoreFileParams(Add('file_ids', Value));
end;

function TVectorStoreFileParams.Files(const Value: TArray<TJSONParam>): TVectorStoreFileParams;
begin
  Result := TVectorStoreFileParams(Add('files', Value));
end;

function TVectorStoreFileParams.Attributes(const Value: TJSONParam): TVectorStoreFileParams;
begin
  Result := TVectorStoreFileParams(Add('attributes', Value));
end;

function TVectorStoreFileParams.ChunkingStrategy(const Value: TJSONParam): TVectorStoreFileParams;
begin
  Result := TVectorStoreFileParams(Add('chunking_strategy', Value));
end;

function TVectorStoreSearchParams.Query(const Value: string): TVectorStoreSearchParams;
begin
  Result := TVectorStoreSearchParams(Add('query', Value));
end;

function TVectorStoreSearchParams.MaxNumResults(const Value: Integer): TVectorStoreSearchParams;
begin
  Result := TVectorStoreSearchParams(Add('max_num_results', Value));
end;

function TVectorStoreSearchParams.Filters(const Value: TJSONParam): TVectorStoreSearchParams;
begin
  Result := TVectorStoreSearchParams(Add('filters', Value));
end;

function TVectorStoreSearchParams.RankingOptions(const Value: TJSONParam): TVectorStoreSearchParams;
begin
  Result := TVectorStoreSearchParams(Add('ranking_options', Value));
end;

function TVectorStoreSearchParams.RewriteQuery(const Value: Boolean): TVectorStoreSearchParams;
begin
  Result := TVectorStoreSearchParams(Add('rewrite_query', Value));
end;

function TVectorStoresRoute.Create(ParamProc: TProc<TVectorStoreParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TVectorStoreParams>('POST', 'vector_stores', ParamProc);
end;

function TVectorStoresRoute.List(ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'vector_stores', ParamProc);
end;

function TVectorStoresRoute.Retrieve(const VectorStoreId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'vector_stores/' + TOpenAIAPI.EncodePath(VectorStoreId));
end;

function TVectorStoresRoute.Modify(const VectorStoreId: string; ParamProc: TProc<TVectorStoreParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TVectorStoreParams>('POST', 'vector_stores/' + TOpenAIAPI.EncodePath(VectorStoreId), ParamProc);
end;

function TVectorStoresRoute.Delete(const VectorStoreId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'vector_stores/' + TOpenAIAPI.EncodePath(VectorStoreId));
end;

function TVectorStoresRoute.Search(const VectorStoreId: string; ParamProc: TProc<TVectorStoreSearchParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TVectorStoreSearchParams>('POST', 'vector_stores/' + TOpenAIAPI.EncodePath(VectorStoreId) + '/search', ParamProc);
end;

function TVectorStoresRoute.CreateFile(const VectorStoreId: string; ParamProc: TProc<TVectorStoreFileParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TVectorStoreFileParams>('POST', 'vector_stores/' + TOpenAIAPI.EncodePath(VectorStoreId) + '/files', ParamProc);
end;

function TVectorStoresRoute.ListFiles(const VectorStoreId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'vector_stores/' + TOpenAIAPI.EncodePath(VectorStoreId) + '/files', ParamProc);
end;

function TVectorStoresRoute.RetrieveFile(const VectorStoreId: string; const FileId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'vector_stores/' + TOpenAIAPI.EncodePath(VectorStoreId) + '/files/' + TOpenAIAPI.EncodePath(FileId) + '');
end;

function TVectorStoresRoute.ModifyFile(const VectorStoreId: string; const FileId: string; ParamProc: TProc<TVectorStoreFileParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TVectorStoreFileParams>('POST', 'vector_stores/' + TOpenAIAPI.EncodePath(VectorStoreId) + '/files/' + TOpenAIAPI.EncodePath(FileId) + '', ParamProc);
end;

function TVectorStoresRoute.DeleteFile(const VectorStoreId: string; const FileId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'vector_stores/' + TOpenAIAPI.EncodePath(VectorStoreId) + '/files/' + TOpenAIAPI.EncodePath(FileId) + '');
end;

function TVectorStoresRoute.FileContent(const VectorStoreId: string; const FileId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'vector_stores/' + TOpenAIAPI.EncodePath(VectorStoreId) + '/files/' + TOpenAIAPI.EncodePath(FileId) + '/content', ParamProc);
end;

function TVectorStoresRoute.CreateFileBatch(const VectorStoreId: string; ParamProc: TProc<TVectorStoreFileParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TVectorStoreFileParams>('POST', 'vector_stores/' + TOpenAIAPI.EncodePath(VectorStoreId) + '/file_batches', ParamProc);
end;

function TVectorStoresRoute.RetrieveFileBatch(const VectorStoreId: string; const BatchId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'vector_stores/' + TOpenAIAPI.EncodePath(VectorStoreId) + '/file_batches/' + TOpenAIAPI.EncodePath(BatchId) + '');
end;

function TVectorStoresRoute.CancelFileBatch(const VectorStoreId: string; const BatchId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'vector_stores/' + TOpenAIAPI.EncodePath(VectorStoreId) + '/file_batches/' + TOpenAIAPI.EncodePath(BatchId) + '/cancel');
end;

function TVectorStoresRoute.ListFileBatchFiles(const VectorStoreId: string; const BatchId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'vector_stores/' + TOpenAIAPI.EncodePath(VectorStoreId) + '/file_batches/' + TOpenAIAPI.EncodePath(BatchId) + '/files', ParamProc);
end;

end.

