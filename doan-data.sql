--
-- PostgreSQL database dump
--

\restrict pw4Kga6ZN4jSudRGeRl4QaZLhessaR2u2xsvNyyP78NaxdsVf4uqhA9a2ZojhRv

-- Dumped from database version 15.17
-- Dumped by pg_dump version 15.17

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Data for Name: courses; Type: TABLE DATA; Schema: public; Owner: doan
--

SET SESSION AUTHORIZATION DEFAULT;

ALTER TABLE public.courses DISABLE TRIGGER ALL;

INSERT INTO public.courses VALUES ('3482a084-4162-41f9-8026-f597d72a1201', 'Lập trình di động', '1', 'HK1', '2025-2026', 3, 3, true, '{}', 'active', '2026-05-23 05:15:59.710091', '2026-05-23 08:40:17.505412', 'Khoa Công nghệ Thông tin', '[]', '{2001230843,2001530842,2001230301}');
INSERT INTO public.courses VALUES ('c9439229-8641-4575-ba90-18b1f390e40c', 'Thực hành Deep Learning', '2', 'HK2', '2026-2027', 2, 5, true, '{}', 'active', '2026-05-28 06:24:30.650256', '2026-05-28 06:24:30.650267', 'Khoa Công nghệ Thông tin', '[]', '{}');
INSERT INTO public.courses VALUES ('71000000-0000-4000-8000-000000000001', 'Lập trình di động', 'MOB-DEMO', 'HK1', '2025-2026', 2, 5, true, '{14DHTH01}', 'active', '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', 'Khoa Công nghệ Thông tin', '[]', '{2001231001,2001231002,2001231003,2001231004,2001231005}');
INSERT INTO public.courses VALUES ('71000000-0000-4000-8000-000000000002', 'Phát triển ứng dụng Web', 'WEB-DEMO', 'HK2', '2025-2026', 2, 5, true, '{14DHTH02}', 'active', '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', 'Khoa Công nghệ Thông tin', '[]', '{2001231006,2001231007,2001231008,2001231009,2001231010}');
INSERT INTO public.courses VALUES ('71000000-0000-4000-8000-000000000003', 'Ứng dụng trí tuệ nhân tạo', 'AI-DEMO', 'HK1', '2026-2027', 2, 5, true, '{14DHTH03}', 'active', '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', 'Khoa Công nghệ Thông tin', '[]', '{2001231011,2001231012,2001231013,2001231014,2001231015}');


ALTER TABLE public.courses ENABLE TRIGGER ALL;

--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: doan
--

ALTER TABLE public.users DISABLE TRIGGER ALL;

