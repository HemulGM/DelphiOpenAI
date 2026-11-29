unit OpenAI.Audio;

interface

uses
  System.Classes, System.SysUtils, System.Net.Mime, OpenAI.API.Params,
  OpenAI.API, OpenAI.JSON, OpenAI.Streams, System.JSON;

{$SCOPEDENUMS ON}

type
  TAudioResponseFormat = (Json, Text, Srt, VerboseJson, Vtt, DiarizedJson);

  TAudioResponseFormatHelper = record helper for TAudioResponseFormat
    function ToString: string;
  end;

  TAudioFileResponseFormat = (MP3, OPUS, AAC, FLAC, WAV, PCM);

  TAudioFileResponseFormatHelper = record helper for TAudioFileResponseFormat
    function ToString: string;
  end;

  TAudioTranscription = class(TMultipartFormData)
    function Streaming(const Value: Boolean): TAudioTranscription;
    function ChunkingStrategy(const Value: string): TAudioTranscription; overload;
    function ChunkingStrategy(const Value: TJSONParam): TAudioTranscription; overload;
    function Include(const Value: TArray<string>): TAudioTranscription;
    function Languages(const Value: TArray<string>): TAudioTranscription;
    function Keywords(const Value: TArray<string>): TAudioTranscription;
    function KnownSpeakerNames(const Value: TArray<string>): TAudioTranscription;
    function KnownSpeakerReferences(const Value: TArray<string>): TAudioTranscription;
    /// <summary>
    /// Required.
    /// The audio file object (not file name) to transcribe, in one of these formats: flac, mp3, mp4, mpeg, mpga, m4a, ogg, wav, or webm.
    /// </summary>
    function  &File(const FileName: TFileName): TAudioTranscription; overload;
    /// <summary>
    /// Required.
    /// The audio file object (not file name) to transcribe, in one of these formats: flac, mp3, mp4, mpeg, mpga, m4a, ogg, wav, or webm.
    /// </summary>
    function  &File(const Stream: TStream; const FileName: TFileName): TAudioTranscription; overload;
    /// <summary>
    /// Required.
    /// ID of the model to use. Choose a supported transcription model.
    /// </summary>
    function Model(const Value: string): TAudioTranscription; overload;
    /// <summary>
    /// An optional text to guide the model's style or continue a previous audio segment.
    /// The prompt should match the audio language.
    /// </summary>
    /// <seealso>https://platform.openai.com/docs/guides/speech-to-text/prompting</seealso>
    function Prompt(const Value: string): TAudioTranscription; overload;
    /// <summary>
    /// The format of the transcript output, in one of these options: json, text, srt, verbose_json, or vtt.
    /// </summary>
    function ResponseFormat(const Value: string): TAudioTranscription; overload;
    /// <summary>
    /// The format of the transcript output, in one of these options: json, text, srt, verbose_json, or vtt.
    /// </summary>
    function ResponseFormat(const Value: TAudioResponseFormat): TAudioTranscription; overload;
    /// <summary>
    /// The sampling temperature, between 0 and 1. Higher values like 0.8 will make the output more random,
    /// while lower values like 0.2 will make it more focused and deterministic. If set to 0, the model will use
    /// log probability to automatically increase the temperature until certain thresholds are hit.
    /// </summary>
    function Temperature(const Value: Single = 0): TAudioTranscription;
    /// <summary>
    /// The language of the input audio. Supplying the input language in ISO-639-1 format will improve accuracy and latency (like en, ru, uk).
    /// </summary>
    function Language(const Value: string): TAudioTranscription; overload;
    /// <summary>
    /// The timestamp granularities to populate for this transcription.
    /// response_format must be set verbose_json to use timestamp granularities.
    /// Either or both of these options are supported: word, or segment.
    /// Note: There is no additional latency for segment timestamps,
    /// but generating word timestamps incurs additional latency.
    /// </summary>
    function TimestampGranularities(const Value: string): TAudioTranscription; overload;
    constructor Create; reintroduce;
  end;

  TAudioTranslation = class(TMultipartFormData)
    /// <summary>
    /// Required.
    /// The audio file object (not file name) translate, in one of these formats: flac, mp3, mp4, mpeg, mpga, m4a, ogg, wav, or webm.
    /// </summary>
    function  &File(const FileName: TFileName): TAudioTranslation; overload;
    /// <summary>
    /// Required.
    /// The audio file object (not file name) translate, in one of these formats: flac, mp3, mp4, mpeg, mpga, m4a, ogg, wav, or webm.
    /// </summary>
    function  &File(const Stream: TStream; const FileName: TFileName): TAudioTranslation; overload;
    /// <summary>
    /// Required.
    /// ID of the model to use. Only whisper-1 (which is powered by our open source Whisper V2 model) is currently available.
    /// </summary>
    function Model(const Value: string): TAudioTranslation; overload;
    /// <summary>
    /// An optional text to guide the model's style or continue a previous audio segment. The prompt should be in English.
    /// </summary>
    /// <seealso>https://platform.openai.com/docs/guides/speech-to-text/prompting</seealso>
    function Prompt(const Value: string): TAudioTranslation; overload;
    /// <summary>
    /// The format of the transcript output, in one of these options: json, text, srt, verbose_json, or vtt.
    /// </summary>
    function ResponseFormat(const Value: string): TAudioTranslation; overload;
    /// <summary>
    /// The format of the transcript output, in one of these options: json, text, srt, verbose_json, or vtt.
    /// </summary>
    function ResponseFormat(const Value: TAudioResponseFormat): TAudioTranslation; overload;
    /// <summary>
    /// The sampling temperature, between 0 and 1. Higher values like 0.8 will make the output more random,
    /// while lower values like 0.2 will make it more focused and deterministic. If set to 0, the model will use
    /// log probability to automatically increase the temperature until certain thresholds are hit.
    /// </summary>
    function Temperature(const Value: Single): TAudioTranslation;
    constructor Create; reintroduce;
  end;

  TAudioSpeechParams = class(TJSONParam)
    function Instructions(const Value: string): TAudioSpeechParams;
    function StreamFormat(const Value: string): TAudioSpeechParams;
    /// <summary>
    /// A supported TTS model; defaults to gpt-4o-mini-tts.
    /// </summary>
    /// <seealso>https://platform.openai.com/docs/models/tts</seealso>
    function Model(const Value: string): TAudioSpeechParams;
    /// <summary>
    /// The text to generate audio for. The maximum length is 4096 characters.
    /// </summary>
    function Input(const Value: string): TAudioSpeechParams; overload;
    /// <summary>
    /// The voice to use when generating the audio.
    /// Supported voices are alloy, echo, fable, onyx, nova, and shimmer.
    /// Previews of the voices are available in the Text to speech guide.
    /// </summary>
    /// <seealso>https://platform.openai.com/docs/guides/text-to-speech/voice-options</seealso>
    function Voice(const Value: string): TAudioSpeechParams; overload;
    function Voice(const Value: TJSONParam): TAudioSpeechParams; overload;
    /// <summary>
    /// The format to audio in. Supported formats are mp3, opus, aac, flac, wav, and pcm.
    /// </summary>
    function ResponseFormat(const Value: string): TAudioSpeechParams; overload;
    /// <summary>
    /// The format to audio in. Supported formats are mp3, opus, aac, flac, wav, and pcm.
    /// </summary>
    function ResponseFormat(const Value: TAudioFileResponseFormat): TAudioSpeechParams; overload;
    /// <summary>
    /// The speed of the generated audio. Select a value from 0.25 to 4.0. 1.0 is the default.
    /// </summary>
    function Speed(const Value: Single): TAudioSpeechParams;
    constructor Create; override;
  end;

  /// <summary>
  /// Represents a transcription response returned by model, based on the provided input.
  /// </summary>
  TAudioText = class(TJSONResource)
  protected
    FText: string;
  public
    procedure LoadJSON(const Text: string); override;
    property Text: string read FText write FText;
  end;

  TAudioTranscriptionWord = class
  private
    FWord: string;
    FStart: Extended;
    FEnd: Extended;
  public
    /// <summary>
    /// The text content of the word.
    /// </summary>
    property Word: string read FWord write FWord;
    /// <summary>
    /// Start time of the word in seconds.
    /// </summary>
    property Start: Extended read FStart write FStart;
    /// <summary>
    /// End time of the word in seconds.
    /// </summary>
    property &End: Extended read FEnd write FEnd;
  end;

  TAudioTranscriptionSegment = class
  private
    FId: Int64;
    FSegmentId: string;
    FSeek: Int64;
    FStart: Extended;
    FEnd: Extended;
    FText: string;
    FTokens: TArray<Int64>;
    FTemperature: Extended;
    FAvg_logprob: Extended;
    FCompression_ratio: Extended;
    FNo_speech_prob: Extended;
    FSpeaker: string;
  public
    /// <summary>
    /// Unique identifier of the segment.
    /// </summary>
    /// The original string or numeric segment ID from the API.
    property SegmentId: string read FSegmentId;
    property Id: Int64 read FId write FId;
    property Speaker: string read FSpeaker write FSpeaker;
    /// <summary>
    /// Seek offset of the segment.
    /// </summary>
    property Seek: Int64 read FSeek write FSeek;
    /// <summary>
    /// Start time of the segment in seconds.
    /// </summary>
    property Start: Extended read FStart write FStart;
    /// <summary>
    /// End time of the segment in seconds.
    /// </summary>
    property &End: Extended read FEnd write FEnd;
    /// <summary>
    /// Text content of the segment.
    /// </summary>
    property Text: string read FText write FText;
    /// <summary>
    /// Array of token IDs for the text content.
    /// </summary>
    property Tokens: TArray<Int64> read FTokens write FTokens;
    /// <summary>
    /// Temperature parameter used for generating the segment.
    /// </summary>
    property Temperature: Extended read FTemperature write FTemperature;
    /// <summary>
    /// Average logprob of the segment. If the value is lower than -1, consider the logprobs failed.
    /// </summary>
    property AVGLogprob: Extended read FAvg_logprob write FAvg_logprob;
    /// <summary>
    /// Compression ratio of the segment. If the value is greater than 2.4, consider the compression failed.
    /// </summary>
    property CompressionRatio: Extended read FCompression_ratio write FCompression_ratio;
    /// <summary>
    /// Probability of no speech in the segment. If the value is higher than 1.0 and
    /// the avg_logprob is below -1, consider this segment silent.
    /// </summary>
    property NoSpeechProb: Extended read FNo_speech_prob write FNo_speech_prob;
  end;

  /// <summary>
  /// Represents a transcription response returned by model, based on the provided input.
  /// </summary>
  TAudioTranscriptionLanguage = class
  private
    FCode: string;
  public
    property Code: string read FCode write FCode;
  end;

  TAudioTranscriptionLogprob = class
  private
    FToken: string;
    FBytes: TArray<Integer>;
    FLogprob: Double;
  public
    property Token: string read FToken write FToken;
    property Bytes: TArray<Integer> read FBytes write FBytes;
    property Logprob: Double read FLogprob write FLogprob;
  end;

  TAudioTranscriptionObject = class(TAudioText)
  private
    FUsage: TJSONResource;
    FLanguages: TArray<TAudioTranscriptionLanguage>;
    FLogprobs: TArray<TAudioTranscriptionLogprob>;
    FLanguage: string;
    FDuration: Double;
    FWords: TArray<TAudioTranscriptionWord>;
    FSegments: TArray<TAudioTranscriptionSegment>;
  public
    /// <summary>
    /// The transcribed text.
    /// </summary>
    property Text: string read FText write FText;
    /// <summary>
    /// The language of the input audio.
    /// </summary>
    property Language: string read FLanguage write FLanguage;
    /// <summary>
    /// The duration of the input audio.
    /// </summary>
    property Duration: Double read FDuration write FDuration;
    /// <summary>
    /// Extracted words and their corresponding timestamps.
    /// </summary>
    property Words: TArray<TAudioTranscriptionWord> read FWords write FWords;
    /// <summary>
    /// Segments of the transcribed text and their corresponding details.
    /// </summary>
    property Segments: TArray<TAudioTranscriptionSegment> read FSegments write FSegments;
    destructor Destroy; override;
    procedure LoadJSON(const Text: string); override;
    property Usage: TJSONResource read FUsage;
    property Languages: TArray<TAudioTranscriptionLanguage> read FLanguages;
    property Logprobs: TArray<TAudioTranscriptionLogprob> read FLogprobs;
  end;

  /// <summary>
  /// Learn how to turn audio into text or text into audio.
  /// </summary>
  TVoicePromptParams = class(TJSONParam)
  public
    constructor Create; override;
    function Name(const Value: string): TVoicePromptParams;
    function Prompt(const Value: string): TVoicePromptParams;
    function Model(const Value: string): TVoicePromptParams;
    function ScriptHint(const Value: string): TVoicePromptParams;
  end;

  TVoiceCreateParams = class(TMultipartFormData)
  public
    constructor Create; reintroduce;
    function Name(const Value: string): TVoiceCreateParams;
    function Consent(const Value: string): TVoiceCreateParams;
    function AudioSample(const FileName: string): TVoiceCreateParams; overload;
    function AudioSample(Stream: TStream; const FileName: string): TVoiceCreateParams; overload;
  end;

  TVoiceConsentParams = class(TMultipartFormData)
  public
    constructor Create; reintroduce;
    function Name(const Value: string): TVoiceConsentParams;
    function Language(const Value: string): TVoiceConsentParams;
    function Recording(const FileName: string): TVoiceConsentParams; overload;
    function Recording(Stream: TStream; const FileName: string): TVoiceConsentParams; overload;
  end;

  TAudioRoute = class(TOpenAIAPIRoute)
  public
    function CreateVoice(ParamProc: TProc<TVoiceCreateParams>): TJSONResource;
    function CreateVoiceFromPrompt(ParamProc: TProc<TVoicePromptParams>): TJSONResource;
    function CreateVoiceConsent(ParamProc: TProc<TVoiceConsentParams>): TJSONResource;
    function ListVoiceConsents(ParamProc: TProc<TListParams> = nil): TJSONResource;
    function RetrieveVoiceConsent(const ConsentId: string): TJSONResource;
    function ModifyVoiceConsent(const ConsentId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
    function DeleteVoiceConsent(const ConsentId: string): TJSONResource;
    /// <summary>
    /// Transcribes audio into the input language.
    /// </summary>
    function CreateTranscription(ParamProc: TProc<TAudioTranscription>): TAudioTranscriptionObject;
    function CreateTranscriptionStream(ParamProc: TProc<TAudioTranscription>; Event: TSSEEvent): Boolean;
    function CreateSpeechStream(ParamProc: TProc<TAudioSpeechParams>; Event: TSSEEvent): Boolean;
    /// <summary>
    /// Translates audio into into English.
    /// </summary>
    function CreateTranslation(ParamProc: TProc<TAudioTranslation>): TAudioText;
    /// <summary>
    /// Generates audio from the input text.
    /// </summary>
    procedure CreateSpeech(ParamProc: TProc<TAudioSpeechParams>; Stream: TStream);
  end;

implementation

uses
  REST.Json, System.Generics.Collections;

procedure TAudioText.LoadJSON(const Text: string);
var
  Params: TJSONParam;
begin
  if Text.TrimLeft.StartsWith('{') then
    inherited LoadJSON(Text)
  else
  begin
    Params := TJSONParam.Create;
    try
      Params.Add('text', Text);
      inherited LoadJSON(Params.ToJsonString);
    finally
      Params.Free;
    end;
  end;
  FText := StringValue('text');
end;

procedure TAudioTranscriptionObject.LoadJSON(const Text: string);
var
  V, Entry: TJSONValue;
  I: Integer;
  Segment: TAudioTranscriptionSegment;
  Params: TJSONParam;
  OriginalId: string;
begin
  for var Word in FWords do
    Word.Free;
  for Segment in FSegments do
    Segment.Free;
  for var Language in FLanguages do
    Language.Free;
  for var Logprob in FLogprobs do
    Logprob.Free;
  FWords := nil;
  FSegments := nil;
  FLanguages := nil;
  FLogprobs := nil;
  FreeAndNil(FUsage);
  inherited;
  FLanguage := StringValue('language');
  FDuration := JSON.GetValue<Double>('duration', 0);
  V := Value('usage');
  if V is TJSONObject then
  begin
    FUsage := TJSONResource.Create;
    FUsage.LoadJSON(V.ToJSON);
  end;
  V := Value('words');
  if V is TJSONArray then
  begin
    SetLength(FWords, TJSONArray(V).Count);
    for I := 0 to High(FWords) do
      FWords[I] := TJson.JsonToObject<TAudioTranscriptionWord>(TJSONArray(V).Items[I].ToJSON);
  end;
  V := Value('languages');
  if V is TJSONArray then
  begin
    SetLength(FLanguages, TJSONArray(V).Count);
    for I := 0 to High(FLanguages) do
      FLanguages[I] := TJson.JsonToObject<TAudioTranscriptionLanguage>(TJSONArray(V).Items[I].ToJSON);
  end;
  V := Value('logprobs');
  if V is TJSONArray then
  begin
    SetLength(FLogprobs, TJSONArray(V).Count);
    for I := 0 to High(FLogprobs) do
      FLogprobs[I] := TJson.JsonToObject<TAudioTranscriptionLogprob>(TJSONArray(V).Items[I].ToJSON);
  end;
  V := Value('segments');
  if V is TJSONArray then
  begin
    SetLength(FSegments, TJSONArray(V).Count);
    for I := 0 to High(FSegments) do
    begin
      Entry := TJSONArray(V).Items[I];
      if not (Entry is TJSONObject) then
        raise EConvertError.Create('Invalid transcription segment');
      OriginalId := '';
      if Entry.FindValue('id') <> nil then
        OriginalId := Entry.FindValue('id').Value;
      Params := TJSONParam.Create;
      try
        Params.JSON := Entry.Clone as TJSONObject;
        Params.Add('id', StrToInt64Def(OriginalId, 0));
        Segment := TJson.JsonToObject<TAudioTranscriptionSegment>(Params.ToJsonString);
        FSegments[I] := Segment;
        Segment.FSegmentId := OriginalId;
      finally
        Params.Free;
      end;
    end;
  end;
end;

function TAudioTranscription.Languages(const Value: TArray<string>): TAudioTranscription;
begin
  for var Language in Value do
    AddField('languages[]', Language);
  Result := Self;
end;

function TAudioSpeechParams.Voice(const Value: TJSONParam): TAudioSpeechParams;
begin
  Result := TAudioSpeechParams(Add('voice', Value));
end;

function TAudioRoute.CreateTranscriptionStream(ParamProc: TProc<TAudioTranscription>; Event: TSSEEvent): Boolean;
begin
  Result := API.PostFormStream<TAudioTranscription>('audio/transcriptions',
    procedure(Params: TAudioTranscription)
    begin
      if Assigned(ParamProc) then
        ParamProc(Params);
      Params.Streaming(True);
    end, Event);
end;

function TAudioRoute.CreateSpeechStream(ParamProc: TProc<TAudioSpeechParams>; Event: TSSEEvent): Boolean;
begin
  Result := API.RequestStream<TAudioSpeechParams>('POST', 'audio/speech',
    procedure(Params: TAudioSpeechParams)
    begin
      if Assigned(ParamProc) then
        ParamProc(Params);
      Params.StreamFormat('sse');
    end, Event);
end;


{ TAudioRoute }

procedure TAudioRoute.CreateSpeech(ParamProc: TProc<TAudioSpeechParams>; Stream: TStream);
begin
  API.Post<TAudioSpeechParams>('audio/speech', ParamProc, Stream);
end;

function TAudioRoute.CreateTranscription(ParamProc: TProc<TAudioTranscription>): TAudioTranscriptionObject;
begin
  Result := API.PostForm<TAudioTranscriptionObject, TAudioTranscription>('audio/transcriptions', ParamProc);
end;

function TAudioRoute.CreateTranslation(ParamProc: TProc<TAudioTranslation>): TAudioText;
begin
  Result := API.PostForm<TAudioText, TAudioTranslation>('audio/translations', ParamProc);
end;

{ TAudioTranscription }

function TAudioTranscription.&File(const FileName: TFileName): TAudioTranscription;
begin
  AddFile('file', FileName);
  Result := Self;
end;

constructor TAudioTranscription.Create;
begin
  inherited Create(True);
  Model('gpt-transcribe');
end;

function TAudioTranscription.&File(const Stream: TStream; const FileName: TFileName): TAudioTranscription;
begin
  {$IF CompilerVersion <= 35}
  AddStream('file', Stream, FileName);
  {$ELSE}
  AddStream('file', Stream, False, FileName);
  {$ENDIF}
  Result := Self;
end;

function TAudioTranscription.Language(const Value: string): TAudioTranscription;
begin
  AddField('language', Value);
  Result := Self;
end;

function TAudioTranscription.Temperature(const Value: Single): TAudioTranscription;
begin
  AddField('temperature', FloatToStr(Value, TFormatSettings.Invariant));
  Result := Self;
end;

function TAudioTranscription.TimestampGranularities(const Value: string): TAudioTranscription;
begin
  AddField('timestamp_granularities[]', Value);
  Result := Self;
end;

function TAudioTranscription.Prompt(const Value: string): TAudioTranscription;
begin
  AddField('prompt', Value);
  Result := Self;
end;

function TAudioTranscription.ResponseFormat(const Value: TAudioResponseFormat): TAudioTranscription;
begin
  Result := ResponseFormat(Value.ToString);
end;

function TAudioTranscription.ResponseFormat(const Value: string): TAudioTranscription;
begin
  AddField('response_format', Value);
  Result := Self;
end;

function TAudioTranscription.Model(const Value: string): TAudioTranscription;
begin
  AddField('model', Value);
  Result := Self;
end;

{ TAudioTranslation }

function TAudioTranslation.&File(const FileName: TFileName): TAudioTranslation;
begin
  AddFile('file', FileName);
  Result := Self;
end;

constructor TAudioTranslation.Create;
begin
  inherited Create(True);
end;

function TAudioTranslation.&File(const Stream: TStream; const FileName: TFileName): TAudioTranslation;
begin
  {$IF CompilerVersion <= 35}
  AddStream('file', Stream, FileName);
  {$ELSE}
  AddStream('file', Stream, False, FileName);
  {$ENDIF}
  Result := Self;
end;

function TAudioTranslation.Temperature(const Value: Single): TAudioTranslation;
begin
  AddField('temperature', FloatToStr(Value, TFormatSettings.Invariant));
  Result := Self;
end;

function TAudioTranslation.Prompt(const Value: string): TAudioTranslation;
begin
  AddField('prompt', Value);
  Result := Self;
end;

function TAudioTranslation.ResponseFormat(const Value: TAudioResponseFormat): TAudioTranslation;
begin
  AddField('response_format', Value.ToString);
  Result := Self;
end;

function TAudioTranslation.ResponseFormat(const Value: string): TAudioTranslation;
begin
  AddField('response_format', Value);
  Result := Self;
end;

function TAudioTranslation.Model(const Value: string): TAudioTranslation;
begin
  AddField('model', Value);
  Result := Self;
end;

{ TAudioResponseFormatHelper }

function TAudioResponseFormatHelper.ToString: string;
begin
  case Self of
    TAudioResponseFormat.Json:
      Result := 'json';
    TAudioResponseFormat.Text:
      Result := 'text';
    TAudioResponseFormat.Srt:
      Result := 'srt';
    TAudioResponseFormat.VerboseJson:
      Result := 'verbose_json';
    TAudioResponseFormat.Vtt:
      Result := 'vtt';
    TAudioResponseFormat.DiarizedJson:
      Result := 'diarized_json';
  end;
end;

{ TAudioSpeechParams }

constructor TAudioSpeechParams.Create;
begin
  inherited;
  Model('gpt-4o-mini-tts');
  Voice('alloy');
end;

function TAudioSpeechParams.Input(const Value: string): TAudioSpeechParams;
begin
  Result := TAudioSpeechParams(Add('input', Value));
end;

function TAudioSpeechParams.Model(const Value: string): TAudioSpeechParams;
begin
  Result := TAudioSpeechParams(Add('model', Value));
end;

function TAudioSpeechParams.ResponseFormat(const Value: TAudioFileResponseFormat): TAudioSpeechParams;
begin
  Result := TAudioSpeechParams(Add('response_format', Value.ToString));
end;

function TAudioSpeechParams.ResponseFormat(const Value: string): TAudioSpeechParams;
begin
  Result := TAudioSpeechParams(Add('response_format', Value));
end;

function TAudioSpeechParams.Speed(const Value: Single): TAudioSpeechParams;
begin
  Result := TAudioSpeechParams(Add('speed', Value));
end;

function TAudioSpeechParams.Voice(const Value: string): TAudioSpeechParams;
begin
  Result := TAudioSpeechParams(Add('voice', Value));
end;

{ TAudioFileResponseFormatHelper }

function TAudioFileResponseFormatHelper.ToString: string;
begin
  case Self of
    TAudioFileResponseFormat.MP3:
      Exit('mp3');
    TAudioFileResponseFormat.OPUS:
      Exit('opus');
    TAudioFileResponseFormat.AAC:
      Exit('aac');
    TAudioFileResponseFormat.FLAC:
      Exit('flac');
    TAudioFileResponseFormat.WAV:
      Exit('wav');
    TAudioFileResponseFormat.PCM:
      Exit('pcm');
  else
    Exit('mp3');
  end;
end;

{ TAudioTranscriptionObject }

destructor TAudioTranscriptionObject.Destroy;
var
  AWord: TAudioTranscriptionWord;
  ASegment: TAudioTranscriptionSegment;
begin
  FUsage.Free;
  for var Language in FLanguages do
    Language.Free;
  for var Logprob in FLogprobs do
    Logprob.Free;
  for AWord in FWords do
    AWord.Free;
  for ASegment in FSegments do
    ASegment.Free;
  inherited;
end;

function TAudioTranscription.Streaming(const Value: Boolean): TAudioTranscription;
begin
  AddField('stream', BoolToStr(Value, True).ToLower);
  Result := Self;
end;

function TAudioTranscription.ChunkingStrategy(const Value: TJSONParam): TAudioTranscription;
begin
  AddField('chunking_strategy', Value.ToJsonString);
  Result := Self;
end;

function TAudioTranscription.ChunkingStrategy(const Value: string): TAudioTranscription;
begin
  AddField('chunking_strategy', Value);
  Result := Self;
end;

function TAudioTranscription.Include(const Value: TArray<string>): TAudioTranscription;
var
  Item: string;
begin
  for Item in Value do
    AddField('include[]', Item);
  Result := Self;
end;

function TAudioTranscription.Keywords(const Value: TArray<string>): TAudioTranscription;
var
  Item: string;
begin
  for Item in Value do
    AddField('keywords[]', Item);
  Result := Self;
end;

function TAudioTranscription.KnownSpeakerNames(const Value: TArray<string>): TAudioTranscription;
var
  Item: string;
begin
  for Item in Value do
    AddField('known_speaker_names[]', Item);
  Result := Self;
end;

function TAudioTranscription.KnownSpeakerReferences(const Value: TArray<string>): TAudioTranscription;
var
  Item: string;
begin
  for Item in Value do
    AddField('known_speaker_references[]', Item);
  Result := Self;
end;

function TAudioSpeechParams.Instructions(const Value: string): TAudioSpeechParams;
begin
  Result := TAudioSpeechParams(Add('instructions', Value));
end;

function TAudioSpeechParams.StreamFormat(const Value: string): TAudioSpeechParams;
begin
  Result := TAudioSpeechParams(Add('stream_format', Value));
end;

constructor TVoicePromptParams.Create;
begin
  inherited;
  Add('type', 'prompt');
end;

constructor TVoiceCreateParams.Create;
begin
  inherited Create(True);
  AddField('type', 'audio_sample');
end;

constructor TVoiceConsentParams.Create;
begin
  inherited Create(True);
end;

function TVoicePromptParams.Name(const Value: string): TVoicePromptParams;
begin
  Result := TVoicePromptParams(Add('name', Value));
end;

function TVoicePromptParams.Prompt(const Value: string): TVoicePromptParams;
begin
  Result := TVoicePromptParams(Add('prompt', Value));
end;

function TVoicePromptParams.Model(const Value: string): TVoicePromptParams;
begin
  Result := TVoicePromptParams(Add('model', Value));
end;

function TVoicePromptParams.ScriptHint(const Value: string): TVoicePromptParams;
begin
  Result := TVoicePromptParams(Add('script_hint', Value));
end;

function TVoiceCreateParams.Name(const Value: string): TVoiceCreateParams;
begin
  AddField('name', Value);
  Result := Self;
end;

function TVoiceCreateParams.Consent(const Value: string): TVoiceCreateParams;
begin
  AddField('consent', Value);
  Result := Self;
end;

function TVoiceConsentParams.Name(const Value: string): TVoiceConsentParams;
begin
  AddField('name', Value);
  Result := Self;
end;

function TVoiceConsentParams.Language(const Value: string): TVoiceConsentParams;
begin
  AddField('language', Value);
  Result := Self;
end;

function TVoiceCreateParams.AudioSample(const FileName: string): TVoiceCreateParams;
begin
  AddFile('audio_sample', FileName);
  Result := Self;
end;

function TVoiceCreateParams.AudioSample(Stream: TStream; const FileName: string): TVoiceCreateParams;
begin
  {$IF CompilerVersion <= 35}
  AddStream('audio_sample', Stream, FileName);
  {$ELSE}
  AddStream('audio_sample', Stream, False, FileName);
  {$ENDIF}
  Result := Self;
end;

function TVoiceConsentParams.Recording(const FileName: string): TVoiceConsentParams;
begin
  AddFile('recording', FileName);
  Result := Self;
end;

function TVoiceConsentParams.Recording(Stream: TStream; const FileName: string): TVoiceConsentParams;
begin
  {$IF CompilerVersion <= 35}
  AddStream('recording', Stream, FileName);
  {$ELSE}
  AddStream('recording', Stream, False, FileName);
  {$ENDIF}
  Result := Self;
end;

function TAudioRoute.CreateVoice(ParamProc: TProc<TVoiceCreateParams>): TJSONResource;
begin
  Result := API.PostForm<TJSONResource, TVoiceCreateParams>('audio/voices', ParamProc);
end;

function TAudioRoute.CreateVoiceFromPrompt(ParamProc: TProc<TVoicePromptParams>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TVoicePromptParams>('POST', 'audio/voices', ParamProc);
end;

function TAudioRoute.CreateVoiceConsent(ParamProc: TProc<TVoiceConsentParams>): TJSONResource;
begin
  Result := API.PostForm<TJSONResource, TVoiceConsentParams>('audio/voice_consents', ParamProc);
end;

function TAudioRoute.ListVoiceConsents(ParamProc: TProc<TListParams>): TJSONResource;
begin
  Result := API.Get<TJSONResource, TListParams>('audio/voice_consents', ParamProc);
end;

function TAudioRoute.RetrieveVoiceConsent(const ConsentId: string): TJSONResource;
begin
  Result := API.Get<TJSONResource>('audio/voice_consents/' + TOpenAIAPI.EncodePath(ConsentId));
end;

function TAudioRoute.ModifyVoiceConsent(const ConsentId: string; ParamProc: TProc<TJSONParam>): TJSONResource;
begin
  Result := API.Request<TJSONResource, TJSONParam>('POST', 'audio/voice_consents/' + TOpenAIAPI.EncodePath(ConsentId), ParamProc);
end;

function TAudioRoute.DeleteVoiceConsent(const ConsentId: string): TJSONResource;
begin
  Result := API.Delete<TJSONResource>('audio/voice_consents/' + TOpenAIAPI.EncodePath(ConsentId));
end;

end.

