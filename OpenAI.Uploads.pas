unit OpenAI.Uploads;

interface

uses
  System.SysUtils, System.JSON, System.Classes, OpenAI.API, OpenAI.API.Params,
  OpenAI.JSON, System.Net.Mime;

type
  TUploadParams = class(TJSONParam)
  public
    function Bytes(const Value: Int64): TUploadParams;
    function Filename(const Value: string): TUploadParams;
    function MimeType(const Value: string): TUploadParams;
    function Purpose(const Value: string): TUploadParams;
  end;

  TUploadCompleteParams = class(TJSONParam)
  public
    function PartIds(const Value: TArray<string>): TUploadCompleteParams;
    function Md5(const Value: string): TUploadCompleteParams;
  end;

  TUploadPartParams = class(TMultipartFormData)
    constructor Create; reintroduce;
    function Data(const FileName: string): TUploadPartParams; overload;
    function Data(const Stream: TStream; const FileName: string): TUploadPartParams; overload;
  end;

  TUploadsRoute = class(TOpenAIAPIRoute)
  public
    function Create(ParamProc: TProc<TUploadParams> = nil): TJSONResource;
    function Cancel(const UploadId: string): TJSONResource;
    function AddPart(const UploadId: string; ParamProc: TProc<TUploadPartParams>): TJSONResource;
    function Complete(const UploadId: string; ParamProc: TProc<TUploadCompleteParams> = nil): TJSONResource;
  end;

implementation

constructor TUploadPartParams.Create;
begin
  inherited Create(True);
end;

function TUploadPartParams.Data(const FileName: string): TUploadPartParams;
begin
  AddFile('data', FileName);
  Result := Self;
end;

function TUploadPartParams.Data(const Stream: TStream; const FileName: string): TUploadPartParams;
begin
  {$IF CompilerVersion <= 35}
  AddStream('data', Stream, FileName);
  {$ELSE}
  AddStream('data', Stream, False, FileName);
  {$ENDIF}
  Result := Self;
end;

function TUploadsRoute.AddPart(const UploadId: string; ParamProc: TProc<TUploadPartParams>): TJSONResource;
begin
  Result := API.PostForm<TJSONResource, TUploadPartParams>('uploads/' + TOpenAIAPI.EncodePath(UploadId) + '/parts', ParamProc);
end;

function TUploadParams.Bytes(const Value: Int64): TUploadParams;
begin
  Result := TUploadParams(Add('bytes', Value));
end;

function TUploadParams.FileName(const Value: string): TUploadParams;
begin
  Result := TUploadParams(Add('filename', Value));
end;

function TUploadParams.MimeType(const Value: string): TUploadParams;
begin
  Result := TUploadParams(Add('mime_type', Value));
end;

function TUploadParams.Purpose(const Value: string): TUploadParams;
begin
  Result := TUploadParams(Add('purpose', Value));
end;

function TUploadCompleteParams.PartIds(const Value: TArray<string>): TUploadCompleteParams;
begin
  Result := TUploadCompleteParams(Add('part_ids', Value));
end;

function TUploadCompleteParams.Md5(const Value: string): TUploadCompleteParams;
begin
  Result := TUploadCompleteParams(Add('md5', Value));
end;

function TUploadsRoute.Create(ParamProc: TProc<TUploadParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TUploadParams>('POST', 'uploads', ParamProc);
end;

function TUploadsRoute.Cancel(const UploadId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'uploads/' + TOpenAIAPI.EncodePath(UploadId) + '/cancel');
end;

function TUploadsRoute.Complete(const UploadId: string; ParamProc: TProc<TUploadCompleteParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TUploadCompleteParams>('POST', 'uploads/' + TOpenAIAPI.EncodePath(UploadId) + '/complete', ParamProc);
end;

end.

