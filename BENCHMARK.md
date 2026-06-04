# Benchmark

Дата запуска: 2026-06-04.

## Платформа

- OS: Darwin 25.3.0, arm64
- Устройство: MacBook Pro, Model Identifier Mac16,1
- CPU: Apple M4, 10 cores (4 Performance + 6 Efficiency)
- RAM: 16 GB

## Методика

Команда:

```bash
bash benchmark.sh
```

Набор данных:

- 500 текстовых файлов;
- 200 строк в каждом текстовом файле;
- 1 бинарный файл для проверки пропуска;
- исходная кодировка текстов: `WINDOWS-1251`;
- целевая кодировка: `UTF-8`.

## Результат

```text
real 3.65
user 1.03
sys  1.68
```
