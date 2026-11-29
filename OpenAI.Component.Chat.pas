unit OpenAI.Component.Chat;

interface

uses
  System.SysUtils, System.Classes, System.SyncObjs, System.Generics.Collections,
  System.Threading, OpenAI.API, OpenAI.Chat.Functions, OpenAI, OpenAI.Chat,
  OpenAI.Component.Functions, OpenAI.Utils.ObjectHolder,
  OpenAI.Component.ChatHistory;

type
  TChat = OpenAI.Chat.TChat;

  TChatMessageBuild = OpenAI.Chat.TChatMessageBuild;

  TOnChat = procedure(Sender: TObject; Event: TChat) of object;

  TOnChatDelta = procedure(Sender: TObject; Event: TChat; IsDone: Boolean) of object;

  TOnFunctionCall = procedure(Sender: TObject; const FuncName, FuncArgs: string) of object;

  TOnCustomToolCall = procedure(Sender: TObject; const Name, Input: string; out Output: string) of object;

  TOnError = procedure(Sender: TObject; Error: Exception) of object;

  ExceptionChatBusy = class(Exception);

  TOpenAIChatCustom = class(TComponent)
  private
    FClient: TOpenAIClient;
    FBusy: Boolean;
    FToken, FLifetime: IRequestCancellation;
    FConversation: TArray<TChatMessageBuild>;
    FActiveFunctions: TArray<IChatFunction>;
    FToolRounds, FMaxToolRounds: Integer;
    FOnCustomToolCall: TOnCustomToolCall;
    FTask: ITask;
    FModel: string;
    FReasoningEffort: TReasoningEffort;
    FN: Integer;
    FPresencePenalty: Single;
    FStream: Boolean;
    FMaxTokens: Integer;
    FStop: TStringList;
    FTopP: Single;
    FTemperature: Single;
    FUser: string;
    FFrequencyPenalty: Single;
    FOnChat: TOnChat;
    FSynchronize: Boolean;
    FOnError: TOnError;
    FOnBeginWork: TNotifyEvent;
    FOnEndWork: TNotifyEvent;
    FOnChatDelta: TOnChatDelta;
    FFunctions: TOpenAIChatFunctions;
    FOnFunctionCall: TOnFunctionCall;
    FHistory: TOpenAIChatHistoryCustom;
    procedure SetClient(const Value: TOpenAIClient);
    procedure SetModel(const Value: string);
    procedure SetFrequencyPenalty(const Value: Single);
    procedure SetMaxTokens(const Value: Integer);
    procedure SetN(const Value: Integer);
    procedure SetPresencePenalty(const Value: Single);
    procedure SetStream(const Value: Boolean);
    procedure SetTemperature(const Value: Single);
    procedure SetTopP(const Value: Single);
    procedure SetUser(const Value: string);
    procedure SetOnChat(const Value: TOnChat);
    procedure CheckTask;
    procedure SetSynchronize(const Value: Boolean);
    procedure SetOnError(const Value: TOnError);
    procedure InternalSend(const Messages: TArray<TChatMessageBuild>);
    procedure InternalStreamSend(const Messages: TArray<TChatMessageBuild>);
    function GetIsBusy: Boolean;
    procedure SetOnBeginWork(const Value: TNotifyEvent);
    procedure SetOnEndWork(const Value: TNotifyEvent);
    procedure SetOnChatDelta(const Value: TOnChatDelta);
    procedure SetFunctions(const Value: TOpenAIChatFunctions);
    procedure SetOnFunctionCall(const Value: TOnFunctionCall);
    procedure DoFunctionCall(ChatFunctions: TArray<TChatToolCall>);
    procedure SetHistory(const Value: TOpenAIChatHistoryCustom);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure DoChat(Chat: TChat); virtual;
    procedure DoChatDelta(Chat: TChat; IsDone: Boolean); virtual;
    procedure DoError(E: Exception); virtual;
    procedure DoBeginWork; virtual;
    procedure DoEndWork; virtual;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  public
    property Client: TOpenAIClient read FClient write SetClient;
    property Functions: TOpenAIChatFunctions read FFunctions write SetFunctions;
    property History: TOpenAIChatHistoryCustom read FHistory write SetHistory;
    property Model: string read FModel write SetModel;
    property ReasoningEffort: TReasoningEffort read FReasoningEffort write FReasoningEffort;
    property Temperature: Single read FTemperature write SetTemperature;
    property TopP: Single read FTopP write SetTopP;
    property N: Integer read FN write SetN;
    property Stream: Boolean read FStream write SetStream;
    property Stop: TStringList read FStop;
    property MaxTokens: Integer read FMaxTokens write SetMaxTokens;
    property PresencePenalty: Single read FPresencePenalty write SetPresencePenalty;
    property FrequencyPenalty: Single read FFrequencyPenalty write SetFrequencyPenalty;
    property User: string read FUser write SetUser;
    property Synchronize: Boolean read FSynchronize write SetSynchronize;
  public
    property IsBusy: Boolean read GetIsBusy;
  public
    procedure Send(const Messages: TArray<TChatMessageBuild>);
    procedure StopStream;
  public
    property MaxToolRounds: Integer read FMaxToolRounds write FMaxToolRounds;
    property OnCustomToolCall: TOnCustomToolCall read FOnCustomToolCall write FOnCustomToolCall;
    property OnChat: TOnChat read FOnChat write SetOnChat;
    property OnChatDelta: TOnChatDelta read FOnChatDelta write SetOnChatDelta;
    property OnFunctionCall: TOnFunctionCall read FOnFunctionCall write SetOnFunctionCall;
    property OnError: TOnError read FOnError write SetOnError;
    property OnBeginWork: TNotifyEvent read FOnBeginWork write SetOnBeginWork;
    property OnEndWork: TNotifyEvent read FOnEndWork write SetOnEndWork;
  end;

  TOpenAIChat = class(TOpenAIChatCustom)
  published
    property Client;
    property History;
    property Functions;
    /// <summary>
    /// ID of the model to use. See the model endpoint compatibility table for details on which models work with the Chat API.
    /// </summary>
    /// <seealso>https://platform.openai.com/docs/models/model-endpoint-compatibility</seealso>
    property Model;
    property ReasoningEffort default TReasoningEffort.None;
    /// <summary>
    /// What sampling temperature to use, between 0 and 2. Higher values like 0.8 will make the output more random,
    /// while lower values like 0.2 will make it more focused and deterministic.
    /// We generally recommend altering this or top_p but not both.
    /// </summary>
    property Temperature;
    /// <summary>
    /// An alternative to sampling with temperature, called nucleus sampling, where the model considers the
    /// results of the tokens with top_p probability mass. So 0.1 means only the tokens comprising the top 10%
    /// probability mass are considered.
    /// We generally recommend altering this or temperature but not both.
    /// </summary>
    property TopP;
    /// <summary>
    /// How many chat completion choices to generate for each input message.
    /// </summary>
    property N default 1;
    /// <summary>
    /// If set, partial message deltas will be sent, like in ChatGPT. Tokens will be sent as
    /// data-only server-sent events as they become available, with the stream terminated by a data: [DONE] message.
    /// </summary>
    property Stream default False;
    /// <summary>
    /// Up to 4 sequences where the API will stop generating further tokens.
    /// </summary>
    property Stop;
    /// <summary>
    /// The maximum number of tokens allowed for the generated answer. By default, the number of
    /// tokens the model can return will be (4096 - prompt tokens).
    /// </summary>
    property MaxTokens default 1024;
    /// <summary>
    /// Number between -2.0 and 2.0. Positive values penalize new tokens based on whether they appear in the text so far,
    /// increasing the model's likelihood to talk about new topics.
    /// </summary>
    property PresencePenalty;
    /// <summary>
    /// Number between -2.0 and 2.0. Positive values penalize new tokens based on their existing frequency in the text so far,
    /// decreasing the model's likelihood to repeat the same line verbatim.
    /// </summary>
    property FrequencyPenalty;
    /// <summary>
    /// A unique identifier representing your end-user, which can help OpenAI to monitor and detect abuse.
    /// </summary>
    property User;
    property Synchronize default True;
  published
    property OnChat;
    property OnChatDelta;
    property OnError;
    property MaxToolRounds;
    property OnCustomToolCall;
    property OnBeginWork;
    property OnEndWork;
  end;

