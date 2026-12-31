unit uLang;
{ 多语言支持：读取 lang 目录下的 ini 语言文件，支持运行时动态切换 }

interface

uses System.SysUtils, System.Classes, System.Generics.Collections, System.TypInfo, Vcl.Forms, Vcl.StdCtrls;

const
  cLangDefault = 'zh-CN';

type
  TLangInfo = record
    Code: string;
    Name: string;
  end;

{ 初始化语言：读取 config.ini 中保存的语言并加载 lang 目录下对应 ini }
procedure InitLanguage;

{ 加载指定语言代码的 ini 文件；失败返回 False }
function LoadLanguage(const ACode: string): Boolean;

{ 保存当前语言代码到 config.ini }
procedure SaveLanguage(const ACode: string);

{ 当前语言代码 }
function CurrentLanguage: string;

{ 是否存在指定翻译键 }
function LangHas(const AKey: string): Boolean;

{ 取翻译文本；找不到时返回 ADefault，ADefault 为空时返回 AKey }
function LangGet(const AKey: string; const ADefault: string = ''): string;

{ 支持的语言列表（按固定顺序，名称优先取自各语言 ini 的 [Language] Name） }
function GetLanguageList: TArray<TLangInfo>;

{ 按控件名 + 属性名（Caption / Hint / TextHint）把当前语言应用到窗体及其组件 }
procedure TranslateForm(AForm: TCustomForm);

{ 按指定的节点名前缀翻译窗体（控件名沿用原有语言文件的节点，例如 'frmMain'） }
procedure TranslateFormSection(AForm: TCustomForm; const ASection: string);

implementation

uses
  System.IniFiles, System.Math, System.StrUtils;

var
  GLangCode: string = '';
  GTexts: TDictionary<string, string>;

function LangDir: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'lang';
end;

function ConfigFileName: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'config.ini';
end;

function LangFileName(const ACode: string): string;
begin
  Result := LangDir + '\' + ACode + '.ini';
end;

procedure EnsureTexts;
begin
  if GTexts = nil then GTexts := TDictionary<string, string>.Create;
end;

function ReadIniValue(const AFileName, ASection, AKey: string): string;
begin
  Result := '';
  if not FileExists(AFileName) then Exit;

  var LSection := '';
  var LLines := TStringList.Create;
  try
    LLines.LoadFromFile(AFileName, TEncoding.UTF8);
    for var I := 0 to LLines.Count - 1 do
    begin
      var LLine := Trim(LLines[I]);
      if LLine.IsEmpty then Continue;
      if LLine.StartsWith(';') or LLine.StartsWith('#') then Continue;
      if LLine.StartsWith('[') and LLine.EndsWith(']') then
      begin
        LSection := Trim(LLine.Substring(1, LLine.Length - 2));
        Continue;
      end;
      if not SameText(LSection, ASection) then Continue;
      var LPos := LLine.IndexOf('=');
      if LPos <= 0 then Continue;
      if SameText(Trim(LLine.Substring(0, LPos)), AKey) then Exit(LLine.Substring(LPos + 1).Trim);
    end;
  finally
    LLines.Free;
  end;
end;

function LoadLanguage(const ACode: string): Boolean;
begin
  Result := False;
  var LCode := Trim(ACode);
  if LCode.IsEmpty then LCode := cLangDefault;

  var LFile := LangFileName(LCode);
  if not FileExists(LFile) then
  begin
    LCode := cLangDefault;
    LFile := LangFileName(LCode);
    if not FileExists(LFile) then Exit;
  end;

  EnsureTexts;
  GTexts.Clear;

  var LSection := '';
  var LLines := TStringList.Create;
  try
    LLines.LoadFromFile(LFile, TEncoding.UTF8);
    for var I := 0 to LLines.Count - 1 do
    begin
      var LLine := Trim(LLines[I]);
      if LLine.IsEmpty then Continue;
      if LLine.StartsWith(';') or LLine.StartsWith('#') then Continue;
      if LLine.StartsWith('[') and LLine.EndsWith(']') then
      begin
        LSection := Trim(LLine.Substring(1, LLine.Length - 2));
        Continue;
      end;
      var LPos := LLine.IndexOf('=');
      if (LPos <= 0) or LSection.IsEmpty then Continue;
      var LKey := LSection + '.' + Trim(LLine.Substring(0, LPos));
      GTexts.AddOrSetValue(LKey, LLine.Substring(LPos + 1).Trim);
    end;
  finally
    LLines.Free;
  end;

  GLangCode := LCode;
  Result := True;
