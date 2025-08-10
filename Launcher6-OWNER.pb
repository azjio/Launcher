EnableExplicit

Structure btn
	grup.s
	exe.s
	arg.s
	hotkey.s
	url.s
	xywh.s
	id.i
	warn.i
	exit.i
	bhide.i
	admin.i
	hide.i
	hicon.i
	color.i
	brush.i
EndStructure

Structure Rect2
	x.l
	y.l
	w.l
	h.l
EndStructure

UseTGAImageDecoder()
UsePNGImageDecoder()
UseJPEGImageDecoder()
UseGIFImageDecoder()
;- Declare
Declare ExitProg()
Declare GetGroupINI(List aIniSec.s())
Declare test_Ini(List aIniSec.s())
Declare Button_Create()
; Declare AddIconToButton(ButtonID,IconID,s=16)
Declare.s PathFind(file$)
Declare EventBtnMenu(event)
Declare GetKey(Hotkey$)
Declare GetExtensionIcon(FileName.s, LargeIcon)
Declare Message(event)
Declare BalloonTip()
Declare BalloonTip2(Gadget, Tip$, Title$ = "", Icon = 0)
Declare Split(String.s, Array StringArray.s(1), Separator.s = " ")
Declare SetActiveButton(btnactive, direction)
Declare WinCallback(hWnd, uMsg, WParam, LParam)
Declare Erase()
Declare CreateBMP()
Declare GadgetUnderMouse()
Declare Explorer(flag = 0)
Declare Search()
Declare SetSearchButton(btnSearch)

XIncludeFile "for_Launcher.pb"
;
;

Global x86_64$, x86_64

CompilerIf #PB_Compiler_Processor = #PB_Processor_x86
	If Is64BitOS()
		SetEnvironmentVariable("P" , "x64")
		x86_64$ = "x64"
		x86_64 = 64
	Else
		SetEnvironmentVariable("P" , "x86")
		x86_64$ = "x86"
		x86_64 = 32
	EndIf
CompilerElse
; 	так как программа x64 запустится только на ОС_x64, то однозначно задаём переменные
	SetEnvironmentVariable("P" , "x64")
	x86_64$ = "x64"
	x86_64 = 64
CompilerEndIf

#Window = 0
#Menu = 0
#Font = 0
#Lib = 0
#q$ = Chr(34)

