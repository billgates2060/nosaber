# 🚀 Comandos Rápidos - NoSaber

## ⚡ Execute estes comandos na ordem:

### 1. Configurar Android SDK (PowerShell como Administrador)
```powershell
# Configurar variáveis de ambiente
[Environment]::SetEnvironmentVariable("ANDROID_HOME", "C:\android\Sdk", "User")
[Environment]::SetEnvironmentVariable("ANDROID_SDK_ROOT", "C:\android\Sdk", "User")

# Adicionar ao PATH
$currentPath = [Environment]::GetEnvironmentVariable("PATH", "User")
$currentPath += ";C:\android\Sdk\platform-tools;C:\android\Sdk\tools"
[Environment]::SetEnvironmentVariable("PATH", $currentPath, "User")

# Reiniciar ADB
C:\android\Sdk\platform-tools\adb.exe kill-server
C:\android\Sdk\platform-tools\adb.exe start-server
```

### 2. Executar Backend (Terminal 1)
```powershell
cd nosaber-backend
npm install
npm run dev
```

### 3. Executar Flutter (Terminal 2)
```powershell
cd nosaber
flutter pub get
flutter run -d chrome
```

## 🎯 URLs de Acesso
- **Flutter Web**: http://localhost:8080
- **Backend API**: http://localhost:3000
- **Health Check**: http://localhost:3000/api/health

## 🔧 Comandos de Verificação
```powershell
# Verificar se tudo está funcionando
flutter doctor
node --version
npm --version

# Verificar dispositivos Android
C:\android\Sdk\platform-tools\adb.exe devices
```

## 💡 Dicas Importantes
1. **Feche e reabra o terminal** após configurar as variáveis de ambiente
2. **Execute o backend primeiro** (Terminal 1)
3. **Execute o Flutter depois** (Terminal 2)
4. **Use Chrome** para Flutter web se não tiver dispositivo Android
