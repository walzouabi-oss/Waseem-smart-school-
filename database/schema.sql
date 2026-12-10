CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY,
  username TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('parent', 'student')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS students (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  parent_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  display_name TEXT NOT NULL,
  grade_id TEXT NOT NULL CHECK (grade_id IN ('g3', 'g6', 'g9', 'g11_science'))
);

CREATE TABLE IF NOT EXISTS subjects (
  id UUID PRIMARY KEY,
  grade_id TEXT NOT NULL,
  name_ar TEXT NOT NULL,
  name_en TEXT
);

CREATE TABLE IF NOT EXISTS books (
  id UUID PRIMARY KEY,
  grade_id TEXT NOT NULL,
  subject_id UUID NOT NULL REFERENCES subjects(id),
  title TEXT NOT NULL,
  academic_year TEXT,
  source_file_key TEXT
);

CREATE TABLE IF NOT EXISTS book_pages (
  id UUID PRIMARY KEY,
  book_id UUID NOT NULL REFERENCES books(id) ON DELETE CASCADE,
  page_number INTEGER NOT NULL,
  extracted_text TEXT,
  UNIQUE(book_id, page_number)
);

CREATE TABLE IF NOT EXISTS learning_sessions (
  id UUID PRIMARY KEY,
  student_id UUID NOT NULL REFERENCES students(id) ON DELETE CASCADE,
  subject_id UUID REFERENCES subjects(id),
  started_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS messages (
  id UUID PRIMARY KEY,
  session_id UUID NOT NULL REFERENCES learning_sessions(id) ON DELETE CASCADE,
  sender TEXT NOT NULL CHECK (sender IN ('student', 'tutor')),
  content TEXT NOT NULL,
  source_page_id UUID REFERENCES book_pages(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS exams (
  id UUID PRIMARY KEY,
  grade_id TEXT NOT NULL,
  subject_id UUID NOT NULL REFERENCES subjects(id),
  title TEXT NOT NULL,
  questions JSONB NOT NULL DEFAULT '[]'::jsonb
);

CREATE TABLE IF NOT EXISTS exam_results (
  id UUID PRIMARY KEY,
  exam_id UUID NOT NULL REFERENCES exams(id),
  student_id UUID NOT NULL REFERENCES students(id),
  score NUMERIC(5,2) NOT NULL,
  completed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
