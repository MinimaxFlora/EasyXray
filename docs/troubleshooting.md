# Troubleshooting

## Hysteria2 / subscription not ready after install

The IP certificate could not be issued. VLESS still works. Allow
`80/tcp` in the firewall **and** the cloud security group, then rerun
the install script; it reuses existing keys and only completes the
certificate, Hy2 and subscription steps. If something else holds port
80, the script stops it during issuance and restores it afterwards.

## Certificate renewal

A daily cron (`/etc/cron.d/easyxray-cert`) renews when fewer than two
days remain; output goes to `data/renew.log`. Check the expiry in
menu item 3 (node info). If the VPS public IP changed, renewal issues
a fresh certificate for the new address automatically.

## Ports moved away from 443

Something already occupied 443, so VLESS/Hy2/subscription fell forward
through 443,8443,9443,7443,10443,4443,5443,6443. The final ports are in
`.env` and in the node-info output; open those ports in the firewall
and security group. Freeing 443 and rerunning the installer moves them
back only if the containers are stopped first.

## Port hopping does not work

The host needs `nft` or `iptables`; without either, hopping is skipped
and the Hy2 main port still works. Also allow the whole
`2800-3500/udp` range in the cloud security group. The rule is restored
after reboot by `/etc/cron.d/easyxray-hop`.

## Client cannot connect after switching encryption

The share link changes with the mode. Re-import from menu item 3 or
refresh the subscription. The UUID did not change.

## Links contain a wrong address

Set `SERVER_ADDR` in `/opt/docker/EasyXray/.env` to the public IP and
rerun the installer (or `docker compose up -d --force-recreate`, then
menu item 3; subscriptions regenerate on the next install/update).

## Logs

```bash
docker logs xray
docker logs xray-sub
cat /opt/docker/EasyXray/data/renew.log
```
