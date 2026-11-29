unit OpenAI.Containers;

interface

uses
  System.SysUtils, System.JSON, System.Classes, OpenAI.API, OpenAI.API.Params,
  OpenAI.JSON, System.Net.Mime;

type
  TContainerParams = class(TJSONParam)
  public
    function Name(const Value: string): TContainerParams;
    function FileIds(const Value: TArray<string>): TContainerParams;
    function ExpiresAfter(const Value: TJSONParam): TContainerParams;
    function MemoryLimit(const Value: string): TContainerParams;
    function NetworkPolicy(const Value: TJSONParam): TContainerParams;
    function Skills(const Value: TArray<TJSONParam>): TContainerParams;
  end;

  TContainerFileParams = class(TMultipartFormData)
    constructor Create; reintroduce;
    function FileId(const Value: string): TContainerFileParams;
    function  &File(const FileName: string): TContainerFileParams; overload;
    function  &File(const Stream: TStream; const FileName: string): TContainerFileParams; overload;
  end;

  TContainersRoute = class(TOpenAIAPIRoute)
  public
    procedure DownloadFile(const ContainerId, FileId: string; Stream: TStream);
    function CreateFile(const ContainerId: string; ParamProc: TProc<TContainerFileParams>): TJSONResource;
    function Create(ParamProc: TProc<TContainerParams> = nil): TJSONResource;
    function List(ParamProc: TProc<TListParams> = nil): TJSONResource;
    function Retrieve(const ContainerId: string): TJSONResource;
    function Delete(const ContainerId: string): TJSONResource;
    function ListFiles(const ContainerId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveFile(const ContainerId: string; const FileId: string): TJSONResource;
    function DeleteFile(const ContainerId: string; const FileId: string): TJSONResource;
  end;

implementation

constructor TContainerFileParams.Create;
begin
  inherited Create(True);
end;

function TContainerFileParams.FileId(const Value: string): TContainerFileParams;
begin
  AddField('file_id', Value);
  Result := Self;
end;

function TContainerFileParams.&File(const FileName: string): TContainerFileParams;
begin
  AddFile('file', FileName);
  Result := Self;
end;

function TContainerFileParams.&File(const Stream: TStream; const FileName: string): TContainerFileParams;
begin
  {$IF CompilerVersion <= 35}
  AddStream('file', Stream, FileName);
  {$ELSE}
  AddStream('file', Stream, False, FileName);
  {$ENDIF}
  Result := Self;
end;

function TContainersRoute.CreateFile(const ContainerId: string; ParamProc: TProc<TContainerFileParams>): TJSONResource;
begin
  Result := API.PostForm<TJSONResource, TContainerFileParams>('containers/' + TOpenAIAPI.EncodePath(ContainerId) + '/files', ParamProc);
end;

procedure TContainersRoute.DownloadFile(const ContainerId, FileId: string; Stream: TStream);
begin
  API.GetFile('containers/' + TOpenAIAPI.EncodePath(ContainerId) + '/files/' + TOpenAIAPI.EncodePath(FileId) + '/content', Stream);
end;

function TContainerParams.Name(const Value: string): TContainerParams;
begin
  Result := TContainerParams(Add('name', Value));
end;

function TContainerParams.FileIds(const Value: TArray<string>): TContainerParams;
begin
  Result := TContainerParams(Add('file_ids', Value));
end;

function TContainerParams.ExpiresAfter(const Value: TJSONParam): TContainerParams;
begin
  Result := TContainerParams(Add('expires_after', Value));
end;

function TContainerParams.MemoryLimit(const Value: string): TContainerParams;
begin
  Result := TContainerParams(Add('memory_limit', Value));
end;

function TContainerParams.NetworkPolicy(const Value: TJSONParam): TContainerParams;
begin
  Result := TContainerParams(Add('network_policy', Value));
end;

function TContainerParams.Skills(const Value: TArray<TJSONParam>): TContainerParams;
begin
  Result := TContainerParams(Add('skills', Value));
end;

function TContainersRoute.Create(ParamProc: TProc<TContainerParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TContainerParams>('POST', 'containers', ParamProc);
end;

function TContainersRoute.List(ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'containers', ParamProc);
end;

function TContainersRoute.Retrieve(const ContainerId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'containers/' + TOpenAIAPI.EncodePath(ContainerId));
end;

function TContainersRoute.Delete(const ContainerId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'containers/' + TOpenAIAPI.EncodePath(ContainerId));
end;

function TContainersRoute.ListFiles(const ContainerId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'containers/' + TOpenAIAPI.EncodePath(ContainerId) + '/files', ParamProc);
end;

function TContainersRoute.RetrieveFile(const ContainerId: string; const FileId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'containers/' + TOpenAIAPI.EncodePath(ContainerId) + '/files/' + TOpenAIAPI.EncodePath(FileId));
end;

function TContainersRoute.DeleteFile(const ContainerId: string; const FileId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'containers/' + TOpenAIAPI.EncodePath(ContainerId) + '/files/' + TOpenAIAPI.EncodePath(FileId));
end;

end.

