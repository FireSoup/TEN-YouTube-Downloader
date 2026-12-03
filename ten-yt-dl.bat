@echo off
setlocal EnableExtensions
if not defined _TEN_CON (
    set "_TEN_CON=1"
    set "_TEN_SELF=%~f0"
    goto :bootstrap
)
:main_start
setlocal EnableDelayedExpansion
chcp 65001 >nul
title TEN-YT-DL
cd /d "%~dp0"
set "SCRIPT_DIR=%~dp0"

:: ---------- Colors (ANSI escape codes, Windows 10+) ----------
for /f %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"
set "C_R=%ESC%[0m"
set "C_CY=%ESC%[38;5;51m"
set "C_GR=%ESC%[38;5;48m"
set "C_YE=%ESC%[38;5;141m"
set "C_RD=%ESC%[91m"
set "C_GY=%ESC%[38;5;245m"
set "C_WH=%ESC%[97m"

:: ---------- Paths ----------
set "DL_ROOT=Downloads"
set "TMPDIR=%DL_ROOT%\.temp_dl"

:: =====================================================================
::  STARTUP: dependency check + optional winget auto-installer
:: =====================================================================
set "install_tried=0"

:startup
call :banner
echo   %C_GY%Checking required tools...%C_R%
echo.
call :check_deps
echo.
if "!missing!"=="0" goto :deps_ready
if "!install_tried!"=="1" goto :deps_evaluate

echo   %C_YE%┌─ MISSING DEPENDENCIES ─────────────────────┐%C_R%
echo   %C_YE%│%C_R%                                            %C_YE%│%C_R%
echo   %C_YE%│%C_R%   Some tools marked %C_RD%[MISS]%C_R% were not found. %C_YE%│%C_R%
echo   %C_YE%│%C_R%   Install them now with %C_WH%winget%C_R%?            %C_YE%│%C_R%
echo   %C_YE%│%C_R%                                            %C_YE%│%C_R%
echo   %C_YE%│%C_R%   %C_GR%[Y]%C_R%  Install missing tools               %C_YE%│%C_R%
echo   %C_YE%│%C_R%   %C_RD%[N]%C_R%  Skip                                %C_YE%│%C_R%
echo   %C_YE%│%C_R%                                            %C_YE%│%C_R%
echo   %C_YE%└────────────────────────────────────────────┘%C_R%
echo.
echo   %C_YE%╰─►%C_R% Press %C_GR%Y%C_R% or %C_RD%N%C_R%
choice /c YN /n >nul
if errorlevel 2 goto :deps_evaluate
call :install_deps
goto :startup

:deps_evaluate
if "!miss_ytdlp!!miss_ffmpeg!"=="00" goto :deps_warn_deno
echo   %C_RD%┌─ CANNOT CONTINUE ──────────────────────────┐%C_R%
echo   %C_RD%│%C_R%                                            %C_RD%│%C_R%
echo   %C_RD%│%C_R%   %C_RD%✘%C_R%  yt-dlp and ffmpeg are required.       %C_RD%│%C_R%
echo   %C_RD%│%C_R%      Install them, or put the .exe files   %C_RD%│%C_R%
echo   %C_RD%│%C_R%      in the same folder as this script.    %C_RD%│%C_R%
echo   %C_RD%│%C_R%                                            %C_RD%│%C_R%
echo   %C_RD%└────────────────────────────────────────────┘%C_R%
echo.
echo   %C_YE%╰─►%C_R% %C_GR%[R]%C_R% Re-check   %C_RD%[Q]%C_R% Quit
choice /c RQ /n >nul
if errorlevel 2 goto :quit
set "install_tried=0"
goto :startup

:deps_warn_deno
echo   %C_YE%[WARN]%C_R% deno is missing. yt-dlp needs a JavaScript runtime
echo          %C_GY%for some YouTube formats; downloads may fail or be limited.%C_R%
echo.
echo   %C_YE%╰─►%C_R% %C_GR%[C]%C_R% Continue anyway   %C_RD%[Q]%C_R% Quit
choice /c CQ /n >nul
if errorlevel 2 goto :quit
goto :menu

:deps_ready
timeout /t 1 >nul