INSERT INTO public.users VALUES ('uOtCZn2wM7RG6ZKUdjaoCwp6TWw2', 'lecturer.demo01@huit.edu.vn', 'Nguyễn Minh Anh', 'lecturer', NULL, NULL, 'Khoa Công nghệ Thông tin', NULL, NULL, NULL, NULL, true, false, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', false, NULL);
INSERT INTO public.users VALUES ('Kt35SCBoWVQl61zXMjz8HH0Lw7w2', 'admin@gmail.com', 'ADMIN', 'admin', NULL, NULL, NULL, NULL, NULL, NULL, NULL, true, false, 'eEFlAdd6T9uJhRxBk_ESzL:APA91bHdFskHKZbv_oxuA8iTfYRwjCD9rzMNSc4iyHpETQP2ibShwntiD9B-qriCMfelyeFTxVolzVl5qIhiONtQ_bfX9Is-TF6pFtT7Dm2OLCf3dPvg4DE', '2026-05-23 10:40:51.15583', '2026-05-23 03:43:25.83278', false, NULL);
INSERT INTO public.users VALUES ('LcCxye5SbFQbbJLMwcDuXzebHLF2', 'lecturer.demo02@huit.edu.vn', 'Trần Quốc Bảo', 'lecturer', NULL, NULL, 'Khoa Công nghệ Thông tin', NULL, NULL, NULL, NULL, true, false, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', false, NULL);
INSERT INTO public.users VALUES ('REjrGcnO4TU7GhffZf0upLrGNUf2', 'tuvv@huit.edu.vn', 'Nguyễn Giảng Viên', 'lecturer', NULL, NULL, 'Khoa Công nghệ Thông tin', NULL, NULL, '0944093371', NULL, true, false, 'eEFlAdd6T9uJhRxBk_ESzL:APA91bHdFskHKZbv_oxuA8iTfYRwjCD9rzMNSc4iyHpETQP2ibShwntiD9B-qriCMfelyeFTxVolzVl5qIhiONtQ_bfX9Is-TF6pFtT7Dm2OLCf3dPvg4DE', '2026-05-23 03:45:01.394498', '2026-05-23 04:07:52.361214', false, NULL);
INSERT INTO public.users VALUES ('fM4oitlNvpONjU37JP5Rd3TgARo1', 'lecturer.demo03@huit.edu.vn', 'Lê Hoàng Phúc', 'lecturer', NULL, NULL, 'Khoa Công nghệ Thông tin', NULL, NULL, NULL, NULL, true, false, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', false, NULL);
INSERT INTO public.users VALUES ('Ox0aV8pNxZd3scm755ovqRuTYTB2', 'trung@huit.edu.vn', 'Huỳnh Giảng Viên', 'lecturer', NULL, NULL, 'Khoa Công nghệ Thông tin', NULL, NULL, '0358206641', NULL, true, false, 'eEFlAdd6T9uJhRxBk_ESzL:APA91bHdFskHKZbv_oxuA8iTfYRwjCD9rzMNSc4iyHpETQP2ibShwntiD9B-qriCMfelyeFTxVolzVl5qIhiONtQ_bfX9Is-TF6pFtT7Dm2OLCf3dPvg4DE', '2026-05-23 04:08:48.319243', '2026-05-23 04:09:59.515505', false, NULL);
INSERT INTO public.users VALUES ('SpizBZao6JVbwqSi3vYwNCm31Nl2', 'student.demo01@gmail.com', 'Nguyễn Gia Hân', 'student', '2001231001', NULL, 'Khoa Công nghệ Thông tin', '14DHTH01', '2023 - 2027', NULL, NULL, true, false, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', false, NULL);
INSERT INTO public.users VALUES ('JX3quSNR5BVDc617fCICYFLNk9j1', 'khanhtu261@gmail.com', 'Nguyễn Tua', 'student', '2001230301', '2000-01-30', 'Khoa Công nghệ Thông tin', '14DHTG15', '2023 - 2026', '0944093321', 'https://firebasestorage.googleapis.com/v0/b/flutter-courseregis.firebasestorage.app/o/avatars%2FJX3quSNR5BVDc617fCICYFLNk9j1%2Favatar.jpg?alt=media&token=abf90a15-22e1-4218-a9e0-145767b39af8', true, false, 'eEFlAdd6T9uJhRxBk_ESzL:APA91bHdFskHKZbv_oxuA8iTfYRwjCD9rzMNSc4iyHpETQP2ibShwntiD9B-qriCMfelyeFTxVolzVl5qIhiONtQ_bfX9Is-TF6pFtT7Dm2OLCf3dPvg4DE', '2026-05-23 09:36:31.327347', '2026-05-23 10:31:24.495602', false, NULL);
INSERT INTO public.users VALUES ('RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'tudz5118@gmail.com', 'Nguyễn Văn Tú', 'student', '2001530842', '2000-01-21', 'Khoa Công nghệ Thông tin', '14DHTH11', '2023 - 2027', '0388650101', 'https://firebasestorage.googleapis.com/v0/b/flutter-courseregis.firebasestorage.app/o/avatars%2FRSlaiRQPFqT0BY6ajVdrNO3sUIF2%2Favatar.jpg?alt=media&token=d979db0c-c764-411f-8e87-3ad9687b9e46&v=1779535629226', true, false, 'eEFlAdd6T9uJhRxBk_ESzL:APA91bHdFskHKZbv_oxuA8iTfYRwjCD9rzMNSc4iyHpETQP2ibShwntiD9B-qriCMfelyeFTxVolzVl5qIhiONtQ_bfX9Is-TF6pFtT7Dm2OLCf3dPvg4DE', '2026-05-23 07:06:10.908778', '2026-05-23 11:27:09.02226', false, NULL);
INSERT INTO public.users VALUES ('ZNDJP3KW3qcqoTB4BvRvfyCiUpE2', 'eeee@gmail.com', 'Nguyễn Hưng Khánh Tú', 'student', '2001230843', '2004-11-26', 'Khoa Công nghệ Thông tin', '14XHTH15', '2023 - 2027', '0388650106', NULL, true, false, 'eEFlAdd6T9uJhRxBk_ESzL:APA91bHdFskHKZbv_oxuA8iTfYRwjCD9rzMNSc4iyHpETQP2ibShwntiD9B-qriCMfelyeFTxVolzVl5qIhiONtQ_bfX9Is-TF6pFtT7Dm2OLCf3dPvg4DE', '2026-05-23 11:34:44.626702', '2026-05-24 11:36:43.794423', false, NULL);
INSERT INTO public.users VALUES ('PAFqZdMQeAdWBh4VDN9tD2wCdob2', 'student.demo02@gmail.com', 'Trần Minh Khang', 'student', '2001231002', NULL, 'Khoa Công nghệ Thông tin', '14DHTH01', '2023 - 2027', NULL, NULL, true, false, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', false, NULL);
INSERT INTO public.users VALUES ('cdWaoccAASThreGigsATpoOOdMy2', 'student.demo03@gmail.com', 'Lê Thảo Nhi', 'student', '2001231003', NULL, 'Khoa Công nghệ Thông tin', '14DHTH01', '2023 - 2027', NULL, NULL, true, false, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', false, NULL);
INSERT INTO public.users VALUES ('bWPsaYlYsEScLepwuT1LR08ZFyH2', 'student.demo04@gmail.com', 'Phạm Quốc Huy', 'student', '2001231004', NULL, 'Khoa Công nghệ Thông tin', '14DHTH01', '2023 - 2027', NULL, NULL, true, false, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', false, NULL);
INSERT INTO public.users VALUES ('jupKDf84bna3WCDzL6AIaGZ2GDv1', 'student.demo05@gmail.com', 'Võ Hoàng Nam', 'student', '2001231005', NULL, 'Khoa Công nghệ Thông tin', '14DHTH01', '2023 - 2027', NULL, NULL, true, false, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', false, NULL);
INSERT INTO public.users VALUES ('Nf1D3utkZMOLEwuRXbTOpsSQAIQ2', 'student.demo06@gmail.com', 'Đặng Ngọc Linh', 'student', '2001231006', NULL, 'Khoa Công nghệ Thông tin', '14DHTH02', '2023 - 2027', NULL, NULL, true, false, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', false, NULL);
INSERT INTO public.users VALUES ('DsGz2W1YZRduQqvUtupkXDtmjkz1', 'student.demo07@gmail.com', 'Bùi Anh Tuấn', 'student', '2001231007', NULL, 'Khoa Công nghệ Thông tin', '14DHTH02', '2023 - 2027', NULL, NULL, true, false, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', false, NULL);
INSERT INTO public.users VALUES ('1mP0f6xouMUr0VTaNieVzFt0VMG3', 'student.demo08@gmail.com', 'Đỗ Khánh Vy', 'student', '2001231008', NULL, 'Khoa Công nghệ Thông tin', '14DHTH02', '2023 - 2027', NULL, NULL, true, false, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', false, NULL);
INSERT INTO public.users VALUES ('UpV59yuRyOUYnU9LWEuSfQl4Xoe2', 'student.demo09@gmail.com', 'Hồ Minh Triết', 'student', '2001231009', NULL, 'Khoa Công nghệ Thông tin', '14DHTH02', '2023 - 2027', NULL, NULL, true, false, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', false, NULL);
INSERT INTO public.users VALUES ('GEqz3oO8tpcku66hWi3OY2jiMgF2', 'student.demo10@gmail.com', 'Dương Mai Anh', 'student', '2001231010', NULL, 'Khoa Công nghệ Thông tin', '14DHTH02', '2023 - 2027', NULL, NULL, true, false, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', false, NULL);
INSERT INTO public.users VALUES ('FEG0NQcNukNtFHDKDaPD9dM4Nq63', 'student.demo11@gmail.com', 'Nguyễn Đức Long', 'student', '2001231011', NULL, 'Khoa Công nghệ Thông tin', '14DHTH03', '2023 - 2027', NULL, NULL, true, false, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', false, NULL);
INSERT INTO public.users VALUES ('JwcyYGhpVBPyf2VbnM80SXbF6Il2', 'student.demo12@gmail.com', 'Trần Hải Yến', 'student', '2001231012', NULL, 'Khoa Công nghệ Thông tin', '14DHTH03', '2023 - 2027', NULL, NULL, true, false, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', false, NULL);
INSERT INTO public.users VALUES ('AG6f75A9uZMIEW38phofrXi2NLw1', 'student.demo13@gmail.com', 'Lê Quang Vinh', 'student', '2001231013', NULL, 'Khoa Công nghệ Thông tin', '14DHTH03', '2023 - 2027', NULL, NULL, true, false, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', false, NULL);
INSERT INTO public.users VALUES ('SS7G1G7vNhVFgtGcfDWPuVwHqk93', 'student.demo14@gmail.com', 'Phạm Thu Trang', 'student', '2001231014', NULL, 'Khoa Công nghệ Thông tin', '14DHTH03', '2023 - 2027', NULL, NULL, true, false, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', false, NULL);
INSERT INTO public.users VALUES ('o0iPKtXPUVVdXZbuNVCZt1OsxiP2', 'student.demo15@gmail.com', 'Võ Nhật Minh', 'student', '2001231015', NULL, 'Khoa Công nghệ Thông tin', '14DHTH03', '2023 - 2027', NULL, NULL, true, false, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', false, NULL);


ALTER TABLE public.users ENABLE TRIGGER ALL;

--
-- Data for Name: course_lecturers; Type: TABLE DATA; Schema: public; Owner: doan
--

ALTER TABLE public.course_lecturers DISABLE TRIGGER ALL;

INSERT INTO public.course_lecturers VALUES ('3482a084-4162-41f9-8026-f597d72a1201', 'REjrGcnO4TU7GhffZf0upLrGNUf2');
INSERT INTO public.course_lecturers VALUES ('c9439229-8641-4575-ba90-18b1f390e40c', 'REjrGcnO4TU7GhffZf0upLrGNUf2');
INSERT INTO public.course_lecturers VALUES ('71000000-0000-4000-8000-000000000001', 'uOtCZn2wM7RG6ZKUdjaoCwp6TWw2');
INSERT INTO public.course_lecturers VALUES ('71000000-0000-4000-8000-000000000002', 'LcCxye5SbFQbbJLMwcDuXzebHLF2');
INSERT INTO public.course_lecturers VALUES ('71000000-0000-4000-8000-000000000003', 'fM4oitlNvpONjU37JP5Rd3TgARo1');


ALTER TABLE public.course_lecturers ENABLE TRIGGER ALL;

--
-- Data for Name: firebase_status_sync_pending; Type: TABLE DATA; Schema: public; Owner: doan
--

ALTER TABLE public.firebase_status_sync_pending DISABLE TRIGGER ALL;



ALTER TABLE public.firebase_status_sync_pending ENABLE TRIGGER ALL;

--
-- Data for Name: flyway_schema_history; Type: TABLE DATA; Schema: public; Owner: doan
--

ALTER TABLE public.flyway_schema_history DISABLE TRIGGER ALL;

INSERT INTO public.flyway_schema_history VALUES (1, '1', 'init users', 'SQL', 'V1__init_users.sql', -430013832, 'doan', '2026-04-21 09:08:11.308388', 79, true);
INSERT INTO public.flyway_schema_history VALUES (2, '2', 'init courses topics', 'SQL', 'V2__init_courses_topics.sql', -1568072971, 'doan', '2026-04-21 09:08:11.429373', 162, true);
INSERT INTO public.flyway_schema_history VALUES (4, '4', 'init collaboration', 'SQL', 'V4__init_collaboration.sql', -854397497, 'doan', '2026-04-21 09:08:11.807729', 137, true);
INSERT INTO public.flyway_schema_history VALUES (5, '5', 'init notifications', 'SQL', 'V5__init_notifications.sql', -847232723, 'doan', '2026-04-21 09:08:11.967201', 36, true);
INSERT INTO public.flyway_schema_history VALUES (3, '3', 'init group lifecycle', 'SQL', 'V3__init_group_lifecycle.sql', -88729334, 'doan', '2026-04-21 09:08:11.625049', 160, true);
INSERT INTO public.flyway_schema_history VALUES (6, '6', 'add course id to users', 'SQL', 'V6__add_course_id_to_users.sql', -431205679, 'doan', '2026-04-21 09:08:12.025915', 10, true);
INSERT INTO public.flyway_schema_history VALUES (7, '7', 'make group invite code global unique', 'SQL', 'V7__make_group_invite_code_global_unique.sql', 1680447278, 'doan', '2026-05-23 09:40:33.839124', 25, true);
INSERT INTO public.flyway_schema_history VALUES (8, '8', 'init group documents', 'SQL', 'V8__init_group_documents.sql', -1138708176, 'doan', '2026-05-23 09:40:33.889543', 44, true);
INSERT INTO public.flyway_schema_history VALUES (9, '9', 'extend topic attachments metadata', 'SQL', 'V9__extend_topic_attachments_metadata.sql', -702484199, 'doan', '2026-05-23 09:40:33.950964', 11, true);
INSERT INTO public.flyway_schema_history VALUES (10, '10', 'allow cancelled registrations', 'SQL', 'V10__allow_cancelled_registrations.sql', -2141988931, 'doan', '2026-05-23 09:40:33.983196', 8, true);
INSERT INTO public.flyway_schema_history VALUES (11, '11', 'add registration friendship integrity constraints', 'SQL', 'V11__add_registration_friendship_integrity_constraints.sql', -468845340, 'doan', '2026-05-23 09:40:34.005632', 11, true);
INSERT INTO public.flyway_schema_history VALUES (12, '12', 'add faculty to courses', 'SQL', 'V12__add_faculty_to_courses.sql', -896030517, 'doan', '2026-05-23 11:57:22.823606', 39, true);
INSERT INTO public.flyway_schema_history VALUES (13, '13', 'add course milestones', 'SQL', 'V13__add_course_milestones.sql', -1082784322, 'doan', '2026-05-23 12:57:24.137642', 106, true);
INSERT INTO public.flyway_schema_history VALUES (14, '14', 'add course enrolled mssv', 'SQL', 'V14__add_course_enrolled_mssv.sql', 315560220, 'doan', '2026-05-23 14:26:52.304972', 134, true);
INSERT INTO public.flyway_schema_history VALUES (15, '15', 'add topic proposing group id', 'SQL', 'V15__add_topic_proposing_group_id.sql', -885532889, 'doan', '2026-05-23 18:58:57.833294', 65, true);
INSERT INTO public.flyway_schema_history VALUES (16, '16', 'backfill topic proposing group id', 'SQL', 'V16__backfill_topic_proposing_group_id.sql', -75369370, 'doan', '2026-05-23 19:06:43.109348', 18, true);
INSERT INTO public.flyway_schema_history VALUES (17, '17', 'add firebase status sync pending', 'SQL', 'V17__add_firebase_status_sync_pending.sql', 505334147, 'doan', '2026-05-25 17:48:07.596759', 58, true);
INSERT INTO public.flyway_schema_history VALUES (18, '18', 'index dashboard registration course status', 'SQL', 'V18__index_dashboard_registration_course_status.sql', -1812841330, 'doan', '2026-05-25 17:48:07.678228', 12, true);


ALTER TABLE public.flyway_schema_history ENABLE TRIGGER ALL;

--
-- Data for Name: friendships; Type: TABLE DATA; Schema: public; Owner: doan
--

ALTER TABLE public.friendships DISABLE TRIGGER ALL;

INSERT INTO public.friendships VALUES ('668379e9-fddc-4fb6-8270-acfa76fc0f7b', 'JX3quSNR5BVDc617fCICYFLNk9j1', 'ZNDJP3KW3qcqoTB4BvRvfyCiUpE2', 'rejected', '2026-05-24 11:30:02.600583', NULL);
INSERT INTO public.friendships VALUES ('fb4bdab0-ebbb-45c0-a006-14e6ad554b60', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'ZNDJP3KW3qcqoTB4BvRvfyCiUpE2', 'pending', '2026-05-24 13:55:26.259519', NULL);


ALTER TABLE public.friendships ENABLE TRIGGER ALL;

--
-- Data for Name: groups; Type: TABLE DATA; Schema: public; Owner: doan
--

ALTER TABLE public.groups DISABLE TRIGGER ALL;

INSERT INTO public.groups VALUES ('b4bcb6db-b90a-4486-91bd-4549febc38ff', 'uia', '3482a084-4162-41f9-8026-f597d72a1201', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'LXYKYOCX', 'registered', '2026-05-23 09:28:41.101', '2026-05-24 07:01:13.177998');
INSERT INTO public.groups VALUES ('73000000-0000-4000-8000-000000000001', 'Nhóm Mobile Demo', '71000000-0000-4000-8000-000000000001', 'SpizBZao6JVbwqSi3vYwNCm31Nl2', 'MOBILE01', 'registered', '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768');
INSERT INTO public.groups VALUES ('73000000-0000-4000-8000-000000000002', 'Nhóm Web Demo', '71000000-0000-4000-8000-000000000002', 'Nf1D3utkZMOLEwuRXbTOpsSQAIQ2', 'WEBDEMO1', 'forming', '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768');
INSERT INTO public.groups VALUES ('73000000-0000-4000-8000-000000000003', 'Nhóm AI Demo', '71000000-0000-4000-8000-000000000003', 'FEG0NQcNukNtFHDKDaPD9dM4Nq63', 'AIDEMO01', 'completed', '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768');


ALTER TABLE public.groups ENABLE TRIGGER ALL;

--
-- Data for Name: group_documents; Type: TABLE DATA; Schema: public; Owner: doan
--

ALTER TABLE public.group_documents DISABLE TRIGGER ALL;

INSERT INTO public.group_documents VALUES ('d34657a9-16ef-4e14-8bf3-26dc768bd294', 'b4bcb6db-b90a-4486-91bd-4549febc38ff', 'ee.txt', 'https://firebasestorage.googleapis.com/v0/b/flutter-courseregis.firebasestorage.app/o/groups%2Fb4bcb6db-b90a-4486-91bd-4549febc38ff%2Fdocuments%2F1779611235449009-16433280-ee.txt?alt=media&token=37015a97-97cf-41fa-b3ce-1eadb4d25440', 'groups/b4bcb6db-b90a-4486-91bd-4549febc38ff/documents/1779611235449009-16433280-ee.txt', 'txt', 80, 'JX3quSNR5BVDc617fCICYFLNk9j1', 'Nguyễn Tua', '2026-05-24 08:27:20.338443');
INSERT INTO public.group_documents VALUES ('fa1f207e-a312-414a-b651-12ebeaa39f2f', 'b4bcb6db-b90a-4486-91bd-4549febc38ff', 'ee.txt', 'https://firebasestorage.googleapis.com/v0/b/flutter-courseregis.firebasestorage.app/o/groups%2Fb4bcb6db-b90a-4486-91bd-4549febc38ff%2Fdocuments%2F1779611318921896-625863393-ee.txt?alt=media&token=3b3cf88f-e489-4caf-8d60-6253e382b5ea', 'groups/b4bcb6db-b90a-4486-91bd-4549febc38ff/documents/1779611318921896-625863393-ee.txt', 'txt', 80, 'JX3quSNR5BVDc617fCICYFLNk9j1', 'Nguyễn Tua', '2026-05-24 08:28:43.907624');
INSERT INTO public.group_documents VALUES ('a6f86802-4a8a-4a5f-9fe3-f225187b7e34', 'b4bcb6db-b90a-4486-91bd-4549febc38ff', 'THPTTKHT.xlsx', 'https://firebasestorage.googleapis.com/v0/b/flutter-courseregis.firebasestorage.app/o/groups%2Fb4bcb6db-b90a-4486-91bd-4549febc38ff%2Fdocuments%2F1779612422336573-2839980483-THPTTKHT.xlsx?alt=media&token=abc9a74e-5ec3-4d72-a823-73cb6fb539d4', 'groups/b4bcb6db-b90a-4486-91bd-4549febc38ff/documents/1779612422336573-2839980483-THPTTKHT.xlsx', 'xlsx', 9305, 'JX3quSNR5BVDc617fCICYFLNk9j1', 'Nguyễn Tua', '2026-05-24 08:47:08.635811');
INSERT INTO public.group_documents VALUES ('adf35e14-0469-4289-98c7-bfee02efa002', 'b4bcb6db-b90a-4486-91bd-4549febc38ff', 'CAO-QUỐC-PHÚ-2026.4-NATTEST-N4-成績表.pdf', 'https://firebasestorage.googleapis.com/v0/b/flutter-courseregis.firebasestorage.app/o/groups%2Fb4bcb6db-b90a-4486-91bd-4549febc38ff%2Fdocuments%2F1779613105707778-3942058854-CAO-QU_C-PH_-2026.4-NATTEST-N4-___.pdf?alt=media&token=9510b498-13f1-437b-93a0-fc9add4da41e', 'groups/b4bcb6db-b90a-4486-91bd-4549febc38ff/documents/1779613105707778-3942058854-CAO-QU_C-PH_-2026.4-NATTEST-N4-___.pdf', 'pdf', 549010, 'JX3quSNR5BVDc617fCICYFLNk9j1', 'Nguyễn Tua', '2026-05-24 08:58:33.440488');
INSERT INTO public.group_documents VALUES ('ec69f01e-b3ea-4c6d-9019-27498cd9dc4f', 'b4bcb6db-b90a-4486-91bd-4549febc38ff', 'CAO-QUỐC-PHÚ-2026.4-NATTEST-N4-成績表.pdf', 'https://firebasestorage.googleapis.com/v0/b/flutter-courseregis.firebasestorage.app/o/groups%2Fb4bcb6db-b90a-4486-91bd-4549febc38ff%2Fdocuments%2F1779613439309778-488376485-CAO-QU_C-PH_-2026.4-NATTEST-N4-___.pdf?alt=media&token=29cdcc92-ba6b-435e-b6c2-082ecfa066d0', 'groups/b4bcb6db-b90a-4486-91bd-4549febc38ff/documents/1779613439309778-488376485-CAO-QU_C-PH_-2026.4-NATTEST-N4-___.pdf', 'pdf', 549010, 'JX3quSNR5BVDc617fCICYFLNk9j1', 'Nguyễn Tua', '2026-05-24 09:04:06.530851');


ALTER TABLE public.group_documents ENABLE TRIGGER ALL;

--
-- Data for Name: group_members; Type: TABLE DATA; Schema: public; Owner: doan
--

ALTER TABLE public.group_members DISABLE TRIGGER ALL;

INSERT INTO public.group_members VALUES ('b4bcb6db-b90a-4486-91bd-4549febc38ff', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'leader', '2026-05-23 09:28:41.07313', '3482a084-4162-41f9-8026-f597d72a1201');
INSERT INTO public.group_members VALUES ('b4bcb6db-b90a-4486-91bd-4549febc38ff', 'JX3quSNR5BVDc617fCICYFLNk9j1', 'member', '2026-05-23 10:28:00.817854', '3482a084-4162-41f9-8026-f597d72a1201');
INSERT INTO public.group_members VALUES ('b4bcb6db-b90a-4486-91bd-4549febc38ff', 'ZNDJP3KW3qcqoTB4BvRvfyCiUpE2', 'member', '2026-05-23 11:39:17.593005', '3482a084-4162-41f9-8026-f597d72a1201');
INSERT INTO public.group_members VALUES ('73000000-0000-4000-8000-000000000001', 'SpizBZao6JVbwqSi3vYwNCm31Nl2', 'leader', '2026-05-31 12:58:54.262355', '71000000-0000-4000-8000-000000000001');
INSERT INTO public.group_members VALUES ('73000000-0000-4000-8000-000000000001', 'PAFqZdMQeAdWBh4VDN9tD2wCdob2', 'member', '2026-05-31 12:58:54.262355', '71000000-0000-4000-8000-000000000001');
INSERT INTO public.group_members VALUES ('73000000-0000-4000-8000-000000000001', 'cdWaoccAASThreGigsATpoOOdMy2', 'member', '2026-05-31 12:58:54.262355', '71000000-0000-4000-8000-000000000001');
INSERT INTO public.group_members VALUES ('73000000-0000-4000-8000-000000000002', 'Nf1D3utkZMOLEwuRXbTOpsSQAIQ2', 'leader', '2026-05-31 12:58:54.262355', '71000000-0000-4000-8000-000000000002');
INSERT INTO public.group_members VALUES ('73000000-0000-4000-8000-000000000002', 'DsGz2W1YZRduQqvUtupkXDtmjkz1', 'member', '2026-05-31 12:58:54.262355', '71000000-0000-4000-8000-000000000002');
INSERT INTO public.group_members VALUES ('73000000-0000-4000-8000-000000000002', '1mP0f6xouMUr0VTaNieVzFt0VMG3', 'member', '2026-05-31 12:58:54.262355', '71000000-0000-4000-8000-000000000002');
INSERT INTO public.group_members VALUES ('73000000-0000-4000-8000-000000000003', 'FEG0NQcNukNtFHDKDaPD9dM4Nq63', 'leader', '2026-05-31 12:58:54.262355', '71000000-0000-4000-8000-000000000003');
INSERT INTO public.group_members VALUES ('73000000-0000-4000-8000-000000000003', 'JwcyYGhpVBPyf2VbnM80SXbF6Il2', 'member', '2026-05-31 12:58:54.262355', '71000000-0000-4000-8000-000000000003');
INSERT INTO public.group_members VALUES ('73000000-0000-4000-8000-000000000003', 'AG6f75A9uZMIEW38phofrXi2NLw1', 'member', '2026-05-31 12:58:54.262355', '71000000-0000-4000-8000-000000000003');


ALTER TABLE public.group_members ENABLE TRIGGER ALL;

--
-- Data for Name: join_requests; Type: TABLE DATA; Schema: public; Owner: doan
--

ALTER TABLE public.join_requests DISABLE TRIGGER ALL;



ALTER TABLE public.join_requests ENABLE TRIGGER ALL;

--
-- Data for Name: notifications; Type: TABLE DATA; Schema: public; Owner: doan
--

ALTER TABLE public.notifications DISABLE TRIGGER ALL;

INSERT INTO public.notifications VALUES ('090cbe47-405c-4602-9814-c942c223a46d', 'REjrGcnO4TU7GhffZf0upLrGNUf2', 'TOPIC_PROPOSED', 'Sinh viên đề xuất đề tài mới', 'Đề tài: quản lý quán ăn — Sinh viên: ZNDJP3KW3qcqoTB4BvRvfyCiUpE2', '1831bbae-0e77-48dc-9309-662075bfbe8c', 'TOPIC', false, '2026-05-23 11:44:18.220038');
INSERT INTO public.notifications VALUES ('3f9a2402-12fe-41da-adce-3d7e85c17700', 'REjrGcnO4TU7GhffZf0upLrGNUf2', 'TOPIC_PROPOSED', 'Sinh viên đề xuất đề tài mới', 'Đề tài: é é — Sinh viên: RSlaiRQPFqT0BY6ajVdrNO3sUIF2', '74dae2bb-e828-422c-a347-be3b75e248d0', 'TOPIC', false, '2026-05-23 11:49:35.964601');
INSERT INTO public.notifications VALUES ('c6977572-240e-4153-b313-c07d303e378a', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'REGISTRATION_APPROVED', 'Đăng ký đề tài được duyệt', 'Nhóm của bạn đã được duyệt đăng ký đề tài (ID: 1e603275-1d71-4687-94c6-d3aa4e0cb515)', '1e603275-1d71-4687-94c6-d3aa4e0cb515', 'REGISTRATION', true, '2026-05-23 12:18:21.727189');
INSERT INTO public.notifications VALUES ('8746fa22-33d5-4588-9bc1-d2bb426e9133', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'TOPIC_REJECTED', 'Đề tài bị từ chối', 'gà lắm em', '74dae2bb-e828-422c-a347-be3b75e248d0', 'TOPIC', true, '2026-05-23 12:24:43.790055');
INSERT INTO public.notifications VALUES ('ec4cddac-dec4-43d5-b740-789ced18ff7b', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'TASK_ASSIGNED', 'Bạn được giao nhiệm vụ mới', 'Nhiệm vụ: é', 'b2a48e71-bb83-4395-9e97-dc2e87783fe3', 'TASK', true, '2026-05-23 12:44:57.073162');
INSERT INTO public.notifications VALUES ('9ebe9db4-fbfc-4768-8f20-f00bbf63eff1', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'TASK_ASSIGNED', 'Bạn được giao nhiệm vụ mới', 'Nhiệm vụ: fukthatshit', '0ab144cf-40ff-4dbb-85d1-1f8590e2ea26', 'TASK', true, '2026-05-23 12:43:10.424138');
INSERT INTO public.notifications VALUES ('de429bd9-8e28-459d-b76b-e25e65588d86', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'TASK_ASSIGNED', 'Bạn được giao nhiệm vụ mới', 'Nhiệm vụ: ez', 'a6590e94-db60-4d4a-8417-69062adf4a5b', 'TASK', true, '2026-05-23 12:42:00.579985');
INSERT INTO public.notifications VALUES ('57186345-66da-4db1-a251-db4569e58ae1', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'TASK_ASSIGNED', 'Bạn được giao nhiệm vụ mới', 'Nhiệm vụ: bái cáo ppt', '2c11bb7b-8970-417c-90d0-b22f30e15e30', 'TASK', true, '2026-05-23 12:40:41.533696');
INSERT INTO public.notifications VALUES ('495f35f1-b347-450c-9ab9-21879d81afe7', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'TOPIC_DELETED', 'Đề tài đã bị hủy', 'Đề tài "quản lý quán ăn" đã bị hủy. Lý do: thua rầu', '1831bbae-0e77-48dc-9309-662075bfbe8c', 'TOPIC', true, '2026-05-24 06:52:35.346694');
INSERT INTO public.notifications VALUES ('346b6fb5-ab2d-437f-b7b3-f32edd58d1ca', 'REjrGcnO4TU7GhffZf0upLrGNUf2', 'TOPIC_PROPOSED', 'Sinh viên đề xuất đề tài mới', 'Đề tài: Quản lý cửa hàng điện thoại — Sinh viên: Nguyễn Văn Tú', '03638f63-51b0-49df-baeb-28d81c868412', 'TOPIC', false, '2026-05-24 06:53:21.554279');
INSERT INTO public.notifications VALUES ('564753d4-f19c-4398-9192-d24de911634e', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'TOPIC_APPROVED', 'Đề tài được duyệt', 'Đề tài "Quản lý cửa hàng điện thoại" đã được duyệt', '03638f63-51b0-49df-baeb-28d81c868412', 'TOPIC', true, '2026-05-24 06:53:49.803084');
INSERT INTO public.notifications VALUES ('6b6a92a6-2af5-4be8-b7c0-cf6267764bcb', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'REGISTRATION_APPROVED', 'Đăng ký đề tài được duyệt', 'Nhóm của bạn đã được duyệt đăng ký đề tài (ID: c70a209f-3233-4542-be56-bcbbee0a2aec)', 'c70a209f-3233-4542-be56-bcbbee0a2aec', 'REGISTRATION', true, '2026-05-24 06:53:49.773841');
INSERT INTO public.notifications VALUES ('9b9f5a1b-a2b8-4feb-b80e-cf717bbd3ac6', 'REjrGcnO4TU7GhffZf0upLrGNUf2', 'TOPIC_PROPOSED', 'Sinh viên đề xuất đề tài mới', 'Đề tài: Quản lý phòng trọ — Sinh viên: Nguyễn Văn Tú', 'dac14512-1087-4e4e-b08a-ffe2e9b60927', 'TOPIC', false, '2026-05-24 06:55:37.239359');
INSERT INTO public.notifications VALUES ('07573181-d6e8-4428-a322-da91fa37efa8', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'TOPIC_DELETED', 'Đề tài đã bị hủy', 'Đề tài "Quản lý cửa hàng điện thoại" đã bị hủy. Lý do: gà', '03638f63-51b0-49df-baeb-28d81c868412', 'TOPIC', true, '2026-05-24 06:55:01.346172');
INSERT INTO public.notifications VALUES ('a2aa1071-a798-4183-a984-bc44a81739aa', 'REjrGcnO4TU7GhffZf0upLrGNUf2', 'TOPIC_PROPOSED', 'Sinh viên đề xuất đề tài mới', 'Đề tài: Quản lý đồ án — Sinh viên: Nguyễn Văn Tú', '7bddb178-af16-4ccb-ab13-0e23e1e5c662', 'TOPIC', false, '2026-05-24 07:00:50.158911');
INSERT INTO public.notifications VALUES ('2aa8c5ae-8e19-429f-99e8-e2fe37bac2e0', 'JX3quSNR5BVDc617fCICYFLNk9j1', 'TASK_ASSIGNED', 'Bạn được giao nhiệm vụ mới', 'Nhiệm vụ: ú í é', 'eb72c284-1f19-4fd6-8843-59354988c361', 'TASK', true, '2026-05-23 12:41:40.918137');
INSERT INTO public.notifications VALUES ('d9c110f4-d0fb-451e-bd1e-6ff91a792716', 'JX3quSNR5BVDc617fCICYFLNk9j1', 'TASK_ASSIGNED', 'Bạn được giao nhiệm vụ mới', 'Nhiệm vụ: fukthatshit', '0ab144cf-40ff-4dbb-85d1-1f8590e2ea26', 'TASK', true, '2026-05-23 12:43:10.544682');
INSERT INTO public.notifications VALUES ('eb8098a1-7726-4b2c-af8f-4a8a9ca83fbb', 'JX3quSNR5BVDc617fCICYFLNk9j1', 'TASK_ASSIGNED', 'Bạn được giao nhiệm vụ mới', 'Nhiệm vụ: jj', '5ad7793c-01f3-42ae-b1b2-a1ae97573f32', 'TASK', true, '2026-05-23 12:43:26.848126');
INSERT INTO public.notifications VALUES ('86f3c3b3-4b35-4103-b48a-f64cb5149081', 'JX3quSNR5BVDc617fCICYFLNk9j1', 'TOPIC_DELETED', 'Đề tài đã bị hủy', 'Đề tài "quản lý quán ăn" đã bị hủy. Lý do: thua rầu', '1831bbae-0e77-48dc-9309-662075bfbe8c', 'TOPIC', true, '2026-05-24 06:52:35.849691');
INSERT INTO public.notifications VALUES ('4617c26a-0e4c-46d6-8258-bacba57524d0', 'JX3quSNR5BVDc617fCICYFLNk9j1', 'TOPIC_APPROVED', 'Đề tài được duyệt', 'Đề tài "Quản lý cửa hàng điện thoại" đã được duyệt', '03638f63-51b0-49df-baeb-28d81c868412', 'TOPIC', true, '2026-05-24 06:53:50.023968');
INSERT INTO public.notifications VALUES ('7b6da383-9e22-427d-b976-420fcf9fb216', 'ZNDJP3KW3qcqoTB4BvRvfyCiUpE2', 'TOPIC_APPROVED', 'Đề tài được duyệt', 'Đề tài "quản lý quán ăn" đã được duyệt', '1831bbae-0e77-48dc-9309-662075bfbe8c', 'TOPIC', true, '2026-05-23 11:48:23.299649');
INSERT INTO public.notifications VALUES ('632a298a-5038-435f-bbd1-cc0bdc8a786c', 'ZNDJP3KW3qcqoTB4BvRvfyCiUpE2', 'TASK_ASSIGNED', 'Bạn được giao nhiệm vụ mới', 'Nhiệm vụ: bnn', '93450b6f-d38f-45a1-a774-683e55c0f713', 'TASK', true, '2026-05-23 12:43:19.761943');
INSERT INTO public.notifications VALUES ('7244c98b-97f3-4f36-95fb-678288d5e0bb', 'ZNDJP3KW3qcqoTB4BvRvfyCiUpE2', 'TASK_ASSIGNED', 'Bạn được giao nhiệm vụ mới', 'Nhiệm vụ: jj', '5ad7793c-01f3-42ae-b1b2-a1ae97573f32', 'TASK', true, '2026-05-23 12:43:26.840634');
INSERT INTO public.notifications VALUES ('581325fe-af0e-4fe0-98e9-c68826d35e8f', 'ZNDJP3KW3qcqoTB4BvRvfyCiUpE2', 'TOPIC_DELETED', 'Đề tài đã bị hủy', 'Đề tài "quản lý quán ăn" đã bị hủy. Lý do: thua rầu', '1831bbae-0e77-48dc-9309-662075bfbe8c', 'TOPIC', true, '2026-05-24 06:52:35.840857');
INSERT INTO public.notifications VALUES ('c3e2ecf2-1550-4efc-a55a-947fc01ba9b3', 'ZNDJP3KW3qcqoTB4BvRvfyCiUpE2', 'TOPIC_APPROVED', 'Đề tài được duyệt', 'Đề tài "Quản lý cửa hàng điện thoại" đã được duyệt', '03638f63-51b0-49df-baeb-28d81c868412', 'TOPIC', true, '2026-05-24 06:53:50.016716');
INSERT INTO public.notifications VALUES ('06d71c52-2205-4a58-b5c8-94e04b102b02', 'ZNDJP3KW3qcqoTB4BvRvfyCiUpE2', 'TOPIC_DELETED', 'Đề tài đã bị hủy', 'Đề tài "Quản lý cửa hàng điện thoại" đã bị hủy. Lý do: gà', '03638f63-51b0-49df-baeb-28d81c868412', 'TOPIC', true, '2026-05-24 06:55:01.454668');
INSERT INTO public.notifications VALUES ('68c49ef8-c518-4136-a90c-f94059e2b49c', 'ZNDJP3KW3qcqoTB4BvRvfyCiUpE2', 'TOPIC_APPROVED', 'Đề tài được duyệt', 'Đề tài "Quản lý phòng trọ" đã được duyệt', 'dac14512-1087-4e4e-b08a-ffe2e9b60927', 'TOPIC', true, '2026-05-24 06:56:04.131508');
INSERT INTO public.notifications VALUES ('50be00c6-de99-4a91-ad4f-3e04a436563e', 'ZNDJP3KW3qcqoTB4BvRvfyCiUpE2', 'TOPIC_DELETED', 'Đề tài đã bị hủy', 'Đề tài "Quản lý phòng trọ" đã bị hủy. Lý do: thua', 'dac14512-1087-4e4e-b08a-ffe2e9b60927', 'TOPIC', true, '2026-05-24 07:00:13.226366');
INSERT INTO public.notifications VALUES ('48616096-e60b-4ec7-a4c8-a287c573f520', 'ZNDJP3KW3qcqoTB4BvRvfyCiUpE2', 'TOPIC_APPROVED', 'Đề tài được duyệt', 'Đề tài "Quản lý đồ án" đã được duyệt', '7bddb178-af16-4ccb-ab13-0e23e1e5c662', 'TOPIC', true, '2026-05-24 07:01:13.378855');
INSERT INTO public.notifications VALUES ('89a77ef7-6d4d-4e97-9949-e2657edccf43', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'TOPIC_APPROVED', 'Đề tài được duyệt', 'Đề tài "Quản lý đồ án" đã được duyệt', '7bddb178-af16-4ccb-ab13-0e23e1e5c662', 'TOPIC', true, '2026-05-24 07:01:13.209376');
INSERT INTO public.notifications VALUES ('97f3f927-fbd4-44f6-8cff-fbce3fb87943', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'TOPIC_DELETED', 'Đề tài đã bị hủy', 'Đề tài "Quản lý phòng trọ" đã bị hủy. Lý do: thua', 'dac14512-1087-4e4e-b08a-ffe2e9b60927', 'TOPIC', true, '2026-05-24 07:00:12.786666');
INSERT INTO public.notifications VALUES ('9d486c2a-db2d-4892-8a28-22c4af84b92b', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'TOPIC_APPROVED', 'Đề tài được duyệt', 'Đề tài "Quản lý phòng trọ" đã được duyệt', 'dac14512-1087-4e4e-b08a-ffe2e9b60927', 'TOPIC', true, '2026-05-24 06:56:04.027842');
INSERT INTO public.notifications VALUES ('27380d1d-521c-42a0-abb0-e39bd3623962', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'REGISTRATION_APPROVED', 'Đăng ký đề tài được duyệt', 'Nhóm của bạn đã được duyệt đăng ký đề tài (ID: 1a24839a-881a-4ca1-adaa-5989bc8beb79)', '1a24839a-881a-4ca1-adaa-5989bc8beb79', 'REGISTRATION', true, '2026-05-24 06:56:04.026896');
INSERT INTO public.notifications VALUES ('6aa8ae6c-8393-4cf0-81dd-c25127d0ce84', 'JX3quSNR5BVDc617fCICYFLNk9j1', 'TOPIC_DELETED', 'Đề tài đã bị hủy', 'Đề tài "Quản lý cửa hàng điện thoại" đã bị hủy. Lý do: gà', '03638f63-51b0-49df-baeb-28d81c868412', 'TOPIC', true, '2026-05-24 06:55:01.469228');
INSERT INTO public.notifications VALUES ('c6752b23-e2a9-4ce4-a8d6-661803630378', 'JX3quSNR5BVDc617fCICYFLNk9j1', 'TOPIC_APPROVED', 'Đề tài được duyệt', 'Đề tài "Quản lý phòng trọ" đã được duyệt', 'dac14512-1087-4e4e-b08a-ffe2e9b60927', 'TOPIC', true, '2026-05-24 06:56:04.141197');
INSERT INTO public.notifications VALUES ('b8321176-9d5e-4747-8a45-d47946472196', 'JX3quSNR5BVDc617fCICYFLNk9j1', 'TOPIC_DELETED', 'Đề tài đã bị hủy', 'Đề tài "Quản lý phòng trọ" đã bị hủy. Lý do: thua', 'dac14512-1087-4e4e-b08a-ffe2e9b60927', 'TOPIC', true, '2026-05-24 07:00:13.243544');
INSERT INTO public.notifications VALUES ('bd92af0f-2561-42cf-acda-9e75ba130c89', 'JX3quSNR5BVDc617fCICYFLNk9j1', 'TOPIC_APPROVED', 'Đề tài được duyệt', 'Đề tài "Quản lý đồ án" đã được duyệt', '7bddb178-af16-4ccb-ab13-0e23e1e5c662', 'TOPIC', true, '2026-05-24 07:01:13.401143');
INSERT INTO public.notifications VALUES ('eca649d8-3708-4158-9f5e-466988ab096b', 'ZNDJP3KW3qcqoTB4BvRvfyCiUpE2', 'FRIEND_REQUEST_RECEIVED', 'Lời mời kết bạn mới', 'Nguyễn Văn Tú đã gửi cho bạn lời mời kết bạn.', 'fb4bdab0-ebbb-45c0-a006-14e6ad554b60', 'FRIENDSHIP', true, '2026-05-24 14:57:48.2798');
INSERT INTO public.notifications VALUES ('3f792cbe-64ce-4276-9f49-753f8abcaa52', 'ZNDJP3KW3qcqoTB4BvRvfyCiUpE2', 'FRIEND_REQUEST_RECEIVED', 'Lời mời kết bạn mới', 'Nguyễn Văn Tú đã gửi cho bạn lời mời kết bạn.', 'fb4bdab0-ebbb-45c0-a006-14e6ad554b60', 'FRIENDSHIP', false, '2026-05-24 14:58:39.023273');


ALTER TABLE public.notifications ENABLE TRIGGER ALL;

--
-- Data for Name: peer_reviews; Type: TABLE DATA; Schema: public; Owner: doan
--

ALTER TABLE public.peer_reviews DISABLE TRIGGER ALL;



ALTER TABLE public.peer_reviews ENABLE TRIGGER ALL;

--
-- Data for Name: topics; Type: TABLE DATA; Schema: public; Owner: doan
--

ALTER TABLE public.topics DISABLE TRIGGER ALL;

INSERT INTO public.topics VALUES ('72000000-0000-4000-8000-000000000001', '71000000-0000-4000-8000-000000000001', 'Ứng dụng quản lý chi tiêu cá nhân', 'Đề tài demo cho Lập trình di động.', '["Flutter", "Firebase"]', 'easy', 3, 1, 'uOtCZn2wM7RG6ZKUdjaoCwp6TWw2', false, NULL, 'approved', NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', NULL);
INSERT INTO public.topics VALUES ('72000000-0000-4000-8000-000000000002', '71000000-0000-4000-8000-000000000001', 'Ứng dụng đặt lịch khám bệnh', 'Đề tài demo cho Lập trình di động.', '["Flutter", "Spring Boot"]', 'medium', 3, 0, 'uOtCZn2wM7RG6ZKUdjaoCwp6TWw2', false, NULL, 'approved', NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', NULL);
INSERT INTO public.topics VALUES ('72000000-0000-4000-8000-000000000003', '71000000-0000-4000-8000-000000000001', 'Ứng dụng học từ vựng thông minh', 'Đề tài demo cho Lập trình di động.', '["Flutter", "PostgreSQL"]', 'hard', 3, 0, 'uOtCZn2wM7RG6ZKUdjaoCwp6TWw2', false, NULL, 'approved', NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', NULL);
INSERT INTO public.topics VALUES ('7bddb178-af16-4ccb-ab13-0e23e1e5c662', '3482a084-4162-41f9-8026-f597d72a1201', 'Quản lý đồ án', 'qlda', '["react"]', 'medium', 1, 1, 'REjrGcnO4TU7GhffZf0upLrGNUf2', true, 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', 'approved', NULL, '2026-05-24 07:00:50.149177', '2026-05-24 07:01:13.172158', 'b4bcb6db-b90a-4486-91bd-4549febc38ff');
INSERT INTO public.topics VALUES ('59e49ddd-a83c-4360-ab8d-4e0b169a73e0', '3482a084-4162-41f9-8026-f597d72a1201', 'ts', 'typeshi', '["ok"]', 'medium', 1, 0, 'REjrGcnO4TU7GhffZf0upLrGNUf2', false, NULL, 'approved', NULL, '2026-05-25 03:46:30.474196', '2026-05-25 03:46:30.474235', NULL);
INSERT INTO public.topics VALUES ('72000000-0000-4000-8000-000000000004', '71000000-0000-4000-8000-000000000001', 'Ứng dụng quản lý câu lạc bộ sinh viên', 'Đề tài demo cho Lập trình di động.', '["Flutter", "Firebase"]', 'easy', 3, 0, 'uOtCZn2wM7RG6ZKUdjaoCwp6TWw2', false, NULL, 'approved', NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', NULL);
INSERT INTO public.topics VALUES ('6504679b-a4a5-42aa-ac25-f1bd23ac26a6', '3482a084-4162-41f9-8026-f597d72a1201', 'App ngân hàng', 'Transaction', '["SQLServer Firebase", "FastAPI"]', 'medium', 3, 0, 'REjrGcnO4TU7GhffZf0upLrGNUf2', false, NULL, 'approved', NULL, '2026-05-28 07:41:27.793836', '2026-05-28 07:41:27.793882', NULL);
INSERT INTO public.topics VALUES ('6caa7240-89f1-49c1-8fd5-0ad570d3e4f5', '3482a084-4162-41f9-8026-f597d72a1201', 'App quản lý chi tiêu', 'Quản lý giao dịch user', '[".NET core"]', 'medium', 1, 0, 'REjrGcnO4TU7GhffZf0upLrGNUf2', false, NULL, 'approved', NULL, '2026-05-28 07:41:27.805782', '2026-05-28 07:41:27.8058', NULL);
INSERT INTO public.topics VALUES ('72000000-0000-4000-8000-000000000005', '71000000-0000-4000-8000-000000000002', 'Website quản lý bán hàng đa kênh', 'Đề tài demo cho Phát triển ứng dụng Web.', '["React", "Spring Boot"]', 'medium', 3, 0, 'LcCxye5SbFQbbJLMwcDuXzebHLF2', false, NULL, 'approved', NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', NULL);
INSERT INTO public.topics VALUES ('72000000-0000-4000-8000-000000000006', '71000000-0000-4000-8000-000000000002', 'Website đặt phòng học trực tuyến', 'Đề tài demo cho Phát triển ứng dụng Web.', '["React", "PostgreSQL"]', 'hard', 3, 0, 'LcCxye5SbFQbbJLMwcDuXzebHLF2', false, NULL, 'approved', NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', NULL);
INSERT INTO public.topics VALUES ('72000000-0000-4000-8000-000000000007', '71000000-0000-4000-8000-000000000002', 'Website quản lý sự kiện sinh viên', 'Đề tài demo cho Phát triển ứng dụng Web.', '["React", "Firebase"]', 'easy', 3, 0, 'LcCxye5SbFQbbJLMwcDuXzebHLF2', false, NULL, 'approved', NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', NULL);
INSERT INTO public.topics VALUES ('72000000-0000-4000-8000-000000000008', '71000000-0000-4000-8000-000000000002', 'Website tuyển dụng thực tập sinh', 'Đề tài demo cho Phát triển ứng dụng Web.', '["React", "Spring Boot"]', 'medium', 3, 0, 'LcCxye5SbFQbbJLMwcDuXzebHLF2', false, NULL, 'approved', NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', NULL);
INSERT INTO public.topics VALUES ('72000000-0000-4000-8000-000000000009', '71000000-0000-4000-8000-000000000003', 'Nhận diện thẻ sinh viên bằng OCR', 'Đề tài demo cho Ứng dụng trí tuệ nhân tạo.', '["Python", "ML Kit"]', 'hard', 3, 1, 'fM4oitlNvpONjU37JP5Rd3TgARo1', false, NULL, 'approved', NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', NULL);
INSERT INTO public.topics VALUES ('72000000-0000-4000-8000-000000000010', '71000000-0000-4000-8000-000000000003', 'Gợi ý đề tài đồ án theo kỹ năng', 'Đề tài demo cho Ứng dụng trí tuệ nhân tạo.', '["Python", "Machine Learning"]', 'easy', 3, 0, 'fM4oitlNvpONjU37JP5Rd3TgARo1', false, NULL, 'approved', NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', NULL);
INSERT INTO public.topics VALUES ('72000000-0000-4000-8000-000000000011', '71000000-0000-4000-8000-000000000003', 'Phân loại phản hồi sinh viên', 'Đề tài demo cho Ứng dụng trí tuệ nhân tạo.', '["Python", "NLP"]', 'medium', 3, 0, 'fM4oitlNvpONjU37JP5Rd3TgARo1', false, NULL, 'approved', NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', NULL);
INSERT INTO public.topics VALUES ('72000000-0000-4000-8000-000000000012', '71000000-0000-4000-8000-000000000003', 'Trợ lý học tập hỏi đáp thông minh', 'Đề tài demo cho Ứng dụng trí tuệ nhân tạo.', '["Python", "LLM"]', 'hard', 3, 0, 'fM4oitlNvpONjU37JP5Rd3TgARo1', false, NULL, 'approved', NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768', NULL);


ALTER TABLE public.topics ENABLE TRIGGER ALL;

--
-- Data for Name: registrations; Type: TABLE DATA; Schema: public; Owner: doan
--

ALTER TABLE public.registrations DISABLE TRIGGER ALL;

INSERT INTO public.registrations VALUES ('bfb3a4e9-2168-447e-8a2b-3c6ed16bff14', 'b4bcb6db-b90a-4486-91bd-4549febc38ff', '7bddb178-af16-4ccb-ab13-0e23e1e5c662', '3482a084-4162-41f9-8026-f597d72a1201', 'approved', NULL, 'REjrGcnO4TU7GhffZf0upLrGNUf2', '2026-05-24 07:01:13.170607', '2026-05-24 07:01:13.168069');
INSERT INTO public.registrations VALUES ('74000000-0000-4000-8000-000000000001', '73000000-0000-4000-8000-000000000001', '72000000-0000-4000-8000-000000000001', '71000000-0000-4000-8000-000000000001', 'approved', NULL, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768');
INSERT INTO public.registrations VALUES ('74000000-0000-4000-8000-000000000003', '73000000-0000-4000-8000-000000000003', '72000000-0000-4000-8000-000000000009', '71000000-0000-4000-8000-000000000003', 'approved', NULL, NULL, '2026-05-31 12:58:54.262355', '2026-05-31 12:59:48.336768');


ALTER TABLE public.registrations ENABLE TRIGGER ALL;

--
-- Data for Name: tasks; Type: TABLE DATA; Schema: public; Owner: doan
--

ALTER TABLE public.tasks DISABLE TRIGGER ALL;

INSERT INTO public.tasks VALUES ('eb72c284-1f19-4fd6-8843-59354988c361', 'b4bcb6db-b90a-4486-91bd-4549febc38ff', 'ú í é', 'ok', 'todo', 'medium', '2026-05-30 12:41:00', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', '2026-05-23 12:41:40.899283', '2026-05-23 12:41:40.89929');
INSERT INTO public.tasks VALUES ('a6590e94-db60-4d4a-8417-69062adf4a5b', 'b4bcb6db-b90a-4486-91bd-4549febc38ff', 'ez', 'zzzz', 'todo', 'medium', NULL, 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', '2026-05-23 12:42:00.561601', '2026-05-23 12:42:00.561608');
INSERT INTO public.tasks VALUES ('0ab144cf-40ff-4dbb-85d1-1f8590e2ea26', 'b4bcb6db-b90a-4486-91bd-4549febc38ff', 'fukthatshit', 'êjdjd', 'todo', 'medium', NULL, 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', '2026-05-23 12:43:10.405686', '2026-05-23 12:43:10.405693');
INSERT INTO public.tasks VALUES ('93450b6f-d38f-45a1-a774-683e55c0f713', 'b4bcb6db-b90a-4486-91bd-4549febc38ff', 'bnn', 'nnn', 'todo', 'medium', NULL, 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', '2026-05-23 12:43:19.7398', '2026-05-23 12:43:19.739809');
INSERT INTO public.tasks VALUES ('5ad7793c-01f3-42ae-b1b2-a1ae97573f32', 'b4bcb6db-b90a-4486-91bd-4549febc38ff', 'jj', 'nn', 'todo', 'medium', NULL, 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', '2026-05-23 12:43:26.822788', '2026-05-23 12:43:26.822798');
INSERT INTO public.tasks VALUES ('b2a48e71-bb83-4395-9e97-dc2e87783fe3', 'b4bcb6db-b90a-4486-91bd-4549febc38ff', 'é', '', 'todo', 'medium', NULL, 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2', '2026-05-23 12:44:57.052783', '2026-05-23 12:44:57.052789');


ALTER TABLE public.tasks ENABLE TRIGGER ALL;

--
-- Data for Name: task_assignees; Type: TABLE DATA; Schema: public; Owner: doan
--

ALTER TABLE public.task_assignees DISABLE TRIGGER ALL;

INSERT INTO public.task_assignees VALUES ('eb72c284-1f19-4fd6-8843-59354988c361', 'JX3quSNR5BVDc617fCICYFLNk9j1');
INSERT INTO public.task_assignees VALUES ('a6590e94-db60-4d4a-8417-69062adf4a5b', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2');
INSERT INTO public.task_assignees VALUES ('0ab144cf-40ff-4dbb-85d1-1f8590e2ea26', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2');
INSERT INTO public.task_assignees VALUES ('0ab144cf-40ff-4dbb-85d1-1f8590e2ea26', 'JX3quSNR5BVDc617fCICYFLNk9j1');
INSERT INTO public.task_assignees VALUES ('93450b6f-d38f-45a1-a774-683e55c0f713', 'ZNDJP3KW3qcqoTB4BvRvfyCiUpE2');
INSERT INTO public.task_assignees VALUES ('5ad7793c-01f3-42ae-b1b2-a1ae97573f32', 'ZNDJP3KW3qcqoTB4BvRvfyCiUpE2');
INSERT INTO public.task_assignees VALUES ('5ad7793c-01f3-42ae-b1b2-a1ae97573f32', 'JX3quSNR5BVDc617fCICYFLNk9j1');
INSERT INTO public.task_assignees VALUES ('b2a48e71-bb83-4395-9e97-dc2e87783fe3', 'RSlaiRQPFqT0BY6ajVdrNO3sUIF2');


ALTER TABLE public.task_assignees ENABLE TRIGGER ALL;

--
-- Data for Name: topic_attachments; Type: TABLE DATA; Schema: public; Owner: doan
--

ALTER TABLE public.topic_attachments DISABLE TRIGGER ALL;



ALTER TABLE public.topic_attachments ENABLE TRIGGER ALL;

--
-- PostgreSQL database dump complete
--

\unrestrict pw4Kga6ZN4jSudRGeRl4QaZLhessaR2u2xsvNyyP78NaxdsVf4uqhA9a2ZojhRv

