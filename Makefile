# ============================================================
#  Jobbank — Makefile
#  Ishlatish: make <command>    |   Ro'yxat: make help
#  FVM ishlatsangiz: make run FLUTTER="fvm flutter" DART="fvm dart"
# ============================================================

FLUTTER ?= flutter
DART    ?= dart

# Lokalizatsiya (easy_localization) sozlamalari
L10N_SRC ?= assets/translations
L10N_OUT ?= lib/core/constants

.DEFAULT_GOAL := help
.PHONY: help get clean upgrade outdated \
        gen watch gen-clean rebuild \
        l10n icons \
        format format-check analyze fix test coverage check \
        run run-release run-profile devices \
        apk apk-split appbundle ipa ios-build \
        pod-install pod-clean reset

## —— Yordam ————————————————————————————————————————————————
help: ## Barcha commandlar ro'yxati
	@grep -E '^[a-zA-Z0-9_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}'

## —— Paketlar ——————————————————————————————————————————————
get: ## Paketlarni o'rnatish (pub get)
	$(FLUTTER) pub get

clean: ## build/ va .dart_tool/ ni tozalab, paketlarni qayta o'rnatish
	$(FLUTTER) clean
	$(FLUTTER) pub get
	cd ios && pod install --verbose
	cd ..

upgrade: ## Paketlarni pubspec chegarasida yangilash
	$(FLUTTER) pub upgrade

outdated: ## Eskirgan paketlarni ko'rsatish
	$(FLUTTER) pub outdated

## —— Kod generatsiya (injectable, freezed, json, flutter_gen) ——
gen: ## build_runner build (konfliktlarni o'chirib)
	$(DART) run build_runner build --delete-conflicting-outputs

watch: ## build_runner watch — o'zgarishda avtomatik generatsiya
	$(DART) run build_runner watch --delete-conflicting-outputs

gen-clean: ## build_runner cache'ini tozalash
	$(DART) run build_runner clean

rebuild: gen-clean gen ## Cache tozalab, qaytadan generatsiya

## —— Resurslar ————————————————————————————————————————————
l10n: ## easy_localization: LocaleKeys generatsiya
	$(DART) run easy_localization:generate -S $(L10N_SRC) -O $(L10N_OUT) -o locale_keys.g.dart -f keys

icons: ## flutter_launcher_icons bilan ilova ikonkasini yaratish
	$(DART) run flutter_launcher_icons

## —— Sifat ———————————————————————————————————————————————
format: ## Kodni formatlash
	$(DART) format lib test

format-check: ## Format tekshiruvi (CI uchun, o'zgartirmaydi)
	$(DART) format --output=none --set-exit-if-changed lib test

analyze: ## Statik tahlil
	$(FLUTTER) analyze

fix: ## dart fix — avtomatik tuzatishlar (deprecated API va h.k.)
	$(DART) fix --apply

test: ## Testlarni ishga tushirish
	$(FLUTTER) test

coverage: ## Testlar + coverage (coverage/lcov.info)
	$(FLUTTER) test --coverage

check: format-check analyze test ## Commitdan oldin: format + analyze + test

## —— Ishga tushirish ————————————————————————————————————————
devices: ## Ulangan qurilmalar
	$(FLUTTER) devices

run: ## Debug rejimda ishga tushirish
	$(FLUTTER) run

run-profile: ## Profile rejim (performance tekshirish)
	$(FLUTTER) run --profile

run-release: ## Release rejimda ishga tushirish
	$(FLUTTER) run --release

## —— Build: Android —————————————————————————————————————————
apk: ## Release APK
	$(FLUTTER) build apk --release

apk-split: ## ABI bo'yicha bo'lingan APK'lar (hajmi kichikroq)
	$(FLUTTER) build apk --release --split-per-abi

appbundle: ## Play Market uchun AAB
	$(FLUTTER) build appbundle --release

## —— Build: iOS ———————————————————————————————————————————————
ios-build: ## iOS release build (imzosiz)
	$(FLUTTER) build ios --release --no-codesign

ipa: ## App Store uchun IPA
	$(FLUTTER) build ipa --release

pod-install: ## CocoaPods o'rnatish
	cd ios && pod install --repo-update

pod-clean: ## Pods, Podfile.lock ni o'chirib qayta o'rnatish
	cd ios && rm -rf Pods Podfile.lock && pod install --repo-update

## —— To'liq tiklash —————————————————————————————————————————
reset: clean gen ## clean + pub get + generatsiya