:: =====================================================================
::  MAIN MENU
:: =====================================================================
:menu
call :banner
echo   %C_CY%┌─ SELECT MODE ──────────────────────────────┐%C_R%
echo   %C_CY%│%C_R%                                            %C_CY%│%C_R%
echo   %C_CY%│%C_R%   %C_GR%[1]%C_R%  %C_YE%♪%C_R%  Music   %C_GY%MP3 · 320/192/128 kbps%C_R%   %C_CY%│%C_R%
echo   %C_CY%│%C_R%   %C_GR%[2]%C_R%  %C_YE%►%C_R%  Video   %C_GY%MP4 · 1080p/720p/480p%C_R%    %C_CY%│%C_R%
echo   %C_CY%│%C_R%   %C_RD%[Q]%C_R%  %C_RD%×%C_R%  Quit                             %C_CY%│%C_R%
echo   %C_CY%│%C_R%                                            %C_CY%│%C_R%
echo   %C_CY%└────────────────────────────────────────────┘%C_R%
echo.
echo   %C_YE%╰─►%C_R% Press %C_GR%1%C_R%, %C_GR%2%C_R% or %C_RD%Q%C_R%
choice /c 12Q /n >nul
if errorlevel 3 goto :quit
if errorlevel 2 goto :set_mp4
set "mode=mp3"
set "label=MP3 (Music)"
goto :menu_audio

:set_mp4
set "mode=mp4"
set "label=MP4 (Video)"
goto :menu_video

:: ---------- Audio quality menu ----------
:menu_audio
call :banner
echo   %C_CY%┌─ AUDIO QUALITY ────────────────────────────┐%C_R%
echo   %C_CY%│%C_R%                                            %C_CY%│%C_R%
echo   %C_CY%│%C_R%   %C_GR%[1]%C_R%  320 kbps   %C_GY%Best quality%C_R%             %C_CY%│%C_R%
echo   %C_CY%│%C_R%   %C_GR%[2]%C_R%  192 kbps   %C_GY%Balanced%C_R%                 %C_CY%│%C_R%
echo   %C_CY%│%C_R%   %C_GR%[3]%C_R%  128 kbps   %C_GY%Compact%C_R%                  %C_CY%│%C_R%
echo   %C_CY%│%C_R%   %C_RD%[B]%C_R%  Back                                %C_CY%│%C_R%
echo   %C_CY%│%C_R%                                            %C_CY%│%C_R%
echo   %C_CY%└────────────────────────────────────────────┘%C_R%
echo.
echo   %C_YE%╰─►%C_R% Press %C_GR%1%C_R%, %C_GR%2%C_R%, %C_GR%3%C_R% or %C_RD%B%C_R%
choice /c 123B /n >nul
if errorlevel 4 goto :menu
if errorlevel 3 goto :aq_128
if errorlevel 2 goto :aq_192
set "a_q=0"
set "a_br=320k"
set "q_label=320 kbps"
goto :ask_url
:aq_192
set "a_q=192K"
set "a_br=192k"
set "q_label=192 kbps"
goto :ask_url
:aq_128
set "a_q=128K"
set "a_br=128k"
set "q_label=128 kbps"
goto :ask_url

:: ---------- Video resolution menu ----------
:menu_video
call :banner
echo   %C_CY%┌─ VIDEO RESOLUTION ─────────────────────────┐%C_R%
echo   %C_CY%│%C_R%                                            %C_CY%│%C_R%
echo   %C_CY%│%C_R%   %C_GR%[1]%C_R%  1080p   %C_GY%Full HD%C_R%                     %C_CY%│%C_R%
echo   %C_CY%│%C_R%   %C_GR%[2]%C_R%   720p   %C_GY%HD%C_R%                          %C_CY%│%C_R%
echo   %C_CY%│%C_R%   %C_GR%[3]%C_R%   480p   %C_GY%SD%C_R%                          %C_CY%│%C_R%
echo   %C_CY%│%C_R%   %C_RD%[B]%C_R%  Back                                %C_CY%│%C_R%
echo   %C_CY%│%C_R%                                            %C_CY%│%C_R%
echo   %C_CY%└────────────────────────────────────────────┘%C_R%
echo.
echo   %C_YE%╰─►%C_R% Press %C_GR%1%C_R%, %C_GR%2%C_R%, %C_GR%3%C_R% or %C_RD%B%C_R%
choice /c 123B /n >nul
if errorlevel 4 goto :menu
if errorlevel 3 goto :vr_480
if errorlevel 2 goto :vr_720
set "v_res=1080"
set "q_label=1080p Full HD"
goto :ask_url
:vr_720
set "v_res=720"
set "q_label=720p HD"
goto :ask_url
:vr_480
set "v_res=480"
set "q_label=480p SD"
goto :ask_url

