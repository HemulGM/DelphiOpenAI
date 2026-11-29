unit OpenAI.Conversations;

interface

uses
  System.SysUtils, System.JSON, System.Classes, OpenAI.API, OpenAI.API.Params,
  OpenAI.JSON;

type
  TConversationParams = class(TJSONParam)
  public
    function Metadata(const Value: TJSONParam): TConversationParams;
    function Items(const Value: TArray<TJSONParam>): TConversationParams;
  end;

  TConversationsRoute = class(TOpenAIAPIRoute)
  public
    function Create(ParamProc: TProc<TConversationParams> = nil): TJSONResource;
    function Retrieve(const ConversationId: string): TJSONResource;
    function Modify(const ConversationId: string; ParamProc: TProc<TConversationParams> = nil): TJSONResource;
    function Delete(const ConversationId: string): TJSONResource;
    function CreateItems(const ConversationId: string; ParamProc: TProc<TConversationParams> = nil): TJSONResource;
    function ListItems(const ConversationId: string; ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveItem(const ConversationId: string; const ItemId: string; ParamProc: TProc<TJSONParam> = nil): TJSONResource;
    function DeleteItem(const ConversationId: string; const ItemId: string): TJSONResource;
  end;

implementation

function TConversationParams.Metadata(const Value: TJSONParam): TConversationParams;
begin
  Result := TConversationParams(Add('metadata', Value));
end;

function TConversationParams.Items(const Value: TArray<TJSONParam>): TConversationParams;
begin
  Result := TConversationParams(Add('items', Value));
end;

function TConversationsRoute.Create(ParamProc: TProc<TConversationParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TConversationParams>('POST', 'conversations', ParamProc);
end;

function TConversationsRoute.Retrieve(const ConversationId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'conversations/' + TOpenAIAPI.EncodePath(ConversationId));
end;

function TConversationsRoute.Modify(const ConversationId: string; ParamProc: TProc<TConversationParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TConversationParams>('POST', 'conversations/' + TOpenAIAPI.EncodePath(ConversationId), ParamProc);
end;

function TConversationsRoute.Delete(const ConversationId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'conversations/' + TOpenAIAPI.EncodePath(ConversationId));
end;

function TConversationsRoute.CreateItems(const ConversationId: string; ParamProc: TProc<TConversationParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TConversationParams>('POST', 'conversations/' + TOpenAIAPI.EncodePath(ConversationId) + '/items', ParamProc);
end;

function TConversationsRoute.ListItems(const ConversationId: string; ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TListParams>('GET', 'conversations/' + TOpenAIAPI.EncodePath(ConversationId) + '/items', ParamProc);
end;

function TConversationsRoute.RetrieveItem(const ConversationId: string; const ItemId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('GET', 'conversations/' + TOpenAIAPI.EncodePath(ConversationId) + '/items/' + TOpenAIAPI.EncodePath(ItemId), ParamProc);
end;

function TConversationsRoute.DeleteItem(const ConversationId: string; const ItemId: string): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('DELETE', 'conversations/' + TOpenAIAPI.EncodePath(ConversationId) + '/items/' + TOpenAIAPI.EncodePath(ItemId));
end;

end.

