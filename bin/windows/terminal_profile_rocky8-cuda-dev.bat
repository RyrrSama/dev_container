@echo off
setlocal

set "SCRIPT_DIR=%~dp0"
pushd "%SCRIPT_DIR%\..\.." >nul

docker compose -f compose\base.yml -f compose\dev.override.yml -f compose\dev.volumes.yml -f compose\cuda.dev.yml -f compose\rocky8.cuda.dev.yml run --rm app %*

popd >nul
endlocal

