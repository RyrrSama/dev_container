@echo off
setlocal

set "SCRIPT_DIR=%~dp0"
pushd "%SCRIPT_DIR%\..\.." >nul

docker compose -f compose\base.yml -f compose\volumes.yml -f compose\cuda.runtime.yml -f compose\rocky8.cuda.runtime.yml run --rm app %*

popd >nul
endlocal

