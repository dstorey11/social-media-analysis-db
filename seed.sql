-- Sample data for testing. Made-up content.

INSERT INTO SocialMedia (name) VALUES
  ('Facebook'), ('Instagram'), ('Twitter'), ('Reddit');

INSERT INTO Person (full_name) VALUES
  ('Alice Johnson'), ('Bob Rivera');

INSERT INTO SocialMediaUser
  (username, media_name, first_name, last_name, country_birth,
   country_residence, age, gender, verified, person_id) VALUES
  ('alicej',   'Twitter',   'Alice', 'Johnson', 'USA', 'USA', 34, 'F', TRUE,  1),
  ('alice.j',  'Facebook',  'Alice', 'Johnson', 'USA', 'USA', 34, 'F', FALSE, 1),
  ('bobr',     'Twitter',   'Bob',   'Rivera',  'Mexico', 'USA', 41, 'M', FALSE, 2),
  ('bob_riv',  'Instagram', 'Bob',   'Rivera',  'Mexico', 'USA', 41, 'M', TRUE,  2),
  ('shadow99', 'Reddit',    NULL,    NULL,      NULL, NULL, NULL, NULL, FALSE, NULL),
  ('newsfan',  'Reddit',    'Dana',  'Lee',     'USA', 'Canada', 28, 'F', FALSE, NULL),
  ('techguy',  'Twitter',   'Sam',   'Ortiz',   'USA', 'USA', 30, 'M', FALSE, NULL),
  ('greenmom', 'Facebook',  'Priya', 'Nair',    'India', 'USA', 45, 'F', FALSE, NULL),
  ('foodie22', 'Instagram', 'Ken',   'Wu',      'USA', 'USA', 26, 'M', FALSE, NULL),
  ('polwatch', 'Twitter',   NULL,    NULL,      NULL, 'UK', NULL, NULL, TRUE, NULL);

INSERT INTO Post (username, media_name, posted_at, content, city, state, country, likes, dislikes, has_multimedia) VALUES
  ('alicej',   'Twitter',   '2026-01-05 09:15:00', 'The new city budget proposal cuts library funding again. Disappointing.', 'Dallas', 'TX', 'USA', 42, 3, FALSE),
  ('alice.j',  'Facebook',  '2026-01-05 09:15:00', 'Cross-posting: city budget thoughts, longer version here.', 'Dallas', 'TX', 'USA', 12, 0, FALSE),
  ('bobr',     'Twitter',   '2026-01-06 18:30:00', 'Watched the debate last night. Neither side addressed housing costs.', 'Austin', 'TX', 'USA', 88, 10, FALSE),
  ('shadow99', 'Reddit',    '2026-01-07 22:41:00', 'Anyone else notice grocery prices dropping this month?', NULL, NULL, NULL, 5, 1, FALSE),
  ('newsfan',  'Reddit',    '2026-01-08 07:02:00', 'BREAKING: viral post claims the election results were altered. No sources given.', NULL, NULL, 'Canada', 230, 45, FALSE),
  ('techguy',  'Twitter',   '2026-01-09 12:00:00', 'New open-source LLM benchmarks out today. Video breakdown: http://example.com/v', 'San Jose', 'CA', 'USA', 156, 2, TRUE),
  ('greenmom', 'Facebook',  '2026-01-10 15:20:00', 'Composting workshop this Saturday at the community garden!', 'Plano', 'TX', 'USA', 34, 0, FALSE),
  ('foodie22', 'Instagram', '2026-01-11 19:45:00', 'Best tacos in town, hands down. Photo thread: http://example.com/p', 'Dallas', 'TX', 'USA', 301, 4, TRUE),
  ('polwatch', 'Twitter',   '2026-01-12 08:00:00', 'Parliament vote scheduled for Thursday on the data privacy bill.', 'London', NULL, 'UK', 77, 6, FALSE),
  ('bobr',     'Twitter',   '2026-01-12 20:10:00', 'Miracle supplement cures everything, doctors hate it. Obvious scam, reported.', 'Austin', 'TX', 'USA', 19, 0, FALSE),
  ('alicej',   'Twitter',   '2026-01-13 10:30:00', 'School board meeting recap: new STEM funding approved unanimously.', 'Dallas', 'TX', 'USA', 55, 1, FALSE),
  ('newsfan',  'Reddit',    '2026-01-14 11:11:00', 'Long analysis of the new climate report. Numbers are worse than headlines say.', NULL, NULL, 'Canada', 412, 20, FALSE),
  ('techguy',  'Twitter',   '2026-01-15 09:00:00', 'Hot take: most AI startups are just prompt wrappers.', 'San Jose', 'CA', 'USA', 540, 60, FALSE),
  ('greenmom', 'Facebook',  '2026-01-16 14:00:00', 'Recycling rules changed this month, here is the updated list.', 'Plano', 'TX', 'USA', 28, 0, FALSE),
  ('shadow99', 'Reddit',    '2026-01-17 23:59:00', 'The moon landing thread got locked again. Mods are hiding something.', NULL, NULL, NULL, 8, 30, FALSE),
  ('foodie22', 'Instagram', '2026-01-18 12:30:00', 'Meal prep Sunday: five lunches under ten dollars.', 'Dallas', 'TX', 'USA', 189, 2, FALSE),
  ('polwatch', 'Twitter',   '2026-01-19 16:45:00', 'Health ministry quietly edited its vaccine FAQ page. Screenshots attached: http://example.com/s', 'London', NULL, 'UK', 96, 12, TRUE),
  ('alicej',   'Twitter',   '2026-01-20 08:20:00', 'Morning run along the trail. City finally fixed the lights.', 'Dallas', 'TX', 'USA', 23, 0, FALSE),
  ('bobr',     'Twitter',   '2026-01-21 13:05:00', 'Rent went up 12 percent. Something has to give.', 'Austin', 'TX', 'USA', 134, 3, FALSE),
  ('techguy',  'Twitter',   '2026-01-22 17:40:00', 'Benchmarks were wrong, publishing a correction. Always verify.', 'San Jose', 'CA', 'USA', 210, 1, FALSE);

