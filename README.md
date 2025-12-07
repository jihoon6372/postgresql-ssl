1. 준비
   chmod +x scripts/\*.sh

2. CA + Server cert 생성
   ./scripts/generate_ca_and_server.sh

3. 도커 시작 (초기화)
   docker compose up -d

   - 초기화가 끝나면 (데이터 디렉터리 생성), 컨테이너 로그 확인:
     docker logs -f postgres18-cert

4. 클라이언트 인증서 생성 (예: myapp_user)
   ./scripts/generate_client_cert.sh myapp_user 365

   -> certs/myapp_user.crt, certs/myapp_user.key 생성

5. 테스트: psql로 접속
   psql "host=localhost port=5432 user=myapp_user dbname=mydb \
   sslmode=verify-full sslcert=./certs/myapp_user.crt sslkey=./certs/myapp_user.key \
   sslrootcert=./certs/ca.crt"

   - 성공하면 비밀번호 없이 접속됩니다.

6. DBeaver / Django 설정

   - DBeaver:

     - Host: localhost (또는 127.0.0.1)
     - SSL 모드 = verify-full
     - SSL 탭에서: client key + client cert + root cert 설정
     - 패스워드 공란
     - 참고: 서버 인증서에 localhost, 127.0.0.1이 SAN으로 포함되어 있어 hostname verification 오류 없이 접속 가능

   - Django (settings.py OPTIONS):
     'sslmode': 'verify-full',
     'sslcert': '/path/to/myapp_user.crt',
     'sslkey': '/path/to/myapp_user.key',
     'sslrootcert': '/path/to/ca.crt'

7. 비밀번호 로그인 제거 (최종 전환)

   - (옵션) 컨테이너 정지:
     docker compose down
   - docker-compose.yml에서 POSTGRES_PASSWORD 줄 제거 (또는 .env에서 제거)
   - 컨테이너 재시작:
     docker compose up -d
   - 확인: client cert 없이 접속 시 실패해야 정상
     psql "host=localhost user=myapp_user sslmode=disable" # 또는 클라이언트 cert 없이 접근 -> 실패

8. 안전권장
   - server.key, client.key 파일의 권한을 600으로 유지
   - CA(특히 ca.key)는 안전한 오프라인 장소에 보관
   - client cert 만료 전 갱신 프로세스 마련 (권장: 만료 30일 전 알림)

---

## 트러블슈팅

### DBeaver: "hostname localhost could not be verified" 오류

원인: 서버 인증서의 호스트명이 접속하는 호스트명과 일치하지 않음

해결방법:

1. 기존 인증서 삭제:

   ```bash
   rm -rf certs/
   ```

2. 스크립트로 인증서 재생성 (SAN이 포함된 인증서 생성):

   ```bash
   ./scripts/generate_ca_and_server.sh
   ./scripts/generate_client_cert.sh myapp_user 365
   ```

3. Docker 컨테이너 재시작:

   ```bash
   docker compose down
   docker compose up -d
   ```

4. DBeaver에서 다시 접속 시도