implementation

uses
  System.Generics.Defaults;

{ TOpenAIChatCustom }

procedure TOpenAIChatCustom.CheckTask;
begin
  if FBusy then
    raise ExceptionChatBusy.Create('Already running');
end;

constructor TOpenAIChatCustom.Create(AOwner: TComponent);
begin
  inherited;
  FLifetime := TRequestCancellation.Create;
  FMaxToolRounds := 16;
  FStop := TStringList.Create;
  FTemperature := 1;
  FStream := False;
  FModel := 'gpt-6-luna';
  FReasoningEffort := TReasoningEffort.None;
  FTopP := 1;
  FN := 1;
  FMaxTokens := 1024;
  FPresencePenalty := 0;
  FFrequencyPenalty := 0;
  FSynchronize := True;
end;

destructor TOpenAIChatCustom.Destroy;
begin
  FLifetime.Cancel;
  StopStream;
  if FTask <> nil then
    FTask.Wait;
  FStop.Free;
  inherited;
end;

procedure TOpenAIChatCustom.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited;
  if Operation <> opRemove then
    Exit;
  if AComponent = FClient then
  begin
    FClient := nil;
    StopStream;
  end;
  if AComponent = FFunctions then
    FFunctions := nil;
  if AComponent = FHistory then
    FHistory := nil;