:: =====================================================================
::  URL INPUT
:: =====================================================================
:ask_url
echo.
echo   %C_GY%Mode:%C_R%    %C_WH%!label!%C_R%
echo   %C_GY%Quality:%C_R% %C_WH%!q_label!%C_R%
echo.
set "url="
set /p "url=  %C_YE%╰─►%C_R% Paste YouTube video or playlist URL: "

:: Trim spaces, then validate (delayed expansion keeps & ? = safe)
set "url=!url: =!"
if "!url!"==""  goto :err_empty
if /i not "!url:~0,4!"=="http" goto :err_badurl

:: Detect whether URL belongs to a playlist (?list= or &list=)
set "pl_flag="
set "scope_label="
set "has_pl=0"
if /i not "!url:&list=!"=="!url!" set "has_pl=1"
if /i not "!url:?list=!"=="!url!" set "has_pl=1"
if "!has_pl!"=="0" goto :start_download
:: Pure /playlist? page has no single video to pick -> download playlist directly
if /i not "!url:/playlist?=!"=="!url!" (
    set "pl_flag=--yes-playlist"
    set "scope_label=Whole playlist"
    goto :start_download
)

:ask_playlist
echo.
echo   %C_YE%┌─ PLAYLIST LINK DETECTED ───────────────────┐%C_R%
echo   %C_YE%│%C_R%                                            %C_YE%│%C_R%
echo   %C_YE%│%C_R%   This link is a video inside a playlist.  %C_YE%│%C_R%
echo   %C_YE%│%C_R%                                            %C_YE%│%C_R%
echo   %C_YE%│%C_R%   %C_GR%[1]%C_R%  Only this video  %C_GY%(recommended)%C_R%      %C_YE%│%C_R%
echo   %C_YE%│%C_R%   %C_GR%[2]%C_R%  Whole playlist                      %C_YE%│%C_R%
echo   %C_YE%│%C_R%   %C_RD%[B]%C_R%  Back                                %C_YE%│%C_R%
echo   %C_YE%│%C_R%                                            %C_YE%│%C_R%
echo   %C_YE%└────────────────────────────────────────────┘%C_R%
echo.
echo   %C_YE%╰─►%C_R% Press %C_GR%1%C_R%, %C_GR%2%C_R% or %C_RD%B%C_R%
choice /c 12B /n >nul
if errorlevel 3 goto :menu
if errorlevel 2 goto :pl_whole
set "pl_flag=--no-playlist"
set "scope_label=Only this video"
goto :start_download
:pl_whole
set "pl_flag=--yes-playlist"
set "scope_label=Whole playlist"

:: =====================================================================
::  DOWNLOAD (primary attempt at the requested quality)
:: =====================================================================
:start_download
set "fallback_used=0"
set "enc_ok=0"
set "enc_fail=0"
set "enc_skip=0"
if "!mode!"=="mp3" (set "DEST=%DL_ROOT%\Music") else set "DEST=%DL_ROOT%\Video"
if not exist "!DEST!" mkdir "!DEST!"
echo.
echo   %C_CY%━━━━━━━━━━━━  DOWNLOADING  ━━━━━━━━━━━━%C_R%
echo   %C_GY%Mode:%C_R%    !label!
echo   %C_GY%Quality:%C_R% !q_label!
if defined scope_label echo   %C_GY%Scope:%C_R%   !scope_label!
echo   %C_GY%Link:%C_R%    !url!
echo   %C_GY%Output:%C_R%  !DEST!
echo   %C_GY%Please wait, this may take a moment...%C_R%
echo.
if "!mode!"=="mp3" goto :dl_mp3
goto :dl_mp4

