# ML Project — Прогнозирование психоакустического валенса музыкальных треков

**Студент:** Сафронова Анфиса Алексеевна

**Группа:** БИВ231


## Оглавление

1. [Описание задачи](#описание-задачи)
2. [Структура репозитория](#структура-репозитория)
3. [Запуск](#запуск)
4. [Данные](#данные)
5. [Результаты](#результаты)
6. [Линтер](#линтер)
7. [Отчёт](#отчёт)


## Описание задачи

**Задача:** Регрессия — предсказание целевой переменной `valence` (непрерывная [0.0, 1.0], отражающая эмоциональную позитивность трека).

**Датасет:** [30000 Spotify Songs](https://www.kaggle.com/datasets/joebeachcapital/30000-spotify-songs) — 32 833 треков с аудио-характеристиками из Spotify Audio Analysis API.

**Целевая переменная:** `valence` — музыкальное настроение (0 = грустный/тёмный, 1 = весёлый/позитивный).

**Основная метрика:** R² (коэффициент детерминации). Дополнительно: MAE, RMSE.


## Структура репозитория

```
.
├── data
│   ├── processed/              # Масштабированные train/val/test splits, артефакты
│   └── raw/                    # Исходный spotify_songs.csv и spotify_10k.csv
├── models/                     # Сохранённые модели (.pkl)
├── notebooks
│   ├── 01_eda.ipynb            # Разведочный анализ данных
│   ├── 02_baseline.ipynb       # Baseline (Linear Regression)
│   └── 03_experiments.ipynb    # Эксперименты: 5+ моделей, FE, гиперпараметры, ансамбли
├── report
│   └── report.md               # Финальный отчёт
├── src
│   ├── preprocessing_before_EDA.ipynb   # Предобработка до EDA
│   └── preprocessing_after_EDA.ipynb    # Предобработка после EDA (сплит, скейлинг)
├── Makefile                    # Запуск линтера
├── Dockerfile                  # Docker-образ для воспроизводимости
├── requirements.txt
└── README.md
```

## Запуск

```bash
# 1. Клонировать репозиторий
git clone <url>
cd <repo-name>

# 2. Создать виртуальное окружение
python -m venv .venv
source .venv/bin/activate   # Linux/macOS
# .venv\Scripts\activate    # Windows

# 3. Установить зависимости
pip install -r requirements.txt

# 4. Запустить ноутбуки по порядку:
# src/preprocessing_before_EDA.ipynb → notebooks/01_eda.ipynb →
# src/preprocessing_after_EDA.ipynb → notebooks/02_baseline.ipynb →
# notebooks/03_experiments.ipynb
```

### Docker

```bash
docker build -t spotify-valence .
docker run --rm -p 8888:8888 -v $(pwd):/app spotify-valence
```

## Данные

- `data/raw/spotify_songs.csv` — исходный датасет (32 833 строк × 23 столбца)
- `data/raw/spotify_10k.csv` — случайная выборка 10 000 строк (seed=42), используется для обучения
- `data/processed/` — масштабированные splits: `X_train_scaled.csv`, `X_val_scaled.csv`, `X_test_scaled.csv`, `y_train.csv`, `y_val.csv`, `y_test.csv`, скалер `standard_scaler.pkl`


## Результаты

| Модель | R² (Val) | MAE (Val) | RMSE (Val) | Примечание |
|--------|----------|-----------|------------|------------|
| LinearRegression (baseline) | 0.2531 | 0.1626 | 0.1981 | Без FE |
| Ridge | 0.2531 | 0.1626 | 0.1981 | Без FE |
| Lasso | 0.2507 | 0.1630 | 0.1984 | Без FE |
| KNeighborsRegressor | 0.2070 | 0.1647 | 0.2041 | Без FE |
| DecisionTreeRegressor | 0.1752 | 0.1691 | 0.2082 | Без FE |
| SVR (rbf) | — | — | — | Без FE |
| ExtraTreesRegressor | 0.2721 | 0.1604 | 0.1956 | Без FE |
| RandomForestRegressor | 0.3215 | 0.1533 | 0.1888 | Без FE |
| GradientBoostingRegressor | 0.3334 | 0.1522 | 0.1872 | Без FE |
| LGBMRegressor | 0.3335 | 0.1509 | 0.1871 | Без FE |
| XGBoostRegressor | 0.3471 | 0.1493 | 0.1852 | Без FE |
| LightGBM + FE + Tuned | 0.3306 | 0.1518 | 0.1876 | С FE |
| StackingRegressor (XGB+LGB+RF+ET) | 0.3577 | 0.1484 | 0.1837 | С FE |
| **XGBoost + FE + Tuned (финал)** | **0.3550** | **0.1484** | **0.1841** | **Test: R²=0.3543** |


## Линтер

```bash
# Запуск линтера
make lint

# Или напрямую
flake8 src/ notebooks/ --max-line-length=100 --exclude=.venv
```


## Отчёт

Финальный отчёт: [`report/report.md`](report/report.md)
