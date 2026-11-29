unit OpenAI.Streams;

interface

uses
  System.SysUtils, System.Classes;

type
  TSSEMessage = record
    Event: string;
    Data: string;
    Id: string;
  end;

  TSSEEvent = reference to procedure(const Message: TSSEMessage; var Cancel: Boolean);

  /// Buffers bytes until a complete UTF-8 line and dispatches at an empty line.
  TSSEParser = class
  private
    FBytes: TBytes;
    FLength: Integer;
    FMessage: TSSEMessage;
    FHasData: Boolean;
    FOnEvent: TSSEEvent;
    FCancelled: Boolean;
    FSkipLF: Boolean;
    FFirstLine: Boolean;
    FEventBytes: Integer;
    procedure ProcessLine(const Line: string);
    procedure DispatchEvent;
  public
    constructor Create(Event: TSSEEvent);
    procedure Feed(const Bytes: TBytes);
    procedure Finish;
    property Cancelled: Boolean read FCancelled;
  end;

  /// Forward-only HTTP sink; only a bounded error preview is retained.
  TSSEStream = class(TStream)
  private
    FParser: TSSEParser;
    FPosition, FSize: Int64;
    FPreview: TBytes;
  protected
    function GetSize: Int64; override;
  public
    constructor Create(Parser: TSSEParser);
    function Read(var Buffer; Count: Longint): Longint; override;
    function Write(const Buffer; Count: Longint): Longint; override;
    function Seek(const Offset: Int64; Origin: TSeekOrigin): Int64; override;
    function ErrorText: string;
  end;

implementation

constructor TSSEParser.Create(Event: TSSEEvent);
begin
  inherited Create;
  FOnEvent := Event;
  FFirstLine := True;
end;

procedure TSSEParser.DispatchEvent;
begin
  if FHasData and Assigned(FOnEvent) and not FCancelled then
    FOnEvent(FMessage, FCancelled);
  FEventBytes := 0;
  FMessage.Event := '';
  FMessage.Data := '';
  FHasData := False;
end;

procedure TSSEParser.ProcessLine(const Line: string);
var
  Field, Text: string;
  P: Integer;
begin
  if Line = '' then
  begin
    DispatchEvent;
    Exit;
  end;
  if Line.StartsWith(':') then
    Exit;
  P := Line.IndexOf(':');
  if P < 0 then
  begin
    Field := Line;
    Text := '';
  end
  else
  begin
    Field := Line.Substring(0, P);
    Text := Line.Substring(P + 1);
    if Text.StartsWith(' ') then
      Text := Text.Substring(1);
  end;
  if Field = 'data' then
  begin
    if FHasData then
      FMessage.Data := FMessage.Data + #10;
    FMessage.Data := FMessage.Data + Text;
    FHasData := True;
  end
  else if Field = 'event' then
    FMessage.Event := Text
  else if (Field = 'id') and not Text.Contains(#0) then
    FMessage.Id := Text;
end;

procedure TSSEParser.Feed(const Bytes: TBytes);
var
  B: Byte;
  Line: string;
  Capacity: Integer;
begin
  if FCancelled then
    Exit;
  for B in Bytes do
  begin
    Inc(FEventBytes);
    if FEventBytes > 16 * 1024 * 1024 then
      raise EStreamError.Create('SSE event exceeds 16 MiB');
    if FSkipLF then
    begin
      FSkipLF := False;
      if B = 10 then
        Continue;
    end;
    if (B = 10) or (B = 13) then
    begin
      Line := TEncoding.UTF8.GetString(FBytes, 0, FLength);
      FLength := 0;
      if FFirstLine and Line.StartsWith(#$FEFF) then
        Line := Line.Substring(1);
      FFirstLine := False;
      FSkipLF := B = 13;
      ProcessLine(Line);
      if FCancelled then
        Break;
    end
    else
    begin
      if FLength = Length(FBytes) then
      begin
        Capacity := Length(FBytes) * 2;
        if Capacity < 256 then
          Capacity := 256;
        SetLength(FBytes, Capacity);
      end;
      FBytes[FLength] := B;
      Inc(FLength);
    end;
  end;
end;

procedure TSSEParser.Finish;
var
  Line: string;
begin
  if FCancelled then
    Exit;
  if FLength > 0 then
  begin
    Line := TEncoding.UTF8.GetString(FBytes, 0, FLength);
    if FFirstLine and Line.StartsWith(#$FEFF) then
      Line := Line.Substring(1);
    ProcessLine(Line);
  end;
  FLength := 0;
  FBytes := nil;
  // An event is dispatched only at a blank line, never merely at EOF.
  FMessage.Data := '';
  FHasData := False;
end;

constructor TSSEStream.Create(Parser: TSSEParser);
begin
  inherited Create;
  FParser := Parser;
end;

function TSSEStream.GetSize: Int64;
begin
  Result := FSize;
end;

function TSSEStream.Read(var Buffer; Count: Longint): Longint;
begin
  raise EStreamError.Create('SSE sink is write-only');
end;

function TSSEStream.Seek(const Offset: Int64; Origin: TSeekOrigin): Int64;
var
  Target: Int64;
begin
  case Origin of
    soBeginning:
      Target := Offset;
    soCurrent:
      Target := FPosition + Offset;
    soEnd:
      Target := FSize + Offset;
  else
    raise EStreamError.Create('Invalid SSE seek origin');
  end;
  // THTTPClient rewinds the response after completion. No bytes are retained for reading.
  if (Target <> 0) and (Target <> FSize) then
    raise EStreamError.Create('SSE sink cannot seek into discarded data');
  FPosition := Target;
  Result := Target;
end;

function TSSEStream.Write(const Buffer; Count: Longint): Longint;
var
  Bytes: TBytes;
  Keep, Previous: Integer;
begin
  Result := Count;
  if Count <= 0 then
    Exit;
  if FPosition <> FSize then
    raise EStreamError.Create('SSE sink cannot overwrite discarded data');
  Previous := Length(FPreview);
  Keep := Count;
  if Keep > 65536 - Previous then
    Keep := 65536 - Previous;
  if Keep > 0 then
  begin
    SetLength(FPreview, Previous + Keep);
    Move(Buffer, FPreview[Previous], Keep);
  end;
  Inc(FPosition, Count);
  Inc(FSize, Count);
  SetLength(Bytes, Count);
  Move(Buffer, Bytes[0], Count);
  FParser.Feed(Bytes);
end;

function TSSEStream.ErrorText: string;
begin
  Result := TEncoding.UTF8.GetString(FPreview);
end;

end.