end;

procedure InitLanguage;
begin
  EnsureTexts;
  var LCode := cLangDefault;
  with TIniFile.Create(ConfigFileName) do
  try
    LCode := ReadString('main', 'language', cLangDefault);
  finally
    Free;
  end;
  if not LoadLanguage(LCode) then LoadLanguage(cLangDefault);
end;

procedure SaveLanguage(const ACode: string);
begin
  var LCode := Trim(ACode);
  if LCode.IsEmpty then LCode := cLangDefault;
  with TIniFile.Create(ConfigFileName) do
  try
    WriteString('main', 'language', LCode);
  finally
    Free;
  end;
end;

function CurrentLanguage: string;
begin
  Result := IfThen(GLangCode.IsEmpty, cLangDefault, GLangCode);
end;

function LangHas(const AKey: string): Boolean;
begin
  Result := (GTexts <> nil) and GTexts.ContainsKey(AKey);
end;

function LangGet(const AKey: string; const ADefault: string = ''): string;
begin
  if (GTexts = nil) or not GTexts.TryGetValue(AKey, Result) then
  begin
    Result := ADefault;
    if Result.IsEmpty then Result := AKey;
  end;
end;

function GetLanguageList: TArray<TLangInfo>;
const
  cCodes: array [0 .. 6] of string = ('zh-CN', 'zh-TW', 'en-US', 'ja-JP', 'ko-KR', 'de-DE', 'fr-FR');
  cNames: array [0 .. 6] of string = ('简体中文', '繁體中文', 'English', '日本語', '한국어', 'Deutsch', 'Français');
begin
  SetLength(Result, Length(cCodes));
  for var I := Low(cCodes) to High(cCodes) do
  begin
    Result[I].Code := cCodes[I];
    var LName := ReadIniValue(LangFileName(cCodes[I]), 'Language', 'Name');
    Result[I].Name := IfThen(LName.IsEmpty, cNames[I], LName);
  end;
end;

procedure TranslateProp(AComp: TComponent; const ASection, AProp: string);
begin
  if AComp.Name = '' then Exit;
  var LKey := ASection + '.' + AComp.Name + '.' + AProp;
  if not LangHas(LKey) then Exit;
  if not IsPublishedProp(AComp, AProp) then Exit;
  SetStrProp(AComp, AProp, LangGet(LKey));
end;

procedure TranslateFormSection(AForm: TCustomForm; const ASection: string);
begin
  if (AForm = nil) or (ASection = '') then Exit;

  var LSection := ASection;
  if LangHas(LSection + '.Caption') then AForm.Caption := LangGet(LSection + '.Caption');

  for var I := 0 to AForm.ComponentCount - 1 do
  begin
    var LComp := AForm.Components[I];
    TranslateProp(LComp, LSection, 'Caption');
    TranslateProp(LComp, LSection, 'Hint');
    TranslateProp(LComp, LSection, 'TextHint');
    if (LComp is TLabel) and LangHas(LSection + '.' + LComp.Name + '.Caption') then TLabel(LComp).AutoSize := True;
  end;
end;

procedure TranslateForm(AForm: TCustomForm);
begin
  if (AForm = nil) or (AForm.Name = '') then Exit;
  TranslateFormSection(AForm, AForm.Name);
end;

initialization

finalization
  FreeAndNil(GTexts);

end.
