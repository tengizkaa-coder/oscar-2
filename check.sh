#!/usr/bin/env bash
# Проверка DNS + HTTPS + перехода для produkti-alko.website.
# Запуск: bash check.sh
# Требует: curl. DNS-часть работает и без dig/nslookup.

DOMAIN="produkti-alko.website"
WWW="www.produkti-alko.website"
TARGET="https://alcohub-msk.com/"
GH_PAGES_IPS="185.199.108.153 185.199.109.153 185.199.110.153 185.199.111.153"

pass=0; fail=0; wait=0
ok()   { printf '  \033[32mOK\033[0m   %s\n' "$1";   pass=$((pass+1)); }
no()   { printf '  \033[31mFAIL\033[0m %s\n' "$1";   fail=$((fail+1)); }
pend() { printf '  \033[33mWAIT\033[0m %s\n' "$1";   wait=$((wait+1)); }

echo "=== 1. DNS: A-записи апекса ($DOMAIN) ==="
IPS=$(python3 -c "
import socket,sys
try:
    print(' '.join(sorted({a[4][0] for a in socket.getaddrinfo('$DOMAIN',443,socket.AF_INET)})))
except Exception as e:
    print('ERR')
")
if [ "$IPS" = "ERR" ]; then
  no "A-записи не резолвятся"
else
  for ip in $GH_PAGES_IPS; do
    case " $IPS " in *" $ip "*) ok "A $ip" ;; *) no "нет A-записи $ip (есть: $IPS)" ;; esac
  done
fi

echo "=== 2. DNS: CNAME для $WWW ==="
CN=$(python3 -c "
import socket,struct,random
def q(name,t):
    tid=random.randint(0,65535); p=struct.pack('>HHHHHH',tid,0x0100,1,0,0,0)
    for l in name.split('.'): p+=bytes([len(l)])+l.encode()
    p+=b'\x00'+struct.pack('>HH',t,1)
    s=socket.socket(socket.AF_INET,socket.SOCK_DGRAM); s.settimeout(6)
    for ns in ('8.8.8.8','1.1.1.1'):
        try:
            s.sendto(p,(ns,53)); d,_=s.recvfrom(4096); break
        except Exception: continue
    else: return 'ERR'
    s.close()
    i=12
    while d[i]!=0: i+=d[i]+1
    i+=5
    an=struct.unpack('>H',d[6:8])[0]; out=[]
    for _ in range(an):
        if d[i]&0xC0==0xC0: i+=2
        else:
            while d[i]!=0: i+=d[i]+1
            i+=1
        ty,cl,ttl,rl=struct.unpack('>HHIH',d[i:i+10]); i+=10; rd=d[i:i+rl]; i+=rl
        if ty==5:
            parts=[]; j=0
            while j<len(rd):
                L=rd[j]; j+=1; parts.append(rd[j:j+L].decode()); j+=L
            out.append('.'.join(parts))
    return ' '.join(out) or 'NONE'
print(q('$WWW',5))
")
case "$CN" in
  *tengizkaa-coder.github.io*) ok "CNAME $WWW -> $CN" ;;
  ERR)   no "DNS-запрос не прошёл (нет доступа к UDP/53)" ;;
  NONE)  no "CNAME для $WWW не найден" ;;
  *)     no "CNAME $WWW -> $CN (ожидался tengizkaa-coder.github.io)" ;;
esac

echo "=== 3. HTTPS апекса: https://$DOMAIN/ ==="
CODE=$(curl -sS -o /tmp/apex.body -w '%{http_code}' --max-time 20 "https://$DOMAIN/" 2>/tmp/apex.err); RC=$?
if [ $RC -ne 0 ]; then
  if grep -qi 'certificate\|SSL' /tmp/apex.err; then
    pend "сертификат ещё не выпущен/не применился: $(head -c 120 /tmp/apex.err)"
  else
    pend "сайт пока не отвечает (Pages не включён или деплой не завершён): $(head -c 120 /tmp/apex.err)"
  fi
elif [ "$CODE" = "200" ]; then
  ok "HTTP $CODE"
  if grep -q 'http-equiv="refresh"' /tmp/apex.body && grep -q "$TARGET" /tmp/apex.body; then
    ok "в HTML есть мета-редирект на $TARGET"
  else
    no "в HTML нет ожидаемого мета-редиректа"
  fi
  grep -q 'Перейти на сайт' /tmp/apex.body && ok "запасная ссылка «Перейти на сайт» есть в разметке (скрыта до 2 с)" || no "нет запасной ссылки"
  grep -q 'location.replace("https://alcohub-msk.com/")' /tmp/apex.body && ok "JS-переход location.replace() в <head> на месте" || no "нет JS-перехода в <head>"
else
  no "HTTP $CODE"
fi

echo "=== 4. HTTPS www: https://$WWW/ ==="
CODE=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 20 "https://$WWW/" 2>/tmp/www.err); RC=$?
if [ $RC -ne 0 ]; then
  pend "www пока недоступен по HTTPS: $(head -c 120 /tmp/www.err)"
elif [ "$CODE" = "200" ]; then
  ok "HTTP $CODE"
else
  no "HTTP $CODE"
fi

echo "=== 5. Целевой сайт $TARGET (не изменяем, только проверяем доступность) ==="
CODE=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 20 -L "$TARGET" 2>/tmp/t.err); RC=$?
if [ $RC -ne 0 ]; then
  pend "целевой сайт не проверен из этой среды: $(head -c 120 /tmp/t.err)"
else
  ok "HTTP $CODE"
fi

echo
echo "Итог: OK=$pass  FAIL=$fail  WAIT=$wait"
[ $fail -eq 0 ] || exit 1
