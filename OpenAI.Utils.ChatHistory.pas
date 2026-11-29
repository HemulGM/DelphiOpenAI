unit OpenAI.Utils.ChatHistory;

interface

uses
  System.SysUtils, System.Generics.Collections, OpenAI.Chat;

type
  TOnCalcTokens = procedure(Sender: TObject; const Content: string; var TokenCount: Int64) of object;

  /// <summary>
  /// This class is used to store chat history.
  /// It can automatically delete previous messages if the total message size exceeds the specified number of tokens.
  /// <br>
  /// Use the ToArray method to pass the history to the Chat.Create request parameters
  /// </summary>
  TChatHistory = class(TList<TChatMessageBuild>)
  private
    FAutoTrim: Boolean;
    FMaxTokensForQuery: Int64;
    FMaxTokensOfModel: Int64;
    FOnCalcContentTokens: TOnCalcTokens;
    procedure SetAutoTrim(const Value: Boolean);
    procedure SetMaxTokensForQuery(const Value: Int64);
    procedure SetMaxTokensOfModel(const Value: Int64);
    procedure SetOnCalcContentTokens(const Value: TOnCalcTokens);
  protected
    procedure Notify(const Item: TChatMessageBuild; Action: TCollectionNotification); override;
  public
    procedure New(Message: TChatMessageBuild); overload;
    procedure New(Role: TMessageRole; const Content, Tag: string); overload;
    procedure NewFunc(const FuncName, FuncResult, Tag: string);
    procedure NewTool(const Content, ToolCallId, Name, Tag: string);
    procedure NewAsistantFunc(const FuncName, Args, Tag: string);
    procedure NewAsistantTool(const Content: string; const ToolCalls: TArray<TChatToolCallBuild>; const Tag: string);
    procedure SetContentByTag(const Tag, Text: string);
    function TextLength: Int64;
    property AutoTrim: Boolean read FAutoTrim write SetAutoTrim;
    property MaxTokensForQuery: Int64 read FMaxTokensForQuery write SetMaxTokensForQuery;
    property MaxTokensOfModel: Int64 read FMaxTokensOfModel write SetMaxTokensOfModel;
    property OnCalcContentTokens: TOnCalcTokens read FOnCalcContentTokens write SetOnCalcContentTokens;
    procedure DeleteByTag(const Tag: string);
    constructor Create;
  end;

var
  DEFAULT_MAX_TOKENS: Integer = 1024;
  DEFAULT_MODEL_TOKENS_LIMIT: Integer = 4096;

implementation

{ TChatHistory }

constructor TChatHistory.Create;
begin
  inherited;
  FAutoTrim := False;
  FMaxTokensForQuery := DEFAULT_MAX_TOKENS;
  FMaxTokensOfModel := DEFAULT_MODEL_TOKENS_LIMIT;
end;

procedure TChatHistory.DeleteByTag(const Tag: string);
var
  i: Integer;
begin
  for i := 0 to Count - 1 do
    if Items[i].Tag = Tag then
    begin
      Delete(i);
      Exit;
    end;
end;

procedure TChatHistory.SetContentByTag(const Tag, Text: string);
var
  i: Integer;
  Item: TChatMessageBuild;
begin
  for i := 0 to Count - 1 do
    if Items[i].Tag = Tag then
    begin
      Item := Items[i];
      Item.Content := Text;
      Items[i] := Item;
      Exit;
    end;
end;

procedure TChatHistory.New(Role: TMessageRole; const Content, Tag: string);
var
  Item: TChatMessageBuild;
begin
  Item := TChatMessageBuild.Create(Role, Content);
  Item.Tag := Tag;
  Add(Item);
end;

procedure TChatHistory.New(Message: TChatMessageBuild);
begin
  Add(Message);
end;

procedure TChatHistory.NewAsistantFunc(const FuncName, Args, Tag: string);
var
  Item: TChatMessageBuild;
begin
  Item := TChatMessageBuild.AssistantFunc(FuncName, Args);
  Item.Tag := Tag;
  Add(Item);
end;

procedure TChatHistory.NewAsistantTool(const Content: string; const ToolCalls: TArray<TChatToolCallBuild>; const Tag: string);
var
  Item: TChatMessageBuild;
begin
  Item := TChatMessageBuild.AssistantTool(Content, ToolCalls);
  Item.Tag := Tag;
  Add(Item);
end;

procedure TChatHistory.NewFunc(const FuncName, FuncResult, Tag: string);
var
  Item: TChatMessageBuild;
begin
  Item := TChatMessageBuild.Func(FuncResult, FuncName);
  Item.Tag := Tag;
  Add(Item);
end;

procedure TChatHistory.NewTool(const Content, ToolCallId, Name, Tag: string);
var
  Item: TChatMessageBuild;
begin
  Item := TChatMessageBuild.Tool(Content, ToolCallId, Name);
  Item.Tag := Tag;
  Add(Item);
end;

procedure TChatHistory.Notify(const Item: TChatMessageBuild; Action: TCollectionNotification);
var
  First, Next, I: Integer;
begin
  inherited;
  if not FAutoTrim or (Action <> TCollectionNotification.cnAdded) then
    Exit;
  while TextLength + FMaxTokensForQuery > FMaxTokensOfModel do
  begin
    First := 0;
    while (First < Count) and (Items[First].Role in [TMessageRole.System, TMessageRole.Developer]) do
      Inc(First);
    Next := First + 1;
    while (Next < Count) and (Items[Next].Role <> TMessageRole.User) do
      Inc(Next);
    // Keep the latest turn whole, including assistant calls and all tool results.
    // A single oversized turn is the caller's responsibility; never loop or truncate it.
    if Next >= Count then
      Break;
    for I := Next - 1 downto First do
      Delete(I);
  end;
end;

procedure TChatHistory.SetAutoTrim(const Value: Boolean);
begin
  FAutoTrim := Value;
end;

procedure TChatHistory.SetMaxTokensForQuery(const Value: Int64);
begin
  FMaxTokensForQuery := Value;
  if FMaxTokensForQuery <= 0 then
    FMaxTokensForQuery := DEFAULT_MAX_TOKENS;
end;

procedure TChatHistory.SetMaxTokensOfModel(const Value: Int64);
begin
  FMaxTokensOfModel := Value;
  if FMaxTokensOfModel <= 0 then
    FMaxTokensOfModel := DEFAULT_MODEL_TOKENS_LIMIT;
end;

procedure TChatHistory.SetOnCalcContentTokens(const Value: TOnCalcTokens);
begin
  FOnCalcContentTokens := Value;
end;

function TChatHistory.TextLength: Int64;
var
  ItemTokenCount: Int64;
  Item: TChatMessageBuild;
  Text: string;
begin
  Result := 0;
  for Item in Self do
  begin
    if (Item.Content = 'null') and ((Length(Item.ToolCalls) > 0) or (Item.FunctionCall.Name <> '')) then
      Text := ''
    else
      Text := Item.Content;
    Text := Text + Item.Refusal + Item.FunctionCall.Name + Item.FunctionCall.Arguments;
    for var Part in Item.Contents do
      Text := Text + Part.Text;
    for var Call in Item.ToolCalls do
      Text := Text + Call.&Function.Name + Call.&Function.Arguments + Call.CustomName + Call.CustomInput;
    ItemTokenCount := Length(Text);
    if Assigned(FOnCalcContentTokens) then
      FOnCalcContentTokens(Self, Text, ItemTokenCount);
    Inc(Result, ItemTokenCount);
  end;
end;

end.

