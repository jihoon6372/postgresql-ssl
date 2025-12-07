-- 초기 테스트용 역할 생성: client cert의 CN 과 동일한 이름으로 생성
CREATE ROLE myapp_user LOGIN;

-- 데이터베이스 생성
CREATE DATABASE mydb OWNER myapp_user;