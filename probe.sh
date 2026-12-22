#!/bin/bash
IP=162.55.246.220
echo "== date $(date -u) runner $(hostname -I 2>/dev/null)"
echo "== baseline via CF"
curl -s -m 10 -o /dev/null -w 'cf gempad.app %{http_code} %{size_download} %{time_total}\n' https://gempad.app/ || echo cf_fail
echo "== direct TLS --resolve per Host"
for h in gempad.app cdn.gempad.app www.gempad.app tonsale.xyz solsale.app demo.solsale.app devnet.solsale.app testnet.gempad.app gp-live-metro gp-preview-edge metro preview pin media based-pin gp-origin-ipfs gp-media gp-pin gp-api gp-web gp-web-next gp-sol-web gp-live-gp-web gp-live-sol-web gp-live-ton gp-live-media gp-live-pin gp-based-pin gp-metro-db gp-origin-db gp-preview gp-live-preview gp-live-metro-api gp-live-metro-web metro-api metro-web gm-metro gpmedia gpapi localhost metro.gempad.app preview.gempad.app based-pin.gempad.app pin.gempad.app media.gempad.app gp-origin-ipfs.gempad.app; do
  body=/tmp/pb_$RANDOM
  r=$(curl -sk -m 6 --resolve $h:443:$IP "https://$h/" -o $body -w '%{http_code} %{size_download} %{time_total} %{content_type}')
  sh=$(sha256sum $body 2>/dev/null | cut -c1-12)
  t=$(grep -o '<title>[^<]*' $body 2>/dev/null | head -1 | cut -c1-60)
  echo "$h | $r | $sh | $t"
  rm -f $body
done
echo "== Host header override with SNI gempad.app"
for h in gp-live-metro gp-preview-edge metro preview pin media; do
  body=/tmp/pb2_$RANDOM
  r=$(curl -sk -m 6 --resolve gempad.app:443:$IP -H "Host: $h" "https://gempad.app/" -o $body -w '%{http_code} %{size_download} %{time_total}')
  echo "$h | $r | $(sha256sum $body|cut -c1-12) | $(grep -o '<title>[^<]*' $body|head -1|cut -c1-60)"
  rm -f $body
done
echo "== api endpoint per vhost"
for h in gempad.app gp-live-metro gp-preview-edge metro preview gp-api gp-web gp-live-gp-api; do
  r=$(curl -sk -m 6 --resolve $h:443:$IP "https://$h/api/admin/get-points" -o /tmp/pb3 -w '%{http_code} %{size_download} %{time_total}')
  echo "$h api | $r | $(head -c 80 /tmp/pb3 | tr '\n' ' ')"
done
echo "== ports"
for p in 22 80 443 3000 3001 3002 3003 3004 3005 3006 3009 3010 3200 5174 8787 18080 27101 27103 27109 5433 33737; do
  if timeout 3 bash -c "echo > /dev/tcp/$IP/$p" 2>/dev/null; then echo "port $p open"; else echo "port $p closed/timeout"; fi
done
echo "== ipv6"
curl -sk -m 6 --resolve gempad.app:443:[2a01:4f8:272:53f9::2] https://gempad.app/ -o /dev/null -w 'v6 %{http_code} %{time_total}\n' || echo v6_fail