INSERT INTO Institute (name) VALUES
  ('Center for Digital Discourse'), ('Applied Media Lab');

INSERT INTO Project (project_name, manager_first, manager_last, institute_name, start_date, end_date) VALUES
  ('Political Leaning Study',          'Maria', 'Chen',  'Center for Digital Discourse', '2026-01-01', '2026-06-30'),
  ('Sentiment and Content Analysis',   'James', 'Okafor','Applied Media Lab',            '2026-01-01', NULL),
  ('Misinformation Detection Project', 'Lena',  'Fischer','Center for Digital Discourse','2026-01-15', NULL);

INSERT INTO ProjectField (project_name, field_name) VALUES
  ('Political Leaning Study', 'political_leaning'),
  ('Sentiment and Content Analysis', 'sentiment'),
  ('Sentiment and Content Analysis', 'object_count'),
  ('Misinformation Detection Project', 'misinformation_flag'),
  ('Misinformation Detection Project', 'confidence_score'),
  ('Misinformation Detection Project', 'category');

INSERT INTO ProjectPost (project_name, post_id) VALUES
  ('Political Leaning Study', 1), ('Political Leaning Study', 3),
  ('Political Leaning Study', 9), ('Political Leaning Study', 13),
  ('Political Leaning Study', 19),
  ('Sentiment and Content Analysis', 1), ('Sentiment and Content Analysis', 7),
  ('Sentiment and Content Analysis', 8), ('Sentiment and Content Analysis', 16),
  ('Sentiment and Content Analysis', 18), ('Sentiment and Content Analysis', 20),
  ('Misinformation Detection Project', 5), ('Misinformation Detection Project', 6),
  ('Misinformation Detection Project', 11), ('Misinformation Detection Project', 15),
  ('Misinformation Detection Project', 17);

INSERT INTO AnalysisResult (project_name, post_id, field_name, value) VALUES
  ('Political Leaning Study', 1,  'political_leaning', 'left'),
  ('Political Leaning Study', 3,  'political_leaning', 'center'),
  ('Political Leaning Study', 9,  'political_leaning', 'center'),
  ('Political Leaning Study', 13, 'political_leaning', 'left'),
  -- post 19 intentionally left without a result (partial)
  ('Sentiment and Content Analysis', 1,  'sentiment', 'negative'),
  ('Sentiment and Content Analysis', 1,  'object_count', '2'),
  ('Sentiment and Content Analysis', 7,  'sentiment', 'positive'),
  ('Sentiment and Content Analysis', 8,  'sentiment', 'positive'),
  ('Sentiment and Content Analysis', 8,  'object_count', '1'),
  ('Sentiment and Content Analysis', 16, 'sentiment', 'positive'),
  ('Sentiment and Content Analysis', 18, 'sentiment', 'positive'),
  ('Sentiment and Content Analysis', 20, 'sentiment', 'neutral'),
  -- posts 7, 16, 18, 20 object_count intentionally omitted (partial)
  ('Misinformation Detection Project', 5,  'misinformation_flag', 'true'),
  ('Misinformation Detection Project', 5,  'confidence_score', '0.91'),
  ('Misinformation Detection Project', 5,  'category', 'election fraud'),
  ('Misinformation Detection Project', 6,  'misinformation_flag', 'false'),
  ('Misinformation Detection Project', 6,  'confidence_score', '0.85'),
  ('Misinformation Detection Project', 11, 'misinformation_flag', 'false'),
  ('Misinformation Detection Project', 11, 'confidence_score', '0.78'),
  ('Misinformation Detection Project', 15, 'misinformation_flag', 'true'),
  ('Misinformation Detection Project', 15, 'confidence_score', '0.74'),
  ('Misinformation Detection Project', 15, 'category', 'conspiracy'),
  ('Misinformation Detection Project', 17, 'misinformation_flag', 'false'),
  ('Misinformation Detection Project', 17, 'confidence_score', '0.92');
  -- post 6, 11, 17 category intentionally omitted (partial)
