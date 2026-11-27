@echo off
cd /d "%~dp0"
echo =====================================
echo         MINDSET - ENEM MVP
echo =====================================
if not exist package.json (
  echo ERRO: package.json nao foi encontrado nesta pasta.
  echo Abra a pasta correta chamada Mindset, que contem package.json.
  pause
  exit /b 1
)
if not exist node_modules (
  echo Instalando dependencias pela primeira vez...
  call npm install
  if errorlevel 1 (
    echo A instalacao falhou. Confira a internet e a versao do Node.js.
    pause
    exit /b 1
  )
)
call npm run dev
pause