end;

procedure TOpenAIChatCustom.DoBeginWork;
begin
  if Assigned(FOnBeginWork) then
    FOnBeginWork(Self);
end;

procedure TOpenAIChatCustom.DoFunctionCall(ChatFunctions: TArray<TChatToolCall>);
var
  Call: TChatToolCall;
  Fn: IChatFunction;
  Output: string;
  Found: Boolean;
  Message: TChatMessageBuild;
  Lifetime, Token: IRequestCancellation;
  Functions: TArray<IChatFunction>;
begin
  Lifetime := FLifetime;
  Token := FToken;
  Functions := Copy(FActiveFunctions);
  Inc(FToolRounds);
  if FToolRounds > FMaxToolRounds then
    raise EInvalidOpException.Create('Tool call round limit exceeded');
  for Call in ChatFunctions do
  begin
    if (FToken <> nil) and FToken.IsCancelled then
      Exit;
    Found := False;
    Output := '';
    if (Call.&Type = 'function') and (Call.&Function <> nil) then
    begin
      if Assigned(FOnFunctionCall) then
        FOnFunctionCall(Self, Call.&Function.Name, Call.&Function.Arguments);
      if Lifetime.IsCancelled or Token.IsCancelled then
        Exit;
      for Fn in Functions do
        if Fn.Name = Call.&Function.Name then
        begin
          Output := Fn.Execute(Call.&Function.Arguments);
          Found := True;
          Break;
        end;
    end
    else if (Call.&Type = 'custom') and (Call.Custom <> nil) and Assigned(FOnCustomToolCall) then
    begin
      FOnCustomToolCall(Self, Call.Custom.Name, Call.Custom.Input, Output);
      Found := True;
    end;
    if Lifetime.IsCancelled or Token.IsCancelled then
      Exit;
    if not Found then
      raise EInvalidOpException.Create('No handler for tool call ' + Call.Id);
    Message := TChatMessageBuild.Tool(Output, Call.Id);
    FConversation := FConversation + [Message];
    if FHistory <> nil then
      FHistory.Items.Add(Message);
  end;
  if (FToken <> nil) and FToken.IsCancelled then
    Exit;
  if FStream then
    InternalStreamSend(FConversation)
  else
    InternalSend(FConversation);
