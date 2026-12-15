@echo off
rem Zwischendurch: fertiges Feature committen, Rolfs Stand holen, alles hochladen.
rem Der Ablauf steht in einem Klammerblock: cmd liest ihn komplett ein, bevor er
rem startet. So stoert es nicht, wenn "git pull" dieses Skript selbst aktualisiert.
(
  git switch develop
  if errorlevel 1 goto :fehler_switch

  rem Offener Merge mit ungeloesten Konflikten? Dann nicht einfach alles adden.
  git ls-files -u | findstr . >nul
  if not errorlevel 1 goto :fehler_merge

  git add .

  rem Konfliktmarker im gestagten Stand? (git grep liefert 0, wenn etwas gefunden wurde)
  git grep --cached -q -I -E "^(<<<<<<<|>>>>>>>) "
  if not errorlevel 1 goto :fehler_marker

  git commit -m "Feature fertig %date%"

  rem Rolfs Stand holen, falls er develop schon aktualisiert hat - sonst wird der Push abgelehnt.
  git pull --no-edit --no-rebase origin develop
  if errorlevel 1 goto :fehler_pull

  git push origin develop
  if errorlevel 1 goto :fehler_push

  echo.
  echo Erledigt! Dein Stand ist auf dem Server.
  pause
  exit /b 0
)

:fehler_switch
echo.
echo ACHTUNG: Konnte nicht auf develop wechseln - siehe Meldung oben.
echo Es wurde NICHTS gesichert. Bitte Rolf Bescheid geben.
pause
exit /b 1

:fehler_merge
echo.
echo ACHTUNG: Es laeuft ein Merge mit ungeloesten Konflikten in:
git diff --name-only --diff-filter=U
echo.
echo Es wurde NICHTS committet und NICHTS gepusht. Bitte Rolf Bescheid geben.
pause
exit /b 1

:fehler_marker
echo.
echo ACHTUNG: In folgenden Dateien stehen Konfliktmarker:
git grep --cached -l -I -E "^(<<<<<<<|>>>>>>>) "
echo.
echo Es wurde NICHTS committet und NICHTS gepusht. Bitte Rolf Bescheid geben.
pause
exit /b 1

:fehler_pull
echo.
echo ACHTUNG: Commit ist lokal gespeichert, aber das Holen vom Server hat NICHT geklappt.
echo Siehe Meldung oben. Ein eventuell begonnener Merge wird abgebrochen.
git merge --abort 2>nul
echo Es wurde NICHTS gepusht. Bitte Rolf Bescheid geben.
pause
exit /b 1

:fehler_push
echo.
echo ACHTUNG: Commit ist lokal gespeichert, aber der Push zum Server hat NICHT geklappt.
echo Siehe Meldung oben. Bitte Rolf Bescheid geben.
pause
exit /b 1
