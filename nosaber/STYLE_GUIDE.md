# 🎨 Guia de Estilo - NoSaber

## 📋 Índice
1. [Visão Geral](#visão-geral)
2. [Paleta de Cores](#paleta-de-cores)
3. [Tipografia](#tipografia)
4. [Espaçamentos](#espaçamentos)
5. [Componentes](#componentes)
6. [Ícones](#ícones)
7. [Animações](#animações)
8. [Acessibilidade](#acessibilidade)

## 🎯 Visão Geral

O NoSaber segue os princípios do **Material Design 3** com adaptações para uma experiência educacional moderna e acessível. O design prioriza clareza, funcionalidade e consistência visual.

### Princípios de Design
- **Simplicidade**: Interface limpa e intuitiva
- **Consistência**: Padrões visuais uniformes
- **Acessibilidade**: Inclusivo para todos os usuários
- **Responsividade**: Adaptável a diferentes dispositivos
- **Performance**: Otimizado para dispositivos de baixo custo

## 🎨 Paleta de Cores

### Cores Primárias
```dart
// Azul Principal
static const Color primaryBlue = Color(0xFF1E3A8A);

// Laranja Secundário
static const Color primaryOrange = Color(0xFFF97316);

// Azul Secundário
static const Color secondaryBlue = Color(0xFF3B82F6);
```

### Cores de Status
```dart
// Sucesso
static const Color successGreen = Color(0xFF10B981);

// Aviso
static const Color warningYellow = Color(0xFFF59E0B);

// Erro
static const Color errorRed = Color(0xFFEF4444);

// Informação
static const Color infoBlue = Color(0xFF3B82F6);
```

### Cores Neutras (Tema Claro)
```dart
// Fundo
static const Color lightBackground = Color(0xFFF8FAFC);
static const Color lightSurface = Color(0xFFFFFFFF);
static const Color lightCard = Color(0xFFFFFFFF);

// Texto
static const Color textPrimary = Color(0xFF1E293B);
static const Color textSecondary = Color(0xFF64748B);
static const Color textTertiary = Color(0xFF94A3B8);
```

### Cores Neutras (Tema Escuro)
```dart
// Fundo
static const Color darkBackground = Color(0xFF0F172A);
static const Color darkSurface = Color(0xFF1E293B);
static const Color darkCard = Color(0xFF334155);

// Texto
static const Color textPrimaryDark = Color(0xFFF1F5F9);
static const Color textSecondaryDark = Color(0xFFCBD5E1);
static const Color textTertiaryDark = Color(0xFF94A3B8);
```

### Uso das Cores
- **Primária**: Botões principais, links, elementos de destaque
- **Secundária**: Botões de ação secundária, FAB, acentos
- **Sucesso**: Confirmações, estados positivos
- **Aviso**: Alertas, estados de atenção
- **Erro**: Mensagens de erro, estados negativos
- **Neutras**: Textos, fundos, bordas

## 📝 Tipografia

### Fonte Principal
- **Família**: Inter (Google Fonts)
- **Fallback**: Roboto, sans-serif
- **Características**: Legível, moderna, suporte completo a caracteres

### Hierarquia Tipográfica

#### Display (32px)
```dart
displayLarge: GoogleFonts.inter(
  fontSize: 32,
  fontWeight: FontWeight.bold,
  height: 1.2,
)
```
**Uso**: Títulos principais de seções

#### Headline (24px)
```dart
headlineSmall: GoogleFonts.inter(
  fontSize: 24,
  fontWeight: FontWeight.bold,
  height: 1.3,
)
```
**Uso**: Títulos de cards, seções importantes

#### Title (16px)
```dart
titleLarge: GoogleFonts.inter(
  fontSize: 16,
  fontWeight: FontWeight.w600,
  height: 1.4,
)
```
**Uso**: Títulos de listas, labels importantes

#### Body (14px)
```dart
bodyMedium: GoogleFonts.inter(
  fontSize: 14,
  fontWeight: FontWeight.normal,
  height: 1.5,
)
```
**Uso**: Texto principal, descrições

#### Label (12px)
```dart
labelMedium: GoogleFonts.inter(
  fontSize: 12,
  fontWeight: FontWeight.w500,
  height: 1.4,
)
```
**Uso**: Labels, metadados, informações secundárias

### Pesos de Fonte
- **Normal (400)**: Texto corrido
- **Medium (500)**: Labels, informações importantes
- **SemiBold (600)**: Títulos, elementos de destaque
- **Bold (700)**: Títulos principais, ênfase forte

## 📏 Espaçamentos

### Sistema de Grid
- **Base**: 8px
- **Múltiplos**: 4px, 8px, 12px, 16px, 24px, 32px, 48px, 64px

### Espaçamentos Padrão
```dart
// Padding interno de cards
const EdgeInsets.all(16)

// Margem entre elementos
const EdgeInsets.symmetric(vertical: 8)

// Espaçamento entre seções
const EdgeInsets.symmetric(vertical: 24)

// Padding de telas
const EdgeInsets.all(16)
```

### Breakpoints
- **Mobile**: < 600px
- **Tablet**: 600px - 1024px
- **Desktop**: > 1024px

## 🧩 Componentes

### Cards
```dart
// Raio de borda
BorderRadius.circular(16)

// Elevação
elevation: 2

// Sombra
BoxShadow(
  color: Colors.black.withOpacity(0.1),
  blurRadius: 8,
  offset: Offset(0, 2),
)
```

### Botões

#### Botão Primário
```dart
// Raio de borda
BorderRadius.circular(12)

// Padding
EdgeInsets.symmetric(horizontal: 24, vertical: 16)

// Altura mínima
48px
```

#### Botão Secundário
```dart
// Estilo outlined
BorderSide(color: primaryColor, width: 1.5)

// Mesmo padding do primário
```

#### Botão de Texto
```dart
// Raio menor
BorderRadius.circular(8)

// Padding reduzido
EdgeInsets.symmetric(horizontal: 16, vertical: 12)
```

### Inputs
```dart
// Raio de borda
BorderRadius.circular(12)

// Padding interno
EdgeInsets.symmetric(horizontal: 16, vertical: 16)

// Altura mínima
56px
```

### Chips
```dart
// Raio de borda
BorderRadius.circular(20)

// Padding
EdgeInsets.symmetric(horizontal: 12, vertical: 8)
```

## 🔍 Ícones

### Biblioteca
- **Material Icons**: Ícones padrão do Material Design
- **Tamanhos**: 16px, 20px, 24px, 32px, 48px

### Tamanhos por Contexto
- **16px**: Ícones inline, labels
- **20px**: Botões pequenos, navegação
- **24px**: Botões padrão, ações principais
- **32px**: Cards, elementos de destaque
- **48px**: Avatars, elementos grandes

### Ícones Específicos do App
```dart
// Navegação
Icons.home
Icons.search
Icons.settings

// Ações
Icons.add
Icons.edit
Icons.delete
Icons.favorite
Icons.comment

// Status
Icons.wifi
Icons.wifi_off
Icons.sync
Icons.check_circle
Icons.error

// Arquivos
Icons.picture_as_pdf
Icons.image
Icons.video_file
Icons.audio_file
Icons.insert_drive_file
```

## ✨ Animações

### Durações
- **Rápida**: 150ms - Micro-interações
- **Padrão**: 300ms - Transições normais
- **Lenta**: 500ms - Transições de tela

### Curvas
- **Ease In Out**: Transições suaves
- **Ease Out**: Elementos que aparecem
- **Ease In**: Elementos que desaparecem

### Animações Específicas
```dart
// Fade in
FadeTransition(
  opacity: animation,
  child: widget,
)

// Slide up
SlideTransition(
  position: Tween<Offset>(
    begin: Offset(0, 1),
    end: Offset.zero,
  ).animate(animation),
  child: widget,
)

// Scale
ScaleTransition(
  scale: animation,
  child: widget,
)
```

### Micro-interações
- **Botões**: Escala 0.95 ao pressionar
- **Cards**: Elevação ao hover (web)
- **Loading**: Rotação contínua
- **Pull to Refresh**: Indicador de progresso

## ♿ Acessibilidade

### Contraste
- **Texto Normal**: Mínimo 4.5:1
- **Texto Grande**: Mínimo 3:1
- **Elementos de Interface**: Mínimo 3:1

### Tamanhos de Toque
- **Mínimo**: 48x48px
- **Recomendado**: 56x56px
- **Espaçamento**: Mínimo 8px entre elementos

### Semântica
```dart
// Widgets semânticos
Semantics(
  label: 'Botão para adicionar conteúdo',
  hint: 'Toque para criar novo conteúdo',
  child: FloatingActionButton(...),
)

// Navegação por teclado
Focus(
  child: TextField(...),
)
```

### Leitores de Tela
- **Labels descritivos**: Sempre fornecer contexto
- **Estados**: Indicar mudanças de estado
- **Navegação**: Estrutura lógica de elementos

## 📱 Responsividade

### Layout Adaptativo
```dart
// Breakpoints
if (MediaQuery.of(context).size.width < 600) {
  // Layout mobile
} else if (MediaQuery.of(context).size.width < 1024) {
  // Layout tablet
} else {
  // Layout desktop
}
```

### Densidade Visual
```dart
// Adaptar ao dispositivo
VisualDensity.adaptivePlatformDensity
```

### Orientação
- **Retrato**: Layout principal
- **Paisagem**: Adaptações específicas quando necessário

## 🎯 Estados de Interface

### Estados de Botões
- **Normal**: Cor primária, elevação padrão
- **Hover**: Elevação aumentada (web)
- **Pressionado**: Escala reduzida, elevação menor
- **Desabilitado**: Opacidade 0.38, sem interação
- **Loading**: Indicador de progresso

### Estados de Inputs
- **Normal**: Borda sutil
- **Focado**: Borda primária, elevação
- **Erro**: Borda vermelha, mensagem de erro
- **Sucesso**: Borda verde, ícone de confirmação

### Estados de Loading
- **Circular**: Para ações específicas
- **Linear**: Para progresso de download
- **Skeleton**: Para carregamento de conteúdo
- **Shimmer**: Para listas e cards

## 📋 Checklist de Design

### ✅ Consistência
- [ ] Cores seguem a paleta definida
- [ ] Tipografia usa a hierarquia correta
- [ ] Espaçamentos seguem o sistema de grid
- [ ] Componentes seguem os padrões

### ✅ Acessibilidade
- [ ] Contraste adequado em todos os elementos
- [ ] Tamanhos de toque apropriados
- [ ] Labels semânticos para leitores de tela
- [ ] Navegação por teclado funcional

### ✅ Performance
- [ ] Animações suaves (60fps)
- [ ] Carregamento otimizado
- [ ] Imagens comprimidas
- [ ] Código limpo e eficiente

### ✅ Responsividade
- [ ] Funciona em diferentes tamanhos de tela
- [ ] Adapta-se a orientações
- [ ] Densidade visual apropriada
- [ ] Navegação intuitiva

---

**Última atualização**: Janeiro 2025
**Versão**: 1.0.0
