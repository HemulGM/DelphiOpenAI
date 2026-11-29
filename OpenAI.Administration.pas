unit OpenAI.Administration;

interface

uses
  System.SysUtils, System.JSON, System.Classes, OpenAI.API, OpenAI.API.Params,
  OpenAI.JSON;

type
  TAdminGroupParams = class(TJSONParam)
  public
    function Name(const Value: string): TAdminGroupParams;
  end;

  TAdminRoleParams = class(TJSONParam)
  public
    function RoleName(const Value: string): TAdminRoleParams;
    function Description(const Value: string): TAdminRoleParams;
    function Permissions(const Value: TArray<string>): TAdminRoleParams;
  end;

  TAdminCertificateParams = class(TJSONParam)
  public
    function Name(const Value: string): TAdminCertificateParams;
    function Certificate(const Value: string): TAdminCertificateParams;
  end;

  TUsageParams = class(TJSONParam)
  public
    function StartTime(const Value: Int64): TUsageParams;
    function EndTime(const Value: Int64): TUsageParams;
    function BucketWidth(const Value: string): TUsageParams;
    function GroupBy(const Value: TArray<string>): TUsageParams;
    function ProjectIds(const Value: TArray<string>): TUsageParams;
    function UserIds(const Value: TArray<string>): TUsageParams;
    function ApiKeyIds(const Value: TArray<string>): TUsageParams;
    function Models(const Value: TArray<string>): TUsageParams;
    function Page(const Value: string): TUsageParams;
    function Limit(const Value: Integer): TUsageParams;
  end;

  TAdministrationRoute = class(TOpenAIAPIRoute)
  public
    function CreateGroup(ParamProc: TProc<TAdminGroupParams> = nil): TJSONResource;
    function ListGroups(ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveGroup(const GroupId: string): TJSONResource;
    function ModifyGroup(const GroupId: string; ParamProc: TProc<TAdminGroupParams> = nil): TJSONResource;
    function DeleteGroup(const GroupId: string): TJSONResource;
    function CreateRole(ParamProc: TProc<TAdminRoleParams> = nil): TJSONResource;
    function ListRoles(ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveRole(const RoleId: string): TJSONResource;
    function ModifyRole(const RoleId: string; ParamProc: TProc<TAdminRoleParams> = nil): TJSONResource;
    function DeleteRole(const RoleId: string): TJSONResource;
    function CreateCertificate(ParamProc: TProc<TAdminCertificateParams> = nil): TJSONResource;
    function ListCertificates(ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveCertificate(const CertificateId: string): TJSONResource;
    function ModifyCertificate(const CertificateId: string; ParamProc: TProc<TAdminCertificateParams> = nil): TJSONResource;
    function DeleteCertificate(const CertificateId: string): TJSONResource;
    function ActivateCertificates(ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function DeactivateCertificates(ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function CreateAdminKey(ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function ListAdminKeys(ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveAdminKey(const KeyId: string): TJSONResource;
    function DeleteAdminKey(const KeyId: string): TJSONResource;
    function RetrieveUser(const UserId: string): TJSONResource;
    function ModifyUser(const UserId: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function DeleteUser(const UserId: string): TJSONResource;
    function RetrieveInvite(const InviteId: string): TJSONResource;
    function DeleteInvite(const InviteId: string): TJSONResource;
    function ListProjectUsers(const ProjectId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveProjectUser(const ProjectId, UserId: string): TJSONResource;
    function DeleteProjectUser(const ProjectId, UserId: string): TJSONResource;
    function CreateProjectUser(const ProjectId: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function ModifyProjectUser(const ProjectId, UserId: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function ListProjectServiceAccounts(const ProjectId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveProjectServiceAccount(const ProjectId, ServiceAccountId: string): TJSONResource;
    function DeleteProjectServiceAccount(const ProjectId, ServiceAccountId: string): TJSONResource;
    function CreateProjectServiceAccount(const ProjectId: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function ListProjectKeys(const ProjectId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveProjectKey(const ProjectId, KeyId: string): TJSONResource;
    function DeleteProjectKey(const ProjectId, KeyId: string): TJSONResource;
    function ListProjectRateLimits(const ProjectId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function ModifyProjectRateLimit(const ProjectId, RateLimitId: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function AssignGroupRole(const GroupId: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function ListGroupRoles(const GroupId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveGroupRole(const GroupId, RoleId: string): TJSONResource;
    function RemoveGroupRole(const GroupId, RoleId: string): TJSONResource;
    function AssignGroupUser(const GroupId: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function ListGroupUsers(const GroupId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveGroupUser(const GroupId, UserId: string): TJSONResource;
    function RemoveGroupUser(const GroupId, UserId: string): TJSONResource;
    function UsageDetails(const Resource: string; ParamProc: TProc<TUsageParams> = nil): TJSONResource;
    function CostDetails(ParamProc: TProc<TUsageParams> = nil): TJSONResource;
    /// Covers organization resources, including groups, roles, keys, limits and certificates.
    function Request(const Method, ResourcePath: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function ListProjects(ParamProc: TProc<TListParams> = nil): TJSONResource;
    function CreateProject(ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function RetrieveProject(const ProjectId: string): TJSONResource;
    function ModifyProject(const ProjectId: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function ArchiveProject(const ProjectId: string): TJSONResource;
    function ListUsers(ParamProc: TProc<TListParams> = nil): TJSONResource;
    function Invite(ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function ListInvites(ParamProc: TProc<TListParams> = nil): TJSONResource;
    function ListAuditLogs(ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function Costs(ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function Usage(const Resource: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
  end;

implementation

function TAdministrationRoute.Request(const Method, ResourcePath: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>(Method, 'organization/' + ResourcePath.TrimLeft(['/']), ParamProc);
end;

function TAdministrationRoute.ListProjects(ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'organization/projects', ParamProc);
end;

function TAdministrationRoute.CreateProject(ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'organization/projects', ParamProc);
end;

function TAdministrationRoute.RetrieveProject(const ProjectId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'organization/projects/' + TOpenAIAPI.EncodePath(ProjectId));
end;

function TAdministrationRoute.ModifyProject(const ProjectId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'organization/projects/' + TOpenAIAPI.EncodePath(ProjectId), ParamProc);
end;

function TAdministrationRoute.ArchiveProject(const ProjectId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'organization/projects/' + TOpenAIAPI.EncodePath(ProjectId) + '/archive');
end;

function TAdministrationRoute.ListUsers(ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'organization/users', ParamProc);
end;

function TAdministrationRoute.Invite(ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'organization/invites', ParamProc);
end;

function TAdministrationRoute.ListInvites(ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'organization/invites', ParamProc);
end;

function TAdministrationRoute.ListAuditLogs(ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'organization/audit_logs', ParamProc);
end;

function TAdministrationRoute.Costs(ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'organization/costs', ParamProc);
end;

function TAdministrationRoute.Usage(const Resource: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'organization/usage/' + TOpenAIAPI.EncodePath(Resource), ParamProc);
end;

function TAdministrationRoute.CreateGroup(ParamProc: TProc<TAdminGroupParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TAdminGroupParams>('POST', 'organization/groups', ParamProc);
end;

function TAdministrationRoute.ListGroups(ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'organization/groups', ParamProc);
end;

function TAdministrationRoute.RetrieveGroup(const GroupId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'organization/groups/' + TOpenAIAPI.EncodePath(GroupId), nil);
end;

function TAdministrationRoute.ModifyGroup(const GroupId: string; ParamProc: TProc<TAdminGroupParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TAdminGroupParams>('POST', 'organization/groups/' + TOpenAIAPI.EncodePath(GroupId), ParamProc);
end;

function TAdministrationRoute.DeleteGroup(const GroupId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'organization/groups/' + TOpenAIAPI.EncodePath(GroupId), nil);
end;

function TAdministrationRoute.CreateRole(ParamProc: TProc<TAdminRoleParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TAdminRoleParams>('POST', 'organization/roles', ParamProc);
end;

function TAdministrationRoute.ListRoles(ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'organization/roles', ParamProc);
end;

function TAdministrationRoute.RetrieveRole(const RoleId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'organization/roles/' + TOpenAIAPI.EncodePath(RoleId), nil);
end;

function TAdministrationRoute.ModifyRole(const RoleId: string; ParamProc: TProc<TAdminRoleParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TAdminRoleParams>('POST', 'organization/roles/' + TOpenAIAPI.EncodePath(RoleId), ParamProc);
end;

function TAdministrationRoute.DeleteRole(const RoleId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'organization/roles/' + TOpenAIAPI.EncodePath(RoleId), nil);
end;

function TAdministrationRoute.CreateCertificate(ParamProc: TProc<TAdminCertificateParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TAdminCertificateParams>('POST', 'organization/certificates', ParamProc);
end;

function TAdministrationRoute.ListCertificates(ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'organization/certificates', ParamProc);
end;

function TAdministrationRoute.RetrieveCertificate(const CertificateId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'organization/certificates/' + TOpenAIAPI.EncodePath(CertificateId), nil);
end;

function TAdministrationRoute.ModifyCertificate(const CertificateId: string; ParamProc: TProc<TAdminCertificateParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TAdminCertificateParams>('POST', 'organization/certificates/' + TOpenAIAPI.EncodePath(CertificateId), ParamProc);
end;

function TAdministrationRoute.DeleteCertificate(const CertificateId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'organization/certificates/' + TOpenAIAPI.EncodePath(CertificateId), nil);
end;

function TAdministrationRoute.ActivateCertificates(ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'organization/certificates/activate', ParamProc);
end;

function TAdministrationRoute.DeactivateCertificates(ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'organization/certificates/deactivate', ParamProc);
end;

function TAdministrationRoute.CreateAdminKey(ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'organization/admin_api_keys', ParamProc);
end;

function TAdministrationRoute.ListAdminKeys(ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'organization/admin_api_keys', ParamProc);
end;

function TAdministrationRoute.RetrieveAdminKey(const KeyId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'organization/admin_api_keys/' + TOpenAIAPI.EncodePath(KeyId), nil);
end;

function TAdministrationRoute.DeleteAdminKey(const KeyId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'organization/admin_api_keys/' + TOpenAIAPI.EncodePath(KeyId), nil);
end;

function TAdministrationRoute.RetrieveUser(const UserId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'organization/users/' + TOpenAIAPI.EncodePath(UserId), nil);
end;

function TAdministrationRoute.ModifyUser(const UserId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'organization/users/' + TOpenAIAPI.EncodePath(UserId), ParamProc);
end;

function TAdministrationRoute.DeleteUser(const UserId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'organization/users/' + TOpenAIAPI.EncodePath(UserId), nil);
end;

function TAdministrationRoute.RetrieveInvite(const InviteId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'organization/invites/' + TOpenAIAPI.EncodePath(InviteId), nil);
end;

function TAdministrationRoute.DeleteInvite(const InviteId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'organization/invites/' + TOpenAIAPI.EncodePath(InviteId), nil);
end;

function TAdministrationRoute.ListProjectUsers(const ProjectId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'organization/projects/' + TOpenAIAPI.EncodePath(ProjectId) + '/users', ParamProc);
end;

function TAdministrationRoute.RetrieveProjectUser(const ProjectId, UserId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'organization/projects/' + TOpenAIAPI.EncodePath(ProjectId) + '/users/' + TOpenAIAPI.EncodePath(UserId), nil);
end;

function TAdministrationRoute.DeleteProjectUser(const ProjectId, UserId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'organization/projects/' + TOpenAIAPI.EncodePath(ProjectId) + '/users/' + TOpenAIAPI.EncodePath(UserId), nil);
end;

function TAdministrationRoute.CreateProjectUser(const ProjectId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'organization/projects/' + TOpenAIAPI.EncodePath(ProjectId) + '/users', ParamProc);
end;

function TAdministrationRoute.ModifyProjectUser(const ProjectId, UserId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'organization/projects/' + TOpenAIAPI.EncodePath(ProjectId) + '/users/' + TOpenAIAPI.EncodePath(UserId), ParamProc);
end;

function TAdministrationRoute.ListProjectServiceAccounts(const ProjectId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'organization/projects/' + TOpenAIAPI.EncodePath(ProjectId) + '/service_accounts', ParamProc);
end;

function TAdministrationRoute.RetrieveProjectServiceAccount(const ProjectId, ServiceAccountId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'organization/projects/' + TOpenAIAPI.EncodePath(ProjectId) + '/service_accounts/' + TOpenAIAPI.EncodePath(ServiceAccountId), nil);
end;

function TAdministrationRoute.DeleteProjectServiceAccount(const ProjectId, ServiceAccountId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'organization/projects/' + TOpenAIAPI.EncodePath(ProjectId) + '/service_accounts/' + TOpenAIAPI.EncodePath(ServiceAccountId), nil);
end;

function TAdministrationRoute.CreateProjectServiceAccount(const ProjectId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'organization/projects/' + TOpenAIAPI.EncodePath(ProjectId) + '/service_accounts', ParamProc);
end;

function TAdministrationRoute.ListProjectKeys(const ProjectId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'organization/projects/' + TOpenAIAPI.EncodePath(ProjectId) + '/api_keys', ParamProc);
end;

function TAdministrationRoute.RetrieveProjectKey(const ProjectId, KeyId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'organization/projects/' + TOpenAIAPI.EncodePath(ProjectId) + '/api_keys/' + TOpenAIAPI.EncodePath(KeyId), nil);
end;

function TAdministrationRoute.DeleteProjectKey(const ProjectId, KeyId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'organization/projects/' + TOpenAIAPI.EncodePath(ProjectId) + '/api_keys/' + TOpenAIAPI.EncodePath(KeyId), nil);
end;

function TAdministrationRoute.ListProjectRateLimits(const ProjectId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'organization/projects/' + TOpenAIAPI.EncodePath(ProjectId) + '/rate_limits', ParamProc);
end;

function TAdministrationRoute.ModifyProjectRateLimit(const ProjectId, RateLimitId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'organization/projects/' + TOpenAIAPI.EncodePath(ProjectId) + '/rate_limits/' + TOpenAIAPI.EncodePath(RateLimitId), ParamProc);
end;

function TAdministrationRoute.AssignGroupRole(const GroupId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'organization/groups/' + TOpenAIAPI.EncodePath(GroupId) + '/roles', ParamProc);
end;

function TAdministrationRoute.ListGroupRoles(const GroupId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'organization/groups/' + TOpenAIAPI.EncodePath(GroupId) + '/roles', ParamProc);
end;

function TAdministrationRoute.RetrieveGroupRole(const GroupId, RoleId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'organization/groups/' + TOpenAIAPI.EncodePath(GroupId) + '/roles/' + TOpenAIAPI.EncodePath(RoleId), nil);
end;

function TAdministrationRoute.RemoveGroupRole(const GroupId, RoleId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'organization/groups/' + TOpenAIAPI.EncodePath(GroupId) + '/roles/' + TOpenAIAPI.EncodePath(RoleId), nil);
end;

function TAdministrationRoute.AssignGroupUser(const GroupId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'organization/groups/' + TOpenAIAPI.EncodePath(GroupId) + '/users', ParamProc);
end;

function TAdministrationRoute.ListGroupUsers(const GroupId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'organization/groups/' + TOpenAIAPI.EncodePath(GroupId) + '/users', ParamProc);
end;

function TAdministrationRoute.RetrieveGroupUser(const GroupId, UserId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'organization/groups/' + TOpenAIAPI.EncodePath(GroupId) + '/users/' + TOpenAIAPI.EncodePath(UserId), nil);
end;

function TAdministrationRoute.RemoveGroupUser(const GroupId, UserId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'organization/groups/' + TOpenAIAPI.EncodePath(GroupId) + '/users/' + TOpenAIAPI.EncodePath(UserId), nil);
end;

function TAdministrationRoute.UsageDetails(const Resource: string; ParamProc: TProc<TUsageParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TUsageParams>('GET', 'organization/usage/' + TOpenAIAPI.EncodePath(Resource), ParamProc);
end;

function TAdministrationRoute.CostDetails(ParamProc: TProc<TUsageParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TUsageParams>('GET', 'organization/costs', ParamProc);
end;

function TAdminGroupParams.Name(const Value: string): TAdminGroupParams;
begin
  Result := TAdminGroupParams(Add('name', Value));
end;

function TAdminRoleParams.RoleName(const Value: string): TAdminRoleParams;
begin
  Result := TAdminRoleParams(Add('role_name', Value));
end;

function TAdminRoleParams.Description(const Value: string): TAdminRoleParams;
begin
  Result := TAdminRoleParams(Add('description', Value));
end;

function TAdminRoleParams.Permissions(const Value: TArray<string>): TAdminRoleParams;
begin
  Result := TAdminRoleParams(Add('permissions', Value));
end;

function TAdminCertificateParams.Name(const Value: string): TAdminCertificateParams;
begin
  Result := TAdminCertificateParams(Add('name', Value));
end;

function TAdminCertificateParams.Certificate(const Value: string): TAdminCertificateParams;
begin
  Result := TAdminCertificateParams(Add('certificate', Value));
end;

function TUsageParams.StartTime(const Value: Int64): TUsageParams;
begin
  Result := TUsageParams(Add('start_time', Value));
end;

function TUsageParams.EndTime(const Value: Int64): TUsageParams;
begin
  Result := TUsageParams(Add('end_time', Value));
end;

function TUsageParams.BucketWidth(const Value: string): TUsageParams;
begin
  Result := TUsageParams(Add('bucket_width', Value));
end;

function TUsageParams.GroupBy(const Value: TArray<string>): TUsageParams;
begin
  Result := TUsageParams(Add('group_by', Value));
end;

function TUsageParams.ProjectIds(const Value: TArray<string>): TUsageParams;
begin
  Result := TUsageParams(Add('project_ids', Value));
end;

function TUsageParams.UserIds(const Value: TArray<string>): TUsageParams;
begin
  Result := TUsageParams(Add('user_ids', Value));
end;

function TUsageParams.ApiKeyIds(const Value: TArray<string>): TUsageParams;
begin
  Result := TUsageParams(Add('api_key_ids', Value));
end;

function TUsageParams.Models(const Value: TArray<string>): TUsageParams;
begin
  Result := TUsageParams(Add('models', Value));
end;

function TUsageParams.Page(const Value: string): TUsageParams;
begin
  Result := TUsageParams(Add('page', Value));
end;

function TUsageParams.Limit(const Value: Integer): TUsageParams;
begin
  Result := TUsageParams(Add('limit', Value));
end;

end.

