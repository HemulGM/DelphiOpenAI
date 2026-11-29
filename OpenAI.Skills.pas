unit OpenAI.Skills;

interface

uses
  System.SysUtils, System.JSON, System.Classes, OpenAI.API, OpenAI.API.Params,
  OpenAI.JSON, System.Net.Mime;

type
  TSkillParams = class(TJSONParam)
  public
    function DefaultVersion(const Value: string): TSkillParams;
  end;

  TSkillUploadParams = class(TMultipartFormData)
    constructor Create; reintroduce;
    function Files(const FileNames: TArray<string>): TSkillUploadParams; overload;
    function Files(const RootDirectory: string; const FileNames: TArray<string>): TSkillUploadParams; overload;
    function Directory(const RootDirectory: string): TSkillUploadParams;
    function AddSkillFile(const LocalFileName, RelativeFileName: string): TSkillUploadParams;
    function ZipFile(const FileName: string): TSkillUploadParams;
  end;

  TSkillsRoute = class(TOpenAIAPIRoute)
  public
    function Create(ParamProc: TProc<TSkillUploadParams>): TJSONResource;
    function CreateVersion(const SkillId: string; ParamProc: TProc<TSkillUploadParams>): TJSONResource;
    procedure Download(const SkillId: string; Stream: TStream);
    procedure DownloadVersion(const SkillId, Version: string; Stream: TStream);
    function List(ParamProc: TProc<TListParams> = nil): TJSONResource;
    function Retrieve(const SkillId: string): TJSONResource;
    function Modify(const SkillId: string; ParamProc: TProc<TSkillParams> = nil): TJSONResource;
    function Delete(const SkillId: string): TJSONResource;
    function ListVersions(const SkillId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveVersion(const SkillId: string; const Version: string): TJSONResource;
    function DeleteVersion(const SkillId: string; const Version: string): TJSONResource;
  end;

implementation

uses
  System.IOUtils;

constructor TSkillUploadParams.Create;
begin
  inherited Create(True);
end;

function TSkillUploadParams.AddSkillFile(const LocalFileName, RelativeFileName: string): TSkillUploadParams;
var
  Stream: TFileStream;
  Name: string;
begin
  Name := RelativeFileName.Replace('\', '/');
  if Name.StartsWith('/') or Name.Contains(':') or Name.Contains('../') or
    (Name = '..') or not Name.Contains('/') then
    raise EArgumentException.Create('Skill filename must include its root folder and stay inside it');
  Stream := TFileStream.Create(LocalFileName, fmOpenRead or fmShareDenyWrite);
  try
    {$IF CompilerVersion <= 35}
    AddStream('files[]', Stream, Name);
    {$ELSE}
    AddStream('files[]', Stream, True, Name);
    {$ENDIF}
    Stream := nil;
  finally
    Stream.Free;
  end;
  Result := Self;
end;

function TSkillUploadParams.Files(const RootDirectory: string; const FileNames: TArray<string>): TSkillUploadParams;
var
  Root, Prefix, Name, FullName, Bundle: string;
begin
  Root := ExcludeTrailingPathDelimiter(TPath.GetFullPath(RootDirectory));
  Prefix := IncludeTrailingPathDelimiter(Root);
  Bundle := TPath.GetFileName(Root);
  for Name in FileNames do
  begin
    FullName := TPath.GetFullPath(Name);
    {$IFDEF MSWINDOWS}
    if not FullName.StartsWith(Prefix, True) then
    {$ELSE}
      if not FullName.StartsWith(Prefix) then
    {$ENDIF}
        raise EArgumentException.Create('Skill file is outside the root directory');
    AddSkillFile(FullName, Bundle + '/' + FullName.Substring(Length(Prefix)));
  end;
  Result := Self;
end;

function TSkillUploadParams.Files(const FileNames: TArray<string>): TSkillUploadParams;
var
  Name, Root: string;
begin
  Root := '';
  for Name in FileNames do
    if SameText(TPath.GetFileName(Name), 'SKILL.md') then
    begin
      if Root <> '' then
        raise EArgumentException.Create('Skill bundle contains multiple SKILL.md files');
      Root := TPath.GetDirectoryName(TPath.GetFullPath(Name));
    end;
  if Root = '' then
    raise EArgumentException.Create('Skill bundle requires SKILL.md at its root');
  Result := Files(Root, FileNames);
end;

function TSkillUploadParams.Directory(const RootDirectory: string): TSkillUploadParams;
begin
  Result := Files(RootDirectory, TDirectory.GetFiles(RootDirectory, '*', TSearchOption.soAllDirectories));
end;

function TSkillUploadParams.ZipFile(const FileName: string): TSkillUploadParams;
begin
  AddFile('files', FileName);
  Result := Self;
end;

function TSkillsRoute.Create(ParamProc: TProc<TSkillUploadParams>): TJSONResource;
begin
  Result := API.PostForm<TJSONResource, TSkillUploadParams>('skills', ParamProc);
end;

function TSkillsRoute.CreateVersion(const SkillId: string; ParamProc: TProc<TSkillUploadParams>): TJSONResource;
begin
  Result := API.PostForm<TJSONResource, TSkillUploadParams>('skills/' + TOpenAIAPI.EncodePath(SkillId) + '/versions', ParamProc);
end;

procedure TSkillsRoute.Download(const SkillId: string; Stream: TStream);
begin
  API.GetFile('skills/' + TOpenAIAPI.EncodePath(SkillId) + '/content', Stream);
end;

procedure TSkillsRoute.DownloadVersion(const SkillId, Version: string; Stream: TStream);
begin
  API.GetFile('skills/' + TOpenAIAPI.EncodePath(SkillId) + '/versions/' + TOpenAIAPI.EncodePath(Version) + '/content', Stream);
end;

function TSkillParams.DefaultVersion(const Value: string): TSkillParams;
begin
  Result := TSkillParams(Add('default_version', Value));
end;

function TSkillsRoute.List(ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'skills', ParamProc);
end;

function TSkillsRoute.Retrieve(const SkillId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'skills/' + TOpenAIAPI.EncodePath(SkillId));
end;

function TSkillsRoute.Modify(const SkillId: string; ParamProc: TProc<TSkillParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TSkillParams>('POST', 'skills/' + TOpenAIAPI.EncodePath(SkillId), ParamProc);
end;

function TSkillsRoute.Delete(const SkillId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'skills/' + TOpenAIAPI.EncodePath(SkillId));
end;

function TSkillsRoute.ListVersions(const SkillId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'skills/' + TOpenAIAPI.EncodePath(SkillId) + '/versions', ParamProc);
end;

function TSkillsRoute.RetrieveVersion(const SkillId: string; const Version: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'skills/' + TOpenAIAPI.EncodePath(SkillId) + '/versions/' + TOpenAIAPI.EncodePath(Version));
end;

function TSkillsRoute.DeleteVersion(const SkillId: string; const Version: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'skills/' + TOpenAIAPI.EncodePath(SkillId) + '/versions/' + TOpenAIAPI.EncodePath(Version));
end;

end.