; для значка кнопки
InitCommonControls_() ; инициализация классов элементов управления
If OpenLibrary(#Lib, "comctl32.dll")
	Prototype ImageList_AddIcon(List, Icon)
	Global ImageList_AddIcon.ImageList_AddIcon
	ImageList_AddIcon = GetFunction(#Lib, "ImageList_AddIcon")
	CloseLibrary(#Lib)
EndIf
; #BCM_FIRST = $1600
; #BCM_SETIMAGELIST = #BCM_FIRST + 2
; #BUTTON_IMAGELIST_ALIGN_LEFT = 0
; конец для значка кнопки
Global NewList BtnLst.btn()
Global ini$, ArSz, hIcon.l, WorkDir$

WorkDir$ = GetPathPart(ProgramFilename())
; Здесь проверяем префиксы параметров, порядок не важен
If CountProgramParameters()
	ini$ = WorkDir$ + ProgramParameter()
Else
	ini$ = WorkDir$ + GetFilePart(ProgramFilename(), #PB_FileSystem_NoExtension) + ".ini"
EndIf

; ini$ = WorkDir$ + "Launcher.ini"

Global NewList aIniSec.s()

If FileSize(ini$) < 0
	MessageRequester("", "Не найден:" + #CRLF$ + ini$)
	End
EndIf

GetGroupINI(aIniSec())

ArSz = ListSize(aIniSec())
If ArSz < 1
	MessageRequester("", "Нет кнопок в ini-файле")
	End
EndIf
; Debug ArSz

Global rows, cols, minH, minW, AreaX, AreaY, AreaWidth, AreaHeight, Bw, Bh, mrgn, d, warn
Global FTitle$, FX, FY, FWidth, FHeight, FBkColor, FPathPic$, flgResize = 1, Ficon$
Global font, fontB, FontName$, btnAlign, Esc, TipStyle, TipWidth, TipTime, CRLF$, TestSize
Global hImg, Event, g_event, m_event, tmp$, hGUI, FStyle, Wow64, FIndexIcon, hMenu, mExit
Global mNext, mPrev, mRight, mLeft, mEnter, mSearch, BorderW, BorderColor, negative
Global btnactive = 0, lastactive = 0
Global rsAcBtn.Rect2, rsOldBtn.Rect2

Define hDC0 = GetWindowDC_(0)
Global DPI.d = GetDeviceCaps_(hDC0, #LOGPIXELSY) / 96
ReleaseDC_(0, hDC0)

Define keys



Global WinBgBrush
Global BCbgBrush, BCbg2Brush, BCfrBrush, BCfr2Brush, BCbg, BCbg2, BCtxt, BCtxt2, BCfr, BCfr2, gLargeIcon, gLargeIcon2, g_icosize, g_icosize2
Global hFont ;,hbtnicon
; ExtractIconEx_("C:\WINDOWS\System32\Shell32.dll", 4, @hbtnicon, 0, 1)
; ExtractIconEx_("C:\WINDOWS\System32\Shell32.dll", 3, 0, @hbtnicon, 1)

; hFont = LoadFont(0, "Arial", 11, #PB_Font_HighQuality)

;--> ini
If OpenPreferences(ini$) ; открываем ini
	If PreferenceGroup("gui")       ; выбираем группу (секцию)
		FTitle$ = ReadPreferenceString("Title" , "Launcher")
		FX = ReadPreferenceInteger("FormX", 0)
		FY = ReadPreferenceInteger("FormY", 0)
		FWidth = ReadPreferenceInteger("FormWidth", 200)
		FHeight = ReadPreferenceInteger("FormHeight", 100)
		FStyle = ReadPreferenceInteger("FormStyle", #PB_Window_SystemMenu | #PB_Window_MinimizeGadget)
		FBkColor = Val("$" + ReadPreferenceString("GuiBkColor", ""))
		FPathPic$ = ReadPreferenceString("Picture", "")
		flgResize = ReadPreferenceInteger("PicResize", 1)
		Ficon$ = ReadPreferenceString("icon" , "")
		FIndexIcon = ReadPreferenceInteger("IndexIcon", 0)
		AreaX = ReadPreferenceInteger("AreaX", 0)
		AreaY = ReadPreferenceInteger("AreaY", 0)
		AreaWidth = ReadPreferenceInteger("AreaWidth", FWidth)
		AreaHeight = ReadPreferenceInteger("AreaHeight", FHeight)
; 		AreaHeight = ReadPreferenceInteger("AreaHeight", ArSz * 25)
		mrgn = ReadPreferenceInteger("Margin", 2)
; 		BtnColor = ReadPreferenceInteger("BtnColor", $dddddd)
; 		TextColor = ReadPreferenceInteger("TextColor", 0)
		minW = ReadPreferenceInteger("BtnMinW", 15)
		minH = ReadPreferenceInteger("BtnMinH", 19)
		font = ReadPreferenceInteger("FontSize", 0)
		fontB = ReadPreferenceInteger("FontStyle", 0)
		FontName$ = ReadPreferenceString("FontName", "")
		cols = ReadPreferenceInteger("Columns", 1)
		CompilerIf #PB_Compiler_Processor = #PB_Processor_x86
			Wow64 = ReadPreferenceInteger("Wow64", 1)
		CompilerElse
			Wow64 = ReadPreferenceInteger("Wow64", 0)
		CompilerEndIf
		btnAlign = ReadPreferenceInteger("BtnAlign", 0)
		Esc = ReadPreferenceInteger("Esc", 0)
		TipStyle = ReadPreferenceInteger("TipStyle", 1)
		TipWidth = ReadPreferenceInteger("TipWidth", 220)
		TipTime = ReadPreferenceInteger("TipTime", 15)
		CRLF$ = ReadPreferenceString("CRLF", "~")
		TestSize = ReadPreferenceInteger("TestSize", 1)
		BorderW = ReadPreferenceInteger("BorderW", 3)
		BorderColor = Val("$" + ReadPreferenceString("BorderColor", "FF8800"))
		BCbg = Val("$" + ReadPreferenceString("BCbg", "444444"))
		BCbg2 = Val("$" + ReadPreferenceString("BCbg2", "222222"))
		BCtxt = Val("$" + ReadPreferenceString("BCtxt", "bbbbbb"))
		BCtxt2 = Val("$" + ReadPreferenceString("BCtxt2", "FF8800"))
		BCfr = Val("$" + ReadPreferenceString("BCfr", "FF8800"))
		BCfr2 = Val("$" + ReadPreferenceString("BCfr2", "FF8800"))
		gLargeIcon = ReadPreferenceInteger("LargeIcon", 1)
		gLargeIcon2 = ReadPreferenceInteger("LargeIcon2", 1)
; 		autoexe$ = ReadPreferenceString("autoexe", "")
; 		If Asc(autoexe)
; 			autoarg$ = ReadPreferenceString("autoarg", "")
; 			autohint$ = ReadPreferenceString("autohint", "")
; 			If MessageRequester("Выполнить", autohint$, #PB_MessageRequester_YesNo) = #PB_MessageRequester_Yes
; 				RunProgram(autoexe$, autohint$, WorkDir$)
; 			EndIf
; 		EndIf
	EndIf
	ClosePreferences()
EndIf

; для отключения перенаправления в папку SysWOW64 при использовании программы x86
Global IsWow64ProcessFlag, hKrnDLL, *Func
; Условия перенаправления: файл 32 бит, система 64 бит и выше чем WinXP, иначе просто отключаем перенавправление флагом Wow64=0 (принудительно)
CompilerIf #PB_Compiler_Processor = #PB_Processor_x86
	If x86_64 = 64 And OSVersion() >= #PB_OS_Windows_Vista
		hKrnDLL = OpenLibrary(#PB_Any, "Kernel32.dll")
		If hKrnDLL
			*Func = GetFunction(hKrnDLL, "IsWow64Process")
			If *Func
				CallFunctionFast(*Func, GetCurrentProcess_(), @IsWow64ProcessFlag)
				*Func = 0
				If IsWow64ProcessFlag And SizeOf(Integer) = 4
					*Func = GetFunction(hKrnDLL, "Wow64DisableWow64FsRedirection")
				EndIf
			EndIf
		EndIf
	Else
	; 	для x64 перенаправление не нужно, поэтому отключаем
		Wow64 = 0
	EndIf
CompilerEndIf
; конец

; принудительно для WindowsXP отключение перенаправления, чтобы не появлялась проблема вызова функции не существующей в WindowsXP
; А также для ОС x32 и для EXE x64 указатель *Func = 0 и перенаправление тоже отключено
If OSVersion() < #PB_OS_Windows_Vista Or Not *Func
	Wow64 = 0
EndIf

If Asc(FontName$)
	If font < 7 Or font > 50
		font = 18
	EndIf
	hFont = CreateFont_(font, 0, 0, 0, 400, 0, 0, 0,
	                    #DEFAULT_CHARSET, #OUT_DEFAULT_PRECIS, #CLIP_DEFAULT_PRECIS, #DEFAULT_QUALITY, 0, FontName$)
Else
	hFont = CreateFont_(18, 0, 0, 0, 400, 0, 0, 0,
	                    #DEFAULT_CHARSET, #OUT_DEFAULT_PRECIS, #CLIP_DEFAULT_PRECIS, #DEFAULT_QUALITY, 0, "Arial")
EndIf
If gLargeIcon
	g_icosize = 32
Else
	g_icosize = 16
EndIf
If gLargeIcon2
	g_icosize2 = 32
Else
	g_icosize2 = 16
EndIf

Procedure RGBtoBGR(c)
	ProcedureReturn RGB(Blue(c), Green(c), Red(c))
EndProcedure

BCbg = RGBtoBGR(BCbg)
BCbg2 = RGBtoBGR(BCbg2)
BCtxt = RGBtoBGR(BCtxt)
BCtxt2 = RGBtoBGR(BCtxt2)
BCfr = RGBtoBGR(BCfr)
BCfr2 = RGBtoBGR(BCfr2)

BCfrBrush = CreateSolidBrush_(BCfr)
BCfr2Brush = CreateSolidBrush_(BCfr2)
BCbg2Brush = CreateSolidBrush_(BCbg2)
BCbgBrush = CreateSolidBrush_(BCbg)

BorderColor = RGBtoBGR(BorderColor)

If cols < 1
	cols = 1
EndIf
If TipTime < 3
	TipStyle = 0
EndIf
If TipWidth < 100
	TipWidth = 220
EndIf
If mrgn < 0
	mrgn = 0
EndIf
If BorderW > mrgn
	BorderW = mrgn
EndIf
If BorderW < 0
	BorderW = 0
EndIf

TipTime * 1000

If minW < 15
	minW = 15
EndIf
If minH < 19
	minH = 19
EndIf

ArSz - negative

If ArSz <> 0

	rows = Round(ArSz / cols, #PB_Round_Up) ; число строк
	cols = Round(ArSz / rows, #PB_Round_Up) ; число столбцов известно, но если 1 кнопка, то столбцов не может быть 2

	If AreaWidth < 30
		AreaWidth = 30
	EndIf
; MessageRequester(Str( ArSz / rows * (minW + mrgn) + mrgn), Str(AreaWidth / ArSz * rows - (mrgn * (cols + 1))) + "<" + Str(minW))

	If ((AreaWidth - mrgn) / cols) - mrgn < minW
; If (AreaWidth / ArSz * rows - (mrgn * (cols + 1))) < minW
		AreaWidth = cols * (minW + mrgn) + mrgn
	EndIf
	If ((AreaHeight - mrgn) / rows) - mrgn < minH
		AreaHeight = rows * (minH + mrgn) + mrgn
	EndIf

; Bw = (AreaWidth - mrgn) / cols
; Bh = (AreaHeight - mrgn) / Round(ArSz / cols, #PB_Round_Up)
	Bw = (AreaWidth - mrgn * (cols + 1)) / cols
; AreaWidth = ArSz / rows * (Bw + mrgn)
	Bh = (AreaHeight - mrgn * (rows + 1)) / Round(ArSz / cols, #PB_Round_Up)
; AreaHeight = ArSz / cols * (Bh + mrgn)
; #Menu_Enter = 99

	If FWidth < AreaX + (Bw + mrgn) * cols + mrgn
		FWidth = AreaX + (Bw + mrgn) * cols + mrgn
	EndIf
	If FHeight < AreaY + (Bh + mrgn) * rows + mrgn
		FHeight = AreaY + (Bh + mrgn) * rows + mrgn
	EndIf

EndIf
ArSz + negative

If TestSize
	ExamineDesktops()
	Define rect.RECT, modification
	SystemParametersInfo_(#SPI_GETWORKAREA, 0, rect, 0)
	modification = rect\bottom - rect\top - GetSystemMetrics_(8) * 2 - GetSystemMetrics_(#SM_CYCAPTION)
	If FHeight > modification And (DesktopHeight(0) - modification) * 6 < DesktopHeight(0)
		AreaHeight * (modification - AreaY) / FHeight
		FHeight = modification
	; 	AreaHeight * (DesktopHeight(0) - 40) /FHeight
	; 	AreaY * (DesktopHeight(0) - 40) /FHeight
		Bh = (AreaHeight - mrgn * (rows + 1)) / Round(ArSz / cols, #PB_Round_Up)
		FY = 0
		FX = (rect\right - rect\left - FWidth) / 2 ; по центру
	EndIf
EndIf

If FX = 0 And FY = 0
	FStyle | #PB_Window_ScreenCentered
EndIf

Global TTip
If Not TipStyle & 1
	BalloonTip()
EndIf

;--> GUI
hGUI = OpenWindow(#Window, FX, FY, FWidth, FHeight, FTitle$, FStyle)
If hGUI
; 	If FStyle & 2156396544
;		SetWindowLongPtr_(hGUI, #GWL_EXSTYLE, GetWindowLongPtr_(hGUI, #GWL_EXSTYLE) | #WS_EX_CONTROLPARENT)
; 	EndIf

	; AddKeyboardShortcut(0, #PB_Shortcut_Return, #PB_Event_Gadget)
	If Asc(FPathPic$) And FileSize(FPathPic$) > 11
		hImg = LoadImage(0, FPathPic$)
		If hImg
			If flgResize
				If DPI > 1 Or flgResize = 2 Or (flgResize > 2 And (ImageWidth(0) <> WindowWidth(#Window) Or ImageHeight(0) <> WindowHeight(#Window)))
					hImg = ResizeImage(0 , WindowWidth(#Window) * DPI, WindowHeight(#Window) * DPI)
				EndIf
			EndIf
			WinBgBrush = SetWindowBackgroundPattern(hGUI, hImg)
		ElseIf FBkColor
			SetWindowColor(#Window, RGB(Blue(FBkColor), Green(FBkColor), Red(FBkColor)))
		EndIf
	ElseIf FBkColor
		SetWindowColor(#Window, RGB(Blue(FBkColor), Green(FBkColor), Red(FBkColor)))
	EndIf

; 	If Asc(FontName$)
; 		If font < 7 Or font > 30
; 			font = 10
; 		EndIf
;
; 		If LoadFont(#Font, FontName$, font, fontB)
; 			SetGadgetFont(#PB_Default, FontID(#Font)) ; Установить загруженный шрифт Arial 16 как новый стандарт
; 		EndIf
; 	EndIf

	; 	If FileSize(GetExePath()+Ficon$) > 11
	If Asc(Ficon$) ; And PathFileExists_(WorkDir$+Ficon$)
		Ficon$ = PathFind(Ficon$)
		hIcon = 0
		If ExtractIconEx_(Ficon$, FIndexIcon, 0, @hIcon, 1)
			SendMessage_ (hGUI, #WM_SETICON, 0, hIcon)
		EndIf
	EndIf

	hMenu = CreatePopupMenu(#Menu)

	Button_Create()
	SetActiveGadget(btnactive)


	mExit = d + 1
	mNext = d + 2
	mPrev = d + 3
	mRight = d + 4
	mLeft = d + 5
	mEnter = d + 6
	mSearch = d + 7
	If hMenu
		If Esc
			MenuItem(mExit, "Exit" + #TAB$ + "Esc")
			AddKeyboardShortcut(#Window, #PB_Shortcut_Escape, mExit)
		EndIf
		MenuItem(mNext, "Следующий" + #TAB$ + "->")
		AddKeyboardShortcut(#Window, #PB_Shortcut_Down, mNext)
		MenuItem(mRight, "Вправо" + #TAB$ + "->")
		AddKeyboardShortcut(#Window, #PB_Shortcut_Right, mRight)
		MenuItem(mPrev, "Предыдущий" + #TAB$ + "<-")
		AddKeyboardShortcut(#Window, #PB_Shortcut_Up, mPrev)
		MenuItem(mLeft, "Влево" + #TAB$ + "<-")
		AddKeyboardShortcut(#Window, #PB_Shortcut_Left, mLeft)
		MenuItem(mEnter, "Enter" + #TAB$ + "Enter")
		AddKeyboardShortcut(#Window, #PB_Shortcut_Return, mEnter)
		MenuItem(mSearch, "Найти" + #TAB$ + "Ctrl+F")
		AddKeyboardShortcut(#Window, #PB_Shortcut_Control | #PB_Shortcut_F, mSearch)
	EndIf

	Global hDC, MemDC, hOldBMP
	Global hGUI, hBtn

; 	Если рамка равна 0, то не задействуем движок рисования рамки
	If BorderW
		With rsAcBtn
			\x = GadgetX(0) * DPI
			\y = GadgetY(0) * DPI
			\w = GadgetWidth(0) * DPI
			\h = GadgetHeight(0) * DPI
		EndWith
		CopyStructure(@rsAcBtn, @rsOldBtn.Rect2, Rect2)

		hDC = GetDC_(hGUI)
		MemDC = CreateCompatibleDC_(hDC)
		CreateBMP()
		SetWindowCallback(@WinCallback())
	EndIf

	;--> цикл опроса
	Repeat
		Event = WaitWindowEvent()
		Select Event
			Case #WM_RBUTTONDOWN       ; нажата правая кнопка мыши =>
				keys = EventwParam()
				g_event = GadgetUnderMouse()
				If g_event < 0
					DisplayPopupMenu(#Menu, hGUI)  ; покажем всплывающее Меню
				Else
					If SelectElement(BtnLst(), g_event)
						If keys & #MK_SHIFT And keys & #MK_CONTROL
							Explorer(1)
							Continue
						EndIf
						If keys & #MK_CONTROL
							Explorer()
							Continue
						EndIf
						If keys & #MK_SHIFT
							Message(g_event)
							Continue
						EndIf
						If Asc(BtnLst()\url)
							RunProgram(BtnLst()\url)
						Else
							Explorer()
						EndIf
					EndIf
				EndIf
; 			Case #PB_Event_RightClick       ; нажата правая кнопка мыши =>
; 				DisplayPopupMenu(#Menu, hGUI)  ; покажем всплывающее Меню
			Case #PB_Event_Menu
				m_event = EventMenu()
				Select m_event
					Case 0 To d
						EventBtnMenu(m_event)
					Case mExit
						ExitProg()
					Case mNext
						btnactive = GetActiveGadget()
						Erase()
						btnactive + 1
						If btnactive > d
							btnactive = 0
						EndIf
						SetActiveButton(btnactive, 1)

					Case mPrev
						btnactive = GetActiveGadget()
						Erase()
						btnactive - 1
						If btnactive < 0
							btnactive = d
						EndIf
						SetActiveButton(btnactive, -1)

					Case mRight
						btnactive = GetActiveGadget()
						Erase()
						btnactive + rows
						If btnactive > d
							btnactive = Mod(btnactive, rows)
						EndIf
						SetActiveButton(btnactive, 1)

					Case mLeft
						btnactive = GetActiveGadget()
						Erase()
						btnactive - rows
						If btnactive < 0
							btnactive = d - (rows - 1 - Mod(btnactive + rows, rows))
						EndIf
						SetActiveButton(btnactive, -1)

					Case mEnter
						PostEvent(#PB_Event_Gadget, #Window, btnactive)

					Case mSearch
						Search()

				EndSelect

			Case #PB_Event_Gadget
				g_event = EventGadget()
				Select g_event
					Case 0 To d
						EventBtnMenu(g_event)
; 						If GetAsyncKeyState_(#VK_F1)
; 							Message(g_event)
; 						Else
; 							EventBtnMenu(g_event)
; 						EndIf
				EndSelect
			Case #PB_Event_CloseWindow
				ExitProg()
		EndSelect
	ForEver

EndIf


Procedure ExitProg()
	ReleaseDC_(hGUI, hDC)
	SelectObject_(MemDC, hOldBMP)
	DeleteDC_(MemDC)

	DeleteObject_(BCbg2Brush)
	DeleteObject_(BCbgBrush)
	DeleteObject_(hFont)
; 				DeleteObject_(hBrush)
	DeleteObject_(BCfrBrush)
	DeleteObject_(BCfr2Brush)
	DeleteObject_(WinBgBrush)
	ForEach BtnLst()
		If BtnLst()\brush
; 						Debug BtnLst()\brush
			DeleteObject_(BtnLst()\brush)
		EndIf
		If BtnLst()\hIcon
			DestroyIcon_(BtnLst()\hIcon)
		EndIf
	Next

	If IsLibrary(hKrnDLL)
		CloseLibrary(hKrnDLL)
	EndIf
	CloseWindow(#Window)
	End
EndProcedure

Procedure Search()
	Protected tmp$, count, res$, btnName$
	tmp$ = InputRequester("Найти", "Допускается часть имени кнопки", "")
	If Asc(tmp$)

		ForEach BtnLst()
			btnName$ = GetGadgetText(BtnLst()\id)
			If FindString(btnName$, tmp$, 1, #PB_String_NoCase)
				count + 1
				res$ + btnName$ + #CRLF$
				If count = 1
					SetSearchButton(BtnLst()\id)
				EndIf
			EndIf
		Next
		If count > 1
			res$ = LSet(res$ , Len(res$) - 2)
			MessageRequester("Найдено больше 2-х", res$, 4096)
		EndIf
	EndIf
EndProcedure

Procedure SetSearchButton(btnSearch)
	If Not IsGadget(btnSearch)
		ProcedureReturn
	EndIf
	btnactive = btnSearch
	Erase()

	SetActiveGadget(btnactive)
	If BorderW
		With rsAcBtn
			\x = GadgetX(btnactive) * DPI
			\y = GadgetY(btnactive) * DPI
			\w = GadgetWidth(btnactive) * DPI
			\h = GadgetHeight(btnactive) * DPI
		EndWith
	EndIf
EndProcedure


Procedure CreateBMP()
	Protected hBrush, MemBMP, Rect.RECT
	MemBMP = CreateCompatibleBitmap_(hDC, FWidth * DPI, FHeight * DPI)
	hOldBMP = SelectObject_(MemDC, MemBMP)
	hBrush = CreateSolidBrush_(BorderColor)
	SelectObject_(MemDC, hBrush)
	With Rect
		\left = 0
		\right = FWidth * DPI
		\top = 0
		\bottom = FHeight * DPI
	EndWith
	FillRect_(MemDC, Rect, hBrush)
	DeleteObject_(hBrush)
	DeleteObject_(MemBMP)
EndProcedure

Procedure Erase()
	Protected rc.RECT
	If BorderW
		CopyStructure(@rsAcBtn, @rsOldBtn.Rect2, Rect2)
		With rsOldBtn
			rc\left = \x - BorderW
			rc\right = \x + \w + BorderW
			rc\top = \y - BorderW
			rc\bottom = \y + \h + BorderW
		EndWith
; 		RedrawWindow очищая старый регион провоцирует перерисовку и рисует кнопку функцией WinCallback
		RedrawWindow_(hGUI, rc, 0, #RDW_ERASE | #RDW_INVALIDATE | #RDW_ERASENOW)
	EndIf
EndProcedure

Procedure SetActiveButton(btnactive, direction)
	While Not IsGadget(btnactive)
		If btnactive > d Or btnactive < 0
			ProcedureReturn
		EndIf
		btnactive + direction
	Wend

	SetActiveGadget(btnactive)
; 	Можно было бы вычислить координаты и размеры как при создании кнопок
	If BorderW
		With rsAcBtn
			\x = GadgetX(btnactive) * DPI
			\y = GadgetY(btnactive) * DPI
			\w = GadgetWidth(btnactive) * DPI
			\h = GadgetHeight(btnactive) * DPI
	; 		BitBlt_(hDC, \x - BorderW, \y - BorderW, \w + BorderW*2, BorderW, MemDC, 0, 0, #SRCCOPY) ; верх
	; 		BitBlt_(hDC, \x - BorderW, \y + \h, \w + BorderW*2, BorderW, MemDC, 0, 0, #SRCCOPY) ; низ
	; 		BitBlt_(hDC, \x - BorderW, \y, BorderW, \h, MemDC, 0, 0, #SRCCOPY) ; слева
	; 		BitBlt_(hDC, \x + \w, \y, BorderW, \h, MemDC, 0, 0, #SRCCOPY) ; справа
		EndWith
	EndIf
EndProcedure



Procedure WinCallback(hWnd, uMsg, WParam, LParam)
	Protected *btn.btn
	Protected *cb.DRAWITEMSTRUCT, rsPTxt.RECT, padding, icosize, style = #DT_VCENTER | #DT_SINGLELINE
	Select uMsg
		Case #WM_PAINT
			With rsAcBtn
				BitBlt_(hDC, \x - BorderW, \y - BorderW, \w + BorderW * 2, BorderW, MemDC, 0, 0, #SRCCOPY) ; верх
				BitBlt_(hDC, \x - BorderW, \y + \h, \w + BorderW * 2, BorderW, MemDC, 0, 0, #SRCCOPY) ; низ
				BitBlt_(hDC, \x - BorderW, \y, BorderW, \h, MemDC, 0, 0, #SRCCOPY) ; слева
				BitBlt_(hDC, \x + \w, \y, BorderW, \h, MemDC, 0, 0, #SRCCOPY)   ; справа
			EndWith
		Case #WM_DRAWITEM
			*cb.DRAWITEMSTRUCT = lParam
; 			*btn.btn = *cb\itemData
			*btn.btn = GetGadgetData(*cb\CtlID)

; CtlType.l
; CtlID.l
; itemID.l
; itemAction.l
; itemState.l
; hwndItem.i
; hDC.i
; rcItem.RECT
; itemData.i

			SetBkMode_(*cb\hDC, #TRANSPARENT)

			If *cb\itemState & #ODS_SELECTED
; 				SelectObject_(*cb\hDC,BCbg2Brush)
				FillRect_(*cb\hDC, *cb\rcItem, BCbg2Brush)
				SetTextColor_(*cb\hDC, BCtxt2)
				FrameRect_(*cb\hDC, *cb\rcItem, BCfr2Brush)
			Else
				; 				SelectObject_(*cb\hDC,BCbgBrush)
				If *btn\brush
					FillRect_(*cb\hDC, *cb\rcItem, *btn\brush)
				Else
					If *btn\color
						*btn\color = RGBtoBGR(*btn\color)
						*btn\brush = CreateSolidBrush_(*btn\color)
; 						*btn\brush = CreateDIBPatternBrushPt_(hBGBMP, #DIB_RGB_COLORS)
; 						*btn\brush = CreatePatternBrush_(imageID)
; 						*btn\brush = WinBgBrush
						FillRect_(*cb\hDC, *cb\rcItem, *btn\brush)
					Else
						FillRect_(*cb\hDC, *cb\rcItem, BCbgBrush)
					EndIf
				EndIf
				SetTextColor_(*cb\hDC, BCtxt)
				FrameRect_(*cb\hDC, *cb\rcItem, BCfrBrush)
			EndIf
; 			FillRect_(*cb\hDC, *cb\rcItem, hBrush)
; 			SelectObject_(*cb\hDC,RBrush)
; 			FrameRect_(*cb\hDC, *cb\rcItem, RBrush)
; 			circle = 0 ; если 0 то квадратная
; 			RoundRect_(*cb\hDC,0,0,*cb\rcItem\right,*cb\rcItem\bottom,circle,circle)
; 			RoundRect_(*cb\hDC,1,1,*cb\rcItem\right-1,*cb\rcItem\bottom-1,circle,circle)


; 			DrawingFont(hfont)
; 			DrawFont_(hfont)
			CopyStructure(*cb\rcItem, @rsPTxt.RECT, RECT)
; 			With rsPTxt
			; 			EndWith
			SelectObject_(*cb\hDC, hFont)
			If *cb\CtlID < ArSz - negative
				icosize = g_icosize
				padding = (Bh * DPI - icosize) / 2
			Else
				icosize = g_icosize2
				padding = (*cb\rcItem\bottom - icosize) / 2
			EndIf
			If btnAlign & 256
				rsPTxt\left + icosize + 10
			Else
				rsPTxt\left + icosize - 4
				style | #DT_CENTER
			EndIf
			DrawText_(*cb\hDC, GetGadgetText(*cb\CtlID),  -1, @rsPTxt, style)
			; 			DrawText_(*cb\hDC,GetGadgetText(*cb\CtlID),-1,@rsPTxt,#DT_CENTER | #DT_VCENTER | #DT_SINGLELINE)
			If *btn\hicon
				DrawIconEx_(*cb\hDC, padding, padding, *btn\hicon, icosize, icosize, 0, 0, #DI_NORMAL)
			EndIf
			; 			SendMessage_(*cb\CtlID, #BCM_SETIMAGELIST, 0, GetGadgetData(*cb\CtlID))

; 			If StartDrawing(*cb\hDC)
; 				DrawingFont(hfont)
; 				DrawText(32, 6, "выап", $aaaaaa, $000000)
; 				StopDrawing()
; 			EndIf

			ProcedureReturn 0
	EndSelect
	ProcedureReturn #PB_ProcessPureBasicEvents
EndProcedure


Procedure Explorer(flag = 0)
	Protected tmp$
	If Wow64
		CallFunctionFast(*Func, 0)
	EndIf
	If FindString(BtnLst()\exe, "%")
		tmp$ = ExpandEnvStr(BtnLst()\exe)
		If Asc(tmp$)
			BtnLst()\exe = tmp$
		EndIf
	Else
		BtnLst()\exe = PathFind2(BtnLst()\exe)
	EndIf
; 	Debug BtnLst()\exe
	If FileSize(BtnLst()\exe) <> -1
		If flag
			tmp$ = GetPathPart(BtnLst()\exe) + "Readme.txt"
			If FileSize(tmp$) <> -1
				RunProgram(tmp$)
			EndIf
		Else
			RunProgram("explorer.exe", "/select," + #q$ + BtnLst()\exe + #q$, "")
		EndIf
	EndIf
	If Wow64
		CallFunctionFast(*Func, 1)
	EndIf
EndProcedure


Procedure Message(event)
	Protected tmp$
	If SelectElement(BtnLst() , event)
		If Asc(BtnLst()\grup)
			tmp$ + "grup = " + BtnLst()\grup + #CRLF$
		EndIf
		If Asc(BtnLst()\exe)
			tmp$ + "exe = " + BtnLst()\exe + #CRLF$
		EndIf
		If Asc(BtnLst()\arg)
			tmp$ + "arg = " + BtnLst()\arg + #CRLF$
		EndIf
		If Asc(BtnLst()\url)
			tmp$ + "url = " + BtnLst()\url + #CRLF$
		EndIf
		If Asc(BtnLst()\hotkey)
			tmp$ + "hotkey = " + BtnLst()\hotkey + #CRLF$
		EndIf
		tmp$ + "id = " + BtnLst()\id + #CRLF$
		If BtnLst()\warn
			tmp$ + "warn = " + BtnLst()\warn + #CRLF$
		EndIf
		If BtnLst()\admin
			tmp$ + "admin = " + BtnLst()\admin + #CRLF$
		EndIf
		If BtnLst()\hide
			tmp$ + "hide = " + BtnLst()\hide + #CRLF$
		EndIf
		If BtnLst()\exit
			tmp$ + "exit = " + BtnLst()\exit + #CRLF$
		EndIf
		If Asc(BtnLst()\xywh)
			tmp$ + "xywh = " + BtnLst()\xywh
		EndIf
	EndIf
	MessageRequester("Инфа кнопки", tmp$)
EndProcedure


Procedure EventBtnMenu(event)
	Protected tmp$
	If SelectElement(BtnLst() , event)
		Erase()
		SetActiveButton(event, -1)
		If BtnLst()\warn
			tmp$ = #q$ + GetGadgetText(BtnLst()\id) + #q$ + #CRLF$ + #CRLF$ + "Продолжить?"
			If BtnLst()\warn = 2 And Asc(BtnLst()\grup)
				If OpenPreferences(ini$)
					If PreferenceGroup(BtnLst()\grup)
						tmp$ = ReadPreferenceString("warntext" , tmp$)
						tmp$ = ReplaceString(tmp$, CRLF$, #CRLF$)
					EndIf
					ClosePreferences()
				EndIf
			EndIf
			If MessageRequester("Предупреждение",
			                    tmp$,
			                    #PB_MessageRequester_YesNo) = #PB_MessageRequester_No
				ProcedureReturn
			EndIf
		EndIf
		If BtnLst()\exe = "Exit"
			End
		EndIf
		If Wow64
			CallFunctionFast(*Func, 0)
		EndIf
		If FindString(BtnLst()\exe, "%")
			tmp$ = ExpandEnvStr(BtnLst()\exe)
			If Asc(tmp$)
				BtnLst()\exe = tmp$
			EndIf
		EndIf
		If FindString(BtnLst()\arg, "%")
			tmp$ = ExpandEnvStr(BtnLst()\arg)
			If Asc(tmp$)
				BtnLst()\arg = tmp$
			EndIf
		EndIf
		If BtnLst()\admin
			If BtnLst()\hide
				ShellExecute_(0, "RunAS", BtnLst()\exe, BtnLst()\arg, WorkDir$, #SW_HIDE)
			Else
				ShellExecute_(0, "RunAS", BtnLst()\exe, BtnLst()\arg, WorkDir$, #SW_SHOWNORMAL)
			EndIf

		Else
			If BtnLst()\hide
				RunProgram(BtnLst()\exe, BtnLst()\arg, WorkDir$, #PB_Program_Hide)
			Else
				RunProgram(BtnLst()\exe, BtnLst()\arg, WorkDir$)
			EndIf
		EndIf
		If Wow64
			CallFunctionFast(*Func, 1)
		EndIf
		If BtnLst()\exit
			End
		EndIf
	EndIf
EndProcedure


Procedure Button_Create()
	Protected *item, Nrow, i, BtnIcon$, BtnText$, Hint$, tmp$, Shortcut, IndexIcon, LargeIcon = gLargeIcon
	Protected Dim asXYWH.s(0)
	If OpenPreferences(ini$) ; открываем ini
		Nrow = 0
		d = 0
		ForEach aIniSec()
; 			If aIniSec() = "gui"
; 				Continue
; 			EndIf
			; 			Debug aIniSec()
			If PreferenceGroup(aIniSec())
				*item = AddElement(BtnLst())
				If *item
					BtnLst()\bhide = ReadPreferenceInteger("bhide", 0)
					If Not BtnLst()\bhide
; 						BtnLst()\color = ReadPreferenceInteger("color", 0)
						BtnLst()\color = Val("$" + ReadPreferenceString("color", "0"))
						BtnLst()\exe = ReadPreferenceString("exe" , "")
						BtnLst()\exe = ReplaceString(BtnLst()\exe, "%%P", x86_64$)
						BtnLst()\arg = ReadPreferenceString("arg" , "")
						BtnLst()\arg = ReplaceString(BtnLst()\arg, "%%P", x86_64$)
						BtnLst()\hotkey = ReadPreferenceString("hotkey" , "")
						BtnLst()\url = ReadPreferenceString("url" , "")
						BtnLst()\id = d
						BtnLst()\warn = ReadPreferenceInteger("warn", 0)
						If BtnLst()\warn = 2
							BtnLst()\grup = aIniSec()
						EndIf
						BtnLst()\exit = ReadPreferenceInteger("exit", 0)
						BtnLst()\admin = ReadPreferenceInteger("admin", 0)
						BtnLst()\hide = ReadPreferenceInteger("hide", 0)
						BtnText$ = ReadPreferenceString("name" , "")
						If btnAlign | #PB_Button_MultiLine
							BtnText$ = ReplaceString(BtnText$, CRLF$, #CRLF$)
; 							BtnText$ = UnescapeString(BtnText$)
						EndIf
						BtnLst()\xywh = ReadPreferenceString("xywh" , "")
						If Asc(BtnLst()\xywh)
							Split(BtnLst()\xywh, asXYWH(), ",")
							If ArraySize(asXYWH()) = 3
								LargeIcon = gLargeIcon2
								ButtonGadget(d, Val(asXYWH(0)), Val(asXYWH(1)), Val(asXYWH(2)), Val(asXYWH(3)), BtnText$, #BS_OWNERDRAW)
							Else
								ButtonGadget(d, mrgn + (Bw + mrgn) * Nrow + AreaX, mrgn + (d - Nrow * rows) * (Bh + mrgn) + AreaY, Bw, Bh, BtnText$, #BS_OWNERDRAW)
							EndIf
						Else
							ButtonGadget(d, mrgn + (Bw + mrgn) * Nrow + AreaX, mrgn + (d - Nrow * rows) * (Bh + mrgn) + AreaY, Bw, Bh, BtnText$, #BS_OWNERDRAW)
						EndIf
						SetGadgetData(d, *item)
						If Asc(BtnLst()\hotkey) And hMenu
							MenuItem(d, ReadPreferenceString("name" , "-") + #TAB$ + BtnLst()\hotkey)
							Shortcut = GetKey(BtnLst()\hotkey)
							If Shortcut
								AddKeyboardShortcut(#Window, Shortcut, d)
								; 							Debug Shortcut
							EndIf
						EndIf
						If Wow64
							CallFunctionFast(*Func, 0)
						EndIf

						; Назначение значков кнопке
						BtnIcon$ = ReadPreferenceString("Icon" , BtnLst()\exe)
						If Asc(BtnIcon$)
							;;;; test=StringRegExp(BtnIcon$, "^(.+),\h*(\d+)$", 3)
							If FindString(BtnIcon$, "%")
								tmp$ = ExpandEnvStr(BtnIcon$)
								If Asc(tmp$)
									BtnIcon$ = tmp$
								EndIf
							EndIf
							If Not FindString(BtnIcon$, ":")
								If Left(BtnIcon$, 1) = "\"
									BtnIcon$ = Right(BtnIcon$, Len(BtnIcon$) - 1)
								EndIf
								If FindString(BtnIcon$, "\")
									BtnIcon$ = WorkDir$ + BtnIcon$
								Else
									; 							BtnIcon$ = "C:\WINDOWS\System32\" + BtnIcon$
									; 							BtnIcon$ = PathFindOnPath_(BtnIcon$, WorkDir$)
									BtnIcon$ = PathFind(BtnIcon$)
								EndIf
							EndIf
							; 					Debug BtnIcon$
							; 					IndexIcon = ReadPreferenceInteger("IndexIcon", 0)
							hIcon = 0
							; If FileSize(BtnIcon$) > 1
							IndexIcon = ReadPreferenceInteger("IndexIcon", 0)
							; 							LargeIcon = ReadPreferenceInteger("LargeIcon", 0)
; 							Debug BtnIcon$
							If LargeIcon
								If Not ExtractIconEx_(BtnIcon$, IndexIcon, @hIcon, 0, 1)
									hIcon = GetExtensionIcon(BtnIcon$, LargeIcon)
								EndIf
							Else
								If Not ExtractIconEx_(BtnIcon$, IndexIcon, 0, @hIcon, 1)
									hIcon = GetExtensionIcon(BtnIcon$, LargeIcon)
								EndIf
							EndIf
							If hIcon
								BtnLst()\hicon = hIcon
							EndIf
							; EndIf
						EndIf

						If Wow64
							CallFunctionFast(*Func, 1)
						EndIf
						;
						; 				ButBkColor = ReadPreferenceInteger("ButColor", 0)
						; 				If ButBkColor
						; 					GUICtrlSetBkColor(BtnLst()\id, ButBkColor)
						; 				Else
						; 					If ButColor <> ""
						; 						GUICtrlSetBkColor(BtnLst()\id, ButColor)
						; 					EndIf
						; 				EndIf
						;
						; 				ButTextColor = ReadPreferenceInteger("TextColor", 0)
						; 				If ButTextColor <> ""
						; 					GUICtrlSetColor(BtnLst()\id, ButTextColor)
						; 				Else
						; 					If TextColor <> ""
						; 						GUICtrlSetColor(BtnLst()\id, TextColor)
						; 					EndIf
						; 				EndIf
						;
						; 				tmp = IniRead(Ini, aIniSec(), "Accelerators", "")
						; 				If tmp
						; 					tmp = _HotKeyString_To_AutoitCode(tmp)
						; 					If Not error
						; 						BtnLst()\id = tmp
						; 					EndIf
						; 				EndIf
						;
						Hint$ = ReadPreferenceString("hint" , "")
						Hint$ = ReplaceString(Hint$, CRLF$, #CRLF$)
						If TipStyle & 2
							If Asc(Hint$)
								Hint$ + #CRLF$ + #CRLF$
							EndIf
							Hint$ + "exe=" + BtnLst()\exe
							If Asc(BtnLst()\arg)
								Hint$ + #CRLF$ + "arg=" + BtnLst()\arg
							EndIf
						EndIf
						If Asc(Hint$)
							; GadgetToolTip(d, Hint$)
							If TipStyle & 1
; 								BalloonTip(hGUI, d, Hint$, TipWidth, TipTime, BtnText$, hIcon)
								BalloonTip2(d, Hint$, BtnText$, hIcon)
							Else
; 								BalloonTip(hGUI, d, Hint$, TipWidth, TipTime)
								BalloonTip2(d, Hint$)
							EndIf
						EndIf
						; 					If BtnLst()\bhide
						; 						HideGadget(d , #True)
					EndIf

					If (ArSz - negative) <> 0
						If Mod(d + 1 , rows) = 0
							Nrow = (d + 1) / rows
						EndIf
					EndIf
					d + 1
				EndIf
			EndIf
		Next
		d - 1
		ClosePreferences()

		; 		ForEach aIniSec()
		; 			Debug aIniSec()
		; 		Next
		; 		ForEach BtnLst()
		; 			Debug BtnLst()\wow64
		; 		Next
		SetGadgetState(0, 512 + 256)
		ProcedureReturn
	EndIf
EndProcedure

Procedure.i GetExtensionIcon(FileName.s, LargeIcon)
	Protected path.String, tmp$, hIcon
	Protected LenStr = #MAX_PATH
	Protected AssIcon$ = Space(LenStr)
	path\s = Space(#MAX_PATH)

	tmp$ = "." + GetExtensionPart(FileName)
	#ASSOCSTR_DEFAULTICON = 15
	If AssocQueryString_(0, #ASSOCSTR_DEFAULTICON, @tmp$ , 0, @AssIcon$, @LenStr) = #S_OK
		PokeS(@path\s, StringField(AssIcon$, 1, ","))
; 		PathFindOnPath_(@path\s, #Null)
		path\s = PathFind(path\s)
		If FileSize(path\s) > 0
; 		Debug Val(StringField(AssIcon$, 2, ","))
			If LargeIcon
				ExtractIconEx_(path\s, Val(StringField(AssIcon$, 2, ",")), @hIcon, 0, 1)
			Else
				ExtractIconEx_(path\s, Val(StringField(AssIcon$, 2, ",")), 0, @hIcon, 1)
			EndIf
		EndIf
	EndIf
	ProcedureReturn hIcon
EndProcedure

Procedure GetKey(Hotkey$)
	Protected Hotkey, length
	Hotkey$ = UCase(Hotkey$)
	Hotkey$ = "+" + ReplaceString(Hotkey$, " ", "")
	If FindString(Hotkey$, "CTRL")
		Hotkey | #PB_Shortcut_Control
		Hotkey$ = ReplaceString(Hotkey$, "+CTRL+", "+")
	EndIf
	If FindString(Hotkey$, "SHIFT")
		Hotkey | #PB_Shortcut_Shift
		Hotkey$ = ReplaceString(Hotkey$, "+SHIFT+", "+")
	EndIf
	If FindString(Hotkey$, "ALT")
		Hotkey | #PB_Shortcut_Alt
		Hotkey$ = ReplaceString(Hotkey$, "+ALT+", "+")
	EndIf
	Hotkey$ = Mid(Hotkey$, 2)
	length = Len(Hotkey$)
	If length = 1
		Hotkey | Asc(Hotkey$)
		ProcedureReturn Hotkey
	EndIf
	If (length = 2 Or length = 3) And Asc(Hotkey$) = 70 ; F
		Hotkey | Val(Mid(Hotkey$, 2)) + 111
; 		Debug Hotkey
		ProcedureReturn Hotkey
	EndIf
	If length = 3
		Select Hotkey$
			Case "ESC"
				Hotkey | #PB_Shortcut_Escape
				ProcedureReturn Hotkey
		EndSelect
	EndIf
	ProcedureReturn 0
EndProcedure

Procedure GetGroupINI(List aIniSec.s())
	Protected tmp$
	Protected NewList ListXYWH.s()
	If OpenPreferences(ini$)
		ExaminePreferenceGroups()
		While NextPreferenceGroup()
			tmp$ = PreferenceGroupName()
			If tmp$ = "gui"
				Continue
			EndIf
			AddElement(aIniSec())
			aIniSec() = tmp$
		Wend
		test_Ini(aIniSec())
; 		Добавляем группы с координатами в конец списка
		ForEach aIniSec()
			If PreferenceGroup(aIniSec())
				If ReadPreferenceInteger("BitsHide", 0) = x86_64
					DeleteElement(aIniSec())
				EndIf
				If Asc(ReadPreferenceString("xywh", ""))
					negative + 1
					AddElement(ListXYWH())
					ListXYWH() = aIniSec()
					DeleteElement(aIniSec())
				EndIf
			EndIf
		Next
		MergeLists(ListXYWH(), aIniSec())
		ClosePreferences()
	EndIf
EndProcedure

Procedure test_Ini(List aIniSec.s())
	Protected i, Count, NewMap StrMap.s()
	; Создаём ключи
	Count = ListSize(aIniSec())
	If Count < 2
		ProcedureReturn 0
	Else
		ForEach aIniSec()
			If aIniSec() = ""
				MessageRequester("Тест INI Ошибка", "Пустое имя группы: " + aIniSec())
				End
			EndIf
			If FindMapElement(StrMap() , aIniSec()) ; если не существует ключ, то
				MessageRequester("Тест INI Ошибка", "Дублируется группа: " + aIniSec())
				End
			Else
				AddMapElement(StrMap(), aIniSec(), #PB_Map_NoElementCheck) ; Добавляем без проверки
			EndIf
		Next
	EndIf
	ProcedureReturn 0
EndProcedure


Procedure GadgetUnderMouse()
	Protected hCtrl, p.POINT
	GetCursorPos_(@p.POINT)
	hCtrl = WindowFromPoint_(p\x | p\y << 32)
	If hGUI = hCtrl
		ProcedureReturn -1
	EndIf
	ProcedureReturn GetDlgCtrlID_(hCtrl)
EndProcedure



Structure other_dirs
	*path
EndStructure

Procedure.s PathFind(file$)
	Protected tmp$, tmp2$
	tmp2$ = WorkDir$
	Protected other_dirs.other_dirs
	other_dirs\path = @tmp2$
	tmp$ = Space(#MAX_PATH)
	PokeS(@tmp$, file$)
	If PathFindOnPath_(@tmp$, @other_dirs)
		file$ = tmp$
	EndIf
	ProcedureReturn file$
EndProcedure

Procedure BalloonTip()
	Protected TStyle = #TTS_NOPREFIX | #TTS_ALWAYSTIP | #WS_POPUP
	If TipStyle & #TTS_BALLOON
		TStyle | #TTS_BALLOON
	EndIf
	TTip = CreateWindowEx_(#WS_EX_TOPMOST, "tooltips_class32", 0, TStyle, 0, 0, 0, 0, 0, 0, GetModuleHandle_(0), 0)
	SetWindowTheme_(TTip, #Null$, #Null$)
	SendMessage_(TTip, #TTM_SETTIPTEXTCOLOR, GetSysColor_(#COLOR_INFOTEXT), 0)
	SendMessage_(TTip, #TTM_SETTIPBKCOLOR, GetSysColor_(#COLOR_INFOBK), 0)
	SendMessage_(TTip, #TTM_SETMAXTIPWIDTH, 0, TipWidth)
	SendMessage_(TTip, #TTM_SETDELAYTIME, 2, TipTime)
EndProcedure

Procedure BalloonTip2(Gadget, Tip$, Title$ = "", Icon = 0)
	If Asc(Title$)
		BalloonTip()
		SendMessage_(TTip, #TTM_SETTITLE, Icon, @Title$)
	EndIf

	Protected ti.TOOLINFO
	ti\cbSize = SizeOf(ti)
	ti\hInst = GetModuleHandle_(0)
	ti\uFlags = #TTF_IDISHWND | #TTF_SUBCLASS
	ti\hwnd = GadgetID(Gadget)
	ti\uId = GadgetID(Gadget)
	ti\lpszText = @Tip$
	SendMessage_(TTip, #TTM_ADDTOOL, 0, ti)
EndProcedure

; https://www.purebasic.fr/english/viewtopic.php?f=12&t=65159&p=486382&hilit=SplitL#p486382
Procedure Split(String.s, Array StringArray.s(1), Separator.s = " ")

	Protected S.String, *S.Integer = @S
	Protected.i asize, i, p, slen
	asize = CountString(String, Separator)
	slen = Len(Separator)
	ReDim StringArray(asize)

	*S\i = @String
	While i < asize
		p = FindString(S\s, Separator)
		StringArray(i) = PeekS(*S\i, p - 1)
		*S\i + (p + slen - 1) << #PB_Compiler_Unicode
		i + 1
	Wend
	StringArray(i) = S\s
	*S\i = 0

EndProcedure


; IDE Options = PureBasic 6.04 LTS (Windows - x64)
; CursorPosition = 54
; FirstLine = 50
; Folding = -----
; EnableXP
; EnableUser
; DPIAware
; UseIcon = launcher.ico
; Executable = Launcher-OWNER.exe
; CompileSourceDirectory
; DisableCompileCount = 4
; EnableBuildCount = 0
; EnableExeConstant
; IncludeVersionInfo
; VersionField0 = 0.6.5.%BUILDCOUNT
; VersionField2 = AZJIO
; VersionField3 = LauncherPB
; VersionField4 = 0.6.5
; VersionField6 = LauncherPB
; VersionField9 = AZJIO