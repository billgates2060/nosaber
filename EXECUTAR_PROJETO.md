# 🚀 Como Executar o Projeto NoSaber

## ⚡ Execução Rápida

### 1. Configurar Ambiente (Execute uma vez)

```powershell
# Execute como Administrador
.\configurar_ambiente.ps1
```

### 2. Executar Backend (Terminal 1)

```powershell
cd nosaber-backend
npm run dev
```

### 3. Executar Flutter (Terminal 2)

```powershell
cd nosaber
flutter run -d chrome
```

## 🛠️ Solução de Problemas

### Problema: ADB não encontrado
```powershell
# Verificar se existe
Test-Path "C:\android\Sdk\platform-tools\adb.exe"

# Se não existir, instalar Android Studio e Platform-Tools
```

### Problema: Flutter não encontra dispositivos
```powershell
# Listar dispositivos
adb devices

# Se não aparecer nada, conectar dispositivo ou iniciar emulador
```

### Problema: Node.js não inicia
```powershell
# Verificar se está no diretório correto
cd nosaber-backend

# Instalar dependências
npm install

# Executar
npm run dev
```

## 🎯 Opções de Execução

### Flutter
- **Web**: `flutter run -d chrome` (mais fácil)
- **Android**: `flutter run` (precisa de dispositivo/emulador)
- **iOS**: `flutter run` (apenas no macOS)

### Backend
- **Desenvolvimento**: `npm run dev`
- **Produção**: `npm start`
- **Docker**: `docker-compose up -d`

## 📱 URLs de Acesso

- **Flutter Web**: http://localhost:8080
- **Backend API**: http://localhost:3000
- **Health Check**: http://localhost:3000/api/health

## 🔧 Comandos Úteis

```powershell
# Verificar status
flutter doctor
node --version
npm --version

# Limpar cache
flutter clean
npm cache clean --force

# Reinstalar dependências
flutter pub get
npm install
```

---

**💡 Dica**: Se tiver problemas, execute o script `configurar_ambiente.ps1` como Administrador!