end;

procedure TOpenAIChatCustom.DoChat(Chat: TChat);
var
  Message: TChatMessageBuild;
  Calls: TArray<TChatToolCallBuild>;
  Call: TChatToolCall;
  Build: TChatToolCallBuild;
begin
  if (Length(Chat.Choices) > 0) and (Chat.Choices[0].Message <> nil) then
  begin
    Calls := nil;
    for Call in Chat.Choices[0].Message.ToolCalls do
    begin
      Build := Default(TChatToolCallBuild);
      Build.Id := Call.Id;
      Build.&Type := Call.&Type;
      if Call.&Function <> nil then
        Build.&Function := TFunctionCallBuild.Create(Call.&Function.Name, Call.&Function.Arguments);
      if Call.Custom <> nil then
      begin
        Build.CustomName := Call.Custom.Name;
        Build.CustomInput := Call.Custom.Input;
      end;
      Calls := Calls + [Build];
    end;
    Message := TChatMessageBuild.AssistantTool(Chat.Choices[0].Message.Content, Calls);
    Message.Refusal := Chat.Choices[0].Message.Refusal;
    if Chat.Choices[0].Message.Audio <> nil then
      Message.AudioId := Chat.Choices[0].Message.Audio.Id;
    FConversation := FConversation + [Message];
    if FHistory <> nil then
      FHistory.Items.Add(Message);
    if Length(Calls) > 0 then
    begin
      DoFunctionCall(Chat.Choices[0].Message.ToolCalls);
      Exit;
    end;
  end;
  if Assigned(FOnChat) then
    FOnChat(Self, Chat);
end;

procedure TOpenAIChatCustom.DoChatDelta(Chat: TChat; IsDone: Boolean);
begin
  if Assigned(FOnChatDelta) then
    FOnChatDelta(Self, Chat, IsDone);
end;

procedure TOpenAIChatCustom.DoEndWork;
begin
  FTask := nil;
  FBusy := False;
  FToken := nil;
  FActiveFunctions := nil;
  if Assigned(FOnEndWork) then
    FOnEndWork(Self);
end;

procedure TOpenAIChatCustom.DoError(E: Exception);
begin
  if Assigned(FOnError) then
    FOnError(Self, E);
end;

function TOpenAIChatCustom.GetIsBusy: Boolean;
begin
  Result := FBusy;
end;

procedure TOpenAIChatCustom.Send(const Messages: TArray<TChatMessageBuild>);
var
  Lifetime: IRequestCancellation;
begin
  Lifetime := FLifetime;
  if TThread.CurrentThread.ThreadID <> MainThreadID then
    raise EInvalidOpException.Create('Chat component Send must be called on the main thread');
  CheckTask;
  if FClient = nil then
    raise EInvalidOpException.Create('Chat Client is not assigned');
  FToken := TRequestCancellation.Create;
  FToolRounds := 0;
  FBusy := True;
  FActiveFunctions := nil;
  if FFunctions <> nil then
    FActiveFunctions := FFunctions.GetList;
  if FHistory <> nil then
  begin
    FHistory.Items.AddRange(Messages);
    FConversation := FHistory.Items.ToArray;
  end
  else
    FConversation := Copy(Messages);
  try
    DoBeginWork;
    if Lifetime.IsCancelled then
      Exit;
    if Stream then
      InternalStreamSend(FConversation)
    else
      InternalSend(FConversation);
  except
    if not Lifetime.IsCancelled then
      DoEndWork;
    raise;
  end;
end;