:dl_mp3
set "OUT=%DEST%\%%(title)s.%%(ext)s"
yt-dlp !pl_flag! -f "bestaudio" --extract-audio --audio-format mp3 --audio-quality !a_q! --embed-thumbnail --add-metadata -o "!OUT!" "!url!" <nul
if not errorlevel 1 goto :done_ok
goto :fallback

:dl_mp4
:: NOTE: the next line uses %%v_res%% on purpose (no delayed expansion),
:: otherwise cmd would strip the caret in the vcodec starts-with filter.
set "FMT=bestvideo[height<=%v_res%][ext=mp4][vcodec^=avc1]+bestaudio[ext=m4a]/best[height<=%v_res%][ext=mp4]"
set "OUT=%DEST%\%%(title)s.%%(ext)s"
yt-dlp !pl_flag! -f "!FMT!" --merge-output-format mp4 --embed-thumbnail --add-metadata -o "!OUT!" "!url!" <nul
if not errorlevel 1 goto :done_ok
goto :fallback

:: =====================================================================
::  FALLBACK: best available stream -> .temp_dl -> ffmpeg re-encode
:: =====================================================================
:fallback
set "fallback_used=1"
:: Remove partial leftovers from the failed primary attempt
del /q "!DEST!\*.part" "!DEST!\*.ytdl" >nul 2>nul
echo.
echo   %C_YE%┌─ FALLBACK ─────────────────────────────────┐%C_R%
echo   %C_YE%│%C_R%   %C_YE%►%C_R%  Requested stream not available.       %C_YE%│%C_R%
echo   %C_YE%│%C_R%      Fetching best available stream, then  %C_YE%│%C_R%
echo   %C_YE%│%C_R%      re-encoding it quietly with ffmpeg.   %C_YE%│%C_R%
echo   %C_YE%└────────────────────────────────────────────┘%C_R%
echo.
if exist "!TMPDIR!" rd /s /q "!TMPDIR!"
mkdir "!TMPDIR!"
set "RAW_OUT=%TMPDIR%\%%(title)s.%%(ext)s"
if "!mode!"=="mp3" goto :fb_mp3
goto :fb_mp4

:fb_mp3
yt-dlp !pl_flag! -f "bestaudio/best" --add-metadata --write-thumbnail --convert-thumbnails jpg -o "!RAW_OUT!" "!url!" <nul
goto :fb_encode

:fb_mp4
set "FMT=bv*[height<=%v_res%]+ba/bv*+ba/b"
yt-dlp !pl_flag! -f "!FMT!" --merge-output-format mkv --add-metadata -o "!RAW_OUT!" "!url!" <nul
goto :fb_encode

:fb_encode
echo.
echo   %C_CY%━━━━━━━━━━━━  RE-ENCODING  ━━━━━━━━━━━━%C_R%
echo   %C_GY%Target:%C_R% !q_label!   %C_GY%(ffmpeg, quiet mode)%C_R%
echo.
:: Delayed expansion is turned OFF while walking the file list so titles
:: containing exclamation marks survive; :encode_one re-enables it.
setlocal DisableDelayedExpansion
for %%F in ("%TMPDIR%\*") do (
    set "raw=%%~fF"
    set "base=%%~nF"
    set "fext=%%~xF"
    set "thumb=%%~dpnF.jpg"
    call :encode_one
    if not errorlevel 3 (
        if errorlevel 2 (set /a "enc_skip+=1") else if errorlevel 1 (set /a "enc_fail+=1") else set /a "enc_ok+=1"
    )
)
endlocal & set "enc_ok=%enc_ok%" & set "enc_fail=%enc_fail%" & set "enc_skip=%enc_skip%"

:: Clean up the temp folder
if exist "!TMPDIR!" rd /s /q "!TMPDIR!"
set /a "enc_good=enc_ok+enc_skip"
if "!enc_good!"=="0" goto :failed
goto :done_ok

:: =====================================================================
::  RESULT
:: =====================================================================
:done_ok
echo.
echo   %C_GR%┌─ DONE ─────────────────────────────────────┐%C_R%
echo   %C_GR%│%C_R%   %C_GR%✔%C_R%  Download complete                     %C_GR%│%C_R%
echo   %C_GR%└────────────────────────────────────────────┘%C_R%
echo   %C_GY%Quality:%C_R%  !q_label!
if "!fallback_used!"=="1" echo   %C_GY%Fallback:%C_R% re-encoded %C_GR%!enc_ok!%C_R%  skipped %C_GY%!enc_skip!%C_R%  failed %C_RD%!enc_fail!%C_R%
echo   %C_GY%Saved in:%C_R% %CD%\!DEST!
goto :again

