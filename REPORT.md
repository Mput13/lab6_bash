# Отчет

## Что сделано

Реализован Bash-скрипт для рекурсивного обхода каталога и перекодировки всех текстовых файлов в указанную кодировку.

Добавлены:

- основной скрипт `recode_texts.sh`;
- тесты `tests/run_tests.sh`;
- benchmark `benchmark.sh`;
- результаты benchmark в `BENCHMARK.md`.

## Как запустить

```bash
./recode_texts.sh DIRECTORY FROM_ENCODING TO_ENCODING
```

Пример:

```bash
./recode_texts.sh ./data WINDOWS-1251 UTF-8
```

## Как запустить тесты

```bash
bash tests/run_tests.sh
```

## Как запустить benchmark

```bash
bash benchmark.sh
```
