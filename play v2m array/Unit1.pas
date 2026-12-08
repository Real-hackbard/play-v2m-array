unit Unit1;

{$H+} // treats the generic string type as a long AnsiString (dynamically allocated, up to ~2 GB) rather than a 255-character ShortString
{$R-} // disables Range Checking (equivalent to {$RANGECHECKS OFF})

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, StdCtrls, farbrausch, MagicV2mEngine, RESv2m,
  farbrauschDemo, placebov2m, ComCtrls, tPORt, XPMan, ShellApi, Math,
  Buttons, MMSystem, MMDevAPI, ActiveX;

type
  TForm1 = class(TForm)
    StatusBar1: TStatusBar;
    Panel1: TPanel;
    Label1: TLabel;
    GroupBox1: TGroupBox;
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    Button8: TButton;
    GroupBox2: TGroupBox;
    Edit1: TEdit;
    OpenDialog1: TOpenDialog;
    Label3: TLabel;
    Label4: TLabel;
    Memo1: TMemo;
    SaveDialog1: TSaveDialog;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    Timer1: TTimer;
    Label9: TLabel;
    ComboBox1: TComboBox;
    Label10: TLabel;
    Label11: TLabel;
    Label12: TLabel;
    ComboBox2: TComboBox;
    Label13: TLabel;
    CheckBox1: TCheckBox;
    CheckBox2: TCheckBox;
    CheckBox3: TCheckBox;
    CheckBox4: TCheckBox;
    CheckBox5: TCheckBox;
    CheckBox6: TCheckBox;
    CheckBox7: TCheckBox;
    Button6: TButton;
    Label14: TLabel;
    SpeedButton1: TSpeedButton;
    SpeedButton2: TSpeedButton;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    BitBtn3: TBitBtn;
    BitBtn4: TBitBtn;
    Label2: TLabel;
    CheckBox8: TCheckBox;
    Label15: TLabel;
    Panel2: TPanel;
    Label16: TLabel;
    CheckBox9: TCheckBox;
    GroupBox3: TGroupBox;
    ComboBox3: TComboBox;
    TrackBar1: TTrackBar;
    Label17: TLabel;
    Label18: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure Button6Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
    procedure Button8Click(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure BitBtn3Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure SpeedButton2Click(Sender: TObject);
    procedure ComboBox1Change(Sender: TObject);
    procedure BitBtn4Click(Sender: TObject);
    procedure CheckBox8Click(Sender: TObject);
    procedure CheckBox9Click(Sender: TObject);
    procedure TrackBar1Change(Sender: TObject);
  private
    { Private declarations }
    FSplitFileSize: Int64;
  public
    { Public declarations }
    endpointVolume: IAudioEndpointVolume;
    LastBeepTime:TDatetime;
  end;

type
  Tv2mClose = procedure; stdcall;
  TV2mPlayFile = procedure(FName: PChar; AuRepeat: Boolean); stdcall;
  TV2mPlayResource = procedure(hInst:Longint; ResName, ResType:Pchar; AuRepeat:Bool); stdcall;
  TV2mGetTime = function :Longint; stdcall;
  TV2mStop = procedure() stdcall;

var
  Form1: TForm1;
  path, dump, dir,
  module: string;
  trackname : string;
  FCount : integer;

const
  SecPerDay = 86400;
  SecPerHour = 3600;
  SecPerMinute = 60;
  DLL_NAME = 'MagicV2mEngine.dll';

  {
type
  // Check the calling convention: Usually 'stdcall' (Windows standard) or 'cdecl' (C/C++)
  // Parameters and return type must be adapted to the DLL signature.
  TMagicInitFunc = function(pTune: Pointer; pPatchMap: Pointer): Integer; stdcall;
  }

//procedure v2mInit(aWindowHandle: HWND); stdcall; external 'MagicV2mEngine.dll';
// Alternativ mit Rückgabewert (z. B. Boolean/Integer für Erfolg):
//function v2mInit(aWindowHandle: HWND): LongBool; stdcall; external 'MagicV2mEngine.dll';

procedure V2mPlayFile(FName:Pchar; AuRepeat:Bool); stdcall;
          external 'MagicV2mEngine.dll' name 'V2mPlayFile';

// Variante A: Ohne Rückgabewert (am häufigsten)
// procedure v2mClose; stdcall; external 'MagicV2mEngine.dll';

// Variante B: Falls die Funktion einen Statuscode zurückgibt
// function v2mClose: Integer; stdcall; external 'vMagicV2mEngine.dll';

// function V2mPlayFile(FileName: PAnsiChar): Boolean; stdcall;
//  external 'MagicV2mEngine.dll'; // or cdecl


procedure V2mPlayStream(VData:Pchar; AuRepeat:Bool); stdcall;
          external 'MagicV2mEngine.dll' name 'V2mPlayStream';

procedure V2mPlayResource(hInst:Longint; ResName, ResType:Pchar; AuRepeat:Bool); stdcall;
          external 'MagicV2mEngine.dll' name 'V2mPlayResource';

procedure V2mStop; stdcall; external 'MagicV2mEngine.dll' name 'V2mStop';

procedure V2mSetAutoRepeat(AuRepeat:Bool); stdcall;
          external 'MagicV2mEngine.dll' name 'V2mSetAutoRepeat';

function  V2mGetTime:Longint; stdcall;
          external 'MagicV2mEngine.dll' name 'V2mGetTime';

function  V2mTotalTime:Longint; stdcall;
          external 'MagicV2mEngine.dll' name 'V2mTotalTime';
          
function  V2mIsPlay:Bool; stdcall; external 'MagicV2mEngine.dll' name 'V2mIsPlay';

implementation

{$R *.dfm}
{ To get audio output device information in Delphi, the most direct approach
  on Windows is using the Windows Multimedia API (MMSystem) for basic
  device names and capabilities, or the
  Windows Core Audio API (WASAPI / IMMDeviceEnumerator) for modern,
  full-length device names, states, and default device detection. }
procedure GetAudioOutputDevices(DeviceList: TStrings);
var
  i, NumDevs: Integer;
  Caps: TWaveOutCaps;
begin
  DeviceList.Clear;
  // Query the number of output devices
  NumDevs := waveOutGetNumDevs;
  
  for i := 0 to NumDevs - 1 do
  begin
    if waveOutGetDevCaps(i, @Caps, SizeOf(TWaveOutCaps)) = MMSYSERR_NOERROR then
    begin
      // Caps.szPname contains the device name (max. 31 characters with the old API)
      DeviceList.Add(Format('%d: %s', [i, Caps.szPname]));
    end;
  end;
end;

// Display a time span (e.g., 100,000 seconds) in HH:MM:SS format
function SecondToTime(const Seconds: Cardinal): Double;
var
  ms, ss, mm, hh, dd: Cardinal;
begin
  dd := Seconds div SecPerDay;
  hh := (Seconds mod SecPerDay) div SecPerHour;
  mm := ((Seconds mod SecPerDay) mod SecPerHour) div SecPerMinute;
  ss := ((Seconds mod SecPerDay) mod SecPerHour) mod SecPerMinute;
  ms := 0;
  Result := dd + EncodeTime(hh, mm, ss, ms);
end;

// determination of the file size
function GetFileSize(const AFile: string): Int64;
var
  SR: TSearchRec;
begin
  if FindFirst(AFile, 0, SR) = 0 then begin
    Int64Rec(Result).Lo := SR.FindData.nFileSizeLow;
    Int64Rec(Result).Hi := SR.FindData.nFileSizeHigh;
    SysUtils.FindClose(SR);
  end else
    Result := -1;
end;

{ wrappers for v2mplayer.dll or libv2 commonly export C-style functions
  like V2mInit, V2mPlay, V2mStop, and V2mClose to shut down the audio thread
  and free synthesizer resources. }
procedure V2mClose;
var
  DllHandle: THandle;
  v2mCloseProc: Tv2mClose;
begin
  // load library
  DllHandle := GetModuleHandle('MagicV2mEngine.dll');
  if DllHandle <> 0 then
  begin
    // to load and invoke dynamically
    @v2mCloseProc := GetProcAddress(DllHandle, 'v2mClose');
    if Assigned(v2mCloseProc) then
      v2mCloseProc;

    //  decrements the reference count of a dynamically loaded DLL and unloads
    // it from memory once that count reaches zero.
    FreeLibrary(DllHandle);
  end;
end;

// get the total time from "v2m" file
procedure ShowV2MTotalTime;
var
  TotalMs: Cardinal;
  Minutes, Seconds: Integer;
begin
  TotalMs := V2mTotalTime; // Zeit in Millisekunden abrufen
  
  Minutes := (TotalMs div 1000) div 60;
  Seconds := (TotalMs div 1000) mod 60;

  Form1.Label16.Caption := Format('%.2d:%.2d', [Minutes, Seconds]) + ' min.';
end;

// V2mGetTime
function CallV2mGetTime: Longint;
begin
 Result := V2mGetTime();
end;

// V2mStop
procedure CallV2mStop();
begin
 V2mStop();
end;

{ This function plays a .v2m file that has been compiled directly into
  the .exe, without the need to first extract it to the hard drive. }
procedure CallV2mPlayResource(hInst:Longint; ResName, ResType:Pchar; AuRepeat:Bool);
begin
 V2mPlayResource(hInst, ResName, ResType, AuRepeat);
end;

// function for deleting files
function DeleteFile(const AFile: string): boolean;
var
 sh: SHFileOpStruct;
begin
 ZeroMemory(@sh, sizeof(sh));
 with sh do
   begin
   Wnd := Application.Handle;
   wFunc := fo_Delete;
   pFrom := PChar(AFile +#0);
   fFlags := fof_Silent or fof_NoConfirmation;
   end;
 result := SHFileOperation(sh) = 0;
end;

// for finding and replacing special characters in file paths or file contents.
function SpecialChars(const S: string): Boolean;
var
  i: Integer;
  c: Char;
begin
  Result := False;
  for i := 1 to Length(S) do
  begin
    c := S[i];

    // Define allowed characters (in this case: letters A–Z, a–z, and numbers 0–9)
    if not ((c in ['A'..'Z']) or (c in ['a'..'z']) or
           (c in ['0'..'9']) or (c in ['\','.',':'])) then
    begin
      Result := True; // Special characters found
      Break;
    end;
  end;
end;

// for removing spaces from file paths or content
function RemoveSpaces(const S: string): string;
begin
  Result := StringReplace(S, ' ', '', [rfReplaceAll]);
end;

procedure TForm1.FormCreate(Sender: TObject);
var
  deviceEnumerator: IMMDeviceEnumerator;
  defaultDevice: IMMDevice;
  VolumeLevel: Single;
begin
  // prevents the time display from flickering
  Panel2.DoubleBuffered := true;

  // 60 seconds countdown
  FCount := 60;
  Timer1.Enabled := true;
  // increases the memory capacity for the array code
  Memo1.MaxLength := $7FFFFFF0;
  Path :=  '"' + ExtractFilePath(Application.ExeName) + 'Data\dump\_dump.com"';

  // Identify the sound devices and pass them to the ComboBox.
  GetAudioOutputDevices(ComboBox3.Items);
  ComboBox3.ItemIndex := 0;

  // Call directly as a procedure:
  V2mPlayStream(@frData,True);
  ShowV2MTotalTime;

  // sets an IAudioEndpointVolume COM interface reference to nil
  EndpointVolume := nil;

  // read out the sound devices
  CoCreateInstance(CLASS_IMMDeviceEnumerator, nil, CLSCTX_INPROC_SERVER, IID_IMMDeviceEnumerator, deviceEnumerator);
  deviceEnumerator.GetDefaultAudioEndpoint(eRender, eConsole, defaultDevice);
  defaultDevice.Activate(IID_IAudioEndpointVolume, CLSCTX_INPROC_SERVER, nil, endpointVolume);
  lastbeeptime := now;

  // set volumen to 50%
  VolumeLevel := 0.50;

  Label12.Caption := 'Title music (farbrausch)';
  // calculate the exact file size
  FSplitFileSize := GetFileSize(ExtractFilePath(Application.ExeName) + 'farbrausch.pas');
  StatusBar1.Panels[1].Text := ExtractFilePath(Application.ExeName) + 'farbrausch.pas';
  // display file size
  Label9.Caption := Format('%.0n bytes', [FSplitFileSize * 1.0]);
end;

procedure TForm1.Button1Click(Sender: TObject);
begin
  Timer1.Enabled := true;
  V2mPlayStream(@resData,True);
  ShowV2MTotalTime;
  V2mSetAutoRepeat(CheckBox8.Checked);
  Label12.Caption := 'RESv2m';
  FSplitFileSize := GetFileSize(ExtractFilePath(Application.ExeName) + 'RESv2m.pas');
  Label9.Caption := Format('%.0n bytes', [FSplitFileSize * 1.0]);
  StatusBar1.Panels[1].Text := ExtractFilePath(Application.ExeName) + 'RESv2m.pas';
end;

// play "farbrausch" array code
procedure TForm1.Button2Click(Sender: TObject);
begin
  Timer1.Enabled := true;
  V2mPlayStream(@farbrauschDemoData,True);
  ShowV2MTotalTime;
  V2mSetAutoRepeat(CheckBox8.Checked);
  Label12.Caption := 'farbrauschDemov2m';
  FSplitFileSize := GetFileSize(ExtractFilePath(Application.ExeName) + 'farbrauschDemo.pas');
  Label9.Caption := Format('%.0n bytes', [FSplitFileSize * 1.0]);
  StatusBar1.Panels[1].Text := ExtractFilePath(Application.ExeName) + 'farbrauschDemo.pas';
end;

// play "placebo" array code
procedure TForm1.Button3Click(Sender: TObject);
begin
  Timer1.Enabled := true;
  V2mPlayStream(@placebo,True);
  ShowV2MTotalTime;
  V2mSetAutoRepeat(CheckBox8.Checked);
  Label12.Caption := 'placebov2m';
  FSplitFileSize := GetFileSize(ExtractFilePath(Application.ExeName) + 'placebov2m.pas');
  Label9.Caption := Format('%.0n bytes', [FSplitFileSize * 1.0]);
  StatusBar1.Panels[1].Text := ExtractFilePath(Application.ExeName) + 'placebov2m.pas';
end;

{-- Loading and playing a v2m file --}
{ To use this feature, the "PlayStream" must not be loaded beforehand; otherwise,
  a driver crash will occur.

  Disable the "PlayStream" in OnCreate event, restart the program, and load
  the v2m file. That is why the "Open" button is disabled. }
procedure TForm1.Button6Click(Sender: TObject);
var
  MusicFile : PChar;
  Buffer: array[0..255] of Byte;
begin
  ZeroMemory(@Buffer[0], SizeOf(Buffer));

  // Check whether at least one parameter (the file path) has been passed
  //if ParamCount >= 1 then
  begin
    // Check whether the file exists before playing it
    //if FileExists(MusicFile) then
    //begin
      // V2mPlayFile aufrufen (True = Endlosschleife / Loop)
      v2mStop();
      v2mClose();
      Sleep(100);

      if OpenDialog1.Execute then
        begin
        try

        // Mask all FPU exceptions before initializing/playing V2M
        SetExceptionMask([exInvalidOp,
                          exDenormalized,
                          exZeroDivide,
                          exOverflow,
                          exUnderflow,
                          exPrecision]);

        V2mPlayFile(PAnsiChar(OpenDialog1.FileName), true);
        ShowV2MTotalTime;
        FSplitFileSize := GetFileSize(OpenDialog1.FileName);
        Label9.Caption := Format('%.0n bytes', [FSplitFileSize * 1.0]);
        Label12.Caption := ExtractFileName(OpenDialog1.FileName);

        Timer1.Enabled := true;
      except
        on E: Exception do
          ShowMessage(E.Message);
      end;
    end
    else
    begin
      ShowMessage('File not found: ' + MusicFile);
    end;
  end;
end;

// play "tPORt" array code
procedure TForm1.Button4Click(Sender: TObject);
begin
  Timer1.Enabled := true;
  V2mPlayStream(@tPORtV2m,True);
  ShowV2MTotalTime;
  V2mSetAutoRepeat(CheckBox8.Checked);
  Label12.Caption := 'tPORtv2m';
  FSplitFileSize := GetFileSize(ExtractFilePath(Application.ExeName) + 'tPORt.pas');
  Label9.Caption := Format('%.0n bytes', [FSplitFileSize * 1.0]);
  StatusBar1.Panels[1].Text := ExtractFilePath(Application.ExeName) + 'tPORt.pas';
end;

// play "Title" array code
procedure TForm1.Button8Click(Sender: TObject);
begin
  Timer1.Enabled := true;
  V2mPlayStream(@frData,True);
  ShowV2MTotalTime;
  V2mSetAutoRepeat(CheckBox8.Checked);
  Label12.Caption := 'Title music (farbrausch)';
  FSplitFileSize := GetFileSize(ExtractFilePath(Application.ExeName) + 'farbrausch.pas');
  Label9.Caption := Format('%.0n bytes', [FSplitFileSize * 1.0]);
  StatusBar1.Panels[1].Text := ExtractFilePath(Application.ExeName) + 'farbrausch.pas';
end;

procedure TForm1.Timer1Timer(Sender: TObject);
var
  time : string;
begin

  { If you want to use a counter, the counter must first be assigned a value.
  if FCount > 0 then
  begin
    Dec(FCount);
    Label9.Caption := IntToStr(FCount);
  end
  else
  begin
    Timer1.Enabled := False;
  end;
  }

  // to calculate the playback time from the total time
  //if (V2mGetTime > 0) and (V2mGetTime < V2mTotalTime) then
  //begin
      // e.g. Label.Caption := ...
  //end;

  // get the v2m time in milliseconds
  time := IntToStr(CallV2mGetTime);
  Panel2.Caption := TimeToStr(SecondToTime(StrToInt(time))) + ' (ms)';
end;

// load v2m to create array code
procedure TForm1.SpeedButton1Click(Sender: TObject);
var
  _func : string; // parameter function
begin
  if OpenDialog1.Execute then
  begin
    _func := '';

    // type switches
    if CheckBox1.Checked = true then _func := _func + '/Dp ';
    if CheckBox2.Checked = true then _func := _func + '/Dv ';
    if CheckBox5.Checked = true then _func := _func + '/Dj ';
    if CheckBox3.Checked = true then _func := _func + '/Df ';
    if CheckBox4.Checked = true then _func := _func + '/Dr ';
    if CheckBox6.Checked = true then _func := _func + '/Dl ';
    if CheckBox7.Checked = true then _func := _func + '/M ';

    // type parameter for source code
    case ComboBox1.ItemIndex of
      0 : Module := ' /Dd ' + _func; // pascal
      1 : Module := ' /Dc ' + _func; // c/c++ compatibel
      2 : Module := ' /Dc ' + _func; // c/c++ compatibel header
      3 : Module := ' /Dm ' + _func; // asm/tasm
      4 : Module := ' /Ds ' + _func; // RCDATA resource
    end;

    try
      // dum the v2m to source unit code
      dump := '/c ' + Path + Module + ExtractFileName(OpenDialog1.FileName);
      dir := ExtractFileDir(OpenDialog1.FileName);
    finally
      BitBtn2.Enabled := true;
    end;

    Edit1.Text := OpenDialog1.FileName;
    Memo1.Clear;

    // The title of the V2M unit code is determined here.
    trackname := PChar(ChangeFileExt(ExtractFileName(OpenDialog1.FileName), ''));
    trackname := RemoveSpaces(trackname);

    // check special chars are removed or not exists
    if SpecialChars(Edit1.Text) then
    begin
      ShowMessage('The text contains disallowed special characters, click "dump"');
    end else begin
      ShowMessage('The text is fine, click "dump"');
    end;
  end;
  StatusBar1.SetFocus;
end;

// save source code
procedure TForm1.BitBtn1Click(Sender: TObject);
begin
  // pass the file name to SaveDialog
  SaveDialog1.FileName := trackname;

  // pass the title to the SaveDialog
  case ComboBox1.ItemIndex of
  0 : SaveDialog1.Filter := 'Delphi pascal code file|*.pas';
  1 : SaveDialog1.Filter := 'C code file|*.c';
  2 : SaveDialog1.Filter := 'C code file|*.h';
  3 : SaveDialog1.Filter := 'Assembly Language code file|*.asm';
  4 : SaveDialog1.Filter := 'Resource code file|*.rc';
  end;

  // pass the file format to the SaveDialog
  if SaveDialog1.Execute then
  begin
    case ComboBox1.ItemIndex of
    0 : Memo1.Lines.SaveToFile(SaveDialog1.FileName + '.pas');
    1 : Memo1.Lines.SaveToFile(SaveDialog1.FileName + '.c');
    2 : Memo1.Lines.SaveToFile(SaveDialog1.FileName + '.h');
    3 : Memo1.Lines.SaveToFile(SaveDialog1.FileName + '.asm');
    4 : Memo1.Lines.SaveToFile(SaveDialog1.FileName + '.rc');
    end;
  end;
  StatusBar1.SetFocus;
end;

// create the dump
procedure TForm1.BitBtn2Click(Sender: TObject);
var
  v2msize, csize,
  asmsize, rcsize : Int64;
begin
  Screen.Cursor := crHourGlass;
  BitBtn1.Enabled := false;
  Memo1.Clear;
  Label8.Caption := 'n/a';
  Label6.Caption := 'n/a';
  StatusBar1.Panels[1].Text := 'calculating, please wait..';
  try
    ShellExecute(Handle, 'open', 'cmd', PChar(dump), PChar(Dir), SW_HIDE);
  finally
    Sleep(1000);
  end;

  // create delphi pascal (tracker) array code
  if ComboBox1.ItemIndex = 0 then
  begin
    Memo1.Lines.BeginUpdate;
    Memo1.Lines.LoadFromFile(Edit1.Text + '.pas');
    try
      Memo1.Text := sLineBreak + Memo1.Text;

      // If the memo has at least 3 lines, overwrite them:
      if Memo1.Lines.Count >= 3 then
      begin
        Memo1.Lines[0] := 'unit ' + trackname + ';';
        Memo1.Lines.Insert(1, '');
        Memo1.Lines[2] := 'interface';
        Memo1.Lines.Insert(3, '');

        // Replaces 'oldText' with 'newText' throughout the entire memo text.
        Memo1.Text := StringReplace(Memo1.Text,
                                    'xm', 'var ' +
                                    trackname +
                                    'V2mData',
                                    [rfReplaceAll, rfIgnoreCase]);

        Memo1.Lines.Add(#13#10);
        Memo1.Lines.Add('implementation' +#13#10);
        Memo1.Lines.Add('end.');
      end;
    finally
      Memo1.Lines.EndUpdate;
      DeleteFile(Edit1.Text + '.pas');
      BitBtn1.Enabled := true;
    end;
  end;

  // create c/c++ (tracker) array code
  if ComboBox1.ItemIndex = 1 then
  begin
    Memo1.Lines.BeginUpdate;

    try
      Memo1.Lines.LoadFromFile(Edit1.Text + '.c');

      // Replaces 'oldText' with 'newText' throughout the entire memo text.
        Memo1.Text := StringReplace(Memo1.Text,
                                    'xm', 'var ' +
                                    trackname +
                                    'V2mData',
                                    [rfReplaceAll, rfIgnoreCase]);

    finally
      Memo1.Lines.EndUpdate;
      DeleteFile(Edit1.Text + '.c');
      BitBtn1.Enabled := true;
    end;
  end;

  // create c/c++ header (tracker) array code
  if ComboBox1.ItemIndex = 2 then
  begin
    Memo1.Lines.BeginUpdate;

    try
      Memo1.Lines.LoadFromFile(Edit1.Text + '.c');

      // Replaces 'oldText' with 'newText' throughout the entire memo text.
        Memo1.Text := StringReplace(Memo1.Text,
                                    'unsigned char xm', 'static const byte ' +
                                    trackname +
                                    'V2mData',
                                    [rfReplaceAll, rfIgnoreCase]);

    finally
      Memo1.Lines.EndUpdate;
      DeleteFile(Edit1.Text + '.c');
      BitBtn1.Enabled := true;
    end;
  end;

  // create asm (tracker) array code
  if ComboBox1.ItemIndex = 3 then
  begin
    Memo1.Lines.BeginUpdate;
    try
      Memo1.Lines.LoadFromFile(Edit1.Text + '.asm');

      // Replaces 'oldText' with 'newText' throughout the entire memo text.
        Memo1.Text := StringReplace(Memo1.Text,
                                    'xm', 'var ' +
                                    trackname +
                                    'V2mData',
                                    [rfReplaceAll, rfIgnoreCase]);
    finally
      Memo1.Lines.EndUpdate;
      DeleteFile(Edit1.Text + '.asm');
      BitBtn1.Enabled := true;
    end;
  end;

  // create resource (tracker) array code
  if ComboBox1.ItemIndex = 4 then
  begin
    Memo1.Lines.BeginUpdate;

    try
      Memo1.Lines.LoadFromFile(Edit1.Text + '.rc');
    finally
      Memo1.Lines.EndUpdate;
      DeleteFile(Edit1.Text + '.rc');
      BitBtn1.Enabled := true;
    end;
  end;

  { For standard ANSI/UTF-8 strings (1 byte per character in the case of ASCII):
    In modern versions of Delphi (Delphi 2009 and later), the "String"
    type defaults to UTF-16. However, Windows files are often saved in
    UTF-8 format. Here is how to determine the exact size of a UTF-8 file
    in memory: }
  case ComboBox2.ItemIndex of
      0 : v2msize := Length(Memo1.Text);
      1 : v2msize := Length(UTF8Encode(Memo1.Text));
    end;

  Label6.Caption := IntToStr(v2msize) + ' bytes';
  Label8.Caption := IntToStr(Memo1.Lines.Count-10);
  StatusBar1.Panels[1].Text := 'calculating, ' + ComboBox1.Text + ' finish';
  BitBtn1.Enabled := true;
  Screen.Cursor := crDefault;
  StatusBar1.SetFocus;
end;

// stop "PlayStream" or "PlayFile"
procedure TForm1.BitBtn3Click(Sender: TObject);
var
  Buffer : array of Byte;
begin
  Timer1.Enabled := false;
  V2mStop();
  V2mClose;
  V2mPlayStream(nil, false);

  { Re-initializing the player engine for the next track is not currently
    included in the driver, but it can be implemented as a functional feature. }
  //v2mInit(44100, Self.Handle);

  // clear memory
  SetLength(Buffer, 32768);
  ZeroMemory(@Buffer[0], sizeof(Buffer));

  // Disables FPU exceptions for C/C++ DLLs
  Set8087CW($133F);

  Label12.Caption := 'n/a';
  Panel2.Caption := 'n/a';
  Label9.Caption := 'n/a';
  Label16.Caption := 'n/a';
  StatusBar1.Panels[1].Text := 'stop';
  StatusBar1.SetFocus;
  Application.ProcessMessages;
end;

procedure TForm1.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Timer1.Enabled := false;      // stop calculating time count
  V2mStop();                    // stop playing
  V2mClose;                     // Release DirectSound/WaveOut handle
  V2mPlayStream(nil, false);    // Pause playback
  //FreeAndNil(V2mEngine);      // Destroy the object and set the pointer to nil
end;

// clear memo code
procedure TForm1.SpeedButton2Click(Sender: TObject);
begin
  Edit1.Clear;
  Memo1.Clear;
  Label8.Caption := 'n/a';
  Label6.Caption := 'n/a';
  StatusBar1.SetFocus;
end;

// change source code parameter
procedure TForm1.ComboBox1Change(Sender: TObject);
var
  _func : string;
begin
  case ComboBox1.ItemIndex of
    0 : Module := ' /Dd ' + _func;
    1 : Module := ' /Dc ' + _func;
    2 : Module := ' /Dc ' + _func;
    3 : Module := ' /Dm ' + _func;
    4 : Module := ' /Ds ' + _func;
  end;

  // pass the parameters to the dump
  dump := '/c ' + Path + Module + ExtractFileName(OpenDialog1.FileName);
  dir := ExtractFileDir(OpenDialog1.FileName);
end;

// Write the example array code into the memo box.
procedure TForm1.BitBtn4Click(Sender: TObject);
var
  v2msize : Int64;
begin
  Screen.Cursor := crHourGlass;
  // check v2m is playing
  if v2mIsPlay then
  begin
    try
      Memo1.Lines.BeginUpdate;
      if Label12.Caption = 'Title music (farbrausch)' then
        Memo1.Lines.LoadFromFile(ExtractFilePath(Application.ExeName) + 'farbrausch.pas');

      if Label12.Caption = 'RESv2m' then
        Memo1.Lines.LoadFromFile(ExtractFilePath(Application.ExeName) + 'RESv2m.pas');

      if Label12.Caption = 'placebov2m' then
        Memo1.Lines.LoadFromFile(ExtractFilePath(Application.ExeName) + 'placebov2m.pas');

      if Label12.Caption = 'farbrauschDemov2m' then
        Memo1.Lines.LoadFromFile(ExtractFilePath(Application.ExeName) + 'farbrauschDemo.pas');

      if Label12.Caption = 'tPORtv2m' then
        Memo1.Lines.LoadFromFile(ExtractFilePath(Application.ExeName) + 'tPORt.pas');
    except
      on E: Exception do
        ShowMessage(E.Message);
    end;
  end
  else
  begin
    // Stream is paused or ended
    ShowMessage('v2m is not playing!');
  end;

  // write the code in Unicode format
  case ComboBox2.ItemIndex of
    0 : v2msize := Length(Memo1.Text);
    1 : v2msize := Length(UTF8Encode(Memo1.Text));
  end;

  // calculate the approximate file size of the code
  Label6.Caption := IntToStr(v2msize) + ' bytes';
  Label8.Caption := IntToStr(Memo1.Lines.Count-10);

  Memo1.Lines.EndUpdate;
  Screen.Cursor := crDefault;
  StatusBar1.SetFocus;
end;

procedure TForm1.CheckBox8Click(Sender: TObject);
begin
  StatusBar1.SetFocus;
end;

procedure TForm1.CheckBox9Click(Sender: TObject);
begin
  if CheckBox9.Checked = true then
  begin
    SetWindowPos(Handle, HWND_TOPMOST, Left,Top, Width,Height,
             SWP_NOACTIVATE or SWP_NOMOVE or SWP_NOSIZE);
  end else begin
    SetWindowPos(Handle, HWND_NoTOPMOST, Left,Top, Width,Height,
             SWP_NOACTIVATE or SWP_NOMOVE or SWP_NOSIZE);
  end;
  StatusBar1.SetFocus;
end;

// adjust the local sound volume
procedure TForm1.TrackBar1Change(Sender: TObject);
var
  VolumeLevel: Single;
begin
  if endpointVolume = nil then
    Exit;

  with Trackbar1 do
    volumeLevel:= Position/max;
    endpointVolume.SetMasterVolumeLevelScalar(VolumeLevel, nil);
      if (now-lastbeeptime)*secsperday < 0.5 then
        exit;  {prevent "double beeping"}

  // display in procent
  Label18.Caption := INtToStr(TrackBar1.Position) + ' %';
end;

end.
