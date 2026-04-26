import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.dates as mdates
from sqlalchemy import create_engine
import warnings
warnings.filterwarnings("ignore")


DB_USER     = "postgres"
DB_PASSWORD = "samamobile2020"
DB_HOST     = "localhost"
DB_PORT     = "5432"
DB_NAME     = "samandar_db"
 
engine = create_engine(
    f"postgresql+psycopg2://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
)

print("=" * 60)
print("  Загрузка данных из PostgreSQL...")
print("=" * 60)

attendance_query = """
    SELECT
        a.attendance_id,
        a.lesson_date,
        a.status,
        s.student_id,
        s.first_name,
        s.last_name,
        gr.name   AS group_name,
        sub.name  AS subject
    FROM attendance a
    JOIN students s   ON s.student_id  = a.student_id
    JOIN groups gr    ON gr.group_id   = s.group_id
    JOIN subjects sub ON sub.subject_id = a.subject_id
"""
df_att = pd.read_sql(attendance_query, engine, parse_dates=["lesson_date"])
print(f"  Посещаемость: {len(df_att)} записей")

grades_query = """
    SELECT
        g.grade_id,
        g.grade_date,
        g.grade_value,
        g.exam_type,
        s.student_id,
        s.first_name,
        s.last_name,
        gr.name   AS group_name,
        sp.name   AS specialty,
        sub.name  AS subject
    FROM grades g
    JOIN students s     ON s.student_id    = g.student_id
    JOIN groups gr      ON gr.group_id     = s.group_id
    JOIN specialties sp ON sp.specialty_id = gr.specialty_id
    JOIN subjects sub   ON sub.subject_id  = g.subject_id
"""
df_gr = pd.read_sql(grades_query, engine, parse_dates=["grade_date"])
print(f"  Оценки: {len(df_gr)} записей")

df_att.dropna(subset=["lesson_date", "status"], inplace=True)
df_gr.dropna(subset=["grade_date", "grade_value"], inplace=True)
df_gr["grade_value"] = pd.to_numeric(df_gr["grade_value"], errors="coerce")
df_gr.dropna(subset=["grade_value"], inplace=True)
print("\n  [Динамика 1] Очистка данных завершена.")

daily_grades = (
    df_gr.groupby("grade_date")["grade_value"]
    .mean()
    .resample("D")
    .mean()
    .ffill()
)
daily_grades_rolling = daily_grades.rolling(7, min_periods=1).mean()
print("  [Динамика 2] Скользящее среднее (7 дней) вычислено.")

df_att["month"] = df_att["lesson_date"].dt.to_period("M")
df_att["is_present"] = (df_att["status"] == "present").astype(int)

pivot_att = df_att.pivot_table(
    index="month",
    columns="group_name",
    values="is_present",
    aggfunc="mean"
) * 100  
pivot_att.index = pivot_att.index.astype(str)
print("  [Динамика 3] Сводная таблица посещаемости по месяцам готова.")
print(pivot_att.round(1).to_string())

monthly_absences = (
    df_att[df_att["status"] == "absent"]
    .set_index("lesson_date")
    .resample("ME")
    .size()
)
monthly_absences_pct = monthly_absences.pct_change() * 100
print("\n  [Динамика 4] Изменение пропусков (%) по месяцам:")
print(monthly_absences_pct.round(1).to_string())

daily_present = (
    df_att[df_att["status"] == "present"]
    .set_index("lesson_date")
    .resample("D")
    .size()
    .fillna(0)
)
cumulative_present = daily_present.cumsum()
print("\n  [Динамика 5] Накопительный итог посещений вычислен.")


print("\n  Построение графиков...")

PALETTE = {
    "blue":   "#2E75B6",
    "orange": "#F4A300",
    "green":  "#3DAA6B",
    "red":    "#D94F3D",
    "purple": "#7B68EE",
    "gray":   "#AAAAAA",
    "bg":     "#F8F9FC",
    "dark":   "#1A1A2E",
}

fig = plt.figure(figsize=(20, 24), facecolor=PALETTE["bg"])
fig.suptitle(
    "Dashboard: Посещаемость и Успеваемость Студентов",
    fontsize=18, fontweight="bold", color=PALETTE["dark"], y=0.98
)

axes = fig.subplots(3, 2, gridspec_kw={"hspace": 0.45, "wspace": 0.35})
for ax in axes.flat:
    ax.set_facecolor(PALETTE["bg"])
    for spine in ax.spines.values():
        spine.set_edgecolor("#DDDDDD")

ax1 = axes[0, 0]
ax1.plot(daily_grades.index, daily_grades.values,
         color=PALETTE["gray"], alpha=0.5, linewidth=1, label="Дневная средняя")
ax1.plot(daily_grades_rolling.index, daily_grades_rolling.values,
         color=PALETTE["blue"], linewidth=2.5, label="Скользящее среднее (7 дн.)")
ax1.set_title("Динамика средних оценок (тренд)", fontsize=13, fontweight="bold",
              color=PALETTE["dark"], pad=12)
ax1.set_xlabel("Дата", fontsize=10)
ax1.set_ylabel("Средняя оценка (0–100)", fontsize=10)
ax1.legend(fontsize=9)
ax1.xaxis.set_major_formatter(mdates.DateFormatter("%b %Y"))
ax1.xaxis.set_major_locator(mdates.MonthLocator())
plt.setp(ax1.get_xticklabels(), rotation=30, ha="right")
ax1.set_ylim(0, 105)
ax1.grid(axis="y", linestyle="--", alpha=0.4)