procedure TOpenAIChatCustom.InternalSend(const Messages: TArray<TChatMessageBuild>);
begin
  // InternalStreamSend snapshots settings and also handles the non-streaming path.
  InternalStreamSend(Messages);
end;

procedure TOpenAIChatCustom.InternalStreamSend(const Messages: TArray<TChatMessageBuild>);
var
  Instance: IOpenAI;
  Route: TChatRoute;
  Token, Lifetime: IRequestCancellation;
  CurrentChat: TOpenAIChatCustom;
  FMessages: TArray<TChatMessageBuild>;
  Configure: TProc<TChatParams>;
  Functions: TArray<IChatFunction>;
  Model: string;
  Reasoning: TReasoningEffort;
  Temperature, TopP, PresencePenalty, FrequencyPenalty: Single;
  N, MaxTokens: Integer;
  Stop: TArray<string>;
  User: string;
  Streaming, Synchronize: Boolean;
begin
  if FClient = nil then
    raise EInvalidOpException.Create('Chat Client is not assigned');
  Instance := FClient.ClientInstance;
  Route := Instance.Chat;
  Token := FToken;
  Lifetime := FLifetime;
  CurrentChat := Self;
  FMessages := Copy(Messages);
  Functions := Copy(FActiveFunctions);
  Model := FModel;
  Reasoning := FReasoningEffort;
  Temperature := FTemperature;
  TopP := FTopP;
  N := Fn;
  MaxTokens := FMaxTokens;
  Stop := FStop.ToStringArray;
  PresencePenalty := FPresencePenalty;
  FrequencyPenalty := FFrequencyPenalty;
  User := FUser;
  Streaming := FStream;
  Synchronize := FSynchronize;
  Configure :=
    procedure(Params: TChatParams)
    var
      Tools: TArray<TChatToolParam>;
      Fn: IChatFunction;
    begin
      Params.Messages(FMessages);
      Params.Model(Model);
      if (Reasoning <> TReasoningEffort.None) or Model.StartsWith('gpt-6-luna', True) or Model.StartsWith('gpt-6-sol', True) then
        Params.ReasoningEffort(Reasoning);
      if (Reasoning = TReasoningEffort.None) and not Model.StartsWith('gpt-6-astra', True) and
        not Model.StartsWith('gpt-6.1-sol', True) and not Model.StartsWith('gpt-5', True) and
        not Model.StartsWith('o1', True) and not Model.StartsWith('o3', True) and not Model.StartsWith('o4', True) then
      begin
        Params.Temperature(Temperature);
        Params.TopP(TopP);
      end;
      Params.N(N);
      Params.MaxCompletionTokens(MaxTokens);
      if Length(Stop) > 0 then
        Params.Stop(Stop);
      if PresencePenalty <> 0 then
        Params.PresencePenalty(PresencePenalty);
      if FrequencyPenalty <> 0 then
        Params.FrequencyPenalty(FrequencyPenalty);
      if User <> '' then
        Params.User(User);
      Tools := nil;
      try
        for Fn in Functions do
          Tools := Tools + [TChatToolFunctionParam.Create(Fn)];
        if Length(Tools) > 0 then
        begin
          Params.Tools(Tools);
          Tools := nil;
        end;
      finally
        for var Tool in Tools do
          Tool.Free;
      end;
    end;
  FTask := TTask.Create(
    procedure
    var
      Chat, FinalChat: TChat;
      Choice: TChatChoice;
      Delta: TChatMessage;
      Calls: TObjectDictionary<Integer, TChatToolCall>;
      Call: TChatToolCall;
      Ordered: TArray<TChatToolCall>;
      Success: Boolean;
      ErrorObject: TObject;
    begin
      if Instance = nil then
        Exit;
      // Keep Instance captured and alive until transport and all callbacks finish.
      Route.API.Cancellation := Token;
      Chat := nil;
      FinalChat := nil;
      Calls := nil;
      try
        try
          Success := not Token.IsCancelled;
          if Success and not Streaming then
            Chat := Route.Create(Configure)
          else if Success then
          begin
            FinalChat := TChat.Create;
            Choice := TChatChoice.Create;
            Choice.Message := TChatMessage.Create;
            Choice.Message.Role := 'assistant';
            FinalChat.Choices := [Choice];
            Calls := TObjectDictionary<Integer, TChatToolCall>.Create([doOwnsValues]);
            Success := Route.CreateStream(Configure,
              procedure(var Chunk: TChat; IsDone: Boolean; var Cancel: Boolean)
              begin
                if Token.IsCancelled then
                begin
                  Cancel := True;
                  Exit;
                end;
                if (Chunk <> nil) then
                  for var ChunkChoice in Chunk.Choices do
                    if (ChunkChoice.Index = 0) and (ChunkChoice.Delta <> nil) then
                    begin
                      Delta := ChunkChoice.Delta;
                      Choice.Message.Content := Choice.Message.Content + Delta.Content;
                      Choice.Message.Refusal := Choice.Message.Refusal + Delta.Refusal;
                      for var Fragment in Delta.ToolCalls do
                      begin
                        if not Calls.TryGetValue(Fragment.Index, Call) then
                        begin
                          Call := TChatToolCall.Create;
                          Call.Index := Fragment.Index;
                          Calls.Add(Fragment.Index, Call);
                        end;
                        if Fragment.Id <> '' then
                          Call.Id := Fragment.Id;
                        if Fragment.&Type <> '' then
                          Call.&Type := Fragment.&Type;
                        if Fragment.&Function <> nil then
                        begin
                          if Call.&Function = nil then
                            Call.&Function := TChatFunctionCall.Create;
                          Call.&Function.Name := Call.&Function.Name + Fragment.&Function.Name;
                          Call.&Function.Arguments := Call.&Function.Arguments + Fragment.&Function.Arguments;
                        end;
                        if Fragment.Custom <> nil then
                        begin
                          if Call.Custom = nil then
                            Call.Custom := TChatCustomToolCall.Create;
                          Call.Custom.Name := Call.Custom.Name + Fragment.Custom.Name;
                          Call.Custom.Input := Call.Custom.Input + Fragment.Custom.Input;
                        end;
                      end;
                    end;
                if Synchronize then
                begin
                  var QueuedChunk := Chunk;
                  Chunk := nil;
                  Queue(
                    procedure
                    begin
                      try
                        if not Lifetime.IsCancelled then
                          CurrentChat.DoChatDelta(QueuedChunk, IsDone);
                      finally
                        QueuedChunk.Free;
                      end;
                    end);
                end
                else if not Lifetime.IsCancelled then
                  CurrentChat.DoChatDelta(Chunk, IsDone);
              end);
            Ordered := Calls.Values.ToArray;
            TArray.Sort<TChatToolCall>(Ordered, TComparer<TChatToolCall>.Construct(
              function(const Left, Right: TChatToolCall): Integer
              begin
                Result := Left.Index - Right.Index;
              end));
            for var CompletedCall in Ordered do
              Calls.ExtractPair(CompletedCall.Index);
            Choice.Message.ToolCalls := Ordered;
            Chat := FinalChat;
            FinalChat := nil;
          end;
          if Token.IsCancelled then
            Success := False;
          var QueuedChat := Chat;
          Chat := nil;
          Queue(
            procedure
            begin
              try
                if Lifetime.IsCancelled then
                  Exit;
                CurrentChat.FTask := nil;
                try
                  if Success then
                    CurrentChat.DoChat(QueuedChat);
                except
                  on E: Exception do
                  begin
                    try
                      CurrentChat.DoError(E);
                    finally
                      if not Lifetime.IsCancelled then
                        CurrentChat.DoEndWork;
                    end;
                    Exit;
                  end;
                end;
                if not Lifetime.IsCancelled then
                  if CurrentChat.FTask = nil then
                    CurrentChat.DoEndWork;
              finally
                QueuedChat.Free;
              end;
            end);
        except
          ErrorObject := AcquireExceptionObject;
          Queue(
            procedure
            begin
              try
                if not Lifetime.IsCancelled then
                begin
                  CurrentChat.FTask := nil;
                  try
                    if not Token.IsCancelled then
                      CurrentChat.DoError(Exception(ErrorObject));
                  finally
                    if not Lifetime.IsCancelled then
                      CurrentChat.DoEndWork;
                  end;
                end;
              finally
                ErrorObject.Free;
              end;
            end);
        end;
      finally
        Calls.Free;
        FinalChat.Free;
        Chat.Free;
        Route.API.Cancellation := nil;
      end;
    end);
  FTask.Start;
