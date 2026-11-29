unit OpenAI.Agents;

interface

uses
  System.SysUtils, System.Classes, System.JSON, OpenAI.API, OpenAI.API.Params,
  OpenAI.JSON, OpenAI.Streams, System.Net.URLClient;

type
  TAgentEnvironmentTemplateParams = class(TJSONParam)
  public
    function Name(const Value: string): TAgentEnvironmentTemplateParams;
    function Env(const Value: TJSONParam): TAgentEnvironmentTemplateParams;
    function Network(const Value: TJSONParam): TAgentEnvironmentTemplateParams;
    function Files(const Value: TArray<TJSONParam>): TAgentEnvironmentTemplateParams;
    function Skills(const Value: TArray<TJSONParam>): TAgentEnvironmentTemplateParams;
    function CapabilityDirectories(const Value: TArray<string>): TAgentEnvironmentTemplateParams;
  end;

  TAgentVaultParams = class(TJSONParam)
  public
    function Name(const Value: string): TAgentVaultParams;
    function Metadata(const Value: TJSONParam): TAgentVaultParams;
  end;

  TAgentCredentialParams = class(TJSONParam)
  public
    function Name(const Value: string): TAgentCredentialParams;
    function Auth(const Value: TJSONParam): TAgentCredentialParams;
    function Metadata(const Value: TJSONParam): TAgentCredentialParams;
  end;

  TAgentParams = class(TJSONParam)
  public
    function Model(const Value: string): TAgentParams;
    function Name(const Value: string): TAgentParams;
    function Instructions(const Value: string): TAgentParams;
    function Metadata(const Value: TJSONParam): TAgentParams;
    function Reasoning(const Value: TJSONParam): TAgentParams;
    function Text(const Value: TJSONParam): TAgentParams;
    function Tools(const Value: TArray<TJSONParam>): TAgentParams;
    function ServiceTier(const Value: string): TAgentParams;
    function MultiAgent(const Value: TJSONParam): TAgentParams;
  end;

  TAgentSessionParams = class(TJSONParam)
  public
    function Agent(const Value: TJSONParam): TAgentSessionParams;
    function Environment(const Value: TJSONParam): TAgentSessionParams;
    function Input(const Value: TArray<TJSONParam>): TAgentSessionParams;
    function Metadata(const Value: TJSONParam): TAgentSessionParams;
    function Stream(const Value: Boolean): TAgentSessionParams;
  end;

  TAgentsRoute = class(TOpenAIAPIRoute)
  public
    procedure DownloadArtifact(const SessionId, ArtifactId: string; Stream: TStream);
    function RetrieveEnvironment(const EnvironmentId: string): TJSONResource;
    function ListEnvironmentFiles(const EnvironmentId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function CreateEnvironmentFile(const EnvironmentId: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function CreateEnvironmentTemplate(ParamProc: TProc<TAgentEnvironmentTemplateParams> = nil): TJSONResource;
    function ListEnvironmentTemplates(ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveEnvironmentTemplate(const TemplateId: string): TJSONResource;
    function ModifyEnvironmentTemplate(const TemplateId: string; ParamProc: TProc<TAgentEnvironmentTemplateParams> = nil): TJSONResource;
    function DeleteEnvironmentTemplate(const TemplateId: string): TJSONResource;
    function ListArtifacts(const SessionId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveArtifact(const SessionId, ArtifactId: string): TJSONResource;
    function DeleteArtifact(const SessionId, ArtifactId: string): TJSONResource;
    function ListSubagents(const SessionId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveSubagent(const SessionId, SubagentId: string): TJSONResource;
    function ListSubagentItems(const SessionId, SubagentId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function ListTurns(const SessionId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveTurn(const SessionId, TurnId: string): TJSONResource;
    function ListTurnItems(const SessionId, TurnId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function ListTraces(const SessionId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function CreateVault(ParamProc: TProc<TAgentVaultParams> = nil): TJSONResource;
    function ListVaults(ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveVault(const VaultId: string): TJSONResource;
    function DeleteVault(const VaultId: string): TJSONResource;
    function CreateCredential(const VaultId: string; ParamProc: TProc<TAgentCredentialParams> = nil): TJSONResource;
    function ListCredentials(const VaultId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveCredential(const VaultId, CredentialId: string): TJSONResource;
    function ModifyCredential(const VaultId, CredentialId: string; ParamProc: TProc<TAgentCredentialParams> = nil): TJSONResource;
    function DeleteCredential(const VaultId, CredentialId: string): TJSONResource;
    /// Additional resources below /agents. Vaults use the named vault methods.
    function Request(const Method, ResourcePath: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function StreamEvents(const SessionId: string; Event: TSSEEvent; ParamProc: TProc<TJSONParam> = nil): Boolean;
    function CreateSessionStream(ParamProc: TProc<TAgentSessionParams>; Event: TSSEEvent): Boolean;
    function Create(ParamProc: TProc<TAgentParams> = nil): TJSONResource;
    function List(ParamProc: TProc<TListParams> = nil): TJSONResource;
    function Retrieve(const AgentId: string): TJSONResource;
    function Modify(const AgentId: string; ParamProc: TProc<TAgentParams> = nil): TJSONResource;
    function Delete(const AgentId: string): TJSONResource;
    function CreateSession(ParamProc: TProc<TAgentSessionParams> = nil): TJSONResource;
    function ListSessions(ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveSession(const SessionId: string): TJSONResource;
    function ModifySession(const SessionId: string; ParamProc: TProc<TAgentSessionParams> = nil): TJSONResource;
    function DeleteSession(const SessionId: string): TJSONResource;
    function CreateEvents(const SessionId: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function ListItems(const SessionId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
  end;

implementation

function TAgentsRoute.Request(const Method, ResourcePath: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>(Method, 'agents/' + ResourcePath.TrimLeft(['/']), ParamProc,
    [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.StreamEvents(const SessionId: string; Event: TSSEEvent; ParamProc: TProc<TJSONParam>): Boolean;
begin
  Result := API.RequestStream<TJSONParam>('GET', 'agents/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/events', ParamProc, Event,
    [TNetHeader.Create('OpenAI-Beta', 'agents=v1')], False);
end;

function TAgentsRoute.CreateSessionStream(ParamProc: TProc<TAgentSessionParams>; Event: TSSEEvent): Boolean;
begin
  Result := API.RequestStream<TAgentSessionParams>('POST', 'agents/sessions',
    procedure(Params: TAgentSessionParams)
    begin
      if Assigned(ParamProc) then
        ParamProc(Params);
      Params.Stream(True);
    end,
        Event, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')], False);
end;

function TAgentParams.Model(const Value: string): TAgentParams;
begin
  Result := TAgentParams(Add('model', Value));
end;

function TAgentParams.Name(const Value: string): TAgentParams;
begin
  Result := TAgentParams(Add('name', Value));
end;

function TAgentParams.Instructions(const Value: string): TAgentParams;
begin
  Result := TAgentParams(Add('instructions', Value));
end;

function TAgentParams.Metadata(const Value: TJSONParam): TAgentParams;
begin
  Result := TAgentParams(Add('metadata', Value));
end;

function TAgentParams.Reasoning(const Value: TJSONParam): TAgentParams;
begin
  Result := TAgentParams(Add('reasoning', Value));
end;

function TAgentParams.Text(const Value: TJSONParam): TAgentParams;
begin
  Result := TAgentParams(Add('text', Value));
end;

function TAgentParams.Tools(const Value: TArray<TJSONParam>): TAgentParams;
begin
  Result := TAgentParams(Add('tools', Value));
end;

function TAgentParams.ServiceTier(const Value: string): TAgentParams;
begin
  Result := TAgentParams(Add('service_tier', Value));
end;

function TAgentParams.MultiAgent(const Value: TJSONParam): TAgentParams;
begin
  Result := TAgentParams(Add('multi_agent', Value));
end;

function TAgentSessionParams.Agent(const Value: TJSONParam): TAgentSessionParams;
begin
  Result := TAgentSessionParams(Add('agent', Value));
end;

function TAgentSessionParams.Environment(const Value: TJSONParam): TAgentSessionParams;
begin
  Result := TAgentSessionParams(Add('environment', Value));
end;

function TAgentSessionParams.Input(const Value: TArray<TJSONParam>): TAgentSessionParams;
begin
  Result := TAgentSessionParams(Add('input', Value));
end;

function TAgentSessionParams.Metadata(const Value: TJSONParam): TAgentSessionParams;
begin
  Result := TAgentSessionParams(Add('metadata', Value));
end;

function TAgentSessionParams.Stream(const Value: Boolean): TAgentSessionParams;
begin
  Result := TAgentSessionParams(Add('stream', Value));
end;

function TAgentsRoute.Create(ParamProc: TProc<TAgentParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TAgentParams>('POST', 'agents', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.List(ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'agents', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.Retrieve(const AgentId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'agents/' + TOpenAIAPI.EncodePath(AgentId), nil, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.Modify(const AgentId: string; ParamProc: TProc<TAgentParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TAgentParams>('POST', 'agents/' + TOpenAIAPI.EncodePath(AgentId), ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.Delete(const AgentId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'agents/' + TOpenAIAPI.EncodePath(AgentId), nil, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.CreateSession(ParamProc: TProc<TAgentSessionParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TAgentSessionParams>('POST', 'agents/sessions', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.ListSessions(ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'agents/sessions', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.RetrieveSession(const SessionId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'agents/sessions/' + TOpenAIAPI.EncodePath(SessionId), nil, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.ModifySession(const SessionId: string; ParamProc: TProc<TAgentSessionParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TAgentSessionParams>('POST', 'agents/sessions/' + TOpenAIAPI.EncodePath(SessionId), ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.DeleteSession(const SessionId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'agents/sessions/' + TOpenAIAPI.EncodePath(SessionId), nil, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.CreateEvents(const SessionId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'agents/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/events', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.ListItems(const SessionId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'agents/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/items', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.RetrieveEnvironment(const EnvironmentId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'agents/environments/' + TOpenAIAPI.EncodePath(EnvironmentId), nil, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.ListEnvironmentFiles(const EnvironmentId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'agents/environments/' + TOpenAIAPI.EncodePath(EnvironmentId) + '/files', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.CreateEnvironmentFile(const EnvironmentId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'agents/environments/' + TOpenAIAPI.EncodePath(EnvironmentId) + '/files', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.CreateEnvironmentTemplate(ParamProc: TProc<TAgentEnvironmentTemplateParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TAgentEnvironmentTemplateParams>('POST', 'agents/environments/templates', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.ListEnvironmentTemplates(ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'agents/environments/templates', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.RetrieveEnvironmentTemplate(const TemplateId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'agents/environments/templates/' + TOpenAIAPI.EncodePath(TemplateId), nil, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.ModifyEnvironmentTemplate(const TemplateId: string; ParamProc: TProc<TAgentEnvironmentTemplateParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TAgentEnvironmentTemplateParams>('POST', 'agents/environments/templates/' + TOpenAIAPI.EncodePath(TemplateId), ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.DeleteEnvironmentTemplate(const TemplateId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'agents/environments/templates/' + TOpenAIAPI.EncodePath(TemplateId), nil, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.ListArtifacts(const SessionId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'agents/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/artifacts', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.RetrieveArtifact(const SessionId, ArtifactId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'agents/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/artifacts/' + TOpenAIAPI.EncodePath(ArtifactId), nil, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.DeleteArtifact(const SessionId, ArtifactId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'agents/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/artifacts/' + TOpenAIAPI.EncodePath(ArtifactId), nil, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.ListSubagents(const SessionId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'agents/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/subagents', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.RetrieveSubagent(const SessionId, SubagentId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'agents/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/subagents/' + TOpenAIAPI.EncodePath(SubagentId), nil, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.ListSubagentItems(const SessionId, SubagentId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'agents/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/subagents/' + TOpenAIAPI.EncodePath(SubagentId) + '/items', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.ListTurns(const SessionId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'agents/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/turns', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.RetrieveTurn(const SessionId, TurnId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'agents/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/turns/' + TOpenAIAPI.EncodePath(TurnId), nil, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.ListTurnItems(const SessionId, TurnId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'agents/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/turns/' + TOpenAIAPI.EncodePath(TurnId) + '/items', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.ListTraces(const SessionId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'agents/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/traces', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.CreateVault(ParamProc: TProc<TAgentVaultParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TAgentVaultParams>('POST', 'vaults', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.ListVaults(ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'vaults', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.RetrieveVault(const VaultId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'vaults/' + TOpenAIAPI.EncodePath(VaultId), nil, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.DeleteVault(const VaultId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'vaults/' + TOpenAIAPI.EncodePath(VaultId), nil, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.CreateCredential(const VaultId: string; ParamProc: TProc<TAgentCredentialParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TAgentCredentialParams>('POST', 'vaults/' + TOpenAIAPI.EncodePath(VaultId) + '/credentials', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.ListCredentials(const VaultId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'vaults/' + TOpenAIAPI.EncodePath(VaultId) + '/credentials', ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.RetrieveCredential(const VaultId, CredentialId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'vaults/' + TOpenAIAPI.EncodePath(VaultId) + '/credentials/' + TOpenAIAPI.EncodePath(CredentialId), nil, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.ModifyCredential(const VaultId, CredentialId: string; ParamProc: TProc<TAgentCredentialParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TAgentCredentialParams>('POST', 'vaults/' + TOpenAIAPI.EncodePath(VaultId) + '/credentials/' + TOpenAIAPI.EncodePath(CredentialId), ParamProc, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentsRoute.DeleteCredential(const VaultId, CredentialId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'vaults/' + TOpenAIAPI.EncodePath(VaultId) + '/credentials/' + TOpenAIAPI.EncodePath(CredentialId), nil, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

function TAgentEnvironmentTemplateParams.Name(const Value: string): TAgentEnvironmentTemplateParams;
begin
  Result := TAgentEnvironmentTemplateParams(Add('name', Value));
end;

function TAgentEnvironmentTemplateParams.Env(const Value: TJSONParam): TAgentEnvironmentTemplateParams;
begin
  Result := TAgentEnvironmentTemplateParams(Add('env', Value));
end;

function TAgentEnvironmentTemplateParams.Network(const Value: TJSONParam): TAgentEnvironmentTemplateParams;
begin
  Result := TAgentEnvironmentTemplateParams(Add('network', Value));
end;

function TAgentEnvironmentTemplateParams.Files(const Value: TArray<TJSONParam>): TAgentEnvironmentTemplateParams;
begin
  Result := TAgentEnvironmentTemplateParams(Add('files', Value));
end;

function TAgentEnvironmentTemplateParams.Skills(const Value: TArray<TJSONParam>): TAgentEnvironmentTemplateParams;
begin
  Result := TAgentEnvironmentTemplateParams(Add('skills', Value));
end;

function TAgentEnvironmentTemplateParams.CapabilityDirectories(const Value: TArray<string>): TAgentEnvironmentTemplateParams;
begin
  Result := TAgentEnvironmentTemplateParams(Add('capability_directories', Value));
end;

function TAgentVaultParams.Name(const Value: string): TAgentVaultParams;
begin
  Result := TAgentVaultParams(Add('name', Value));
end;

function TAgentVaultParams.Metadata(const Value: TJSONParam): TAgentVaultParams;
begin
  Result := TAgentVaultParams(Add('metadata', Value));
end;

function TAgentCredentialParams.Name(const Value: string): TAgentCredentialParams;
begin
  Result := TAgentCredentialParams(Add('name', Value));
end;

function TAgentCredentialParams.Auth(const Value: TJSONParam): TAgentCredentialParams;
begin
  Result := TAgentCredentialParams(Add('auth', Value));
end;

function TAgentCredentialParams.Metadata(const Value: TJSONParam): TAgentCredentialParams;
begin
  Result := TAgentCredentialParams(Add('metadata', Value));
end;

procedure TAgentsRoute.DownloadArtifact(const SessionId, ArtifactId: string; Stream: TStream);
begin
  API.GetFile('agents/sessions/' + TOpenAIAPI.EncodePath(SessionId) + '/artifacts/' +
    TOpenAIAPI.EncodePath(ArtifactId) + '/content', Stream, [TNetHeader.Create('OpenAI-Beta', 'agents=v1')]);
end;

end.

