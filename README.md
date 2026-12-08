# :computer: play-v2m-array

</br>

![Compiler](https://github.com/user-attachments/assets/a916143d-3f1b-4e1f-b1e0-1067ef9e0401) ![Delphi-7 Pro](https://github.com/user-attachments/assets/d694645a-9959-47bd-be32-6707d06b2f0c)  ![Delphi-7 Enterprise](https://github.com/user-attachments/assets/576fc937-5c99-40ef-9c19-3957c686bf35)  ![Delphi-7 Science Edition 2020](https://github.com/user-attachments/assets/7e21dfba-f9a4-4871-aff0-a4f2ebe8941c)  
![Components](https://github.com/user-attachments/assets/d6a7a7a4-f10e-4df1-9c4f-b4a1a8db7f0e) ![None](https://github.com/user-attachments/assets/30ebe930-c928-4aaf-a8e1-5f68ec1ff349)  
![Description](https://github.com/user-attachments/assets/dbf330e0-633c-4b31-a0ef-b1edb9ed5aa7) <img width="117" height="20" alt="play v2m array" src="https://github.com/user-attachments/assets/e7b3567d-dc57-4cc6-b94e-561ee570fb0e" />  
![Last Update](https://github.com/user-attachments/assets/e1d05f21-2a01-4ecf-94f3-b7bdff4d44dd) <img width="57" height="20" alt="122026" src="https://github.com/user-attachments/assets/475d3d80-4d61-4292-9846-5a6f5aacaa11" />  
![License](https://github.com/user-attachments/assets/ff71a38b-8813-4a79-8774-09a2f3893b48) ![Freeware](https://github.com/user-attachments/assets/1fea2bbf-b296-4152-badd-e1cdae115c43)  

</br>

This is an example of how V2M files are converted into array data and played back directly from the code via the audio device after the implementation.

The audio file can be converted into various source code formats, which must then be implemented into the project following conversion. The library allows developers to play extremely small music files in the .v2m format directly from system memory or a resource file. According to signature analyses (e.g., using [PEiD](https://peid.de.uptodown.com/windows)), the DLL was originally compiled with [Borland Delphi 7](https://winworldpc.com/product/delphi/70).

### :wrench: Source-Codes:
* [Pascal](https://en.wikipedia.org/wiki/Pascal_(programming_language))
* [C/C++](https://en.wikipedia.org/wiki/C%2B%2B) & Header compatible
* [ASM/tASM/MASM](https://en.wikiversity.org/wiki/Assembly_language)
* [RCDATA](https://learn.microsoft.com/en-us/windows/win32/menurc/rcdata-resource) Resource file

<br>

<img width="500" height="646" alt="V2m" src="https://github.com/user-attachments/assets/c67ed280-c0c4-464e-bcfe-ddae502e8e4a" />

<br><br>

To play V2M files (the music format used by the legendary V2 software synthesizer from the demoscene group [Farbrausch](https://demozoo.org/groups/211/)) in Delphi, the best approach is to use an existing DLL wrapper or a native Object Pascal port. Since the original V2 engine was written in C++ and x86 assembly, integrating a precompiled library is the most reliable method.

Classic V2M libraries (DLL / Lib): Within the demoscene, compact V2M replay DLLs (such as ```MagicV2mEngine.dll``` or ```libv2m```) are in circulation; these provide simple `stdcall` or `cdecl` exports. In Delphi, these can be integrated using the `external 'MagicV2mEngine.dll'` syntax.

```Fixing error messages```. 

If a message stating that ```"MagicV2mEngine.dll"``` is missing appears when you launch a program, it is usually because the file has been moved to quarantine by [Windows Defender](https://en.wikipedia.org/wiki/Microsoft_Defender_Antivirus) or your antivirus software. Check the protection history of your security software—provided that you trust the program in question.

<br>

# :speech_balloon: MagicV2mEngine.dll content:
MagicV2mEngine.dll is a dynamic-link library (DLL) for Windows used for playing back V2M audio files (chiptune synthesizer music). It is based on the well-known V2 software synthesizer, which is frequently used for background music in intros as well as in small indie or retro-style programs. It is often integrated into languages ​​such as [Delphi](https://en.wikipedia.org/wiki/Delphi_(software)), [Lazarus](https://en.wikipedia.org/wiki/Lazarus_(software)), [MASM32](https://en.wikipedia.org/wiki/Microsoft_Macro_Assembler) (assembler), or [AutoHotkey](https://en.wikipedia.org/wiki/AutoHotkey) to create lightweight music players.

Frequent false positives. Because this library has historically been used very often in keygens and cracking tools, many antivirus programs classify it—as a blanket rule—as a potentially unwanted program ([PUP](https://learn.microsoft.com/en-us/answers/questions/3308526/pups-deiected-what-are-pups)) or a Trojan.

### :wrench: Driver function Content:
```
V2mPlayFile
V2mPlayStream
V2mPlayResource
V2mStop
V2mSetAutoRepeat
V2mGetTime
V2mTotalTime
V2mIsPlay
```

<br>

### :wrench: Delphi
```pascal
procedure V2mPlayFile(FName:Pchar; AuRepeat:Bool); stdcall; external 'MagicV2mEngine.dll' name 'V2mPlayFile';
procedure V2mPlayStream(VData:Pchar; AuRepeat:Bool); stdcall; external 'MagicV2mEngine.dll' name 'V2mPlayStream';
procedure V2mPlayResource(hInst:Longint; ResName, ResType:Pchar; AuRepeat:Bool); stdcall; external 'MagicV2mEngine.dll' name 'V2mPlayResource';
procedure V2mStop; stdcall; external 'MagicV2mEngine.dll' name 'V2mStop';
procedure V2mSetAutoRepeat(AuRepeat:Bool); stdcall; external 'MagicV2mEngine.dll' name 'V2mSetAutoRepeat';
function  V2mGetTime:Longint; stdcall; external 'MagicV2mEngine.dll' name 'V2mGetTime';
function  V2mTotalTime:Longint; stdcall; external 'MagicV2mEngine.dll' name 'V2mTotalTime';
function  V2mIsPlay:Bool; stdcall; external 'MagicV2mEngine.dll' name 'V2mIsPlay';
```

<br>

### :wrench: VC++
```cpp
typedef void(_stdcall *V2MPLAYFILE)(LPSTR,bool);
typedef void(_stdcall *V2MPLAYSTREAM)(const unsigned char*,bool);
typedef void(_stdcall *V2MPLAYRESOURCE)(HMODULE,LPSTR,LPSTR,bool);
typedef void(_stdcall *V2MSTOP)(void);
typedef void(_stdcall *V2MSETAUTOREPEAT)(bool);
typedef DWORD (_stdcall *V2MGETTIME)(void);
typedef DWORD (_stdcall *V2MTOTALTIME)(void);
typedef bool  (_stdcall *V2MISPLAY)(void);

V2MPLAYFILE V2mPlayFile;
V2MPLAYSTREAM V2mPlayStream;
V2MPLAYRESOURCE V2mPlayResource;
V2MSTOP V2mStop;
V2MSETAUTOREPEAT V2mSetAutoRepeat;
V2MGETTIME V2mGetTime;
V2MTOTALTIME V2mTotalTime;
V2MISPLAY V2mIsPlay;
HINSTANCE hInst;
bool V2mLoaded=FALSE;

hInst = LoadLibrary("MagicV2mEngine.dll");
if (hInst !=NULL) V2mLoaded=TRUE;
V2mPlayFile = (V2MPLAYFILE)GetProcAddress(hInst,"V2mPlayFile");
V2mPlayStream = (V2MPLAYSTREAM)GetProcAddress(hInst,"V2mPlayStream");
V2mPlayResource = (V2MPLAYRESOURCE)GetProcAddress(hInst,"V2mPlayResource");
V2mStop = (V2MSTOP)GetProcAddress(hInst,"V2mStop");
V2mSetAutoRepeat = (V2MSETAUTOREPEAT)GetProcAddress(hInst,"V2mSetAutoRepeat");
V2mGetTime = (V2MGETTIME)GetProcAddress(hInst,"V2mGetTime");
V2mTotalTime = (V2MTOTALTIME)GetProcAddress(hInst,"V2mTotalTime");
V2mIsPlay = (V2MISPLAY)GetProcAddress(hInst,"V2mIsPlay");


//example:

if (V2mLoaded) {
 V2mPlayFile("test.v2m",TRUE);
 MessageBox(0,"Playing","Playing",0);
 V2mStop();
}
ExitProcess(0);
```

<br>

### :wrench: C#
```C#
using System.Runtime.InteropServices;
using System.Reflection;
using System.Resources;
using System.IO;

[DllImport("MagicV2mEngine.dll")]
static extern void V2mPlayFile(string FName, bool AuRepeat);

[DllImport("MagicV2mEngine.dll")]
static extern void V2mPlayStream(byte[] VData, bool AuRepeat);

[DllImport("MagicV2mEngine.dll")]
static extern void V2mStop();

[DllImport("MagicV2mEngine.dll")]
static extern void V2mSetAutoRepeat(bool AuRepeat);

[DllImport("MagicV2mEngine.dll")]
static extern int V2mGetTime();

[DllImport("MagicV2mEngine.dll")]
static extern int V2mTotalTime();

[DllImport("MagicV2mEngine.dll")]
static extern bool V2mIsPlay();

static void V2mPlayResource(string AppNameSpace, string V2m, bool AuRepeat)
{
    Stream ResData = System.Reflection.Assembly.GetExecutingAssembly().GetManifestResourceStream(AppNameSpace + "." + V2m);
    if ( ResData == null ) return;
    byte[] V2mData = new Byte[ResData.Length];
    ResData.Read(V2mData, 0, (int)ResData.Length);
    V2mPlayStream(V2mData, AuRepeat);
}

//examples:

V2mPlayResource("WindowsApplication1", "test.v2m", true);
V2mPlayFile("test.v2m", true);
```

<br>

### :wrench: VB
```vb
Public Declare Sub V2mPlayFile Lib "MagicV2mEngine.dll" (ByVal FileName As String, ByVal AuRepeat As Boolean)
Public Declare Sub V2mPlayStream Lib "MagicV2mEngine.dll" (ByVal VData As Long, ByVal AuRepeat As Boolean)
Public Declare Sub V2mPlayResource Lib "MagicV2mEngine.dll" (ByVal hInst As Long, ByVal ResName As Long, ByVal ResType As String, ByVal AuRepeat As Boolean)
Public Declare Sub V2mStop Lib "MagicV2mEngine.dll" ()
Public Declare Sub V2mSetAutoRepeat Lib "MagicV2mEngine.dll" (ByVal AuRepeat As Boolean)
Public Declare Function V2mGetTime Lib "MagicV2mEngine.dll" () As Long
Public Declare Function V2mTotalTime Lib "MagicV2mEngine.dll" () As Long
Public Declare Function V2mIsPlay Lib "MagicV2mEngine.dll" () As Boolean
```

<br>

# :speech_balloon: Online player:
Browser-based testing without compilation: The WebAssembly port [webV2M](https://bitbucket.org/wothke/webV2M/src/master/) is a suitable tool for quickly checking V2M files—in advance—to verify their version and playability.

* https://www.wothke.ch/webV2M/  

This is a JavaScript/WebAudio plugin of "V2 by farbrausch" (see https://www.kvraudio.com/product/v2-by-farbrausch) used to play music from .v2m files.

This plugin is designed to work with my generic WebAudio ScriptProcessor music player (see separate project) but the API exposed by the lib can be used in any JavaScript program (it should look familiar to anyone that has ever done some sort of music player plugin).

* https://chiptune.app/browse/Farbrausch%20V2

Chip Player JS is a free, browser-based music player for chiptune and video game music, developed by [Matt Montag](https://www.mattmontag.com/music/chip-player-js). The web app uses JavaScript and WebAssembly to emulate classic sound chips from retro consoles and home computers directly within the browser, without the need for any additional plugins.