end;

procedure TOpenAIChatCustom.SetClient(const Value: TOpenAIClient);
begin
  CheckTask;
  if FClient <> nil then
    FClient.RemoveFreeNotification(Self);
  FClient := Value;
  if FClient <> nil then
    FClient.FreeNotification(Self);
end;

procedure TOpenAIChatCustom.SetFrequencyPenalty(const Value: Single);
begin
  FFrequencyPenalty := Value;
end;

procedure TOpenAIChatCustom.SetFunctions(const Value: TOpenAIChatFunctions);
begin
  CheckTask;
  if FFunctions <> nil then
    FFunctions.RemoveFreeNotification(Self);
  FFunctions := Value;
  if FFunctions <> nil then
    FFunctions.FreeNotification(Self);
end;

procedure TOpenAIChatCustom.SetHistory(const Value: TOpenAIChatHistoryCustom);
begin
  CheckTask;
  if FHistory <> nil then
    FHistory.RemoveFreeNotification(Self);
  FHistory := Value;
  if FHistory <> nil then
    FHistory.FreeNotification(Self);
end;

procedure TOpenAIChatCustom.SetMaxTokens(const Value: Integer);
begin
  FMaxTokens := Value;
end;

procedure TOpenAIChatCustom.SetModel(const Value: string);
begin
  FModel := Value;
