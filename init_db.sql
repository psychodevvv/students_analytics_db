CREATE TABLE IF NOT EXISTS specialties (
    specialty_id   SERIAL PRIMARY KEY,
    name           VARCHAR(150) NOT NULL,
    code           VARCHAR(20)  NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS groups (
    group_id       SERIAL PRIMARY KEY,
    specialty_id   INTEGER REFERENCES specialties(specialty_id) ON DELETE SET NULL,
    name           VARCHAR(50) NOT NULL,
    year_of_study  INTEGER NOT NULL CHECK (year_of_study BETWEEN 1 AND 4),
    shift          INTEGER NOT NULL CHECK (shift IN (1, 2))
);

CREATE TABLE IF NOT EXISTS students (
    student_id     SERIAL PRIMARY KEY,
    group_id       INTEGER REFERENCES groups(group_id) ON DELETE SET NULL,
    first_name     VARCHAR(100) NOT NULL,
    last_name      VARCHAR(100) NOT NULL,
    birth_date     DATE,
    email          VARCHAR(150) UNIQUE
);

CREATE TABLE IF NOT EXISTS subjects (
    subject_id     SERIAL PRIMARY KEY,
    name           VARCHAR(200) NOT NULL,
    hours_total    INTEGER NOT NULL DEFAULT 60
);

CREATE TABLE IF NOT EXISTS attendance (
    attendance_id  SERIAL PRIMARY KEY,
    student_id     INTEGER REFERENCES students(student_id) ON DELETE CASCADE,
    subject_id     INTEGER REFERENCES subjects(subject_id) ON DELETE CASCADE,
    lesson_date    DATE NOT NULL,
    status         VARCHAR(20) NOT NULL CHECK (status IN ('present', 'absent', 'late'))
);

CREATE TABLE IF NOT EXISTS grades (
    grade_id       SERIAL PRIMARY KEY,
    student_id     INTEGER REFERENCES students(student_id) ON DELETE CASCADE,
    subject_id     INTEGER REFERENCES subjects(subject_id) ON DELETE CASCADE,
    grade_value    NUMERIC(4,2) NOT NULL CHECK (grade_value BETWEEN 0 AND 100),
    exam_type      VARCHAR(30) NOT NULL CHECK (exam_type IN ('midterm', 'final', 'quiz')),
    grade_date     DATE NOT NULL
);


INSERT INTO specialties (name, code) VALUES
('Разработка программного обеспечения', 'RPO'),
('Информационные системы',              'IS'),
('Сетевые и вычислительные системы',    'NVS'),
('Дизайн (по отраслям)',                'DES')
ON CONFLICT DO NOTHING;

INSERT INTO groups (specialty_id, name, year_of_study, shift) VALUES
(1, 'РПО6-24Р',  2, 2),
(1, 'РПО5-23Р',  3, 1),
(2, 'ИС6-24Р',   2, 1),
(2, 'ИС5-23Р',   3, 2),
(3, 'НВС6-24Р',  2, 1),
(4, 'ДИЗ6-24Р',  2, 2)
ON CONFLICT DO NOTHING;

INSERT INTO subjects (name, hours_total) VALUES
('Базы данных',                   72),
('Математика',                    90),
('Английский язык',               60),
('Алгоритмы и структуры данных',  72),
('Веб-разработка',                80),
('Операционные системы',          60),
('Сетевые технологии',            64),
('Python-программирование',       80)
ON CONFLICT DO NOTHING;

DO $$
DECLARE
    first_names TEXT[] := ARRAY[
        'Алия','Дамир','Айгерим','Нурлан','Зарина','Арман','Мадина','Серик',
        'Камила','Азамат','Диана','Бекзат','Жания','Тимур','Салтанат','Ернар',
        'Гульнара','Асель','Максат','Ольга','Виктор','Санжар','Айша','Руслан',
        'Назгуль','Алибек','Акерке','Данияр','Меруерт','Ерлан'
    ];
    last_names TEXT[] := ARRAY[
        'Алиев','Сейткали','Нурмагамбетов','Жаксыбеков','Асанов','Бекова',
        'Омаров','Касымов','Дюсенов','Иванов','Петров','Сидоров','Ахметов',
        'Байжанов','Мусин','Карибаев','Смагулов','Темиров','Жумабеков','Кали'
    ];
    g_id   INTEGER;
    f_name TEXT;
    l_name TEXT;
    i      INTEGER;
    cnt    INTEGER;
BEGIN
    FOR g_id IN 1..6 LOOP
        FOR i IN 1..30 LOOP
            f_name := first_names[floor(random()*30+1)::int];
            l_name := last_names[floor(random()*20+1)::int];
            cnt    := (SELECT COUNT(*) FROM students);
            INSERT INTO students (group_id, first_name, last_name, birth_date, email)
            VALUES (
                g_id,
                f_name,
                l_name,
                ('2003-01-01'::date + (floor(random()*730))::int),
                lower(f_name) || '.' || lower(l_name) || cnt || '@college.kz'
            );
        END LOOP;
    END LOOP;
END $$;

DO $$
DECLARE
    s_id    INTEGER;
    sub_id  INTEGER;
    d       DATE;
    st      TEXT;
    statuses TEXT[] := ARRAY['present','present','present','absent','late'];
    lesson_days DATE[];
    ld      DATE;
BEGIN
    lesson_days := ARRAY[]::DATE[];
    d := '2024-01-08';
    WHILE d <= '2024-06-30' LOOP
        IF EXTRACT(DOW FROM d) NOT IN (0, 6) THEN
            lesson_days := lesson_days || d;
        END IF;
        d := d + 1;
    END LOOP;

    FOR s_id IN (SELECT student_id FROM students ORDER BY random() LIMIT 120) LOOP
        FOR sub_id IN (SELECT subject_id FROM subjects ORDER BY random() LIMIT 4) LOOP
            FOR i IN 1..8 LOOP
                ld := lesson_days[floor(random()*array_length(lesson_days,1)+1)::int];
                st := statuses[floor(random()*5+1)::int];
                INSERT INTO attendance (student_id, subject_id, lesson_date, status)
                VALUES (s_id, sub_id, ld, st)
                ON CONFLICT DO NOTHING;
            END LOOP;
        END LOOP;
    END LOOP;
END $$;

DO $$
DECLARE
    s_id   INTEGER;
    sub_id INTEGER;
    etypes TEXT[] := ARRAY['midterm','final','quiz'];
    etype  TEXT;
    gval   NUMERIC;
    gdate  DATE;
BEGIN
    FOR s_id IN (SELECT student_id FROM students) LOOP
        FOR sub_id IN (SELECT subject_id FROM subjects ORDER BY random() LIMIT 4) LOOP
            gval  := round((55 + random()*45)::numeric, 2);
            gdate := '2024-03-01'::date + (floor(random()*30))::int;
            INSERT INTO grades (student_id, subject_id, grade_value, exam_type, grade_date)
            VALUES (s_id, sub_id, gval, 'midterm', gdate);

            gval  := round((50 + random()*50)::numeric, 2);
            gdate := '2024-05-15'::date + (floor(random()*30))::int;
            INSERT INTO grades (student_id, subject_id, grade_value, exam_type, grade_date)
            VALUES (s_id, sub_id, gval, 'final', gdate);

            gval  := round((40 + random()*60)::numeric, 2);
            gdate := '2024-02-01'::date + (floor(random()*60))::int;
            INSERT INTO grades (student_id, subject_id, grade_value, exam_type, grade_date)
            VALUES (s_id, sub_id, gval, 'quiz', gdate);
        END LOOP;
    END LOOP;
END $$;
