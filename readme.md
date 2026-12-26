# NixOS Package for WeChat Desktop

[Русский](#русский) | [English](#english)

---

## Русский

Неофициальный Nix-пакет для [WeChat 4.x](https://linux.weixin.qq.com/) (`x86_64-linux`), собранный из официального AppImage. Позволяет встроить клиент в конфигурацию NixOS как нативный пакет без ручной установки через `pkexec` и без проблем с отображением интерфейса на неанглоязычных локалях.

### ✨ Особенности пакета

* **Запуск без `pkexec` и установки в `/opt`:** пакет на этапе сборки распаковывает `wechat-payload.tar` из официального AppImage напрямую в `/nix/store` и запускает клиент в изолированном `buildFHSEnv` со всеми необходимыми библиотеками (`libgbm`, `xkeyboard-config`, Qt/Chromium зависимости).
* **Исправление невидимых иконок и кнопок:** обёртка автоматически сбрасывает `LC_ALL` и выставляет `LC_NUMERIC=C` + `LANG=en_US.UTF-8`. Это исправляет баг WeChat 4.x на локалях с десятичной запятой (например, `ru_RU.UTF-8`, `de_DE.UTF-8`), из-за которого в интерфейсе пропадают SVG-иконки, аватарки, пузыри сообщений и кнопки окна.
* **Интеграция с рабочим столом:** готовый `.desktop`-файл и иконка приложения.
* **Автообновление с учётом тихих перезаливок:** GitHub Actions проверяет SHA256-хеш официального файла на CDN Tencent каждые 6 часов и автоматически обновляет `package.nix`, даже если Tencent обновила сборку без смены версии.

> **Примечание:** Tencent раздаёт AppImage по статической ссылке без номера версии. Если при сборке возникла ошибка несовпадения хеша (`hash mismatch`), значит Tencent только что перезалила файл на сервере — обновите `flake.lock` после ближайшего прогона GitHub Actions.

### ⚠️ Дисклеймер / Отказ от ответственности

* **Я НЕ являюсь создателем или разработчиком WeChat.**
* Данный репозиторий содержит **исключительно код сборки (рецепт) пакета** для операционной системы NixOS и не распространяет бинарные файлы Tencent.
* Все права на оригинальный продукт, торговые марки и интеллектуальную собственность принадлежат их законным владельцам (Tencent).
* Продукт распространяется «как есть», используйте на свой страх и риск.

---

### 🚀 Установка

#### Вариант 1.1: Прямое использование через Flakes

Добавьте репозиторий в `inputs` вашего `flake.nix`:

```nix
inputs = {
  wechat = {
    url = "github:Damima3369/WeChat";
    inputs.nixpkgs.follows = "nixpkgs";
  };
};
```

И подключите пакет напрямую в `configuration.nix`:

```nix
environment.systemPackages = [
  inputs.wechat.packages.${pkgs.stdenv.hostPlatform.system}.default
];
```

#### Вариант 1.2: Подключение через Overlay (Рекомендуемый)

Добавьте репозиторий в `inputs` вашего `flake.nix`:

```nix
inputs = {
  wechat = {
    url = "github:Damima3369/WeChat";
    inputs.nixpkgs.follows = "nixpkgs";
  };
};
```

Подключите оверлей в `outputs` вашего `flake.nix` (он переопределит `pkgs.wechat`):

```nix
outputs = { self, nixpkgs, wechat, ... }@inputs: {
  nixosConfigurations.your-hostname = nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      ./configuration.nix
      {
        nixpkgs.overlays = [ wechat.overlays.default ];
      }
    ];
  };
};
```

После этого добавьте пакет в `configuration.nix`:

```nix
environment.systemPackages = with pkgs; [
  wechat
];
```

#### Вариант 2: Без Flakes (Классический NixOS)

Добавьте следующий импорт прямо в список пакетов вашего `configuration.nix`:

```nix
environment.systemPackages = [
  (import (builtins.fetchGit {
    url = "[https://github.com/Damima3369/WeChat.git](https://github.com/Damima3369/WeChat.git)";
    ref = "main";
  }) { inherit pkgs; })
];
```

### ⚡ Быстрый запуск без установки

Попробовать клиент без добавления в систему:

```bash
nix run github:Damima3369/WeChat
```

---

## English

Unofficial Nix package for [WeChat 4.x](https://linux.weixin.qq.com/) (`x86_64-linux`), built directly from the official AppImage. Allows clean integration into your NixOS configuration without running Tencent's `pkexec` installer and fixes missing UI icons on non-English locales.

### ✨ Features

* **No `pkexec` or `/opt` installation:** extracts `wechat-payload.tar` from the official AppImage straight into `/nix/store` at build time and runs the client inside `buildFHSEnv` with all required Qt/Chromium runtime libraries (`libgbm`, `xkeyboard-config`, etc.).
* **Invisible icons & buttons fix:** the wrapper unsets `LC_ALL` and sets `LC_NUMERIC=C` alongside `LANG=en_US.UTF-8`. This resolves the WeChat 4.x SVG/Qt parsing bug on locales that use a decimal comma (such as `ru_RU.UTF-8`, `de_DE.UTF-8`), where icons, avatars, message bubbles, and window buttons disappear.
* **Desktop integration:** includes a `.desktop` entry and application icon.
* **Automated updates & silent re-upload tracking:** GitHub Actions checks the SHA256 hash of Tencent's official AppImage every 6 hours and automatically updates `package.nix`, even when Tencent silently replaces the file without bumping the version.

> **Note:** Tencent distributes the AppImage via an unversioned static URL. If you hit a `hash mismatch` during a build, Tencent has likely just re-uploaded the file — update your `flake.lock` after the next scheduled GitHub Actions run.

### ⚠️ Disclaimer

* **I am NOT the creator or developer of WeChat.**
* This repository contains **only the packaging code (derivation)** for the NixOS operating system and does not redistribute any Tencent binaries.
* All rights, trademarks, and intellectual property belong to their respective owners (Tencent).
* This package is provided "as is", use it at your own risk.

---

### 🚀 Installation

#### Option 1.1: Direct Usage via Flakes

Add this repository to `inputs` in your `flake.nix`:

```nix
inputs = {
  wechat = {
    url = "github:Damima3369/WeChat";
    inputs.nixpkgs.follows = "nixpkgs";
  };
};
```

Then add the package directly inside your `configuration.nix`:

```nix
environment.systemPackages = [
  inputs.wechat.packages.${pkgs.stdenv.hostPlatform.system}.default
];
```

#### Option 1.2: Clean Setup via Overlay (Recommended)

Add this repository to `inputs` in your `flake.nix`:

```nix
inputs = {
  wechat = {
    url = "github:Damima3369/WeChat";
    inputs.nixpkgs.follows = "nixpkgs";
  };
};
```

Pass the overlay inside `outputs` of your `flake.nix` (this overrides `pkgs.wechat`):

```nix
outputs = { self, nixpkgs, wechat, ... }@inputs: {
  nixosConfigurations.your-hostname = nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      ./configuration.nix
      {
        nixpkgs.overlays = [ wechat.overlays.default ];
      }
    ];
  };
};
```

Now add `wechat` in `configuration.nix`:

```nix
environment.systemPackages = with pkgs; [
  wechat
];
```

#### Option 2: Legacy / Non-Flakes

Add this import directly to the package list in your `configuration.nix`:

```nix
environment.systemPackages = [
  (import (builtins.fetchGit {
    url = "[https://github.com/Damima3369/WeChat.git](https://github.com/Damima3369/WeChat.git)";
    ref = "main";
  }) { inherit pkgs; })
];
```

### ⚡ Try Without Installing

Test the client on the fly without adding it to your system configuration:

```bash
nix run github:Damima3369/WeChat
```