end;

procedure TOpenAIChatCustom.SetN(const Value: Integer);
begin
  Fn := Value;
end;

procedure TOpenAIChatCustom.SetOnBeginWork(const Value: TNotifyEvent);
begin
  FOnBeginWork := Value;
end;

procedure TOpenAIChatCustom.SetOnChat(const Value: TOnChat);
begin
  FOnChat := Value;
end;

procedure TOpenAIChatCustom.SetOnChatDelta(const Value: TOnChatDelta);
begin
  FOnChatDelta := Value;
end;

procedure TOpenAIChatCustom.SetOnEndWork(const Value: TNotifyEvent);
begin
  FOnEndWork := Value;
end;

procedure TOpenAIChatCustom.SetOnError(const Value: TOnError);
begin
  FOnError := Value;
end;

procedure TOpenAIChatCustom.SetOnFunctionCall(const Value: TOnFunctionCall);
begin
  FOnFunctionCall := Value;
end;

procedure TOpenAIChatCustom.SetPresencePenalty(const Value: Single);
begin
  FPresencePenalty := Value;
end;

procedure TOpenAIChatCustom.SetStream(const Value: Boolean);
begin
  FStream := Value;
end;

procedure TOpenAIChatCustom.SetSynchronize(const Value: Boolean);
begin
  FSynchronize := Value;
end;

procedure TOpenAIChatCustom.SetTemperature(const Value: Single);
begin
  FTemperature := Value;
end;

procedure TOpenAIChatCustom.SetTopP(const Value: Single);
begin
  FTopP := Value;
end;

procedure TOpenAIChatCustom.SetUser(const Value: string);
begin
  FUser := Value;
end;

procedure TOpenAIChatCustom.StopStream;
begin
  if FToken <> nil then
    FToken.Cancel;
end;

end.