:failed
echo.
echo   %C_RD%┌─ FAILED ───────────────────────────────────┐%C_R%
echo   %C_RD%│%C_R%   %C_RD%✘%C_R%  Download failed                       %C_RD%│%C_R%
echo   %C_RD%└────────────────────────────────────────────┘%C_R%
echo   %C_GY%An error occurred during download or conversion.%C_R%
echo   %C_GY%Check the link, your connection, or update yt-dlp: yt-dlp -U%C_R%

:again
echo.
echo   %C_YE%Download another?%C_R%  %C_GR%[Y]%C_R% Yes   %C_RD%[N]%C_R% Exit
choice /c YN /n >nul
if errorlevel 2 goto :quit
goto :menu

:: ---------- Errors ----------
:err_empty
echo.
echo   %C_RD%[ERROR]%C_R% URL cannot be empty.
goto :retry

:err_badurl
echo.
echo   %C_RD%[ERROR]%C_R% Invalid URL. It must start with http or https.
goto :retry

:retry
echo.
echo   %C_GY%Press any key to go back to the menu...%C_R%
pause >nul
goto :menu

:quit
echo.
echo   %C_CY%Thanks for using TEN-YT-DL. Bye^^!%C_R%
timeout /t 2 >nul
endlocal
exit /b 0

:: =====================================================================
::  SUBROUTINES
:: =====================================================================

:: ---------- Re-encode one temp file (uses vars: raw base fext thumb) ----------
::   exit 0 = encoded, 1 = failed, 2 = skipped (exists), 3 = not a media file
:encode_one
setlocal EnableDelayedExpansion
for %%X in (.jpg .jpeg .png .webp .part .ytdl .json .temp) do if /i "!fext!"=="%%X" exit /b 3
if "!mode!"=="mp3" (set "target=!DEST!\!base!.mp3") else set "target=!DEST!\!base!.mp4"
echo   %C_CY%►%C_R% !base!
if exist "!target!" (
    echo     %C_GY%Already exists in output folder, skipped.%C_R%
    exit /b 2
)
if "!mode!"=="mp3" goto :enc_mp3
ffmpeg -nostdin -hide_banner -loglevel error -stats -y -i "!raw!" -map 0:v:0 -map 0:a:0? -vf "scale=-2:'min(!v_res!,ih)'" -c:v libx264 -preset medium -crf 23 -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart -map_metadata 0 "!target!" <nul
goto :enc_check

:enc_mp3
if exist "!thumb!" goto :enc_mp3_cover
ffmpeg -nostdin -hide_banner -loglevel error -stats -y -i "!raw!" -map 0:a:0 -c:a libmp3lame -b:a !a_br! -map_metadata 0 -id3v2_version 3 "!target!" <nul
goto :enc_check

:enc_mp3_cover
ffmpeg -nostdin -hide_banner -loglevel error -stats -y -i "!raw!" -i "!thumb!" -map 0:a:0 -map 1:0 -c:a libmp3lame -b:a !a_br! -c:v copy -disposition:v:0 attached_pic -metadata:s:v title="Album cover" -metadata:s:v comment="Cover (front)" -map_metadata 0 -id3v2_version 3 "!target!" <nul

:enc_check
if errorlevel 1 (
    if exist "!target!" del /q "!target!" >nul 2>nul
    echo     %C_RD%[FAIL]%C_R% ffmpeg could not convert this file.
    exit /b 1
)
echo     %C_GR%[ OK ]%C_R% Saved as !q_label!
exit /b 0

:: ---------- Dependency check ----------
:check_deps
set "missing=0"
set "miss_list="
call :check_one yt-dlp "yt-dlp" "Downloader core      " miss_ytdlp
call :check_one ffmpeg "ffmpeg" "Merge / convert      " miss_ffmpeg
call :check_one deno   "deno  " "JavaScript runtime   " miss_deno
exit /b

