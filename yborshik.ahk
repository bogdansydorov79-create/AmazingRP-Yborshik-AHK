#NoEnv
#SingleInstance Force
SetBatchLines, -1
CoordMode, Pixel, Screen
CoordMode, Mouse, Screen
SendMode Input

scriptActive := false
pressCount := 0 ; Счетчик нажатий
keysDir := A_ScriptDir . "\Keys"

; Убеждаемся, что папка Keys существует
if !InStr(FileExist(keysDir), "D") {
    MsgBox, 16, Ошибка, Папка Keys не найдена в %A_ScriptDir%!
    ExitApp
}

; ==========================================
; F8: Запуск / Остановка
; ==========================================
F8::
    scriptActive := !scriptActive
    if (scriptActive) {
        pressCount := 0 ; Сбрасываем счетчик при запуске
        ToolTip, Поиск клавиш: ВКЛЮЧЕН, 10, 10
        SoundBeep, 1000, 200
        SetTimer, ScanScreen, 30
    } else {
        SetTimer, ScanScreen, Off
        ToolTip, Поиск клавиш: ВЫКЛЮЧЕН, 10, 10
        SoundBeep, 500, 200
        SetTimer, RemoveToolTip, 1500
    }
return

; ==========================================
; Основной цикл поиска
; ==========================================
ScanScreen:
    if (!scriptActive)
        return

    Loop, Files, %keysDir%\*.png
    {
        ; Извлекаем имя файла без расширения
        SplitPath, A_LoopFileName, , , , keyName
        
        ; Проверяем, является ли клавиша спецсимволом
        if (keyName = "lalt" || keyName = "lctrl" || keyName = "lshift") {
            ; Координаты для спецсимволов: (880, 779) - (1037, 849)
            ImageSearch, FoundX, FoundY, 880, 779, 1037, 849, *30 %A_LoopFileFullPath%
        } else {
            ; Координаты для обычных букв: (917, 775) - (993, 853)
            ImageSearch, FoundX, FoundY, 917, 775, 993, 853, *30 %A_LoopFileFullPath%
        }
        
        if (ErrorLevel = 0) {
            ; Зажимаем клавишу
            Send, {%keyName% down}
            
            ; Держим ровно 1.48 секунды (1480 миллисекунд)
            Sleep, 1480
            
            ; Отпускаем клавишу
            Send, {%keyName% up}
            
            ; Увеличиваем счетчик зажатых клавиш
            pressCount++
            
            ; Пауза после отпускания
            Sleep, 200
            
            ; Проверка: если зажали 9 клавиш
            if (pressCount >= 9) {
                Sleep, 1200 ; Ждем 1.2 секунды
                
                ; Прожимаем E
                Send, {e down}
                Sleep, 100
                Send, {e up}
                
                pressCount := 0 ; Сбрасываем счетчик обратно на 0
                Sleep, 1000 ; Дополнительная пауза перед следующим кругом
            }
            
            break
        }
    }
return

RemoveToolTip:
    SetTimer, RemoveToolTip, Off
    ToolTip
return