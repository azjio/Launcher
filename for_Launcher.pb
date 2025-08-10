
; Declare SetWindowBackgroundPattern(win, imageID)
; Declare.s ExpandEnvStr(EnvPath$)
; Declare.s PathFind2(file$)
; 
; CompilerIf #PB_Compiler_Processor = #PB_Processor_x86
; 	Declare Is64BitOS()
; CompilerEndIf

; только для x32 имеет смысл определять ОС
; https://www.purebasic.fr/english/viewtopic.php?p=581152#p581152
CompilerIf #PB_Compiler_Processor = #PB_Processor_x86
	Procedure.i Is64BitOS()
		Protected HDLL, IsWow64Process_, Is64BitOS
		
		If SizeOf(Integer) = 8
			Is64BitOS = 1   ; this is a 64 bit exe
		Else
			HDll = OpenLibrary(#PB_Any, "kernel32.dll")
			If HDll
				IsWow64Process_ = GetFunction(HDll, "IsWow64Process")
				If IsWow64Process_
					CallFunctionFast(IsWow64Process_, GetCurrentProcess_(), @Is64BitOS)
				EndIf
				CloseLibrary(HDll)
			EndIf
		EndIf
		
		ProcedureReturn Is64BitOS
	EndProcedure
CompilerEndIf


Procedure.s PathFind2(file$)
	Protected tmp$
	tmp$ = Space(#MAX_PATH)
	PokeS(@tmp$, file$)
	If PathFindOnPath_(@tmp$, #Null)
		file$ = tmp$
	EndIf
	ProcedureReturn file$
EndProcedure


Procedure.s ExpandEnvStr(EnvPath$)
	Protected *mem, length
	length = ExpandEnvironmentStrings_(@EnvPath$, 0, 0)
	If length > 0
		length * 2 + 2
		*mem = AllocateMemory(length)
		If *mem
			If ExpandEnvironmentStrings_(@EnvPath$, *mem, length)
				EnvPath$ = PeekS(*mem, length)
			EndIf
			FreeMemory(*mem)
			ProcedureReturn EnvPath$
		EndIf
	EndIf
	ProcedureReturn ""
EndProcedure


; Danilo
; https://www.purebasic.fr/english/viewtopic.php?p=436446#p436446
Procedure SetWindowBackgroundPattern(win, imageID)
	Protected brush
	brush = CreatePatternBrush_(imageID)
	If brush
		SetClassLongPtr_(win,#GCL_HBRBACKGROUND,brush)
		InvalidateRect_(win,0,#True)
		UpdateWindow_(win)
		ProcedureReturn brush
	EndIf
EndProcedure

; IDE Options = PureBasic 6.00 LTS (Windows - x64)
; CursorPosition = 74
; FirstLine = 42
; Folding = -
; EnableXP
; EnableUser
; DPIAware
; UseIcon = launcher.ico
; Executable = Launcher.exe
; CompileSourceDirectory
; DisableCompileCount = 4
; EnableBuildCount = 0
; EnableExeConstant
; IncludeVersionInfo
; VersionField0 = 0.5.7.%BUILDCOUNT
; VersionField2 = AZJIO
; VersionField3 = LauncherPB
; VersionField4 = 0.5.7
; VersionField6 = LauncherPB
; VersionField9 = AZJIO