ax2 = axes[0, 1]
avg_by_subject = (
    df_gr.groupby("subject")["grade_value"]
    .mean()
    .sort_values(ascending=True)
)
colors_bar = [PALETTE["green"] if v >= 70 else PALETTE["orange"] if v >= 55 else PALETTE["red"]
              for v in avg_by_subject.values]
bars = ax2.barh(avg_by_subject.index, avg_by_subject.values,
                color=colors_bar, edgecolor="white", linewidth=0.5)
for bar, val in zip(bars, avg_by_subject.values):
    ax2.text(val + 0.5, bar.get_y() + bar.get_height() / 2,
             f"{val:.1f}", va="center", fontsize=9, color=PALETTE["dark"])
ax2.set_title("Средняя оценка по предметам", fontsize=13, fontweight="bold",
              color=PALETTE["dark"], pad=12)
ax2.set_xlabel("Средняя оценка (0–100)", fontsize=10)
ax2.set_xlim(0, 110)
ax2.axvline(70, color=PALETTE["green"], linestyle="--", alpha=0.6, label="Порог 70")
ax2.legend(fontsize=9)
ax2.grid(axis="x", linestyle="--", alpha=0.4)

ax3 = axes[1, 0]
status_counts = df_att["status"].value_counts()
labels_map = {"present": "Присутствовал", "absent": "Пропустил", "late": "Опоздал"}
labels = [labels_map.get(s, s) for s in status_counts.index]
pie_colors = [PALETTE["green"], PALETTE["red"], PALETTE["orange"]]
wedges, texts, autotexts = ax3.pie(
    status_counts.values,
    labels=labels,
    colors=pie_colors[:len(labels)],
    autopct="%1.1f%%",
    startangle=140,
    wedgeprops={"edgecolor": "white", "linewidth": 2},
    pctdistance=0.75,
)
for at in autotexts:
    at.set_fontsize(10)
    at.set_fontweight("bold")
ax3.set_title("Распределение статусов посещаемости", fontsize=13, fontweight="bold",
              color=PALETTE["dark"], pad=12)

ax4 = axes[1, 1]

att_pct = (
    df_att.groupby("student_id")["is_present"]
    .mean() * 100
).rename("att_pct")

avg_grade_s = (
    df_gr.groupby("student_id")["grade_value"]
    .mean()
).rename("avg_grade")

scatter_df = pd.concat([att_pct, avg_grade_s], axis=1).dropna()
ax4.scatter(
    scatter_df["att_pct"], scatter_df["avg_grade"],
    alpha=0.55, color=PALETTE["purple"], edgecolors="white",
    linewidths=0.4, s=60
)
if len(scatter_df) > 2:
    import numpy as np
    z = np.polyfit(scatter_df["att_pct"], scatter_df["avg_grade"], 1)
    p = np.poly1d(z)
    x_line = pd.Series(sorted(scatter_df["att_pct"]))
    ax4.plot(x_line, p(x_line), color=PALETTE["red"], linewidth=2, linestyle="--",
             label=f"Тренд (r={scatter_df.corr().iloc[0,1]:.2f})")
ax4.set_title("Корреляция: Посещаемость → Оценка", fontsize=13, fontweight="bold",
              color=PALETTE["dark"], pad=12)
ax4.set_xlabel("Процент посещаемости (%)", fontsize=10)
ax4.set_ylabel("Средняя оценка", fontsize=10)
ax4.legend(fontsize=9)
ax4.grid(linestyle="--", alpha=0.4)

ax5 = axes[2, 0]
final_grades = df_gr[df_gr["exam_type"] == "final"]["grade_value"]
n, bins, patches = ax5.hist(
    final_grades, bins=15, color=PALETTE["blue"],
    edgecolor="white", linewidth=0.8, alpha=0.85
)
for patch, left in zip(patches, bins):
    if left < 50:
        patch.set_facecolor(PALETTE["red"])
    elif left < 70:
        patch.set_facecolor(PALETTE["orange"])
    else:
        patch.set_facecolor(PALETTE["green"])
ax5.axvline(final_grades.mean(), color=PALETTE["dark"], linestyle="--", linewidth=1.5,
            label=f"Среднее: {final_grades.mean():.1f}")
ax5.set_title("Распределение финальных оценок", fontsize=13, fontweight="bold",
              color=PALETTE["dark"], pad=12)
ax5.set_xlabel("Оценка (0–100)", fontsize=10)
ax5.set_ylabel("Количество студентов", fontsize=10)
ax5.legend(fontsize=9)
ax5.grid(axis="y", linestyle="--", alpha=0.4)

ax6 = axes[2, 1]
ax6.plot(cumulative_present.index, cumulative_present.values,
         color=PALETTE["blue"], linewidth=2.5, label="Накопительно")
ax6.fill_between(cumulative_present.index, cumulative_present.values,
                 alpha=0.2, color=PALETTE["blue"])
ax6.set_title("Накопительный итог посещений за период", fontsize=13, fontweight="bold",
              color=PALETTE["dark"], pad=12)
ax6.set_xlabel("Дата", fontsize=10)
ax6.set_ylabel("Суммарное число посещений", fontsize=10)
ax6.legend(fontsize=9)
ax6.xaxis.set_major_formatter(mdates.DateFormatter("%b %Y"))
ax6.xaxis.set_major_locator(mdates.MonthLocator())
plt.setp(ax6.get_xticklabels(), rotation=30, ha="right")
ax6.grid(linestyle="--", alpha=0.4)

OUTPUT = "dashboard.png"
plt.savefig(OUTPUT, dpi=150, bbox_inches="tight", facecolor=PALETTE["bg"])
print(f"\n  ✅ Dashboard сохранён: {OUTPUT}")
plt.close()