:: %1 = exe name   %2 = padded label   %3 = description   %4 = flag var
:check_one
where %~1 >nul 2>nul
if errorlevel 1 (
    echo   %C_RD%[MISS]%C_R% %~2  %C_GY%%~3%C_R%
    set "%~4=1"
    set /a "missing+=1"
    set "miss_list=!miss_list! %~1"
    exit /b
)
set "%~4=0"
set "where_src=PATH"
if exist "%SCRIPT_DIR%%~1.exe" set "where_src=local folder"
echo   %C_GR%[ OK ]%C_R% %~2  %C_GY%%~3· !where_src!%C_R%
exit /b

:: ---------- winget installer ----------
:install_deps
set "install_tried=1"
echo.
where winget >nul 2>nul
if errorlevel 1 goto :no_winget
echo   %C_CY%━━━━━━━━━━━━  INSTALLING  ━━━━━━━━━━━━%C_R%
if "!miss_ytdlp!"=="1"  call :winget_one yt-dlp.yt-dlp yt-dlp
if "!miss_ffmpeg!"=="1" call :winget_one Gyan.FFmpeg.Essentials ffmpeg
if "!miss_deno!"=="1"   call :winget_one DenoLand.Deno deno
echo.
echo   %C_GY%Refreshing PATH for this session...%C_R%
call :refresh_path
timeout /t 2 >nul
exit /b

:no_winget
echo   %C_RD%┌─ WINGET NOT AVAILABLE ─────────────────────┐%C_R%
echo   %C_RD%│%C_R%                                            %C_RD%│%C_R%
echo   %C_RD%│%C_R%   %C_RD%✘%C_R%  Windows Package Manager not found.    %C_RD%│%C_R%
echo   %C_RD%│%C_R%      Install "App Installer" from the      %C_RD%│%C_R%
echo   %C_RD%│%C_R%      Microsoft Store, or place yt-dlp.exe  %C_RD%│%C_R%
echo   %C_RD%│%C_R%      ffmpeg.exe and deno.exe next to this  %C_RD%│%C_R%
echo   %C_RD%│%C_R%      script, then re-check.                %C_RD%│%C_R%
echo   %C_RD%│%C_R%                                            %C_RD%│%C_R%
echo   %C_RD%└────────────────────────────────────────────┘%C_R%
echo.
echo   %C_GY%Press any key to continue...%C_R%
pause >nul
exit /b

:: %1 = winget package id   %2 = display name
:winget_one
echo.
echo   %C_CY%►%C_R% Installing %C_WH%%~2%C_R%  %C_GY%· winget id: %~1%C_R%
winget install --id %~1 --exact --source winget --silent --disable-interactivity --accept-package-agreements --accept-source-agreements <nul
set "wrc=!errorlevel!"
if "!wrc!"=="0" (
    echo   %C_GR%[ OK ]%C_R% %~2 installed.
) else (
    echo   %C_YE%[WARN]%C_R% winget exited with code !wrc! for %~2. Re-checking anyway...
)
exit /b

:: ---------- Reload PATH from the registry (HKLM + HKCU) ----------
:refresh_path
set "sys_path="
set "usr_path="
for /f "skip=2 tokens=2,*" %%A in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v Path 2^>nul') do set "sys_path=%%B"
for /f "skip=2 tokens=2,*" %%A in ('reg query "HKCU\Environment" /v Path 2^>nul') do set "usr_path=%%B"
if not defined sys_path if not defined usr_path exit /b
:: CALL forces a second expansion pass so REG_EXPAND_SZ entries like %SystemRoot% resolve
call set "PATH=%sys_path%;%usr_path%;%SCRIPT_DIR%"
exit /b

