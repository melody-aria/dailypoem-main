# 表结构

```sql
CREATE TABLE datasets( key TEXT PRIMARY KEY, name TEXT, path TEXT, tag TEXT );
```

```sql
CREATE TABLE works( id INTEGER PRIMARY KEY, dataset_key TEXT NOT NULL, author TEXT, title TEXT, rhythmic TEXT, content TEXT, paragraphs_json TEXT, notes_json TEXT, source_file TEXT, FOREIGN KEY(dataset_key) REFERENCES datasets(key) );
```

```sql
CREATE INDEX idx_works_dataset_author_title ON works(dataset_key, author, title);
```

> 说明： datasets 存放数据集元信息；works 存放具体作品。 works.content 为拼接后的正文文本；paragraphs_json、notes_json 保留源结构。