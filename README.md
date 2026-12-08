# :computer: play-v2m-array

</br>

![Compiler](https://github.com/user-attachments/assets/a916143d-3f1b-4e1f-b1e0-1067ef9e0401) ![Delphi-7 Pro](https://github.com/user-attachments/assets/d694645a-9959-47bd-be32-6707d06b2f0c)  ![Delphi-7 Enterprise](https://github.com/user-attachments/assets/576fc937-5c99-40ef-9c19-3957c686bf35)  ![Delphi-7 Science Edition 2020](https://github.com/user-attachments/assets/7e21dfba-f9a4-4871-aff0-a4f2ebe8941c)  
![Components](https://github.com/user-attachments/assets/d6a7a7a4-f10e-4df1-9c4f-b4a1a8db7f0e) ![None](https://github.com/user-attachments/assets/30ebe930-c928-4aaf-a8e1-5f68ec1ff349)  
![Description](https://github.com/user-attachments/assets/dbf330e0-633c-4b31-a0ef-b1edb9ed5aa7) <img width="117" height="20" alt="play v2m array" src="https://github.com/user-attachments/assets/e7b3567d-dc57-4cc6-b94e-561ee570fb0e" />  
![Last Update](https://github.com/user-attachments/assets/e1d05f21-2a01-4ecf-94f3-b7bdff4d44dd) <img width="57" height="20" alt="122026" src="https://github.com/user-attachments/assets/475d3d80-4d61-4292-9846-5a6f5aacaa11" />  
![License](https://github.com/user-attachments/assets/ff71a38b-8813-4a79-8774-09a2f3893b48) ![Freeware](https://github.com/user-attachments/assets/1fea2bbf-b296-4152-badd-e1cdae115c43)  

</br>

This is an example of how V2M files are converted into array data and played back directly from the code via the audio device.

The audio file can be converted into various source code formats, which must then be implemented into the project following conversion.

### :speech_balloon: Source-Codes:
* Pascal
* C/C++ & Header compatible
* ASM/tASM
* Resource file

<br>

<img width="500" height="646" alt="V2m" src="https://github.com/user-attachments/assets/c67ed280-c0c4-464e-bcfe-ddae502e8e4a" />

<br><br>

To play V2M files (the music format used by the legendary V2 software synthesizer from the demoscene group Farbrausch) in Delphi, the best approach is to use an existing DLL wrapper or a native Object Pascal port. Since the original V2 engine was written in C++ and x86 assembly, integrating a precompiled library is the most reliable method.

Classic V2M libraries (DLL / Lib): Within the demoscene, compact V2M replay DLLs (such as MagicV2mEngine.dll or libv2m) are in circulation; these provide simple `stdcall` or `cdecl` exports. In Delphi, these can be integrated using the `external 'v2mplayer.dll'` syntax.