:: ---------- Bootstrap: disable QuickEdit, fix Raster Fonts, relaunch inside same console ----------
:bootstrap
where powershell >nul 2>nul
if errorlevel 1 goto :main_start
powershell -NoProfile -NonInteractive -Command "Add-Type -TypeDefinition 'using System;using System.Diagnostics;using System.Runtime.InteropServices;public static class ConFix{[StructLayout(LayoutKind.Sequential)]public struct C{public short X,Y;}[StructLayout(LayoutKind.Sequential,CharSet=CharSet.Unicode)]public struct F{public uint cbSize,nFont;public C dwFontSize;public int FontFamily,FontWeight;[MarshalAs(UnmanagedType.ByValTStr,SizeConst=32)]public string FaceName;}[DllImport(\"kernel32.dll\",CharSet=CharSet.Unicode)]static extern IntPtr CreateFile(string n,uint a,uint s,IntPtr sa,uint c,uint f,IntPtr t);[DllImport(\"kernel32.dll\")]static extern bool CloseHandle(IntPtr h);[DllImport(\"kernel32.dll\")]static extern bool GetConsoleMode(IntPtr h,out uint m);[DllImport(\"kernel32.dll\")]static extern bool SetConsoleMode(IntPtr h,uint m);[DllImport(\"kernel32.dll\",CharSet=CharSet.Unicode)]static extern bool GetCurrentConsoleFontEx(IntPtr h,bool x,ref F f);[DllImport(\"kernel32.dll\",CharSet=CharSet.Unicode)]static extern bool SetCurrentConsoleFontEx(IntPtr h,bool x,ref F f);public static int Run(){IntPtr hi=CreateFile(\"CONIN$\",0xC0000000u,3u,IntPtr.Zero,3u,0u,IntPtr.Zero);if(hi.ToInt64()>0){uint m;if(GetConsoleMode(hi,out m))SetConsoleMode(hi,(m&~80u)|128u);CloseHandle(hi);}IntPtr ho=CreateFile(\"CONOUT$\",0xC0000000u,3u,IntPtr.Zero,3u,0u,IntPtr.Zero);if(ho.ToInt64()>0){F f=new F{cbSize=(uint)Marshal.SizeOf(typeof(F))};if(GetCurrentConsoleFontEx(ho,false,ref f)&&(f.FontFamily&4)==0){f.nFont=0;f.FontFamily=54;f.FontWeight=400;f.FaceName=\"Consolas\";f.dwFontSize.X=0;if(f.dwFontSize.Y<16)f.dwFontSize.Y=16;SetCurrentConsoleFontEx(ho,false,ref f);}CloseHandle(ho);}Console.CancelKeyPress+=delegate(object s,ConsoleCancelEventArgs e){e.Cancel=true;};string q=\"\"+(char)34;var p=Process.Start(new ProcessStartInfo(\"cmd.exe\",\"/d /c \"+q+q+Environment.GetEnvironmentVariable(\"_TEN_SELF\")+q+q){UseShellExecute=false});p.WaitForExit();return p.ExitCode;}}';exit [ConFix]::Run()"
exit /b %errorlevel%

:: ---------- Banner (subroutine) ----------
:banner
cls
echo.
echo  %ESC%[38;5;135m████████╗███████╗███╗   ██╗       ██╗   ██╗████████╗       ██████╗ ██╗%C_R%
echo  %ESC%[38;5;99m╚══██╔══╝██╔════╝████╗  ██║       ╚██╗ ██╔╝╚══██╔══╝       ██╔══██╗██║%C_R%
echo  %ESC%[38;5;63m   ██║   █████╗  ██╔██╗ ██║█████╗  ╚████╔╝    ██║   █████╗ ██║  ██║██║%C_R%
echo  %ESC%[38;5;33m   ██║   ██╔══╝  ██║╚██╗██║╚════╝   ╚██╔╝     ██║   ╚════╝ ██║  ██║██║%C_R%
echo  %ESC%[38;5;39m   ██║   ███████╗██║ ╚████║          ██║      ██║          ██████╔╝███████╗%C_R%
echo  %ESC%[38;5;51m   ╚═╝   ╚══════╝╚═╝  ╚═══╝          ╚═╝      ╚═╝          ╚═════╝ ╚══════╝%C_R%
echo  %ESC%[38;5;135m━━━━━━━━━━━━%ESC%[38;5;99m━━━━━━━━━━━━%ESC%[38;5;63m━━━━━━━━━━━━%ESC%[38;5;33m━━━━━━━━━━━━%ESC%[38;5;39m━━━━━━━━━━━━%ESC%[38;5;51m━━━━━━━━━━━━%C_R%
echo   %C_GY%YouTube Downloader  ·  MP3 / MP4  ·  yt-dlp + ffmpeg + deno%C_R%
echo.
exit /b
